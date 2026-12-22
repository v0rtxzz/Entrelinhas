"""Gera database/seeds/obras_novas.sql a partir de obras_novas.txt.

Só a ficha: título, autor, ano, capa e sinopse escrita por nós. Nunca o texto da obra.
A capa vem da Open Library (edição brasileira quando existe).

Uso:  python -X utf8 scripts/catalogo/gerar_obras_novas.py
"""
import re, sys, urllib.parse
from concurrent.futures import ThreadPoolExecutor

ARGS = sys.argv[1:]
sys.argv = sys.argv[:1]
import gerar_catalogo as g

LISTA = g.AQUI / 'obras_novas.txt'
SAIDA = g.SAIDA.with_name('obras_novas.sql')
RUIM = re.compile(r'companion|study|guide|notes|summary|analysis|colou?ring|journal|notebook|calendar|'
                  r'collection set|box|workbook|adaptation|abridged|sparknotes', re.I)
TEMAS = {'Suspense': 'Mistério', 'Ficção Científica': 'Tecnologia', 'Terror': 'Mistério', 'Filosofia': 'Sociedade'}


def ler():
    for n, linha in enumerate(LISTA.read_text('utf-8').splitlines(), 1):
        if linha.strip() and not linha.startswith('#'):
            p = [c.strip() for c in linha.split('|')]
            if len(p) not in (7, 8) or not all(p[:7]):
                raise SystemExit(f'linha {n} incompleta: {linha[:80]}')
            yield p + [''] * (8 - len(p))


def sem_artigo(titulo):
    return g.chave(re.sub(r'^(the|an?|o|os|as|um|uma)\s+', '', titulo.strip(), flags=re.I))


def achar(item):
    """Devolve (código da obra, número da capa) ou None."""
    genero, titulo, autor, _, _, busca, _, capa = item
    if capa == '-':
        return None
    if ':' in capa:  # obra e capa já escolhidas: "OL123W:456"
        obra, numero = capa.split(':')
        return obra, int(numero)
    nome = re.sub(r'[^\w\s]', ' ', autor.split(' e ')[0]).split()[-1]
    limpo = re.sub(r'[^\w\s]', ' ', busca)
    # "The Trial Kafka" é busca com o autor junto: o título é o que sobra
    curto = re.sub(rf'\s+(\w+\s+)?{re.escape(nome)}$', '', limpo, flags=re.I)
    alvos = {sem_artigo(x) for x in (limpo, curto, titulo, ' '.join(limpo.split()[:-1]) if limpo.split()[-1] == nome else limpo)}
    achou = None
    for q in (f'title:({limpo}) author:({nome})', f'{limpo} {nome}', f'{titulo} {nome}', limpo):
        p = urllib.parse.urlencode(dict(q=q, limit=20, fields='key,title,author_name,cover_i,edition_count'))
        docs = (g.baixar(f'{g.OL}/search.json?{p}') or {}).get('docs', [])
        docs = [d for d in docs if (d.get('cover_i') or 0) > 0 and not RUIM.search(d['title'])
                and (g.chave(nome)[:4] in g.chave(' '.join(d.get('author_name') or [])) or q == limpo
                     and g.chave(d['title']).startswith(g.chave(limpo)[:12]))]
        # o título tem de bater; entre os que batem, fica o mais editado
        certos = [d for d in docs if sem_artigo(d['title']) in alvos]
        parecidos = [d for d in docs if any(sem_artigo(d['title']).startswith(a) for a in alvos)]
        if certos or parecidos:
            achou = max(certos or parecidos[:3], key=lambda d: d.get('edition_count') or 0)
            break
        # subtítulo de HQ varia muito na base: aceita a primeira e a capa é conferida a olho
        if docs and genero == 'HQ':
            achou = docs[0]
            break
    if capa:
        return (achou['key'].split('/')[-1] if achou else f'C{capa}'), int(capa)
    if not achou:
        return None
    if genero not in ('HQ', 'Mangá'):
        ed = g.melhor_edicao(achou)
        # só aceita a edição em português se o título dela for o mesmo do site
        if ed and (g.sem_artigo(titulo)[:9] in g.chave(ed[0])):
            return achou['key'].split('/')[-1], ed[1]
    return achou['key'].split('/')[-1], achou['cover_i']


def main():
    obras = list(ler())
    nomes = [g.sem_artigo(o[1]) + g.chave(o[2]) for o in obras]
    repetidas = {o[1] for o, n in zip(obras, nomes) if nomes.count(n) > 1}
    if repetidas:
        raise SystemExit('repetidas na lista: ' + ', '.join(sorted(repetidas)))
    ja_usados = set(re.findall(r"\('(OL-[^']+)'", g.SAIDA.read_text('utf-8')))
    with ThreadPoolExecutor(3) as ex:
        achados = list(ex.map(achar, obras))
    linhas, sem_capa = [], []
    for (genero, titulo, autor, ano, idade, _, sinopse, capa), a in zip(obras, achados):
        if not a:
            sem_capa.append(titulo)
            continue
        codigo = {'HQ': 'OL-H-', 'Mangá': 'OL-M-'}.get(genero, 'OL-') + a[0]
        if codigo in ja_usados and capa.isdigit():  # mesma ficha na base, capa escolhida à mão
            codigo = f"{codigo.rsplit('-', 1)[0]}-C{capa}"
        if codigo in ja_usados:
            print('  código já usado por outra obra:', titulo, codigo)
            continue
        ja_usados.add(codigo)
        linhas.append((codigo, titulo, autor, int(ano) if int(ano) >= 1000 else None, genero, TEMAS.get(genero),
                       idade, f'https://covers.openlibrary.org/b/id/{a[1]}-L.jpg', sinopse))
    print('com capa:', len(linhas), '| sem capa, ficaram de fora:', ', '.join(sem_capa) or 'nenhuma')
    cab = """-- =====================================================================
-- SEED · OBRAS ESCOLHIDAS À MÃO, COM SINOPSE
-- ---------------------------------------------------------------------
-- Gerado por scripts/catalogo/gerar_obras_novas.py a partir de
-- obras_novas.txt. Não edite à mão. Só a ficha, nunca o texto da obra.
-- As sinopses foram escritas para o site. Obras 18+ ficam no arquivo,
-- mas só entram no banco quando o dono decidir.
-- Rodar de novo não duplica: só completa a sinopse de quem está sem.
-- =====================================================================
insert into livros (codigo_acervo, titulo, autor, ano_publicacao, genero, tematica, classificacao_etaria, capa_url, sinopse)
select * from (values
"""
    vivos = [l for l in linhas if l[6] != '18']
    adultos = [l for l in linhas if l[6] == '18']
    corpo = ',\n'.join('  (' + ', '.join(g.sql(v) for v in l) + ')' for l in vivos)
    corpo = corpo.replace(', null, ', ', null::integer, ', 1) if ', null, ' in corpo.split('\n')[0] and vivos[0][3] is None else corpo
    fim = """
) as nova(codigo_acervo, titulo, autor, ano_publicacao, genero, tematica, classificacao_etaria, capa_url, sinopse)
on conflict (codigo_acervo) do update set sinopse = coalesce(livros.sinopse, excluded.sinopse);
"""
    fora = ''.join(f'-- 18+: {l[1]} ({l[2]})\n' for l in adultos)
    SAIDA.write_text(cab + corpo + fim + fora, 'utf-8', newline='\n')
    print('no arquivo:', len(vivos), '| 18+ anotadas:', len(adultos))


if __name__ == '__main__':
    main()
