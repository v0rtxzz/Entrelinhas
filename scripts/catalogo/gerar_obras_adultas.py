"""Gera database/seeds/obras_adultas.sql a partir de obras_adultas.txt.

A lista diz quais obras 18+ do catálogo entram no site, com capa e sinopse.
O site só mostra essas obras a quem libera no "Controle de idade".
Uso:  python -X utf8 scripts/catalogo/gerar_obras_adultas.py
"""
import re, sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
SEEDS = AQUI.parent.parent / 'database' / 'seeds'
CAPA = 'https://covers.openlibrary.org/b/id/{}-L.jpg'


def sql(texto):
    return "'" + texto.replace("'", "''") + "'"


def main():
    # código -> (título, tudo o que vem antes da capa, já em SQL)
    fichas = {}
    for linha in (SEEDS / 'catalogo_aberto.sql').read_text('utf-8').splitlines():
        m = re.match(r"  \(('([^']+)', '((?:[^']|'')+)', .*, '18'), 'https://", linha)
        if m:
            fichas[m[2]] = (m[3].replace("''", "'"), m[1])
    linhas, vistos, erros = [], set(), []
    for n, linha in enumerate((AQUI / 'obras_adultas.txt').read_text('utf-8').splitlines(), 1):
        if not linha.strip() or linha.startswith('#'):
            continue
        codigo, titulo, capa, sinopse = linha.split('|')
        if fichas.get(codigo, [None])[0] != titulo:
            erros.append(f'linha {n}: {codigo} não é "{titulo}" ou não é 18+ no catálogo')
            continue
        if codigo in vistos or not capa.isdigit() or not 60 <= len(sinopse) <= 400:
            erros.append(f'linha {n}: repetida, sem capa ou sinopse com tamanho estranho ({titulo})')
        vistos.add(codigo)
        linhas.append(f'  ({fichas[codigo][1]}, {sql(CAPA.format(capa))}, {sql(sinopse)})')
    if erros:
        sys.exit('\n'.join(erros))
    cab = """-- =====================================================================
-- SEED · OBRAS 18+
-- ---------------------------------------------------------------------
-- Gerado por scripts/catalogo/gerar_obras_adultas.py. Não edite à mão.
-- Só capa, sinopse e ficha. A API esconde estas obras por padrão.
-- Rodar de novo não duplica: só completa a sinopse de quem está sem.
-- =====================================================================
insert into livros (codigo_acervo, titulo, autor, ano_publicacao, genero, tematica, classificacao_etaria, capa_url, sinopse) values
"""
    fim = '\non conflict (codigo_acervo) do update set sinopse = coalesce(livros.sinopse, excluded.sinopse);\n'
    (SEEDS / 'obras_adultas.sql').write_text(cab + ',\n'.join(linhas) + fim, 'utf-8', newline='\n')
    print('obras 18+:', len(linhas))


if __name__ == '__main__':
    main()
