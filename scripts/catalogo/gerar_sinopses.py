"""Gera database/seeds/sinopses.sql a partir de sinopses.txt.

Só preenche quem está sem sinopse: nunca passa por cima do que a equipe escreveu.
Uso:  python -X utf8 scripts/catalogo/gerar_sinopses.py
"""
import re, sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
SEEDS = AQUI.parent.parent / 'database' / 'seeds'


def sql(texto):
    return "'" + texto.replace("'", "''") + "'"


def main():
    catalogo = (SEEDS / 'catalogo_aberto.sql').read_text('utf-8')
    titulos = {c: t.replace("''", "'") for c, t in re.findall(r"^  \('([^']+)', '((?:[^']|'')+)'", catalogo, re.M)}
    linhas, vistos, erros = [], set(), []
    for n, linha in enumerate((AQUI / 'sinopses.txt').read_text('utf-8').splitlines(), 1):
        if not linha.strip() or linha.startswith('#'):
            continue
        codigo, _, texto = linha.partition('|')
        if codigo not in titulos:
            erros.append(f'linha {n}: {codigo} não está no catálogo')
        if codigo in vistos:
            erros.append(f'linha {n}: {codigo} repetido')
        if not 60 <= len(texto) <= 400 or '|' in texto:
            erros.append(f'linha {n}: sinopse com tamanho estranho ({len(texto)})')
        vistos.add(codigo)
        linhas.append(f'  ({sql(codigo)}, {sql(texto)})')
    if erros:
        sys.exit('\n'.join(erros))
    cab = """-- =====================================================================
-- SEED · SINOPSES DO CATÁLOGO
-- ---------------------------------------------------------------------
-- Gerado por scripts/catalogo/gerar_sinopses.py. Não edite à mão.
-- Textos escritos para o site. Só preenche obra sem sinopse.
-- =====================================================================
update livros l set sinopse = v.sinopse from (values
"""
    fim = "\n) as v(codigo, sinopse)\nwhere l.codigo_acervo = v.codigo and l.dono_id is null and coalesce(l.sinopse, '') = '';\n"
    (SEEDS / 'sinopses.sql').write_text(cab + ',\n'.join(linhas) + fim, 'utf-8', newline='\n')
    print('sinopses:', len(linhas))


if __name__ == '__main__':
    main()
