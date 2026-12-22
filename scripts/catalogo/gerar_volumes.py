"""Gera database/seeds/volumes_series.sql a partir de volumes.txt.

Uso: python scripts/catalogo/gerar_volumes.py

Rode depois do gerar_catalogo.py: o código do acervo muda quando a capa de um
mangá é trocada na lista. Código que não existe mais no catálogo para o
programa com um aviso, para nenhuma série ficar sem a contagem em silêncio.
"""
import re
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
SEEDS = AQUI.parent.parent / 'database' / 'seeds'

titulos = {}
for linha in (SEEDS / 'catalogo_aberto.sql').read_text(encoding='utf-8').splitlines():
    achado = re.match(r"  \('([^']+)', '((?:[^']|'')*)'", linha)
    if achado:
        titulos[achado[1]] = achado[2].replace("''", "'")

erros, comandos, vistos = [], [], set()
for n, linha in enumerate((AQUI / 'volumes.txt').read_text(encoding='utf-8').splitlines(), 1):
    if not linha.strip() or linha.startswith('#'):
        continue
    partes = linha.split('|')
    if len(partes) != 4:
        erros.append(f'linha {n}: são 4 campos')
        continue
    codigo, total, andamento, fonte = (p.strip() for p in partes)
    if codigo not in titulos:
        erros.append(f'linha {n}: {codigo} não está no catálogo')
    elif codigo in vistos:
        erros.append(f'linha {n}: {codigo} repetido')
    elif not total.isdigit() or not 2 <= int(total) <= 32767:
        erros.append(f'linha {n}: total de volumes inválido')
    elif andamento not in ('s', 'n') or not fonte.startswith('https://'):
        erros.append(f'linha {n}: falta s/n ou a fonte')
    else:
        vistos.add(codigo)
        comandos.append(f"update livros set total_volumes = {total}, serie_em_andamento = "
                        f"{'true' if andamento == 's' else 'false'} where codigo_acervo = '{codigo}'; -- {titulos[codigo]}")
if erros:
    sys.exit('\n'.join(erros))

(SEEDS / 'volumes_series.sql').write_text(f'''-- =====================================================================
-- SEED · TOTAL DE VOLUMES DAS SÉRIES
-- ---------------------------------------------------------------------
-- Gerado por scripts/catalogo/gerar_volumes.py. Não edite à mão.
-- Rode depois da migração que cria total_volumes e serie_em_andamento
-- e depois de catalogo_aberto.sql. Pode rodar de novo sem problema.
-- Total de volumes da edição original; a fonte de cada um está em
-- scripts/catalogo/volumes.txt.
-- =====================================================================
''' + '\n'.join(comandos) + '\n', encoding='utf-8', newline='\n')
print('séries com total de volumes:', len(comandos))
