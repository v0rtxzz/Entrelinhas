"""Gera database/seeds/colecoes_grandes.sql a partir de colecoes.txt.

Uso: python scripts/catalogo/gerar_colecoes.py [--ver]

Rode toda vez que entrar obra nova no catálogo (depois do gerar_catalogo.py).
Para com um aviso, sem escrever nada, quando:
  * alguma obra ficou sem coleção (nem aqui, nem em seeds/colecoes.sql);
  * um título, autor ou gênero das regras não existe no catálogo;
  * a mesma obra aparece na Marvel e na DC.
Com --ver, mostra também quantas obras cada coleção tem.
"""
import re
import sys
import unicodedata
from collections import Counter
from pathlib import Path

AQUI = Path(__file__).resolve().parent
SEEDS = AQUI.parent.parent / 'database' / 'seeds'
CATEGORIAS = {'ordem-hqs', 'ordem-livros', 'herois', 'quadrinhos', 'mangas', 'sagas', 'generos', 'conhecimento', 'autores', 'temas'}
QUADRINHOS = {'HQ', 'Mangá'}
TEXTO = r"'((?:[^']|'')*)'"


def chave(texto):
    sem = unicodedata.normalize('NFD', texto)
    return ' '.join(''.join(c for c in sem if not unicodedata.combining(c)).lower().split())


def sql(texto):
    return 'null' if not texto else "'" + texto.replace("'", "''") + "'"


def ler_catalogo():
    """Obras do catálogo: código -> (título, autor, ano, gênero)."""
    obras = {}
    for linha in (SEEDS / 'catalogo_aberto.sql').read_text('utf-8').splitlines():
        m = re.match(rf"  \({TEXTO}, {TEXTO}, {TEXTO}, (\d+|null), {TEXTO}", linha)
        if m:
            cod, titulo, autor, ano, genero = (x.replace("''", "'") for x in m.groups())
            obras[cod] = (titulo, autor, 0 if ano == 'null' else int(ano), genero)
    novas = SEEDS / 'obras_novas.sql'
    texto = novas.read_text('utf-8') if novas.exists() else ''
    for m in re.finditer(rf"^  \({TEXTO}, {TEXTO}, {TEXTO}, (\d+|null)(?:::integer)?, {TEXTO}", texto, re.M):
        cod, titulo, autor, ano, genero = (x.replace("''", "'") for x in m.groups())
        obras[cod] = (titulo, autor, 0 if ano == 'null' else int(ano), genero)
    # Fichas antigas: a ordem das colunas depois do autor muda de arquivo para arquivo
    for nome in ('classicos_dominio_publico', 'livros_exemplo', 'projeto_107'):
        texto = (SEEDS / f'{nome}.sql').read_text('utf-8')
        padrao = rf"^\s*\({TEXTO},\s*{TEXTO},\s*{TEXTO},\s*{TEXTO},\s*{TEXTO},\s*'?(\d+|null)'?,\s*{TEXTO}"
        for m in re.finditer(padrao, texto, re.M):
            cod, titulo, autor, _, _, ano, genero = (x.replace("''", "'") for x in m.groups())
            obras.setdefault(cod, (titulo, autor, 0 if ano == 'null' else int(ano), genero))
    for linha in (AQUI / 'colecoes.txt').read_text('utf-8').splitlines():
        if linha.startswith('ficha: '):
            cod, titulo, autor, ano, genero = (x.strip() for x in linha[7:].split('|'))
            obras.setdefault(cod, (titulo, autor, int(ano), genero))
    return obras


def ler_regras():
    colecoes, atual, secao = [], None, ''
    for n, bruta in enumerate((AQUI / 'colecoes.txt').read_text('utf-8').splitlines(), 1):
        linha = bruta.strip()
        if not linha or linha.startswith(('#', 'ficha: ')):
            continue
        m = re.fullmatch(r'\[([a-z0-9]+(?:-[a-z0-9]+)*)\] (.+?) \| ([\w-]+)', linha)
        if m:
            atual = dict(slug=m[1], titulo=m[2], categoria=m[3], descricao='', itens=[], linha=n)
            colecoes.append(atual)
            secao = ''
        elif atual is None:
            sys.exit(f'linha {n}: falta começar uma coleção com [endereco]')
        elif not atual['descricao']:
            atual['descricao'] = linha
        elif linha.startswith('== '):
            secao = linha[3:]
        else:
            m = re.fullmatch(r'(autor|genero|sobra|usar|fora|capa): (.+)', linha)
            atual['itens'].append((n, secao, m[1] if m else 'titulo', m[2] if m else linha))
    return colecoes


