# 🗄️ Banco de dados (Supabase / PostgreSQL)

## Jeito rápido
Cole **`setup_completo.sql`** no **SQL Editor** do Supabase → **Run**. Pronto.
(Pode rodar de novo sem quebrar nada.)

## Arquivos
| Arquivo | O que faz |
|---|---|
| `migrations/01_tabelas.sql` | Cria `perfis`, `livros`, `avaliacoes`, `resenhas`, `favoritos` e índices |
| `migrations/02_funcoes_e_gatilhos.sql` | Funções de permissão, perfil automático no cadastro, média de estrelas, bloqueio de auto-promoção a admin |
| `migrations/03_seguranca_rls.sql` | Políticas RLS (quem pode ver e mudar cada coisa) |
| `migrations/04_storage_capas.sql` | Bucket público `capas` (só equipe envia; até 2 MB) |
| `migrations/05_login_google.sql` | Perfil criado com o nome da conta Google |
| `migrations/06_link_leitura.sql` | Coluna `link_leitura` (botão "Ler grátis") |
| `migrations/07_diario_e_curtidas.sql` | Meia estrela (nota 1–10), diário `leituras`, `curtidas_livro`, `curtidas_resenha` (+ contador por gatilho), spoiler nas resenhas, `distribuicao_notas()`, top 4 `perfil_favoritos` e RLS de tudo |
| `migrations/08_leitor.sql` | Leitor no site: `livros.arquivo_texto`, bucket público `textos`, `progresso_leitura` e `grifos` (privados, RLS) |
| `migrations/09_arquivos_pessoais.sql` | Bucket PRIVADO `pessoais`: o PDF/EPUB que cada pessoa envia, já convertido para o texto do leitor (cada conta só acessa a própria pasta) |
| `migrations/10_colecoes_e_meus_livros.sql` | Tabelas `colecoes` e `colecao_livros` (coleções oficiais e da pessoa) e `livros.dono_id` para livros particulares da "Minha estante" |
| `migrations/11_autor_opcional_na_estante.sql` | Autor passa a ser opcional nos livros da "Minha estante" (os do acervo continuam exigindo autor) |
| `migrations/12_volumes_das_series.sql` | `livros.total_volumes` e `serie_em_andamento`; tabela `volumes_lidos` (privada, RLS): os volumes que cada pessoa marcou dentro da série |
| `migrations/13_limite_arquivos_pessoais.sql` | Cada conta guarda até 100 arquivos e 50 MB no bucket `pessoais` |
| `migrations/14_paginas_originais.sql` | O bucket `pessoais` guarda também o PDF, para o leitor mostrar as páginas originais (50 MB por arquivo; 100 MB por conta) |
| `migrations/15_foto_e_fundo_do_perfil.sql` | Foto e fundo do perfil: colunas em `perfis`, bucket público `perfis` (cada conta só mexe na própria pasta), `denuncias_perfil` e a remoção pela equipe |
| `migrations/16_arquivo_por_volume.sql` | Nas séries, o arquivo enviado, o ponto da leitura e os grifos são de cada volume (`volume` em `progresso_leitura` e `grifos`; 0 = obra única) |
| `migrations/17_luz_do_fundo.sql` | O fundo do perfil pode ser escurecido ou clareado (`perfis.fundo_luz`, de -80 a 80; 0 = original) |
| `migrations/18_paginas_publicas.sql` | Bucket público `paginas`: as HQs em domínio público abrem no site, uma imagem por página |
| `setup_completo.sql` | Os arquivos acima juntos, na ordem |
| `seeds/livros_exemplo.sql` | 12 livros de exemplo + leituras, notas e resenhas de exemplo (uma com spoiler) usando as contas que já existem (opcional) |
| `seeds/classicos_dominio_publico.sql` | 87 clássicos em domínio público com link de leitura na Wikisource (já inclui a migration 06) |
| `seeds/projeto_107.sql` | As 107 fichas do Projeto 107 (101 da trilha principal + 6 técnicos), sem texto — o leitor envia o próprio PDF/EPUB |
| `seeds/colecoes.sql` | 43 coleções oficiais (vestibular, estudo, escolas literárias, autores, temas, momento) ligadas aos livros pelo `codigo_acervo` |
| `seeds/catalogo_aberto.sql` | O catálogo grande: livros, mangás e HQs com capa da Open Library |
| `seeds/hqs_dominio_publico.sql` | HQs em domínio público completas para ler no site (migration 18); rode antes de `colecoes_grandes.sql` |
| `seeds/obras_novas.sql` | 448 obras escolhidas à mão, com capa e sinopse. Gerado por `scripts/catalogo/gerar_obras_novas.py`; rode antes de `colecoes_grandes.sql` |
| `seeds/colecoes_grandes.sql` | 131 coleções por ordem cronológica, universo, saga, autor, gênero e assunto (Marvel, DC, mangás...). Gerado por `scripts/catalogo/gerar_colecoes.py` a partir de `colecoes.txt`; rode de novo sempre que entrar obra nova |
| `seeds/sinopses.sql` | Sinopses escritas para o site; só preenche obra que está sem. |
| `seeds/volumes_series.sql` | Quantos volumes cada série tem |
| `scripts/definir_primeiro_admin.sql` | Promove sua conta a admin (rodar uma vez) |

