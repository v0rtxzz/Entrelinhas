# 🔌 API do Entrelinhas

Base: `https://SEU-BACKEND.vercel.app/api` (local: `http://localhost:3001/api`)

**Autenticação:** rotas 🔑/📚/🛡️ precisam do cabeçalho
`Authorization: Bearer <access_token do Supabase>` — o front-end coloca sozinho (`frontend/src/services/api.js`).

**Erros** sempre vêm assim:
```json
{ "erro": "Alguns campos precisam de atenção.", "detalhes": { "titulo": "Título é obrigatório." } }
```
| Status | Quando |
|---|---|
| 400 | Dados inválidos (veja `detalhes`) |
| 401 | Sem login ou sessão expirada |
| 403 | Sem permissão / conta desativada |
| 404 | Não encontrado |
| 409 | Duplicado (ex.: código do acervo repetido) |

Legenda: 🌐 público · 🔑 logado · 📚 bibliotecária ou admin · 🛡️ só admin

---

## Livros

### 🌐 `GET /livros` — vitrine com filtros (RF12, RF14–RF21)
| Parâmetro | Exemplo | Descrição |
|---|---|---|
| `busca` | `dom` | procura em título, autor e descrição |
| `autor` | `Machado de Assis` | autor exato |
| `genero` | `Romance` | |
| `tematica` | `História` | |
| `classificacao` | `L,10,12` | uma ou várias faixas |
| `ano` | `1899` | |
| `status` | `disponivel` | `disponivel` · `emprestado` · `consulta_local` |
| `ordem` | `nota` | `az` (padrão) · `za` · `nota` · `recentes` |
| `pagina`, `porPagina` | `1`, `12` | máx. 48 por página |

Resposta: `{ livros: [...], total, pagina, porPagina, totalPaginas }`

### 🌐 `GET /livros/opcoes-filtro`
`{ autores: [], generos: [], tematicas: [], anos: [] }` — só valores que existem no acervo.

### 🌐 `GET /livros/destaques?limite=6` — ranking (RF30)

### 🌐 `GET /livros/:id` — ficha completa (RF13)
`{ livro, minhaNota, favorito, curti, li }` — `minhaNota` em estrelas (0,5 a 5); os 4 últimos só são preenchidos se logado.

### 📚 `POST /livros` — cadastrar (RF07)
```json
{
  "codigo_acervo": "ENT-0013", "titulo": "…", "autor": "…", "genero": "Romance",
  "tematica": "Cotidiano", "classificacao_etaria": "12", "status_disponibilidade": "disponivel",
  "ano_publicacao": 2001, "descricao": "…", "sinopse": "…", "capa_url": "https://…"
}
```
Obrigatórios: `codigo_acervo`, `titulo`, `autor`, `genero`, `classificacao_etaria`.

### 📚 `PUT /livros/:id` — editar (RF10) · envia só os campos que mudam
### 📚 `PATCH /livros/:id/status` — `{ "status_disponibilidade": "emprestado" }` (RF08)
### 📚 `DELETE /livros/:id` — excluir (RF11)

---

## Avaliações (estrelas com meia estrela + coração) — RF23, RF24, RF31, RF33, RF36

> **Escala:** a API recebe e devolve a nota em **estrelas, de 0,5 a 5, de meia em meia**
> (`0.5, 1, 1.5 … 5`). No banco ela é guardada de **1 a 10** (cada unidade = meia estrela).
> `media_estrelas` continua de 0 a 5.

### 🔑 `PUT /livros/:id/avaliacao` — `{ "nota": 3.5, "curtiu": true }`
Os dois campos são opcionais (dá para só curtir, sem nota). Nota inválida (ex.: `3.3`) → 400.
Resposta: `{ minhaNota, curti, media_estrelas, total_avaliacoes, mensagem }`.

### 🔑 `DELETE /livros/:id/avaliacao` — tira só a nota (o coração continua)

### 🌐 `GET /livros/:id/estatisticas` — para a média grande e o histograma
```json
{ "media": 4.3, "total": 12,
  "histograma": [{ "estrelas": 0.5, "total": 0 }, … { "estrelas": 5, "total": 4 }],
  "leitores": 9, "curtidas": 7 }
```
`histograma` sempre tem 10 barras (função SQL `distribuicao_notas`). `leitores` = pessoas com
pelo menos uma leitura no diário; `curtidas` = corações no livro.

---

## Diário de leitura — RF32

