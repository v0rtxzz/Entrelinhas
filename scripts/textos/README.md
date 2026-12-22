# Textos do leitor (obras em domínio público)

O leitor do site (`/ler/:id`) mostra o texto completo de cada obra a partir de
um JSON guardado no bucket público **`textos`** do Supabase Storage. O livro
ganha o botão **Ler agora** quando a coluna `livros.arquivo_texto` aponta para
o arquivo (ex.: `ENT-0003.json`).

| Arquivo | O que faz |
|---|---|
| `baixar_textos.py` | Lê os livros com link da Wikisource e baixa o texto de cada capítulo |
| `limpeza.py` | Tira menus, notas, numeração de página etc. e separa parágrafos/versos |
| `enviar_textos.py` | Envia os JSONs ao bucket e preenche `arquivo_texto` |

```bash
pip install beautifulsoup4
export SUPABASE_URL=https://SEU-PROJETO.supabase.co
export SUPABASE_ANON_KEY=...            # pública
python3 baixar_textos.py saida
export SUPABASE_SERVICE_ROLE_KEY=...    # SECRETA: nunca no GitHub nem no front
python3 enviar_textos.py saida
```

Formato do JSON:

```json
{ "titulo": "O Alienista", "fonte": "https://pt.wikisource.org/wiki/O_Alienista",
  "capitulos": [ { "titulo": "Capítulo I", "blocos": [["p", "Texto do parágrafo…"]] } ] }
```

Tipos de bloco: `p` parágrafo · `h` título · `v` verso · `c` centralizado.

**Importante:** só entram obras em domínio público. Não mude a ordem dos blocos de
um texto já publicado sem necessidade: o progresso e os grifos das pessoas
apontam para (capítulo, bloco).

## HQs (uma imagem por página)

HQ em domínio público não tem texto: o JSON lista as páginas, que ficam no
bucket público **`paginas`**, em `<pasta>/001.webp`, `002.webp`...

```json
{ "titulo": "Juca e Chico", "fonte": "Biblioteca Nacional, edição de 1911", "capitulos": [],
  "imagens": { "pasta": "juca-e-chico", "medidas": [[1300, 2010], [1300, 2068]] } }
```

`medidas` é a largura e a altura de cada página, na ordem. Envie as pastas e os
JSONs com a CLI do Supabase (`supabase storage cp --experimental -r`) e depois
rode `database/seeds/hqs_dominio_publico.sql`.
