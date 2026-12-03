# =====================================================================
# BAIXAR TEXTOS — obras em domínio público da Wikisource -> JSON
# Uso:
#   pip install beautifulsoup4
#   export SUPABASE_URL=https://xxxx.supabase.co SUPABASE_ANON_KEY=...
#   python3 baixar_textos.py saida            # todos os livros com link da Wikisource
#   python3 baixar_textos.py saida ENT-0003   # só alguns códigos
# Usa a API REST da Wikimedia (HTML já pronto em cache), 4 pedidos por vez.
# Formato: { titulo, capitulos: [{ titulo, blocos: [[tipo, texto]] }] }
# =====================================================================
import json, os, re, sys, time, urllib.parse, urllib.request
from concurrent.futures import ThreadPoolExecutor
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import limpeza as base

REST = 'https://pt.wikisource.org/api/rest_v1/page/html/'

def html_de(titulo):
    url = REST + urllib.parse.quote(titulo.replace(' ', '_'), safe='')
    for tentativa in range(12):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers=base.UA), timeout=60) as r:
                final = urllib.parse.unquote(r.geturl().split('/page/html/', 1)[1]).split('/', 0)[0]
                html = r.read().decode('utf-8')
                # links do Parsoid: "./Titulo" -> "/wiki/Titulo" (formato que o extrair.py entende)
                html = html.replace('href="./', 'href="/wiki/')
                return final.replace('_', ' '), html
        except urllib.error.HTTPError as e:
            if e.code == 404: return None, None
            if e.code in (429, 502, 503):
                time.sleep(int(e.headers.get('Retry-After') or 5) + 1); continue
            raise
        except Exception:
            time.sleep(3 * (tentativa + 1))
    raise RuntimeError('falhou: ' + titulo)

def baixar(livro):
    titulo = urllib.parse.unquote(livro['link_leitura'].split('/wiki/', 1)[1]).replace('_', ' ')
    titulo, html = html_de(titulo)
    if html is None: return {'erro': 'página não encontrada'}
    subs = base.subpaginas(titulo, html)
    capitulos = []
    if subs:
        def um(par):
            alvo, rotulo = par
            _, h = html_de(alvo)
            if not h: return None
            blocos = base.extrair_blocos(h)
            if not blocos: return None
            return {'titulo': rotulo or alvo.split('/', 1)[1], 'blocos': blocos}
        with ThreadPoolExecutor(4) as ex:
            capitulos = [c for c in ex.map(um, subs) if c]
    else:
        blocos = base.extrair_blocos(html)
        atual = {'titulo': livro['titulo'], 'blocos': []}
        for b in blocos:
            if b[0] == 'h' and atual['blocos'] and len(blocos) > 60:
                capitulos.append(atual); atual = {'titulo': b[1], 'blocos': []}
            atual['blocos'].append(b)
        if atual['blocos']: capitulos.append(atual)
    return {'versao': 1, 'livro_id': livro['id'], 'codigo': livro['codigo_acervo'], 'titulo': livro['titulo'],
            'fonte': livro['link_leitura'], 'capitulos': capitulos}

if __name__ == '__main__':
    pasta = sys.argv[1]
    so = sys.argv[2:]
    os.makedirs(pasta, exist_ok=True)
    url = os.environ['SUPABASE_URL'].rstrip('/') + '/rest/v1/livros?select=id,codigo_acervo,titulo,link_leitura&link_leitura=like.*wikisource.org*&order=id'
    chave = os.environ['SUPABASE_ANON_KEY']
    livros = json.load(urllib.request.urlopen(urllib.request.Request(url, headers={'apikey': chave, 'Authorization': f'Bearer {chave}'})))
    ordem = os.environ.get('ORDEM', 'normal')
    if ordem == 'reversa': livros = livros[::-1]
    elif ordem == 'meio': livros = livros[len(livros) // 2:] + livros[:len(livros) // 2]
    for l in livros:
        if so and l['codigo_acervo'] not in so: continue
        arq = f"{pasta}/{l['codigo_acervo']}.json"
        if os.path.exists(arq) and not so: continue
        try:
            d = baixar(l)
        except Exception as e:
            d = {'erro': str(e)}
        if 'erro' in d or not d['capitulos']:
            print('ERRO', l['codigo_acervo'], l['titulo'], d.get('erro', 'sem capitulos'), flush=True); continue
        json.dump(d, open(arq, 'w'), ensure_ascii=False, separators=(',', ':'))
        chars = sum(len(b[1]) for c in d['capitulos'] for b in c['blocos'])
        print(l['codigo_acervo'], l['titulo'][:35], 'caps', len(d['capitulos']), 'chars', chars, flush=True)
    print('FIM', flush=True)
