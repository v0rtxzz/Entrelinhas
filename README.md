# Entrelinhas - Biblioteca digital

> **Trabalho entregue para avaliação do professor.**
> Este arquivo reúne os links de planejamento (Kanban no Trello), design (Figma),
> documentação (Canva), o site publicado e o código-fonte.

Entrelinhas é uma biblioteca digital acolhedora e intuitiva, guiada pelo gatinho
**Avelã**. Ela liga a gestão do acervo feita pela bibliotecária à descoberta de
livros pelos estudantes, com filtros, classificação etária, notas de 0,5 a 5
estrelas, resenhas, coleções prontas e leitura dentro do próprio site.

O catálogo tem cerca de 2 mil títulos, separados em **Livros**, **Mangás** e **HQs**.

![Página inicial do Entrelinhas no tema escuro](docs/telas/inicio.jpg)

![Página de uma série, com os volumes que a pessoa já leu](docs/telas/serie-com-volumes.jpg)

---

## 1. Links para a avaliação

| Item avaliado | Link |
|---|---|
| **Kanban (quadro no Trello)** | <https://trello.com/invite/b/6afb47949e18ce7fb93d9dd4/ATTIe700af2623ad6bb91613251c66485c8859B2DA17/entrelinhas> |
| **Design e protótipo (Figma)** | <https://www.figma.com/design/r7u86v71utfhvMSDJTSvku/Entrelinhas?node-id=0-1> |
| **Documentação (Canva)** - Design Thinking, requisitos e diagramas | <https://canva.link/t5xzjg60qjyep51> |
| **Site publicado** | <https://leia-entrelinhas.vercel.app> |
| **API publicada** (teste rápido) | <https://entrelinhas-lovat.vercel.app/api/saude> |
| **Código-fonte (GitHub)** | <https://github.com/v0rtxzz/Entrelinhas> |

Telas exportadas do Figma e guia de estilo também estão no repositório, na pasta
[`docs/figma/`](docs/figma/).

---

## 2. Equipe

| Integrante | Papel principal | Foco técnico |
|---|---|---|
| Clarice da Silva Manso | Planejamento, Requisitos e Qualidade | Documentação, Casos de Uso e Testes |
| Mariana Prins | Identidade Visual e Frontend | Design (Figma) e Frontend |
| Ana Caroline dos Santos de Lima | Prototipação e Frontend | Protótipo (Figma) e Frontend |
| Mirella Buselli Rocco | Desenvolvimento Backend | Lógica de Servidor e Integração |
| Eduardo Peres | Banco de Dados e Backend | Banco de Dados e Backend |

---

## 3. Metodologia

- **Design Thinking:** definição do público (bibliotecária e estudantes), das dores
  (dificuldade de achar livros, insegurança na escolha, idades diferentes,
  interfaces frias) e da proposta de valor. Detalhes no documento do Canva.
- **Kanban:** tarefas da equipe organizadas no quadro do Trello (link na seção 1).
- **Protótipo:** telas desenhadas no Figma antes do código (link na seção 1).

---

## 4. Tecnologias

| Camada | Tecnologia | Pasta | Onde roda |
|---|---|---|---|
| Front-end | React 18 + Vite + React Router | `frontend/` | Vercel |
| Back-end | Node.js 20 + Express 5 (API REST) | `backend/` | Vercel (serverless) |
| Banco de dados | PostgreSQL + Auth + Storage | `database/` | Supabase |
| Testes | Vitest + Supertest | `backend/tests/` | GitHub Actions |

---

## 5. Como o sistema funciona

```
 Navegador (React)              API (Express)               Supabase
+------------------+  /api   +------------------+  SQL   +----------------------+
| telas, filtros,  | ------> | valida e limpa   | -----> | PostgreSQL + RLS     |
| leitor, Avela    | <------ | os dados, confere| <----- | gatilhos (media)     |
+------------------+  JSON   | login e cargo    |        | Auth (login)         |
         |                   +------------------+        | Storage (arquivos)   |
         +---------- login, cadastro, capas -----------> +----------------------+
```

- **Login** feito direto no Supabase Auth (e-mail e senha ou conta Google).
- **Dados** (livros, resenhas, coleções...) passam pela API, que valida tudo.
- **Segurança em 3 camadas:** o site esconde o que a pessoa não pode ver, a API
  confere o cargo e o banco (Row Level Security) bloqueia de verdade.

---

