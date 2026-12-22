# ✅ Requisitos → Onde está no código

Use esta página para achar rápido **onde mexer** em cada funcionalidade.
Caminhos abreviados: `FE` = `frontend/src`, `BE` = `backend/src`, `DB` = `database/migrations`.

## Requisitos Funcionais

| RF | O que é | Status | Onde está |
|---|---|:-:|---|
| RF01 | Cadastro (perfil "Usuário" automático) | ✅ | `FE/pages/auth/Cadastrar.jsx` · gatilho `criar_perfil_novo_usuario` em `DB/02` |
| RF02 | Login e menu por perfil | ✅ | `FE/pages/auth/Entrar.jsx` · `FE/contexts/AuthContext.jsx` · `FE/components/layout/Cabecalho.jsx` |
| RF03 | Logout e recuperação de senha | ✅ | `FE/pages/auth/EsqueciSenha.jsx` · `NovaSenha.jsx` · `sair()` no AuthContext |
| RF04 | Perfil do estudante (dados, avatar, resenhas, favoritos) | ✅ | `FE/pages/Perfil.jsx` · `BE/controllers/perfilController.js` |
| RF05 | Painel da Bibliotecária | ✅ | `FE/pages/painel/PainelBiblioteca.jsx` |
| RF06 | Painel Admin (cargos, desativar contas) | ✅ | `FE/pages/painel/PainelAdmin.jsx` · `BE/controllers/adminController.js` |
| RF07 | Cadastro completo de livros (com capa) | ✅ | `FE/pages/painel/FormLivro.jsx` · `BE/controllers/livrosController.js → criar` |
| RF08 | Disponível / Emprestado / Consulta local | Retirado das telas | o site não controla empréstimos; o campo continua no banco e na API |
| RF09 | Listagem administrativa com busca | ✅ | aba "Acervo" do `PainelBiblioteca.jsx` |
| RF10 | Editar livro | ✅ | `FormLivro.jsx` (modo edição) · `atualizar` |
| RF11 | Excluir com confirmação | ✅ | `FE/components/ui/ModalConfirmar.jsx` · `excluir` |
| RF12 | Vitrine em cards | ✅ | `FE/pages/Acervo.jsx` · `FE/components/livros/CardLivro.jsx` |
| RF13 | Página de detalhes | ✅ | `FE/pages/DetalheLivro.jsx` |
| RF14 | Busca por texto | ✅ | `FE/components/livros/Filtros.jsx` · `listar` no back |
| RF15 | Ordenar A–Z, Z–A, nota, recentes | ✅ | `ORDENACOES` em `FE/utils/constantes.js` e `BE/utils/constantes.js` |
| RF16–RF20 | Filtros autor, gênero, temática, idade, ano | ✅ | `Filtros.jsx` · `listar` |
| RF21 | Combinar e limpar filtros | ✅ | filtros ficam na URL (`Acervo.jsx`) · botão "Limpar filtros" |
| RF22 | Estado vazio com o Avelã | ✅ | `FE/components/avela/EstadoVazio.jsx` |
| RF23 | Estrelas 1–5, um voto por pessoa | ✅ | `FE/components/livros/Estrelas.jsx` · `unique (livro_id, usuario_id)` em `DB/01` |
| RF24 | Média automática | ✅ | gatilho `recalcular_media_livro` em `DB/02` |
| RF25 | Publicar resenha com nome e nota | ✅ | `FE/components/resenhas/SecaoResenhas.jsx` |
| RF26 | Editar/apagar a própria resenha | ✅ | `SecaoResenhas.jsx` · RLS em `DB/03` |
| RF27 | Ordenar resenhas | ✅ | select "Ordenar por" em `SecaoResenhas.jsx` |
| RF28 | Moderação | ✅ | aba "Moderação" do painel · botão "Moderar" na ficha |
| RF29 | Lista "Quero Ler" | ✅ | botão na ficha · aba no Perfil · `favoritosController.js` |
| RF30 | Ranking de destaques | ✅ | `destaques` · `GET /livros/destaques` (média em meia estrela) |
| RF31 | Nota com meia estrela (0,5 a 5) | ✅ | `FE/components/livros/Estrelas.jsx` (`SeletorEstrelas`, slider acessível) · `validarNota` · nota 1–10 em `DB/07` |
| RF32 | Diário de leitura (data, releitura, nota, coração, resenha) | ✅ | `ModalRegistrarLeitura.jsx` · aba Diário do perfil · `leiturasController.js` · tabela `leituras` |
| RF33 | Curtir o livro (coração) | ✅ | `BarraAcoesLivro.jsx` · ações rápidas do `CardLivro.jsx` · tabela `curtidas_livro` |
| RF34 | Curtir resenhas, ordenar por "Mais curtidas" e aviso de spoiler | ✅ | `CardResenha.jsx` · `SecaoResenhas.jsx` · `curtidas_resenha` + gatilho do contador |
| RF35 | Top 4 livros favoritos no perfil | ✅ | `components/perfil/PerfilLeitor.jsx` · `PUT /perfil/favoritos` · `perfil_favoritos` |
| RF36 | Estatísticas do livro: histograma de 10 barras, leitores e curtidas | ✅ | `HistogramaNotas.jsx` · `GET /livros/:id/estatisticas` · `distribuicao_notas()` |
| RF37 | Perfil público de leitor (`/leitores/:id`) | ✅ | `pages/Leitor.jsx` · `GET /usuarios/:id/perfil-publico` (só nome e avatar) |
| RF38 | Ler as obras em domínio público dentro do site (páginas, folha virando, sumário, ajustes de letra/tema/fonte) | ✅ | `pages/LeituraLivro.jsx` (`/ler/:id`) · `components/leitor/*` · textos no bucket `textos` · `GET /livros/:id/leitura` |
| RF39 | Lembrar onde a pessoa parou (conta + navegador) e "Continuar lendo" no acervo | ✅ | `progresso_leitura` · `PUT /livros/:id/progresso` · `GET /leituras/em-andamento` · `ContinuarLendo.jsx` |
| RF40 | Grifar trechos em 4 cores e escrever notas (privados) | ✅ | `BalaoGrifo.jsx` · tabela `grifos` · `POST /livros/:id/grifos` · `PUT/DELETE /grifos/:id` |
| RF41 | Enviar o próprio PDF/EPUB de um livro do acervo e lê-lo no leitor do site (arquivo privado) | ✅ | `ArquivoPessoal.jsx` · `utils/converterArquivo.js` · bucket privado `pessoais` (`09_arquivos_pessoais.sql`) |
| RF42 | Coleções oficiais (vestibular, estudo, escolas literárias, autores, temas, momento) com progresso de leitura e "próximo livro" | ✅ | `pages/Colecoes.jsx` · `pages/Colecao.jsx` · `PrateleirasColecoes.jsx` · `10_colecoes_e_meus_livros.sql` · `seeds/colecoes.sql` |
| RF43 | Minhas coleções: criar, editar, apagar, deixar pública ou privada, e incluir/tirar livros pela página do livro | ✅ | `ColecoesDoLivro.jsx` · `FormColecao.jsx` · `colecoesController.js` |
| RF44 | Minha estante: cadastrar um livro que não está no acervo (só o dono vê) e ler o próprio PDF/EPUB dele | ✅ | `pages/MinhaEstante.jsx` · `FormMeuLivro.jsx` · `meusLivrosController.js` · `livros.dono_id` |
| RF45 | Volumes das séries: marcar os que já leu dentro da página da obra | ✅ | `VolumesDaSerie.jsx` · `volumesController.js` · tabela `volumes_lidos` (`12_volumes_das_series.sql`) |
| RF46 | Ler as páginas originais do próprio PDF (mangás e HQs) | ✅ | `LeitorDePaginas.jsx` · `utils/pdf.js` · `14_paginas_originais.sql` |
| RF47 | Foto e fundo do perfil: 8 desenhos prontos ou a própria imagem (também GIF) | ✅ | `ModalFotoFundo.jsx` · `CabecalhoLeitor.jsx` · `fundos.js` · `15_foto_e_fundo_do_perfil.sql` |
| RF48 | Denunciar imagem de perfil; a equipe vê a lista e remove | ✅ | `DenunciarPerfil.jsx` · `AbaDenuncias.jsx` · `denunciasController.js` |

