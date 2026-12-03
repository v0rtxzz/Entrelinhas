# Limpeza do HTML da Wikisource -> blocos de texto [tipo, texto]
# (usado por baixar_textos.py). tipos: p parágrafo, h título, v verso, c centralizado
import json, re, sys, time, urllib.parse, urllib.request, os
from bs4 import BeautifulSoup, Comment, NavigableString, Tag

UA = {'User-Agent': 'EntrelinhasLeitor/1.0 (https://leia-entrelinhas.vercel.app; leitura de obras em dominio publico)'}
SAIDA = 'saida'

def api(**p):
    p.update(format='json', formatversion=2, redirects=1)
    url = 'https://pt.wikisource.org/w/api.php?' + urllib.parse.urlencode(p)
    for tentativa in range(30):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=90) as r:
                return json.load(r)
        except urllib.error.HTTPError as e:
            if e.code in (429, 503, 502):
                espera = int(e.headers.get('Retry-After') or 10)
                time.sleep(espera + 2); continue
            raise
        except Exception:
            time.sleep(5 * (tentativa + 1))
    raise RuntimeError('falhou: ' + url)

LIXO = ['.ws-noexport', '#navigationHeader', '.noprint', '.pagenum', '.ws-pagenum', 'sup.reference', '.mw-editsection',
        '.mw-references-wrap', 'ol.references', '.reference', 'style', 'script', '#modernizar', '.wst-dhr', 'table.toccolours',
        '.metadata', '.licenca', '.licença', '.ambox', '#ws-data', '.mw-empty-elt', '.prp-pages-output > .ws-noexport', 'span.pagenum']

def limpar(t):
    t = t.replace(' ', ' ')
    t = re.sub(r'[ \t\r\f\v]+', ' ', t)
    t = re.sub(r' *\n *', '\n', t)
    return t.strip()

def texto_com_quebras(el):
    partes = []
    for d in el.descendants:
        if isinstance(d, Comment): continue
        if isinstance(d, NavigableString):
            if d.parent and d.parent.name in ('style', 'script'): continue
            partes.append(str(d))
        elif d.name == 'br':
            partes.append('\n')
    return limpar(''.join(partes))

BLOCOS = {'p', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'div', 'center', 'blockquote', 'poem', 'dl', 'dd', 'ul', 'ol', 'li', 'table', 'pre'}

def extrair_blocos(html):
    sopa = BeautifulSoup(html, 'html.parser')
    raiz = sopa.select_one('.mw-parser-output') or sopa
    for sel in LIXO:
        for el in raiz.select(sel): el.decompose()
    # licencas / predefinicoes no fim
    for el in raiz.find_all(['div', 'table']):
        txt = el.get_text(' ', strip=True)[:200].lower()
        if 'domínio público' in txt and ('licença' in txt or 'esta obra' in txt) and len(txt) < 1000:
            el.decompose()
    blocos = []
    def visitar(el):
        for filho in list(el.children):
            if isinstance(filho, Comment): continue
            if isinstance(filho, NavigableString):
                t = limpar(str(filho))
                if t and len(t) > 1: blocos.append(['p', t])
                continue
            if not isinstance(filho, Tag): continue
            nome = filho.name
            classes = ' '.join(filho.get('class', []))
            estilo = (filho.get('style') or '').replace(' ', '').lower()
            if nome in ('h1', 'h2', 'h3', 'h4', 'h5', 'h6'):
                t = limpar(filho.get_text(' '))
                if t: blocos.append(['h', t])
            elif nome == 'p':
                t = texto_com_quebras(filho)
                if t: blocos.append(['v' if '\n' in t and len(t) / (t.count('\n') + 1) < 70 else 'p', t])
            elif nome in ('div', 'center', 'blockquote', 'dl', 'dd', 'span', 'section') and filho.find(list(BLOCOS - {'div'}) + ['div']) and nome != 'span':
                # tem blocos dentro: desce
                if 'poem' in classes:
                    t = texto_com_quebras(filho)
                    if t: blocos.append(['v', t])
                else:
                    visitar(filho)
            elif nome in ('div', 'center', 'blockquote', 'dd', 'span', 'b', 'i', 'em', 'strong', 'small', 'big', 'font', 'a'):
                t = texto_com_quebras(filho)
                if not t: continue
                if 'poem' in classes or ('\n' in t and len(t) / (t.count('\n') + 1) < 70):
                    blocos.append(['v', t])
                elif nome == 'center' or 'text-align:center' in estilo or 'tiInherit' in classes:
                    blocos.append(['c', t])
                else:
                    blocos.append(['p', t])
            elif nome in ('ul', 'ol'):
                for li in filho.find_all('li', recursive=False):
                    t = texto_com_quebras(li)
                    if t: blocos.append(['p', '• ' + t])
            elif nome == 'table':
                t = texto_com_quebras(filho)
                if t: blocos.append(['v', t])
            elif nome == 'hr':
                blocos.append(['c', '* * *'])
            else:
                t = texto_com_quebras(filho)
                if t: blocos.append(['p', t])
    visitar(raiz)
    # Prosa copiada linha a linha do livro impresso: junta as linhas.
    # (Verso de verdade quase sempre começa cada linha com maiúscula.)
    for b in blocos:
        if b[0] == 'v':
            linhas = b[1].split('\n')
            minusc = sum(1 for l in linhas[1:] if l[:1].islower() or l[:1] in '(,;')
            if len(linhas) > 1 and minusc / (len(linhas) - 1) > 0.35:
                txt = ''
                for l in linhas:
                    if txt.endswith('-') and l[:1].islower(): txt = txt[:-1] + l
                    else: txt = (txt + ' ' + l) if txt else l
                b[0], b[1] = 'p', txt
    # junta paragrafos repetidos/vazios
    final = []
    for b in blocos:
        if b[1] in ('', '*'): continue
        if b[1].startswith(('Render ID', 'Saved in parser cache', 'NewPP limit')): continue
        if final and final[-1] == b: continue
        final.append(b)
    return final

def subpaginas(titulo, html):
    sopa = BeautifulSoup(html, 'html.parser')
    raiz = sopa.select_one('.mw-parser-output') or sopa
    for sel in ['#navigationHeader', '.ws-noexport', '#ws-data']:
        for el in raiz.select(sel): el.decompose()
    vistos, ordem = set(), []
    prefixo = '/wiki/' + urllib.parse.quote(titulo.replace(' ', '_'), safe='') + '/'
    for a in raiz.find_all('a', href=True):
        href = a['href'].split('#')[0]
        h = urllib.parse.unquote(href)
        if not h.startswith('/wiki/' + titulo.replace(' ', '_') + '/'): continue
        alvo = h[len('/wiki/'):].replace('_', ' ')
        if alvo in vistos: continue
        vistos.add(alvo)
        ordem.append((alvo, limpar(a.get_text(' '))))
    return ordem
