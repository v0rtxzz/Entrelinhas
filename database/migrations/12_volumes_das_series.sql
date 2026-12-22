-- =====================================================================
-- ENTRELINHAS · 12 · VOLUMES DENTRO DA SÉRIE (mangás e HQs)
-- ---------------------------------------------------------------------
-- A série é UM título só no acervo. Os volumes aparecem dentro da página
-- dela, e cada pessoa marca os que já leu.
--  1. livros.total_volumes e livros.serie_em_andamento
--  2. volumes_lidos: o que cada pessoa marcou
--  3. RLS: a marcação é PRIVADA (só a própria pessoa)
-- Guarda só o número do volume. Nenhum conteúdo das obras.
-- Pode rodar mais de uma vez.
-- =====================================================================
alter table public.livros add column if not exists total_volumes smallint;
alter table public.livros add column if not exists serie_em_andamento boolean not null default false;

alter table public.livros drop constraint if exists livros_total_volumes_valido;
alter table public.livros
  add constraint livros_total_volumes_valido
  check (total_volumes is null or total_volumes between 2 and 999);

comment on column public.livros.total_volumes is 'Quantos volumes a série tem. Vazio = obra única ou total não confirmado.';
comment on column public.livros.serie_em_andamento is 'A série ainda recebe volumes novos.';

create table if not exists public.volumes_lidos (
  usuario_id  uuid     not null references public.perfis (id) on delete cascade,
  livro_id    bigint   not null references public.livros (id) on delete cascade,
  numero      smallint not null check (numero between 1 and 999),
  created_at  timestamptz not null default now(),
  primary key (usuario_id, livro_id, numero)
);

create index if not exists idx_volumes_lidos_livro on public.volumes_lidos (livro_id);

alter table public.volumes_lidos enable row level security;

drop policy if exists "volumes: ver os proprios" on public.volumes_lidos;
create policy "volumes: ver os proprios"
  on public.volumes_lidos for select to authenticated
  using (usuario_id = auth.uid());

drop policy if exists "volumes: marcar os proprios" on public.volumes_lidos;
create policy "volumes: marcar os proprios"
  on public.volumes_lidos for insert to authenticated
  with check (usuario_id = auth.uid() and public.usuario_ativo());

drop policy if exists "volumes: desmarcar os proprios" on public.volumes_lidos;
create policy "volumes: desmarcar os proprios"
  on public.volumes_lidos for delete to authenticated
  using (usuario_id = auth.uid());

grant select, insert, delete on public.volumes_lidos to authenticated;