## Requisitos Não Funcionais

| RNF | O que é | Onde está |
|---|---|---|
| RNF01 | Paleta avelã | `FE/styles/tokens.css` (todas as cores num lugar só) |
| RNF02 | Mascote Avelã | `FE/components/avela/Avela.jsx` (SVG com 6 avatares e 4 expressões) |
| RNF03 | Carregamento com novelo e patinhas | `FE/components/avela/TelaCarregamento.jsx` + `FE/styles/avela.css` |
| RNF04 | Usabilidade multigeracional | fontes grandes, rótulos em todos os campos, foco visível, botões grandes |
| RNF05 | Feedback visual | `FE/contexts/ToastContext.jsx` |
| RNF06 | Supabase Auth | `FE/contexts/AuthContext.jsx` |
| RNF07 | RLS | `DB/03_seguranca_rls.sql` (testado com cada perfil) |
| RNF08 | Proteção de rotas | `FE/components/rotas/RotaProtegida.jsx` + middlewares em `BE/middlewares/autenticacao.js` |
| RNF09 | Validação (nota só inteiro 1–5) | `BE/utils/validacoes.js` + `check` no banco |
| RNF10 | Sanitização XSS | `BE/utils/sanitizar.js` (o React também escapa tudo) |
| RNF11 | Banco relacional | `DB/01_tabelas.sql` (chaves estrangeiras com `on delete cascade`) |
| RNF12 | Capas no Storage | `DB/04_storage_capas.sql` · `FE/services/capas.js` |
| RNF13 | Vercel + HTTPS | `docs/DEPLOY.md` · `vercel.json` em cada pasta |
| RNF14 | Camadas separadas | pastas `frontend/`, `backend/`, `database/` + `.env.example` em cada uma |
| RNF15 | Responsivo | `@media` em `layout.css`, `componentes.css`, `paginas.css`, `painel.css` |
| RNF17 | ≤ 3 s | índices em `DB/01` · paginação · busca com espera de 400 ms |