def main():
    obras = ler_catalogo()
    por_titulo, erros = {}, []
    for cod, (titulo, *_) in obras.items():
        por_titulo.setdefault(chave(titulo), []).append(cod)
    antigas = set(re.findall(r"^  \('([^']+)', \d+, ", (SEEDS / 'colecoes.sql').read_text('utf-8'), re.M))
    slugs_antigos = set(re.findall(r"values \('([a-z0-9-]+)', '", (SEEDS / 'colecoes.sql').read_text('utf-8')))
    colecoes = ler_regras()
    por_slug = {c['slug']: c for c in colecoes}
    for slug, vezes in Counter(c['slug'] for c in colecoes).items():
        if vezes > 1 or slug in slugs_antigos:
            erros.append(f'[{slug}] já existe')
    for c in colecoes:
        if c['categoria'] not in CATEGORIAS:
            erros.append(f"linha {c['linha']}: categoria {c['categoria']} não existe")

    def achar(n, titulo):
        codigos = por_titulo.get(chave(titulo), [])
        if len(codigos) != 1:
            erros.append(f'linha {n}: "{titulo}" ' + ('não está no catálogo' if not codigos else f'é ambíguo: {codigos}'))
            return None
        return codigos[0]

    prontas, abertas = {}, set()

    def montar(slug, usadas=None):
        """Lista de (código, seção); `usadas` só vem na segunda volta, para as sobras."""
        if slug in prontas and usadas is None:
            return prontas[slug]
        if slug in abertas:
            sys.exit(f'[{slug}] usa a si mesma')
        abertas.add(slug)
        c, saida = por_slug[slug], {}
        fora = {achar(n, t) for n, _, tipo, t in c['itens'] if tipo == 'fora'}
        so_quadrinhos = c['categoria'] in ('ordem-hqs', 'herois', 'quadrinhos', 'mangas')

        def por(regra, n, valor, secao):
            campo = 1 if regra == 'autor' else 3
            achados = [cod for cod, o in obras.items() if chave(o[campo]) == chave(valor)
                       and (regra != 'autor' or (o[3] in QUADRINHOS) == so_quadrinhos)]
            if not achados:
                erros.append(f'linha {n}: nada com {regra} {valor}')
            for cod in sorted(achados, key=lambda k: (obras[k][2], obras[k][0])):
                if cod not in fora and not (regra == 'sobra' and cod in usadas):
                    saida.setdefault(cod, secao)

        for n, secao, tipo, valor in c['itens']:
            if tipo == 'titulo':
                cod = achar(n, valor)
                if cod in saida and saida[cod] == secao:
                    erros.append(f'linha {n}: "{valor}" repetido na mesma seção')
                if cod:
                    saida.setdefault(cod, secao)
            elif tipo == 'usar':
                if valor not in por_slug:
                    erros.append(f'linha {n}: não existe [{valor}]')
                    continue
                for cod in [k for k, _ in montar(valor)]:
                    saida.setdefault(cod, secao)
            elif tipo in ('autor', 'genero') or (tipo == 'sobra' and usadas is not None):
                por(tipo, n, valor, secao)
        abertas.discard(slug)
        frente = [achar(n, t) for n, _, tipo, t in c['itens'] if tipo == 'capa']
        erros.extend(f'[{slug}] a capa {k} não está na coleção' for k in frente if k not in saida)
        ordem = frente + [k for k in saida if k not in frente]
        prontas[slug] = [(k, saida[k]) for k in ordem if k in saida]
        return prontas[slug]

    for c in colecoes:
        montar(c['slug'])
    usadas = antigas | {cod for lista in prontas.values() for cod, _ in lista}
    for c in colecoes:
        if any(tipo == 'sobra' for _, _, tipo, _ in c['itens']):
            montar(c['slug'], usadas)

    todas = antigas | {cod for lista in prontas.values() for cod, _ in lista}
    for cod, (titulo, autor, _, genero) in obras.items():
        if cod not in todas:
            erros.append(f'sem coleção: {titulo} ({autor}) [{genero}]')
    # Separação que o dono pediu: Marvel é Marvel, DC é DC
    de = {s: {cod for cod, _ in prontas.get(s, [])} for s in por_slug}
    marvel = de['marvel'] | de['homem-aranha'] | de['x-men'] | de['vingadores']
    dc = de['dc'] | de['batman'] | de['superman'] | de['liga-da-justica']
    for a, b, nomes in ((marvel, dc, 'Marvel e DC'), (marvel, de['vertigo'], 'Marvel e Vertigo'),
                        (marvel | dc, de['outros-herois'], 'Marvel/DC e outros heróis')):
        erros += [f'{obras[cod][0]} está em {nomes}' for cod in a & b]
    for c in colecoes:
        certo = {'mangas': {'Mangá'}, 'herois': {'HQ'}, 'ordem-hqs': {'HQ'}, 'quadrinhos': {'HQ'}}.get(c['categoria'])
        for cod, _ in prontas[c['slug']]:
            if certo and obras[cod][3] not in certo:
                erros.append(f"[{c['slug']}] {obras[cod][0]} é {obras[cod][3]}")
        if len(prontas[c['slug']]) < 3:
            erros.append(f"[{c['slug']}] tem menos de 3 obras")
    if erros:
        sys.exit('\n'.join(dict.fromkeys(erros)))

    partes = ['''-- =====================================================================
-- SEED · COLEÇÕES GRANDES (Marvel, DC, mangás, sagas, autores, gêneros...)
-- ---------------------------------------------------------------------
-- Gerado por scripts/catalogo/gerar_colecoes.py. Não edite à mão:
-- mude scripts/catalogo/colecoes.txt e gere de novo.
-- Rode depois de catalogo_aberto.sql e colecoes.sql. Pode repetir.
-- Obra que não está no banco é pulada sem erro.
-- =====================================================================
begin;''']
    for ordem, c in enumerate(colecoes, 100):
        slug, linhas = sql(c['slug']), []
        for pos, (cod, secao) in enumerate(prontas[c['slug']]):
            linhas.append(f"  ({sql(cod)}, {pos}, {sql(secao)})")
        partes.append(f'''
-- {c['titulo']} ({len(linhas)})
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ({slug}, {sql(c['titulo'])}, {sql(c['descricao'])}, '{c['categoria']}', {ordem}, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = {slug});
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
''' + ',\n'.join(linhas) + f'''
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = {slug}) c;''')
    (SEEDS / 'colecoes_grandes.sql').write_text('\n'.join(partes) + '\n\ncommit;\n', encoding='utf-8', newline='\n')
    if '--ver' in sys.argv:
        for c in colecoes:
            print(f"{c['categoria']:13}{len(prontas[c['slug']]):4}  {c['titulo']}")
    print(f'{len(colecoes)} coleções, {len(todas & set(obras))} de {len(obras)} obras com lugar')


main()
