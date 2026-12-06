-- =====================================================================
-- 10 · COLEÇÕES E "MEUS LIVROS"
-- ---------------------------------------------------------------------
-- 1) MEUS LIVROS: o leitor cadastra um livro que não está no acervo
--    (para ler o PDF/EPUB que ele tem). O livro ganha dono_id e fica
--    visível SÓ para essa pessoa — a RLS esconde de todo o resto,
--    inclusive da listagem pública. O arquivo continua no bucket privado
--    "pessoais" (migration 09).
-- 2) COLEÇÕES: listas organizadas de livros (ENEM, FUVEST, escolas
--    literárias, trilhas de estudo...). Coleções "oficiais" (dono_id
--    nulo) são mantidas pela equipe; cada pessoa também pode criar as
--    suas, privadas ou públicas.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1) MEUS LIVROS
-- ---------------------------------------------------------------------
alter table public.livros
  add column if not exists dono_id uuid references auth.users (id) on delete cascade;
create index if not exists idx_livros_dono on public.livros (dono_id) where dono_id is not null;

drop policy if exists "livros: todos podem ver" on public.livros;
create policy "livros: todos podem ver"
  on public.livros for select
  to anon, authenticated
  using (dono_id is null or dono_id = auth.uid());

drop policy if exists "livros: leitor cadastra o seu" on public.livros;
create policy "livros: leitor cadastra o seu"
  on public.livros for insert
  to authenticated
  with check (dono_id = auth.uid() and arquivo_texto is null and link_leitura is null);

drop policy if exists "livros: leitor edita o seu" on public.livros;
create policy "livros: leitor edita o seu"
  on public.livros for update
  to authenticated
  using (dono_id = auth.uid())
  with check (dono_id = auth.uid() and arquivo_texto is null and link_leitura is null);

drop policy if exists "livros: leitor exclui o seu" on public.livros;
create policy "livros: leitor exclui o seu"
  on public.livros for delete
  to authenticated
  using (dono_id = auth.uid());

-- ---------------------------------------------------------------------
-- 2) COLEÇÕES
-- ---------------------------------------------------------------------
create table if not exists public.colecoes (
  id          bigint generated always as identity primary key,
  slug        varchar(80)  not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  titulo      varchar(120) not null check (length(trim(titulo)) > 0),
  descricao   text,
  categoria   varchar(30)  not null default 'pessoal',
  emoji       varchar(8),
  ordem       integer      not null default 0,
  dono_id     uuid references auth.users (id) on delete cascade,  -- nulo = coleção oficial
  publica     boolean      not null default true,
  created_at  timestamptz  not null default now(),
  updated_at  timestamptz  not null default now()
);
create index if not exists idx_colecoes_categoria on public.colecoes (categoria, ordem);
create index if not exists idx_colecoes_dono on public.colecoes (dono_id) where dono_id is not null;

create table if not exists public.colecao_livros (
  colecao_id  bigint  not null references public.colecoes (id) on delete cascade,
  livro_id    bigint  not null references public.livros (id) on delete cascade,
  posicao     integer not null default 0,
  secao       varchar(80),          -- ex.: "Ciclo C01", "Prosa", "Fase realista"
  created_at  timestamptz not null default now(),
  primary key (colecao_id, livro_id)
);
create index if not exists idx_colecao_livros_livro on public.colecao_livros (livro_id);

alter table public.colecoes       enable row level security;
alter table public.colecao_livros enable row level security;

-- Quem pode mexer numa coleção: o dono, ou a equipe nas oficiais
create or replace function public.pode_editar_colecao(c public.colecoes)
returns boolean language sql stable security definer set search_path = public as $$
  select (c.dono_id is not null and c.dono_id = auth.uid())
      or (c.dono_id is null and public.eh_equipe());
$$;

drop policy if exists "colecoes: ver oficiais, públicas e as minhas" on public.colecoes;
create policy "colecoes: ver oficiais, públicas e as minhas"
  on public.colecoes for select to anon, authenticated
  using (dono_id is null or publica or dono_id = auth.uid());

drop policy if exists "colecoes: criar" on public.colecoes;
create policy "colecoes: criar"
  on public.colecoes for insert to authenticated
  with check ((dono_id = auth.uid()) or (dono_id is null and public.eh_equipe()));

drop policy if exists "colecoes: editar" on public.colecoes;
create policy "colecoes: editar"
  on public.colecoes for update to authenticated
  using (public.pode_editar_colecao(colecoes))
  with check ((dono_id = auth.uid()) or (dono_id is null and public.eh_equipe()));

drop policy if exists "colecoes: apagar" on public.colecoes;
create policy "colecoes: apagar"
  on public.colecoes for delete to authenticated
  using (public.pode_editar_colecao(colecoes));

drop policy if exists "colecao_livros: ver" on public.colecao_livros;
create policy "colecao_livros: ver"
  on public.colecao_livros for select to anon, authenticated
  using (exists (select 1 from public.colecoes c where c.id = colecao_id
                 and (c.dono_id is null or c.publica or c.dono_id = auth.uid())));

drop policy if exists "colecao_livros: incluir" on public.colecao_livros;
create policy "colecao_livros: incluir"
  on public.colecao_livros for insert to authenticated
  with check (exists (select 1 from public.colecoes c where c.id = colecao_id and public.pode_editar_colecao(c)));

drop policy if exists "colecao_livros: reordenar" on public.colecao_livros;
create policy "colecao_livros: reordenar"
  on public.colecao_livros for update to authenticated
  using (exists (select 1 from public.colecoes c where c.id = colecao_id and public.pode_editar_colecao(c)));

drop policy if exists "colecao_livros: tirar" on public.colecao_livros;
create policy "colecao_livros: tirar"
  on public.colecao_livros for delete to authenticated
  using (exists (select 1 from public.colecoes c where c.id = colecao_id and public.pode_editar_colecao(c)));

drop trigger if exists antes_atualizar_colecao on public.colecoes;
create trigger antes_atualizar_colecao
  before update on public.colecoes
  for each row execute function public.atualizar_updated_at();