## Detalhes do banco

- `livros.total_avaliacoes` — usado no RF24.
- `updated_at` em `livros`, `avaliacoes` e `resenhas` — para mostrar "(editada)".
- `classificacao_etaria` guarda `L, 10, 12, 14, 16, 18`; `status_disponibilidade` guarda `disponivel, emprestado, consulta_local`. Os textos bonitos ficam em `FE/utils/constantes.js`.

---

## 💡 Ideias de melhoria (escolha o que quiser priorizar)

**Para a biblioteca**
- [ ] Empréstimos de verdade: tabela `emprestimos` (quem pegou, data de devolução, atrasos)
- [ ] Mais de um exemplar por livro (quantidade disponível)
- [ ] Importar livros por planilha CSV ou buscar dados pelo ISBN (Google Books / Open Library)
- [ ] Relatórios: livros mais lidos, mais favoritados, alunos mais ativos

**Para os estudantes**
- [x] "Já li" (botão **Li** + diário de leitura) — feito no RF32
- [ ] "Lendo agora", além do "Li" e do "Quero Ler"
- [ ] Recomendações: "quem gostou deste também gostou de…"
- [x] Curtir resenhas e ordenar por "Mais curtidas" — feito no RF34
- [ ] Denunciar resenha (cai na fila de moderação)
- [ ] Filtro automático pela idade do aluno (guardar data de nascimento/nível de ensino)

**Técnico**
- [x] Testes automáticos da API (Vitest + Supertest)
- [ ] Testes automáticos do front
- [ ] Limite de requisições (rate limit) na API
- [ ] Filtro de palavrões nas resenhas antes de publicar
- [x] Modo escuro
- [ ] Busca sem acento (extensão `unaccent` do PostgreSQL)