| | |
|---|---|
| 🔑 `POST /livros/:id/leituras` | registra uma leitura (corpo abaixo). Corpo vazio = só marcar **Li** |
| 🔑 `DELETE /livros/:id/leituras` | desmarca **Li** (apaga as leituras daquele livro) |
| 🔑 `GET /leituras/minhas?ano=2026` | o próprio diário (com `livros { id, titulo, autor, capa_url… }`) |
| 🌐 `GET /usuarios/:id/leituras?ano=2026` | diário público de um leitor |
| 🔑 `PUT /leituras/:id` | `{ lido_em?, releitura?, nota?, curtiu? }` · só a própria |
| 🔑/📚 `DELETE /leituras/:id` | a própria, ou qualquer uma se for equipe |

Corpo do `POST`:
```json
{ "lido_em": "2026-12-03", "releitura": false, "nota": 4.5, "curtiu": true,
  "texto": "Resenha opcional…", "contem_spoiler": false }
```
- `lido_em` pode ser `null` ("não lembro a data"); não aceita data no futuro.
- Se vier `nota`, a avaliação do livro é atualizada; `curtiu: true` liga o coração;
  se vier `texto`, cria a resenha e liga ela à leitura (`resenha_id`).

---

## Resenhas — RF25–RF28, RF34

### 🌐 `GET /livros/:id/resenhas?ordem=recentes|notas|populares` (RF27)
`populares` = mais curtidas. Cada item:
```json
{ "id": "…", "texto": "…", "contem_spoiler": true, "total_curtidas": 3, "eu_curti": false,
  "nota": 3.5, "curtiu": true, "releitura": false, "created_at": "…", "updated_at": "…",
  "usuario_id": "…", "autor": { "nome": "…", "avatar_avela": "leitor", "cargo": "usuario" } }
```
`eu_curti` só vem `true` se quem pede estiver logado. `curtiu` = o autor curtiu o livro;
`releitura` vem do diário.

### 🔑 `POST /livros/:id/resenhas` — `{ "texto": "…", "nota": 4.5, "contem_spoiler": false }` (RF25)
`nota` é opcional; se vier, também salva a avaliação.

### 🔑 `PUT /resenhas/:id` — `{ "texto": "…", "contem_spoiler": true }` · só a própria (RF26)
### 🔑/📚 `DELETE /resenhas/:id` — a própria, ou qualquer uma se for equipe (RF26, RF28)
### 🔑 `POST /resenhas/:id/curtida` · `DELETE /resenhas/:id/curtida` (RF34)
Resposta: `{ eu_curti, total_curtidas }`. Curtir duas vezes não dá erro. O contador é mantido
por gatilho no banco — ninguém consegue alterá-lo direto.
### 📚 `GET /resenhas?pagina=1` — lista geral para moderação (RF28)

Todos os textos passam por `utils/sanitizar.js` (sem HTML/script) antes de ir para o banco.

---

## Favoritos ("Quero Ler") — RF29
| | |
|---|---|
| 🔑 `GET /favoritos` | `{ livros: [...] }` |
| 🔑 `POST /favoritos/:livroId` | adiciona (clicar 2× não dá erro) |
| 🔑 `DELETE /favoritos/:livroId` | remove |

## Perfil — RF04
| | |
|---|---|
| 🔑 `GET /perfil` | `{ perfil, resenhas }` |
| 🔑 `PATCH /perfil` | `{ nome?, foto?, fundo?, fundo_imagem?, fundo_quadro?, fundo_altura? }`. As imagens já foram enviadas ao bucket `perfis`; aqui vai só o caminho (`<id>/foto-….jpg`). As antigas são apagadas |
| 🔑 `PUT /perfil/favoritos` | Top 4 do perfil: `{ "livros": [12, null, 7, null] }` (posição 1 a 4; `null` = vaga vazia; sem repetir) → `{ top4 }` |
| 🔑 `POST /usuarios/:id/denuncias` | denuncia uma imagem do perfil: `{ alvo: "foto"\|"fundo", motivo? }` |
| 🛡️ `GET /denuncias` | imagens denunciadas, agrupadas por pessoa (equipe) |
| 🛡️ `DELETE /usuarios/:id/imagens/:alvo` | tira a imagem do perfil e apaga o arquivo (equipe) |
| 🛡️ `DELETE /usuarios/:id/denuncias/:alvo` | encerra a denúncia e mantém a imagem (equipe) |
| 🔑 `GET /perfil/marcas` | o que o usuário já fez em cada livro: `{ notas: { "12": 3.5 }, curtidos: [12], lidos: [12, 7], queroLer: [3] }` (selinhos e ações rápidas dos cards) |

## Perfil público de leitor — RF35, RF37
### 🌐 `GET /usuarios/:id/perfil-publico`
```json
{ "leitor": { "id": "…", "nome": "Ana", "avatar_avela": "laco" },
  "top4": [{ "id": 12, "titulo": "…", "capa_url": null }, null, null, null],
  "estatisticas": { "livrosLidos": 18, "lidosNoAno": 7, "ano": 2026, "totalResenhas": 5,
                    "totalNotas": 15, "media": 3.9, "histograma": [ …10 barras… ] },
  "resenhas": [ …últimas 30, com o livro… ] }
```
Só dados públicos — **nunca** e-mail ou cargo.

