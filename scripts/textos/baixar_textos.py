# =====================================================================
# BAIXAR TEXTOS — obras em domínio público da Wikisource -> JSON
# Uso:
#   pip install beautifulsoup4
#   export SUPABASE_URL=https://xxxx.supabase.co SUPABASE_ANON_KEY=...
#   python3 baixar_textos.py saida            # todos os livros com link da Wikisource
#   python3 baixar_textos.py saida ENT-0003   # só alguns códigos
# Usa a API REST da Wikimedia (HTML já pronto em cache), 2 pedidos por vez.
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
                # links para páginas que ainda não existem (vermelhos) não são capítulos
                html = re.sub(r'href="/wiki/[^"]*redlink=1[^"]*"', 'href="#"', html)
                return final.replace('_', ' '), html
        except urllib.error.HTTPError as e:
            if e.code == 404: return None, None
            if e.code in (429, 502, 503):
                time.sleep(int(e.headers.get('Retry-After') or 5) + 1); continue
            raise
        except Exception:
            time.sleep(3 * (tentativa + 1))
    raise RuntimeError('falhou: ' + titulo)

def edicoes(titulo, html):
    """Página que só lista as edições: links para "Título (1860)" etc."""
    from bs4 import BeautifulSoup
    vistos, lista = {titulo}, []
    # ex.: "Os Sertões" -> "Os Sertões (1902)"; "Eu (Augusto dos Anjos)" -> "Eu (Augusto dos Anjos, 1912)"
    raiz = titulo.split(' (')[0]
    for a in BeautifulSoup(html, 'html.parser').find_all('a', href=True):
        h = urllib.parse.unquote(a['href'].split('#')[0])
        if not h.startswith('/wiki/') or '?' in h: continue
        alvo = h[len('/wiki/'):].replace('_', ' ')
        if ':' in alvo or alvo in vistos: continue
        if '/' in alvo:
            # "Macunaíma/1928": edição como subpágina (o ano depois da barra)
            if alvo.lower().startswith(titulo.lower() + '/') and alvo.split('/', 1)[1].strip().isdigit():
                vistos.add(alvo); lista.append(alvo)
            continue
        a_min, r_min = alvo.lower(), raiz.lower()
        if not (a_min.startswith(r_min + ' (') or a_min.startswith(r_min + ',')): continue
        vistos.add(alvo); lista.append(alvo)
    return lista

def obras_linkadas(titulo, html):
    """Coletâneas (contos, poemas): cada obra é uma página própria ligada no índice."""
    from bs4 import BeautifulSoup
    sopa = BeautifulSoup(html, 'html.parser')
    for sel in ['#navigationHeader', '.ws-noexport', '#ws-data', '.ws-header', 'table.ws-ficha', '.mw-references-wrap']:
        for el in sopa.select(sel): el.decompose()
    vistos, lista = {titulo.lower()}, []
    for a in sopa.find_all('a', href=True):
        h = urllib.parse.unquote(a['href'].split('#')[0])
        if not h.startswith('/wiki/') or '?' in h: continue
        alvo = h[len('/wiki/'):].replace('_', ' ')
        if ':' in alvo or alvo.lower() in vistos or alvo.lower().startswith(titulo.lower() + '/'): continue
        vistos.add(alvo.lower()); lista.append((alvo, base.limpar(a.get_text(' ')) or alvo))
    return lista[:120]

def caracteres(d):
    return sum(len(b[1]) for c in d.get('capitulos', []) for b in c['blocos'])

def baixar(livro, titulo=None, profundidade=0, colecao=True):
    d = baixar_simples(livro, titulo, profundidade)
    if not colecao or caracteres(d) >= 40000 or 'erro' in d: return d
    # pouco texto: talvez seja uma coletânea com uma página por obra
    titulo_real, html = html_de(titulo or urllib.parse.unquote(livro['link_leitura'].split('/wiki/', 1)[1]).replace('_', ' '))
    obras = obras_linkadas(titulo_real, html) if html else []
    if len(obras) < 3: return d
    def uma(par):
        alvo, rotulo = par
        try:
            o = baixar(livro, alvo, 0, colecao=False)
        except Exception:
            return []
        caps = [c for c in o.get('capitulos', []) if c['blocos']]
        if not caps: return []
        if len(caps) == 1: caps[0]['titulo'] = rotulo
        else:
            for c in caps: c['titulo'] = f"{rotulo} — {c['titulo']}"
        return caps
    with ThreadPoolExecutor(2) as ex:
        partes = list(ex.map(uma, obras))
    novo = dict(d, capitulos=[c for c in d.get('capitulos', []) if caracteres({'capitulos': [c]}) > 400] + [c for p in partes for c in p])
    return novo if caracteres(novo) > caracteres(d) * 1.5 else d

def subpaginas_flex(titulo, html):
    """Edições que apontam capítulos com outro nome: "Os Sertões (1902)" -> "Os Sertões/A Terra/I"."""
    from bs4 import BeautifulSoup
    raiz = titulo.split(' (')[0].lower()
    vistos, lista = set(), []
    for a in BeautifulSoup(html, 'html.parser').find_all('a', href=True):
        h = urllib.parse.unquote(a['href'].split('#')[0])
        if not h.startswith('/wiki/') or '?' in h: continue
        alvo = h[len('/wiki/'):].replace('_', ' ')
        if '/' not in alvo or ':' in alvo.split('/')[0] or alvo in vistos: continue
        if alvo.split('/')[0].split(' (')[0].lower() != raiz: continue
        vistos.add(alvo); lista.append((alvo, base.limpar(a.get_text(' '))))
    return lista

def baixar_simples(livro, titulo=None, profundidade=0):
    titulo = titulo or urllib.parse.unquote(livro['link_leitura'].split('/wiki/', 1)[1]).replace('_', ' ')
    titulo, html = html_de(titulo)
    if html is None: return {'erro': 'página não encontrada'}
    subs = base.subpaginas(titulo, html)
    if profundidade > 0 and len(subs) < 3:
        subs = subpaginas_flex(titulo, html) or subs
    so_edicoes = subs and all(a.split('/', 1)[1].strip().isdigit() for a, _ in subs)
    if (not subs or so_edicoes) and profundidade == 0:
        # página de edições: usa a primeira edição que tiver o texto completo
        for ed in edicoes(titulo, html)[::-1]:
            d = baixar_simples(livro, ed, 1)
            if d.get('capitulos') and sum(len(b[1]) for c in d['capitulos'] for b in c['blocos']) > 20000:
                return d
    capitulos = []
    if subs:
        def um(par):
            alvo, rotulo = par
            try:
                _, h = html_de(alvo)
            except Exception:
                return None  # um capítulo que não abre não derruba o livro todo
            if not h: return None
            blocos = base.extrair_blocos(h)
            if not blocos: return None
            return {'titulo': rotulo or alvo.split('/', 1)[1], 'blocos': blocos}
        with ThreadPoolExecutor(2) as ex:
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