## 6. Funcionalidades

- **Acervo:** vitrine em cards, busca por texto, filtros combinados (autor,
  gênero, temática, idade, ano) e ordenação.
- **Séries:** cada mangá é um título só, e os volumes ficam dentro da página dele,
  para marcar os que já leu.
- **Página do livro:** ficha completa, notas com meia estrela, média automática,
  histograma, resenhas com aviso de spoiler e curtidas.
- **Diário de leitura**, lista "Quero Ler", curtir livros e top 4 no perfil.
- **Coleções prontas** (43): vestibular e ENEM, estudo, escolas literárias,
  autores, temas. A pessoa também cria as próprias coleções.
- **Leitor no site:** páginas, sumário, ajuste de letra, lembra onde parou e
  grifos em 4 cores.
- **Minha estante:** cadastrar um livro que não está no acervo e ler o próprio
  PDF/EPUB (com reconhecimento de texto em páginas escaneadas). Mangás e HQs abrem
  com as páginas originais. O arquivo é privado: só quem enviou consegue abrir.
- **Tema claro e escuro.**
- **Painel da Bibliotecária:** cadastrar, editar, excluir livros e moderar resenhas.
- **Painel Admin:** gerenciar contas e cargos.

A lista completa dos requisitos (RF01 a RF46 e RNF01 a RNF17), com o arquivo que
implementa cada um, está em [`docs/REQUISITOS.md`](docs/REQUISITOS.md).

---

## 7. Perfis de acesso

| Ação | Estudante | Bibliotecária | Admin |
|---|:-:|:-:|:-:|
| Pesquisar, filtrar, ver detalhes, resenhas e coleções | Sim | Sim | Sim |
| Avaliar, escrever e editar as próprias resenhas | Sim | Sim | Sim |
| "Quero Ler", perfil, minhas coleções e estante | Sim | Sim | Sim |
| Cadastrar, editar e excluir livros | Não | Sim | Sim |
| Moderar resenhas de outras pessoas | Não | Sim | Sim |
| Gerenciar contas e cargos | Não | Não | Sim |

---

## 8. Estrutura de pastas

```
entrelinhas/
|-- README.md            este arquivo
|-- docs/
|   |-- REQUISITOS.md    cada requisito e onde ele está no código
|   |-- API.md           todas as rotas da API com exemplos
|   |-- DEPLOY.md        passo a passo: GitHub -> Supabase -> Vercel
|   |-- figma/           telas exportadas e guia de estilo
|   |-- marca/           símbolo do Entrelinhas
|   +-- telas/           imagens do site
|-- database/
|   |-- setup_completo.sql   cria o banco inteiro de uma vez
|   |-- migrations/          01 a 14, em ordem
|   |-- seeds/               livros e coleções
|   +-- scripts/             definir o primeiro admin
|-- scripts/catalogo/    gera o catálogo de livros, mangás e HQs
|-- backend/             API REST (Express)
|   |-- src/routes/      mapa de todas as rotas
|   |-- src/controllers/ lógica de cada recurso
|   +-- tests/           testes automáticos
+-- frontend/            site (React)
    |-- src/App.jsx      mapa de todas as telas
    |-- src/pages/       uma tela por arquivo
    +-- src/components/  peças reutilizáveis
```

---

## 9. Como rodar no computador

Pré-requisitos: **Node.js 20+** e um projeto no **Supabase**
(veja [`docs/DEPLOY.md`](docs/DEPLOY.md), passos 2 e 3).

1. Banco: cole `database/setup_completo.sql` no SQL Editor do Supabase e rode.
2. Back-end:
   ```
   cd backend
   cp .env.example .env      (preencha SUPABASE_URL e SUPABASE_ANON_KEY)
   npm install
   npm run dev               (abre em http://localhost:3001/api/saude)
   ```
3. Front-end (em outro terminal):
   ```
   cd frontend
   cp .env.example .env      (preencha VITE_SUPABASE_URL e VITE_SUPABASE_ANON_KEY)
   npm install
   npm run dev               (abre em http://localhost:5173)
   ```
4. Crie sua conta no site e rode `database/scripts/definir_primeiro_admin.sql`
   com o seu e-mail para virar admin.

**Testes:** `cd backend && npm test`

---

## 10. Testes e publicação automática

A cada envio para a branch `main`, o GitHub Actions roda os testes da API e o build do
site. Só se tudo passar o projeto é publicado na Vercel.