Avatares: `classico`, `leitor`, `cachecol`, `laco`, `noturno`, `formatura`.

## Leitor dentro do site — RF38, RF39, RF40
O texto completo de cada obra fica no Storage (bucket público `textos`,
um JSON por livro: `{ titulo, capitulos: [{ titulo, blocos: [[tipo, texto]] }] }`,
tipos `p` parágrafo · `h` título · `v` verso · `c` centralizado).
A posição é guardada como **capítulo + bloco** (parágrafo), não como número
de página: continua certa se a pessoa mudar a letra ou trocar de aparelho.

### 🌐 `GET /livros/:id/leitura`
`{ livro: { id, titulo, autor, arquivo_texto, … }, progresso: { capitulo, bloco, percentual } | null, grifos: [...] }`
Sem login, `progresso` vem `null` e `grifos` vazio. 404 se o livro não tiver texto.

### 🔑 `PUT /livros/:id/progresso` — `{ "capitulo": 2, "bloco": 14, "percentual": 23.5 }`
### 🔑 `GET /leituras/em-andamento` — até 12 livros começados (menos de 99,5%)
### 🔑 `POST /livros/:id/grifos` — `{ capitulo, bloco_inicio, offset_inicio, bloco_fim, offset_fim, texto, cor?, nota? }`
`cor`: `amarelo` (padrão) · `verde` · `rosa` · `azul`. `nota` até 1000 caracteres.
### 🔑 `PUT /grifos/:id` — `{ cor?, nota? }` · 🔑 `DELETE /grifos/:id`

Progresso e grifos são **privados** (RLS: só a própria pessoa vê).


### Volumes das séries — RF45
Autenticado: `PUT /livros/:id/volumes` — `{ "de": 1, "ate": 12, "lido": true }` → `{ volumesLidos: [1, 2, ...] }`

### Arquivo pessoal (PDF/EPUB) — RF41
Livros sem texto no acervo podem ser lidos com o arquivo que a própria pessoa
envia. O navegador converte o PDF/EPUB para o mesmo JSON do leitor e grava em
`pessoais/<usuario>/<livro>.json`, junto com o PDF, em `<livro>.pdf` (bucket **privado**; RLS: cada conta só lê,
grava e apaga a própria pasta). Para esses livros, `GET /livros/:id/leitura`
exige login e responde `pessoal: true` — o front então baixa o texto do bucket
privado com a sessão da pessoa. Progresso e grifos funcionam igual.

## Coleções — RF42, RF43
Coleções oficiais têm `dono_id` nulo; as da pessoa podem ser privadas (padrão) ou públicas (qualquer um com o link vê).
### 🌐 `GET /colecoes?categoria=vestibular` — oficiais + as minhas, com `total`, `lidos` e até 4 capas
### 🌐 `GET /colecoes/:slug` — `{ colecao, livros: [...card, secao, posicao, lido], lidos, proximo }`
### 🌐 `GET /livros/:id/colecoes` — `{ colecoes (oficiais que têm o livro), minhas: [{..., contem}] }`
### 🔑 `POST /colecoes` — `{ titulo, descricao?, publica?, livroId? }` · 🔑 `PUT /colecoes/:id` · 🔑 `DELETE /colecoes/:id`
### 🔑 `POST /colecoes/:id/livros` — `{ livroId }` · 🔑 `DELETE /colecoes/:id/livros/:livroId`
Só o dono mexe nas próprias coleções; as oficiais respondem 404 para edição.

## Minha estante (livros particulares) — RF44
Livro com `dono_id` = a pessoa: não aparece no acervo, na busca nem para outras contas (RLS). O texto vem do PDF/EPUB que ela envia (bucket `pessoais`).
### 🔑 `GET /meus-livros` · 🔑 `POST /meus-livros` — `{ titulo, autor?, genero?, ano_publicacao?, sinopse?, capa_url? }` (só o título é obrigatório)
### 🔑 `PUT /meus-livros/:id` · 🔑 `DELETE /meus-livros/:id`

## Admin — RF06
| | |
|---|---|
| 🛡️ `GET /admin/usuarios?busca=ana` | lista contas |
| 🛡️ `PATCH /admin/usuarios/:id` | `{ cargo?: "usuario"\|"bibliotecaria"\|"admin", ativo?: true\|false }` |

O admin não pode alterar o próprio cargo nem se desativar (evita ficar trancado para fora).

## Saúde
🌐 `GET /saude` → `{ "status": "ok" }` — use para testar se a API está no ar.