> Se mudar algo em `migrations/`, gere o `setup_completo.sql` de novo (ou rode só o arquivo alterado).

## Diagrama (resumo)

```
auth.users ──1:1── perfis ──1:N── avaliacoes ────────N:1── livros
                     │                                       │
                     ├──1:N── resenhas ──────────────N:1─────┤
                     │          └──1:N── curtidas_resenha    │
                     ├──1:N── leituras (diário) ─────N:1─────┤
                     ├──1:N── curtidas_livro ────────N:1─────┤
                     ├──1:N── perfil_favoritos (top 4) N:1───┤
                     └──1:N── favoritos ("Quero Ler") N:1────┘
```

### Escala das notas (migration 07)
`avaliacoes.nota` e `leituras.nota` vão de **1 a 10**: cada unidade é meia estrela
(`7` = 3,5★). A API converte para 0,5–5. `livros.media_estrelas` continua de 0 a 5.

### Por que "curtir o livro" é uma tabela e não uma coluna em `avaliacoes`?
Porque dá para curtir sem dar nota. Assim `avaliacoes.nota`
continua obrigatória e a média não muda de lógica.

### Ordem para rodar num banco que já existe
1. `migrations/08_leitor.sql`, `09_arquivos_pessoais.sql` e `10_colecoes_e_meus_livros.sql` `11_autor_opcional_na_estante.sql`, `12_volumes_das_series.sql`, `13_limite_arquivos_pessoais.sql` e `14_paginas_originais.sql` (as 01–07 já estão aplicadas), depois `seeds/colecoes.sql`.
2. (Opcional) `seeds/livros_exemplo.sql` para ter exemplos.

Banco novo: `setup_completo.sql` (já inclui 01–08) → seeds (opcional).

## O que acontece sozinho (gatilhos)
- **Alguém se cadastra** → cria a linha em `perfis` com cargo `usuario`.
- **Alguém avalia/muda/apaga nota** → recalcula `livros.media_estrelas` (média ÷ 2, de 0 a 5) e `total_avaliacoes`.
- **Alguém curte/descurte uma resenha** → recalcula `resenhas.total_curtidas` (ninguém altera o contador na mão).
- **Alguém tenta mudar o próprio cargo** → erro (só admin pode).
- **Livro excluído** → apaga junto as avaliações, resenhas e favoritos dele.

## Testado
As políticas foram testadas simulando estudante, bibliotecária, admin, conta desativada e visitante: cada um só consegue o que a matriz permite.
