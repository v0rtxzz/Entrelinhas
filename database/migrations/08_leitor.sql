-- =====================================================================
-- 08 — LEITOR DENTRO DO SITE
-- ---------------------------------------------------------------------
--  1. livros.arquivo_texto: nome do arquivo com o texto completo
--     (fica no bucket público "textos" do Storage)
--  2. Bucket "textos" (todos leem; só a equipe envia)
--  3. progresso_leitura: onde cada pessoa parou em cada livro
--  4. grifos: trechos marcados (com cor) e notas da pessoa
--  5. RLS: progresso e grifos são PRIVADOS (só a própria pessoa)
-- Pode rodar mais de uma vez.
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1. ARQUIVO DO TEXTO
-- ---------------------------------------------------------------------
alter table public.livros add column if not exists arquivo_texto text;
alter table public.livros drop constraint if exists livros_arquivo_texto_formato;
alter table public.livros
  add constraint livros_arquivo_texto_formato
  check (arquivo_texto is null or arquivo_texto ~ '^[A-Za-z0-9_.-]+\.json$');

comment on column public.livros.arquivo_texto is
  'Arquivo JSON com o texto completo no bucket "textos" (só obras em domínio público).';


-- ---------------------------------------------------------------------
-- 2. BUCKET "textos"
-- ---------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('textos', 'textos', true, 15728640, array['application/json'])
on conflict (id) do update
  set public = true, file_size_limit = 15728640, allowed_mime_types = array['application/json'];

drop policy if exists "textos: todos podem ler" on storage.objects;
create policy "textos: todos podem ler"
  on storage.objects for select to anon, authenticated
  using (bucket_id = 'textos');

drop policy if exists "textos: equipe envia" on storage.objects;
create policy "textos: equipe envia"
  on storage.objects for insert to authenticated
  with check (bucket_id = 'textos' and public.eh_equipe());

drop policy if exists "textos: equipe atualiza" on storage.objects;
create policy "textos: equipe atualiza"
  on storage.objects for update to authenticated
  using (bucket_id = 'textos' and public.eh_equipe());

drop policy if exists "textos: equipe apaga" on storage.objects;
create policy "textos: equipe apaga"
  on storage.objects for delete to authenticated
  using (bucket_id = 'textos' and public.eh_equipe());


-- ---------------------------------------------------------------------
-- 3. ONDE A PESSOA PAROU
-- A posição é guardada pelo capítulo e pelo bloco (parágrafo), e não
-- pelo número da página: assim continua certa mesmo se a pessoa mudar
-- o tamanho da letra ou ler em outra tela.
-- ---------------------------------------------------------------------
create table if not exists public.progresso_leitura (
  usuario_id  uuid     not null references public.perfis (id) on delete cascade,
  livro_id    bigint   not null references public.livros (id) on delete cascade,
  capitulo    integer  not null default 0 check (capitulo >= 0),
  bloco       integer  not null default 0 check (bloco >= 0),
  percentual  numeric(5,2) not null default 0 check (percentual between 0 and 100),
  updated_at  timestamptz not null default now(),
  primary key (usuario_id, livro_id)
);

create index if not exists idx_progresso_recentes on public.progresso_leitura (usuario_id, updated_at desc);


-- ---------------------------------------------------------------------
-- 4. GRIFOS E NOTAS
-- O trecho vai do (bloco_inicio, offset_inicio) até (bloco_fim,
-- offset_fim) dentro de um capítulo. "texto" guarda o trecho marcado
-- (para listar os grifos sem precisar abrir o livro).
-- ---------------------------------------------------------------------
create table if not exists public.grifos (
  id             uuid primary key default gen_random_uuid(),
  usuario_id     uuid    not null references public.perfis (id) on delete cascade,
  livro_id       bigint  not null references public.livros (id) on delete cascade,
  capitulo       integer not null check (capitulo >= 0),
  bloco_inicio   integer not null check (bloco_inicio >= 0),
  offset_inicio  integer not null check (offset_inicio >= 0),
  bloco_fim      integer not null check (bloco_fim >= 0),
  offset_fim     integer not null check (offset_fim >= 0),
  texto          text    not null check (char_length(texto) between 1 and 3000),
  cor            varchar(12) not null default 'amarelo'
                 check (cor in ('amarelo', 'verde', 'rosa', 'azul')),
  nota           text check (nota is null or char_length(nota) <= 1000),
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  check (bloco_fim > bloco_inicio or (bloco_fim = bloco_inicio and offset_fim > offset_inicio))
);

create index if not exists idx_grifos_livro on public.grifos (usuario_id, livro_id, capitulo, bloco_inicio);

drop trigger if exists antes_atualizar_grifo on public.grifos;
create trigger antes_atualizar_grifo
  before update on public.grifos
  for each row execute function public.atualizar_updated_at();


-- ---------------------------------------------------------------------
-- 5. RLS — privados: cada pessoa só vê e mexe nos próprios
-- ---------------------------------------------------------------------
alter table public.progresso_leitura enable row level security;
alter table public.grifos            enable row level security;

drop policy if exists "progresso: ver o proprio" on public.progresso_leitura;
create policy "progresso: ver o proprio"
  on public.progresso_leitura for select to authenticated
  using (usuario_id = auth.uid());

drop policy if exists "progresso: criar o proprio" on public.progresso_leitura;
create policy "progresso: criar o proprio"
  on public.progresso_leitura for insert to authenticated
  with check (usuario_id = auth.uid() and public.usuario_ativo());

drop policy if exists "progresso: atualizar o proprio" on public.progresso_leitura;
create policy "progresso: atualizar o proprio"
  on public.progresso_leitura for update to authenticated
  using (usuario_id = auth.uid() and public.usuario_ativo())
  with check (usuario_id = auth.uid());

drop policy if exists "progresso: apagar o proprio" on public.progresso_leitura;
create policy "progresso: apagar o proprio"
  on public.progresso_leitura for delete to authenticated
  using (usuario_id = auth.uid());

drop policy if exists "grifos: ver os proprios" on public.grifos;
create policy "grifos: ver os proprios"
  on public.grifos for select to authenticated
  using (usuario_id = auth.uid());

drop policy if exists "grifos: criar os proprios" on public.grifos;
create policy "grifos: criar os proprios"
  on public.grifos for insert to authenticated
  with check (usuario_id = auth.uid() and public.usuario_ativo());

drop policy if exists "grifos: editar os proprios" on public.grifos;
create policy "grifos: editar os proprios"
  on public.grifos for update to authenticated
  using (usuario_id = auth.uid() and public.usuario_ativo())
  with check (usuario_id = auth.uid());

drop policy if exists "grifos: apagar os proprios" on public.grifos;
create policy "grifos: apagar os proprios"
  on public.grifos for delete to authenticated
  using (usuario_id = auth.uid());
