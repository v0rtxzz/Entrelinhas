-- =====================================================================
-- ENTRELINHAS · SETUP COMPLETO (gerado juntando migrations/01..13)
-- Cole TUDO no SQL Editor do Supabase e clique em Run.
-- Pode rodar de novo sem problema (é idempotente).
-- Os arquivos separados em migrations/ são a versão "para ler".
-- =====================================================================


-- >>>>>>>>>>>>>>>>>>>> migrations/01_tabelas.sql <<<<<<<<<<<<<<<<<<<<
-- =====================================================================
-- ENTRELINHAS · 01 · TABELAS
-- ---------------------------------------------------------------------
-- Cria as 5 tabelas do DER: perfis, livros, avaliacoes, resenhas e
-- favoritos. Rode este arquivo PRIMEIRO no SQL Editor do Supabase.
--
-- Diferenças em relação ao DER do PDF (todas pequenas e documentadas):
--   * livros.total_avaliacoes  -> pedido pelo RF24 ("total de avaliações")
--   * updated_at em livros, avaliacoes e resenhas -> saber quando algo
--     foi editado (útil para mostrar "editada" nas resenhas)
--   * favoritos.id e livros.id usam bigint identity (auto incremento)
-- =====================================================================


-- ---------------------------------------------------------------------
-- PERFIS
-- Um perfil para cada usuário do Supabase Auth (auth.users).
-- O perfil é criado automaticamente por um gatilho (ver arquivo 02).
-- ---------------------------------------------------------------------
create table if not exists public.perfis (
  id             uuid primary key references auth.users (id) on delete cascade,
  nome           varchar(120) not null,
  email          varchar(255) not null unique,
  turma_unidade  varchar(120),
  cargo          varchar(20)  not null default 'usuario'
                 check (cargo in ('usuario', 'bibliotecaria', 'admin')),
  avatar_avela   varchar(40)  not null default 'classico',
  ativo          boolean      not null default true,
  created_at     timestamptz  not null default now()
);

comment on table  public.perfis       is 'Dados públicos e de permissão de cada usuário.';
comment on column public.perfis.cargo is 'usuario (estudante) | bibliotecaria | admin';
comment on column public.perfis.avatar_avela is 'Código do avatar do mascote Avelã escolhido pelo usuário.';


-- ---------------------------------------------------------------------
-- LIVROS
-- Acervo da biblioteca. Só a equipe (bibliotecária/admin) altera.
-- ---------------------------------------------------------------------
create table if not exists public.livros (
  id                      bigint generated always as identity primary key,
  codigo_acervo           varchar(30)  not null unique,
  titulo                  varchar(200) not null,
  autor                   varchar(150) not null,
  descricao               text,
  sinopse                 text,
  ano_publicacao          integer
                          check (ano_publicacao between 1000 and 2100),
  genero                  varchar(60)  not null,
  tematica                varchar(60),
  classificacao_etaria    varchar(4)   not null default 'L'
                          check (classificacao_etaria in ('L', '10', '12', '14', '16', '18')),
  status_disponibilidade  varchar(20)  not null default 'disponivel'
                          check (status_disponibilidade in ('disponivel', 'emprestado', 'consulta_local')),
  capa_url                text,
  media_estrelas          numeric(2,1) not null default 0,
  total_avaliacoes        integer      not null default 0,
  created_at              timestamptz  not null default now(),
  updated_at              timestamptz  not null default now()
);

comment on column public.livros.classificacao_etaria   is 'L = Livre, 10, 12, 14, 16, 18 (anos)';
comment on column public.livros.status_disponibilidade is 'disponivel | emprestado | consulta_local';
comment on column public.livros.media_estrelas         is 'Calculada automaticamente pelo gatilho de avaliações.';

-- Índices para deixar filtros e ordenações rápidos (RNF17)
create index if not exists idx_livros_titulo   on public.livros (lower(titulo));
create index if not exists idx_livros_autor    on public.livros (autor);
create index if not exists idx_livros_genero   on public.livros (genero);
create index if not exists idx_livros_tematica on public.livros (tematica);
create index if not exists idx_livros_ano      on public.livros (ano_publicacao);
create index if not exists idx_livros_media    on public.livros (media_estrelas desc, total_avaliacoes desc);


-- ---------------------------------------------------------------------
-- AVALIACOES (estrelas de 1 a 5)
-- Um voto por usuário em cada livro (RF23) -> unique (livro_id, usuario_id)
-- ---------------------------------------------------------------------
create table if not exists public.avaliacoes (
  id          uuid primary key default gen_random_uuid(),
  livro_id    bigint not null references public.livros (id) on delete cascade,
  usuario_id  uuid   not null references public.perfis (id) on delete cascade,
  nota        smallint not null check (nota between 1 and 5),
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  unique (livro_id, usuario_id)
);

create index if not exists idx_avaliacoes_livro on public.avaliacoes (livro_id);


-- ---------------------------------------------------------------------
-- RESENHAS
-- Texto escrito pelo usuário. A nota exibida ao lado vem de "avaliacoes".
-- ---------------------------------------------------------------------
create table if not exists public.resenhas (
  id          uuid primary key default gen_random_uuid(),
  livro_id    bigint not null references public.livros (id) on delete cascade,
  usuario_id  uuid   not null references public.perfis (id) on delete cascade,
  texto       text   not null check (char_length(texto) between 3 and 2000),
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create index if not exists idx_resenhas_livro   on public.resenhas (livro_id, created_at desc);
create index if not exists idx_resenhas_usuario on public.resenhas (usuario_id);


-- ---------------------------------------------------------------------
-- FAVORITOS (lista "Quero Ler")
-- ---------------------------------------------------------------------
create table if not exists public.favoritos (
  id          bigint generated always as identity primary key,
  livro_id    bigint not null references public.livros (id) on delete cascade,
  usuario_id  uuid   not null references public.perfis (id) on delete cascade,
  created_at  timestamptz not null default now(),
  unique (livro_id, usuario_id)
);

create index if not exists idx_favoritos_usuario on public.favoritos (usuario_id);


-- >>>>>>>>>>>>>>>>>>>> migrations/02_funcoes_e_gatilhos.sql <<<<<<<<<<<<<<<<<<<<
-- =====================================================================
-- ENTRELINHAS · 02 · FUNÇÕES E GATILHOS (triggers)
-- ---------------------------------------------------------------------
-- Rode DEPOIS do 01_tabelas.sql.
--
-- O que tem aqui:
--   1. Funções de permissão usadas nas políticas RLS (arquivo 03)
--   2. Criação automática do perfil quando alguém se cadastra (RF01)
--   3. Proteção: usuário comum não consegue se promover a admin
--   4. Recalcular média de estrelas a cada voto (RF24)
--   5. Atualizar updated_at automaticamente
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1. FUNÇÕES DE PERMISSÃO
-- "security definer" = a função roda com permissão do dono, então ela
-- consegue ler a tabela perfis mesmo com RLS ligada (evita recursão).
-- ---------------------------------------------------------------------

-- Cargo do usuário logado ('usuario' | 'bibliotecaria' | 'admin') ou null
create or replace function public.cargo_atual()
returns text
language sql
stable
security definer
set search_path = public
as $$
  select cargo
    from public.perfis
   where id = auth.uid()
     and ativo = true;
$$;

-- Usuário logado e com a conta ativa?
create or replace function public.usuario_ativo()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(
    (select ativo from public.perfis where id = auth.uid()),
    false
  );
$$;

-- Bibliotecária ou admin? (a "equipe" da biblioteca)
create or replace function public.eh_equipe()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(public.cargo_atual() in ('bibliotecaria', 'admin'), false);
$$;

-- Admin?
create or replace function public.eh_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(public.cargo_atual() = 'admin', false);
$$;


-- Nome e avatar de uma lista de usuários (para mostrar quem escreveu
-- cada resenha). Devolve SÓ dados públicos — nunca e-mail ou turma.
drop function if exists public.perfis_publicos(uuid[]);
create function public.perfis_publicos(ids uuid[])
returns table (id uuid, nome varchar, avatar_avela varchar, cargo varchar)
language sql
stable
security definer
set search_path = public
as $$
  select p.id, p.nome, p.avatar_avela, p.cargo
    from public.perfis p
   where p.id = any(ids);
$$;

grant execute on function public.perfis_publicos(uuid[]) to anon, authenticated;


-- ---------------------------------------------------------------------
-- 2. CRIAR PERFIL AUTOMATICAMENTE NO CADASTRO (RF01)
-- O front-end envia nome e turma_unidade em "options.data" do signUp.
-- Todo mundo nasce com cargo 'usuario'.
-- ---------------------------------------------------------------------
create or replace function public.criar_perfil_novo_usuario()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.perfis (id, nome, email, turma_unidade)
  values (
    new.id,
    left(coalesce(
      nullif(trim(new.raw_user_meta_data ->> 'nome'), ''),
      nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''),  -- login com Google
      nullif(trim(new.raw_user_meta_data ->> 'name'), ''),
      split_part(new.email, '@', 1)
    ), 120),
    new.email,
    nullif(trim(new.raw_user_meta_data ->> 'turma_unidade'), '')
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists ao_criar_usuario on auth.users;
create trigger ao_criar_usuario
  after insert on auth.users
  for each row execute function public.criar_perfil_novo_usuario();


-- ---------------------------------------------------------------------
-- 3. PROTEGER CAMPOS SENSÍVEIS DO PERFIL
-- A política RLS deixa o usuário editar o PRÓPRIO perfil, mas ele não
-- pode mudar o próprio cargo, o status "ativo" nem o e-mail por ali.
-- Só admin pode. Comandos sem usuário logado (SQL Editor do Supabase
-- ou a chave service_role do back-end) também passam — visitantes
-- anônimos já são barrados pela RLS antes de chegar aqui.
-- ---------------------------------------------------------------------
create or replace function public.proteger_campos_perfil()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is null or public.eh_admin() then
    return new;
  end if;

  if new.cargo is distinct from old.cargo
     or new.ativo is distinct from old.ativo
     or new.email is distinct from old.email then
    raise exception 'Você não tem permissão para alterar cargo, status ou e-mail.'
      using errcode = '42501';
  end if;

  return new;
end;
$$;

drop trigger if exists antes_atualizar_perfil on public.perfis;
create trigger antes_atualizar_perfil
  before update on public.perfis
  for each row execute function public.proteger_campos_perfil();


-- ---------------------------------------------------------------------
-- 4. RECALCULAR MÉDIA DE ESTRELAS (RF24)
-- Roda depois de qualquer insert/update/delete em avaliacoes.
-- ---------------------------------------------------------------------
create or replace function public.recalcular_media_livro()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_livro_id bigint := coalesce(new.livro_id, old.livro_id);
begin
  update public.livros l
     set media_estrelas   = coalesce(s.media, 0),
         total_avaliacoes = coalesce(s.total, 0)
    from (
      select round(avg(nota)::numeric, 1) as media,
             count(*)::int                as total
        from public.avaliacoes
       where livro_id = v_livro_id
    ) s
   where l.id = v_livro_id;

  return null; -- gatilho "after": o retorno é ignorado
end;
$$;

drop trigger if exists apos_mudar_avaliacao on public.avaliacoes;
create trigger apos_mudar_avaliacao
  after insert or update or delete on public.avaliacoes
  for each row execute function public.recalcular_media_livro();


-- ---------------------------------------------------------------------
-- 5. updated_at AUTOMÁTICO
-- ---------------------------------------------------------------------
create or replace function public.atualizar_updated_at()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists antes_atualizar_livro on public.livros;
create trigger antes_atualizar_livro
  before update on public.livros
  for each row execute function public.atualizar_updated_at();

drop trigger if exists antes_atualizar_avaliacao on public.avaliacoes;
create trigger antes_atualizar_avaliacao
  before update on public.avaliacoes
  for each row execute function public.atualizar_updated_at();

drop trigger if exists antes_atualizar_resenha on public.resenhas;
create trigger antes_atualizar_resenha
  before update on public.resenhas
  for each row execute function public.atualizar_updated_at();


-- >>>>>>>>>>>>>>>>>>>> migrations/03_seguranca_rls.sql <<<<<<<<<<<<<<<<<<<<
-- =====================================================================
-- ENTRELINHAS · 03 · SEGURANÇA (Row Level Security) — RNF07
-- ---------------------------------------------------------------------
-- Rode DEPOIS do 02_funcoes_e_gatilhos.sql.
--
-- RLS = o próprio banco decide quem pode ler/escrever cada linha.
-- Mesmo que alguém pule o front-end e o back-end, o banco bloqueia.
-- As regras seguem a "Matriz de Perfis e Permissões" do documento.
--
-- Legenda das funções (definidas no arquivo 02):
--   auth.uid()        -> id do usuário logado
--   usuario_ativo()   -> conta ativa?
--   eh_equipe()       -> bibliotecária ou admin
--   eh_admin()        -> admin
-- =====================================================================

alter table public.perfis     enable row level security;
alter table public.livros     enable row level security;
alter table public.avaliacoes enable row level security;
alter table public.resenhas   enable row level security;
alter table public.favoritos  enable row level security;


-- ---------------------------------------------------------------------
-- PERFIS
-- Cada um vê/edita o próprio. Equipe vê todos. Só admin altera outros.
-- (Nomes dos autores das resenhas são lidos pelo back-end, que devolve
--  só nome e avatar — nunca e-mail.)
-- ---------------------------------------------------------------------
drop policy if exists "perfis: ver o proprio ou equipe ve todos" on public.perfis;
create policy "perfis: ver o proprio ou equipe ve todos"
  on public.perfis for select
  to authenticated
  using (id = auth.uid() or public.eh_equipe());

drop policy if exists "perfis: editar o proprio" on public.perfis;
create policy "perfis: editar o proprio"
  on public.perfis for update
  to authenticated
  using (id = auth.uid() and public.usuario_ativo())
  with check (id = auth.uid());

drop policy if exists "perfis: admin edita qualquer um" on public.perfis;
create policy "perfis: admin edita qualquer um"
  on public.perfis for update
  to authenticated
  using (public.eh_admin())
  with check (public.eh_admin());


-- ---------------------------------------------------------------------
-- LIVROS
-- Qualquer pessoa (até visitante) pode ver o acervo.
-- Só a equipe cadastra, edita e exclui (RF07–RF11).
-- ---------------------------------------------------------------------
drop policy if exists "livros: todos podem ver" on public.livros;
create policy "livros: todos podem ver"
  on public.livros for select
  to anon, authenticated
  using (true);

drop policy if exists "livros: equipe cadastra" on public.livros;
create policy "livros: equipe cadastra"
  on public.livros for insert
  to authenticated
  with check (public.eh_equipe());

drop policy if exists "livros: equipe edita" on public.livros;
create policy "livros: equipe edita"
  on public.livros for update
  to authenticated
  using (public.eh_equipe())
  with check (public.eh_equipe());

drop policy if exists "livros: equipe exclui" on public.livros;
create policy "livros: equipe exclui"
  on public.livros for delete
  to authenticated
  using (public.eh_equipe());


-- ---------------------------------------------------------------------
-- AVALIACOES
-- Todos veem. Usuário ativo cria/edita/apaga só a própria nota.
-- ---------------------------------------------------------------------
drop policy if exists "avaliacoes: todos podem ver" on public.avaliacoes;
create policy "avaliacoes: todos podem ver"
  on public.avaliacoes for select
  to anon, authenticated
  using (true);

drop policy if exists "avaliacoes: criar a propria" on public.avaliacoes;
create policy "avaliacoes: criar a propria"
  on public.avaliacoes for insert
  to authenticated
  with check (usuario_id = auth.uid() and public.usuario_ativo());

drop policy if exists "avaliacoes: editar a propria" on public.avaliacoes;
create policy "avaliacoes: editar a propria"
  on public.avaliacoes for update
  to authenticated
  using (usuario_id = auth.uid() and public.usuario_ativo())
  with check (usuario_id = auth.uid());

drop policy if exists "avaliacoes: apagar a propria" on public.avaliacoes;
create policy "avaliacoes: apagar a propria"
  on public.avaliacoes for delete
  to authenticated
  using (usuario_id = auth.uid());


-- ---------------------------------------------------------------------
-- RESENHAS
-- Todos veem. Usuário ativo escreve/edita a própria (RF25, RF26).
-- Equipe pode excluir qualquer uma — moderação (RF28).
-- ---------------------------------------------------------------------
drop policy if exists "resenhas: todos podem ver" on public.resenhas;
create policy "resenhas: todos podem ver"
  on public.resenhas for select
  to anon, authenticated
  using (true);

drop policy if exists "resenhas: criar a propria" on public.resenhas;
create policy "resenhas: criar a propria"
  on public.resenhas for insert
  to authenticated
  with check (usuario_id = auth.uid() and public.usuario_ativo());

drop policy if exists "resenhas: editar a propria" on public.resenhas;
create policy "resenhas: editar a propria"
  on public.resenhas for update
  to authenticated
  using (usuario_id = auth.uid() and public.usuario_ativo())
  with check (usuario_id = auth.uid());

drop policy if exists "resenhas: apagar a propria ou moderar" on public.resenhas;
create policy "resenhas: apagar a propria ou moderar"
  on public.resenhas for delete
  to authenticated
  using (usuario_id = auth.uid() or public.eh_equipe());


-- ---------------------------------------------------------------------
-- FAVORITOS ("Quero Ler") — totalmente privados (RF29)
-- ---------------------------------------------------------------------
drop policy if exists "favoritos: ver os proprios" on public.favoritos;
create policy "favoritos: ver os proprios"
  on public.favoritos for select
  to authenticated
  using (usuario_id = auth.uid());

drop policy if exists "favoritos: adicionar os proprios" on public.favoritos;
create policy "favoritos: adicionar os proprios"
  on public.favoritos for insert
  to authenticated
  with check (usuario_id = auth.uid() and public.usuario_ativo());

drop policy if exists "favoritos: remover os proprios" on public.favoritos;
create policy "favoritos: remover os proprios"
  on public.favoritos for delete
  to authenticated
  using (usuario_id = auth.uid());


-- >>>>>>>>>>>>>>>>>>>> migrations/04_storage_capas.sql <<<<<<<<<<<<<<<<<<<<
-- =====================================================================
-- ENTRELINHAS · 04 · STORAGE (imagens das capas) — RNF12
-- ---------------------------------------------------------------------
-- Rode DEPOIS do 03_seguranca_rls.sql.
--
-- Cria o "bucket" público chamado  capas  no Supabase Storage.
--   * Qualquer pessoa pode VER as capas (para aparecer no site)
--   * Só a equipe (bibliotecária/admin) pode enviar, trocar ou apagar
--   * Limite de 2 MB e apenas imagens
-- =====================================================================

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'capas',
  'capas',
  true,
  2097152, -- 2 MB
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
  set public             = excluded.public,
      file_size_limit    = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "capas: todos podem ver" on storage.objects;
create policy "capas: todos podem ver"
  on storage.objects for select
  to anon, authenticated
  using (bucket_id = 'capas');

drop policy if exists "capas: equipe envia" on storage.objects;
create policy "capas: equipe envia"
  on storage.objects for insert
  to authenticated
  with check (bucket_id = 'capas' and public.eh_equipe());

drop policy if exists "capas: equipe atualiza" on storage.objects;
create policy "capas: equipe atualiza"
  on storage.objects for update
  to authenticated
  using (bucket_id = 'capas' and public.eh_equipe());

drop policy if exists "capas: equipe apaga" on storage.objects;
create policy "capas: equipe apaga"
  on storage.objects for delete
  to authenticated
  using (bucket_id = 'capas' and public.eh_equipe());


-- >>>>>>>>>>>>>>>>>>>> migrations/05_login_google.sql <<<<<<<<<<<<<<<<<<<<
-- =====================================================================
-- 05 — LOGIN COM GOOGLE
-- Quem entra pela conta Google não preenche o formulário de cadastro,
-- então o nome vem nos dados do Google ("full_name" / "name").
-- Esta versão do gatilho usa esse nome ao criar o perfil.
-- Rode no SQL Editor do Supabase (pode rodar mais de uma vez).
-- =====================================================================
create or replace function public.criar_perfil_novo_usuario()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.perfis (id, nome, email, turma_unidade)
  values (
    new.id,
    left(coalesce(
      nullif(trim(new.raw_user_meta_data ->> 'nome'), ''),
      nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''),  -- login com Google
      nullif(trim(new.raw_user_meta_data ->> 'name'), ''),
      split_part(new.email, '@', 1)
    ), 120),
    new.email,
    nullif(trim(new.raw_user_meta_data ->> 'turma_unidade'), '')
  )
  on conflict (id) do nothing;
  return new;
end;
$$;


-- >>>>>>>>>>>>>>>>>>>> migrations/06_link_leitura.sql <<<<<<<<<<<<<<<<<<<<
-- =====================================================================
-- 06 — LINK DE LEITURA GRATUITA
-- Livros em domínio público ganham um link para ler o texto completo
-- (ex.: Wikisource). No site aparece o botão "Ler grátis".
-- Pode rodar mais de uma vez.
-- =====================================================================
alter table public.livros
  add column if not exists link_leitura text;

alter table public.livros drop constraint if exists livros_link_leitura_https;
alter table public.livros
  add constraint livros_link_leitura_https
  check (link_leitura is null or link_leitura ~ '^https://');

comment on column public.livros.link_leitura is 'Link para ler a obra gratuitamente (só domínio público).';

create index if not exists idx_livros_com_leitura on public.livros ((link_leitura is not null));


-- >>>>>>>>>>>>>>>>>>>> migrations/07_diario_e_curtidas.sql <<<<<<<<<<<<<<<<<<<<
-- =====================================================================
-- 07 — AVALIAÇÃO, DIÁRIO E CURTIDAS
-- ---------------------------------------------------------------------
--  1. Meia estrela: avaliacoes.nota passa a ir de 1 a 10 (7 = 3,5★)
--  2. Diário de leitura (tabela leituras)
--  3. Curtir o livro (tabela curtidas_livro)
--  4. Resenhas: contem_spoiler e total_curtidas
--  5. Curtidas em resenhas (tabela curtidas_resenha + gatilho)
--  6. Função distribuicao_notas(livro) para o histograma
--  7. Top 4 favoritos do perfil (tabela perfil_favoritos)
--  8. RLS de tudo que é novo
--
-- Pode rodar mais de uma vez: a conversão das notas só acontece
-- enquanto o check antigo (1 a 5) ainda existir.
--
-- Por que "curtir o livro" é uma tabela separada e não uma coluna em
-- avaliacoes? Porque dá para curtir sem dar nota,
-- e avaliacoes.nota continua obrigatória — a média não muda de lógica.
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1. MEIA ESTRELA
-- media_estrelas continua na escala de 0 a 5 (só divide por 2).
-- ---------------------------------------------------------------------
create or replace function public.recalcular_media_livro()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_livro_id bigint := coalesce(new.livro_id, old.livro_id);
begin
  update public.livros l
     set media_estrelas   = coalesce(s.media, 0),
         total_avaliacoes = coalesce(s.total, 0)
    from (
      select round((avg(nota) / 2.0)::numeric, 1) as media,
             count(*)::int                         as total
        from public.avaliacoes
       where livro_id = v_livro_id
    ) s
   where l.id = v_livro_id;

  return null;
end;
$$;

do $$
begin
  if exists (
    select 1 from pg_constraint
     where conrelid = 'public.avaliacoes'::regclass
       and conname  = 'avaliacoes_nota_check'
  ) then
    alter table public.avaliacoes drop constraint avaliacoes_nota_check;
    update public.avaliacoes set nota = nota * 2;
  end if;
end;
$$;

alter table public.avaliacoes drop constraint if exists avaliacoes_nota_meia_estrela;
alter table public.avaliacoes
  add constraint avaliacoes_nota_meia_estrela check (nota between 1 and 10);

comment on column public.avaliacoes.nota is 'De 1 a 10: cada unidade é meia estrela (7 = 3,5★).';


-- ---------------------------------------------------------------------
-- 2. DIÁRIO DE LEITURA (cada leitura registrada)
-- Uma pessoa pode registrar o mesmo livro várias vezes (releituras).
-- ---------------------------------------------------------------------
create table if not exists public.leituras (
  id          uuid primary key default gen_random_uuid(),
  livro_id    bigint not null references public.livros (id) on delete cascade,
  usuario_id  uuid   not null references public.perfis (id) on delete cascade,
  lido_em     date,
  releitura   boolean  not null default false,
  nota        smallint check (nota between 1 and 10),
  curtiu      boolean  not null default false,
  resenha_id  uuid references public.resenhas (id) on delete set null,
  created_at  timestamptz not null default now()
);

comment on table  public.leituras         is 'Diário de leitura: cada vez que a pessoa leu um livro.';
comment on column public.leituras.lido_em is 'Pode ficar vazio (só marcou "Li").';
comment on column public.leituras.nota    is 'Nota daquela leitura (1 a 10 = meia estrela).';

create index if not exists idx_leituras_usuario on public.leituras (usuario_id, lido_em desc nulls last, created_at desc);
create index if not exists idx_leituras_livro   on public.leituras (livro_id);


-- ---------------------------------------------------------------------
-- 3. CURTIR O LIVRO (coração)
-- ---------------------------------------------------------------------
create table if not exists public.curtidas_livro (
  livro_id    bigint not null references public.livros (id) on delete cascade,
  usuario_id  uuid   not null references public.perfis (id) on delete cascade,
  created_at  timestamptz not null default now(),
  primary key (livro_id, usuario_id)
);

create index if not exists idx_curtidas_livro_usuario on public.curtidas_livro (usuario_id);


-- ---------------------------------------------------------------------
-- 4. RESENHAS: spoiler e contador de curtidas
-- ---------------------------------------------------------------------
alter table public.resenhas add column if not exists contem_spoiler boolean not null default false;
alter table public.resenhas add column if not exists total_curtidas integer not null default 0;

create index if not exists idx_resenhas_populares on public.resenhas (livro_id, total_curtidas desc);


-- ---------------------------------------------------------------------
-- 5. CURTIDAS EM RESENHAS
-- O gatilho mantém resenhas.total_curtidas. Ninguém consegue mudar o
-- contador "na mão": o gatilho de proteção só deixa quando a mudança
-- vem de dentro de outro gatilho (pg_trigger_depth() > 1).
-- ---------------------------------------------------------------------
create table if not exists public.curtidas_resenha (
  resenha_id  uuid not null references public.resenhas (id) on delete cascade,
  usuario_id  uuid not null references public.perfis (id) on delete cascade,
  created_at  timestamptz not null default now(),
  unique (resenha_id, usuario_id)
);

create index if not exists idx_curtidas_resenha_usuario on public.curtidas_resenha (usuario_id);

create or replace function public.contar_curtidas_resenha()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_resenha_id uuid := coalesce(new.resenha_id, old.resenha_id);
begin
  update public.resenhas r
     set total_curtidas = (select count(*) from public.curtidas_resenha c where c.resenha_id = v_resenha_id)
   where r.id = v_resenha_id;
  return null;
end;
$$;

drop trigger if exists apos_mudar_curtida_resenha on public.curtidas_resenha;
create trigger apos_mudar_curtida_resenha
  after insert or delete on public.curtidas_resenha
  for each row execute function public.contar_curtidas_resenha();

create or replace function public.proteger_contador_resenha()
returns trigger
language plpgsql
as $$
begin
  if pg_trigger_depth() <= 1 then
    new.total_curtidas := old.total_curtidas;
  end if;
  return new;
end;
$$;

drop trigger if exists antes_atualizar_contador_resenha on public.resenhas;
create trigger antes_atualizar_contador_resenha
  before update on public.resenhas
  for each row execute function public.proteger_contador_resenha();


-- ---------------------------------------------------------------------
-- 6. DISTRIBUIÇÃO DAS NOTAS (histograma de 10 barras)
-- ---------------------------------------------------------------------
create or replace function public.distribuicao_notas(p_livro_id bigint)
returns table (nota smallint, total integer)
language sql
stable
set search_path = public
as $$
  select n::smallint as nota,
         count(a.id)::int as total
    from generate_series(1, 10) as n
    left join public.avaliacoes a
           on a.nota = n and a.livro_id = p_livro_id
   group by n
   order by n;
$$;

grant execute on function public.distribuicao_notas(bigint) to anon, authenticated;


-- ---------------------------------------------------------------------
-- 7. TOP 4 FAVORITOS DO PERFIL
-- (diferente da lista "Quero Ler", que continua na tabela favoritos)
-- ---------------------------------------------------------------------
create table if not exists public.perfil_favoritos (
  usuario_id  uuid     not null references public.perfis (id) on delete cascade,
  livro_id    bigint   not null references public.livros (id) on delete cascade,
  posicao     smallint not null check (posicao between 1 and 4),
  created_at  timestamptz not null default now(),
  unique (usuario_id, posicao),
  unique (usuario_id, livro_id)
);


-- ---------------------------------------------------------------------
-- 8. RLS — leitura pública; escrita só da própria pessoa (ativa);
--    equipe pode apagar para moderar.
-- ---------------------------------------------------------------------
alter table public.leituras          enable row level security;
alter table public.curtidas_livro    enable row level security;
alter table public.curtidas_resenha  enable row level security;
alter table public.perfil_favoritos  enable row level security;

-- LEITURAS
drop policy if exists "leituras: todos podem ver" on public.leituras;
create policy "leituras: todos podem ver"
  on public.leituras for select to anon, authenticated using (true);

drop policy if exists "leituras: criar a propria" on public.leituras;
create policy "leituras: criar a propria"
  on public.leituras for insert to authenticated
  with check (usuario_id = auth.uid() and public.usuario_ativo());

drop policy if exists "leituras: editar a propria" on public.leituras;
create policy "leituras: editar a propria"
  on public.leituras for update to authenticated
  using (usuario_id = auth.uid() and public.usuario_ativo())
  with check (usuario_id = auth.uid());

drop policy if exists "leituras: apagar a propria ou moderar" on public.leituras;
create policy "leituras: apagar a propria ou moderar"
  on public.leituras for delete to authenticated
  using (usuario_id = auth.uid() or public.eh_equipe());

-- CURTIDAS DO LIVRO
drop policy if exists "curtidas_livro: todos podem ver" on public.curtidas_livro;
create policy "curtidas_livro: todos podem ver"
  on public.curtidas_livro for select to anon, authenticated using (true);

drop policy if exists "curtidas_livro: curtir" on public.curtidas_livro;
create policy "curtidas_livro: curtir"
  on public.curtidas_livro for insert to authenticated
  with check (usuario_id = auth.uid() and public.usuario_ativo());

drop policy if exists "curtidas_livro: descurtir ou moderar" on public.curtidas_livro;
create policy "curtidas_livro: descurtir ou moderar"
  on public.curtidas_livro for delete to authenticated
  using (usuario_id = auth.uid() or public.eh_equipe());

-- CURTIDAS EM RESENHAS
drop policy if exists "curtidas_resenha: todos podem ver" on public.curtidas_resenha;
create policy "curtidas_resenha: todos podem ver"
  on public.curtidas_resenha for select to anon, authenticated using (true);

drop policy if exists "curtidas_resenha: curtir" on public.curtidas_resenha;
create policy "curtidas_resenha: curtir"
  on public.curtidas_resenha for insert to authenticated
  with check (usuario_id = auth.uid() and public.usuario_ativo());

drop policy if exists "curtidas_resenha: descurtir ou moderar" on public.curtidas_resenha;
create policy "curtidas_resenha: descurtir ou moderar"
  on public.curtidas_resenha for delete to authenticated
  using (usuario_id = auth.uid() or public.eh_equipe());

-- TOP 4
drop policy if exists "perfil_favoritos: todos podem ver" on public.perfil_favoritos;
create policy "perfil_favoritos: todos podem ver"
  on public.perfil_favoritos for select to anon, authenticated using (true);

drop policy if exists "perfil_favoritos: escolher os proprios" on public.perfil_favoritos;
create policy "perfil_favoritos: escolher os proprios"
  on public.perfil_favoritos for insert to authenticated
  with check (usuario_id = auth.uid() and public.usuario_ativo());

drop policy if exists "perfil_favoritos: trocar os proprios" on public.perfil_favoritos;
create policy "perfil_favoritos: trocar os proprios"
  on public.perfil_favoritos for update to authenticated
  using (usuario_id = auth.uid() and public.usuario_ativo())
  with check (usuario_id = auth.uid());

drop policy if exists "perfil_favoritos: remover os proprios ou moderar" on public.perfil_favoritos;
create policy "perfil_favoritos: remover os proprios ou moderar"
  on public.perfil_favoritos for delete to authenticated
  using (usuario_id = auth.uid() or public.eh_equipe());


-- >>>>>>>>>>>>>>>>>>>> migrations/08_leitor.sql <<<<<<<<<<<<<<<<<<<<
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


-- >>>>>>>>>>>>>>>>>>>> migrations/09_arquivos_pessoais.sql <<<<<<<<<<<<<<<<<<<<
-- =====================================================================
-- 09 · ARQUIVOS PESSOAIS (PDF/EPUB de cada leitor)
-- ---------------------------------------------------------------------
-- O leitor envia o PDF ou EPUB que ele tem de um livro do acervo. O
-- navegador converte o arquivo para o mesmo formato de texto do leitor
-- (JSON com capítulos e blocos) e guarda em pessoais/<usuario>/<livro>.json.
-- O bucket é PRIVADO: cada pessoa só lê, grava e apaga a própria pasta.
-- =====================================================================
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('pessoais', 'pessoais', false, 26214400, array['application/json'])
on conflict (id) do update set public = false, file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "pessoais: ler a própria pasta" on storage.objects;
drop policy if exists "pessoais: enviar na própria pasta" on storage.objects;
drop policy if exists "pessoais: trocar na própria pasta" on storage.objects;
drop policy if exists "pessoais: apagar da própria pasta" on storage.objects;

create policy "pessoais: ler a própria pasta" on storage.objects for select to authenticated
  using (bucket_id = 'pessoais' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "pessoais: enviar na própria pasta" on storage.objects for insert to authenticated
  with check (bucket_id = 'pessoais' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "pessoais: trocar na própria pasta" on storage.objects for update to authenticated
  using (bucket_id = 'pessoais' and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id = 'pessoais' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "pessoais: apagar da própria pasta" on storage.objects for delete to authenticated
  using (bucket_id = 'pessoais' and (storage.foldername(name))[1] = auth.uid()::text);


-- >>>>>>>>>>>>>>>>>>>> migrations/10_colecoes_e_meus_livros.sql <<<<<<<<<<<<<<<<<<<<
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


-- >>>>>>>>>>>>>>>>>>>> migrations/11_autor_opcional_na_estante.sql <<<<<<<<<<<<<<<<<<<<
-- =====================================================================
-- ENTRELINHAS · 11 · AUTOR OPCIONAL NOS LIVROS DA "MINHA ESTANTE"
-- ---------------------------------------------------------------------
-- Quem cadastra um livro particular só precisa dar o título. Os livros
-- do acervo (dono_id nulo) continuam exigindo autor.
-- =====================================================================
alter table public.livros alter column autor drop not null;

alter table public.livros drop constraint if exists livros_autor_no_acervo;
alter table public.livros
  add constraint livros_autor_no_acervo
  check (dono_id is not null or nullif(btrim(autor), '') is not null);


-- >>>>>>>>>>>>>>>>>>>> migrations/12_volumes_das_series.sql <<<<<<<<<<<<<<<<<<<<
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


-- >>>>>>>>>>>>>>>>>>>> migrations/13_limite_arquivos_pessoais.sql <<<<<<<<<<<<<<<<<<<<
-- =====================================================================
-- ENTRELINHAS · 13 · LIMITE DOS ARQUIVOS ENVIADOS
-- ---------------------------------------------------------------------
-- Cada conta guarda até 100 arquivos e 50 MB no bucket "pessoais" (um
-- livro convertido ocupa perto de 0,3 MB). Sem limite, uma conta sozinha
-- encheria o espaço de todo mundo.
-- Quem chegou ao limite continua lendo, trocando por um menor e apagando.
-- Pode rodar mais de uma vez.
-- =====================================================================
create or replace function public.cabe_arquivo_pessoal(p_nome text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  -- conta os OUTROS arquivos da própria pessoa: trocar um arquivo não soma dois
  select count(*) < 100
     and coalesce(sum((o.metadata ->> 'size')::bigint), 0) < 50 * 1024 * 1024
    from storage.objects o
   where o.bucket_id = 'pessoais'
     and o.name like (select auth.uid())::text || '/%'
     and o.name <> p_nome;
$$;

revoke execute on function public.cabe_arquivo_pessoal(text) from public, anon;
grant execute on function public.cabe_arquivo_pessoal(text) to authenticated, service_role;

drop policy if exists "pessoais: enviar na própria pasta" on storage.objects;
create policy "pessoais: enviar na própria pasta" on storage.objects for insert to authenticated
  with check (
    bucket_id = 'pessoais'
    and (storage.foldername(name))[1] = auth.uid()::text
    and public.cabe_arquivo_pessoal(name)
  );

drop policy if exists "pessoais: trocar na própria pasta" on storage.objects;
create policy "pessoais: trocar na própria pasta" on storage.objects for update to authenticated
  using (bucket_id = 'pessoais' and (storage.foldername(name))[1] = auth.uid()::text)
  with check (
    bucket_id = 'pessoais'
    and (storage.foldername(name))[1] = auth.uid()::text
    and public.cabe_arquivo_pessoal(name)
  );


-- >>>>>>>>>>>>>>>>>>>> migrations/14_paginas_originais.sql <<<<<<<<<<<<<<<<<<<<
-- =====================================================================
-- ENTRELINHAS · 14 · PÁGINAS ORIGINAIS DOS ARQUIVOS ENVIADOS
-- ---------------------------------------------------------------------
-- O bucket "pessoais" passa a guardar também o PDF (<usuario>/<livro>.pdf),
-- para o leitor mostrar mangá, HQ e livro com as páginas como elas são.
-- Continua PRIVADO, com as mesmas regras da migration 09.
-- Limites: 50 MB por arquivo; por conta, 200 arquivos (cada PDF usa dois:
-- as páginas e o texto) e 100 MB.
-- Rode depois da 13. Pode rodar mais de uma vez.
-- =====================================================================
update storage.buckets
   set file_size_limit = 52428800,
       allowed_mime_types = array['application/json', 'application/pdf']
 where id = 'pessoais';

create or replace function public.cabe_arquivo_pessoal(p_nome text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  -- conta os OUTROS arquivos da própria pessoa: trocar um arquivo não soma dois
  select count(*) < 200
     and coalesce(sum((o.metadata ->> 'size')::bigint), 0) < 100 * 1024 * 1024
    from storage.objects o
   where o.bucket_id = 'pessoais'
     and o.name like (select auth.uid())::text || '/%'
     and o.name <> p_nome;
$$;

revoke execute on function public.cabe_arquivo_pessoal(text) from public, anon;
grant execute on function public.cabe_arquivo_pessoal(text) to authenticated, service_role;


-- >>>>>>>>>>>>>>>>>>>> migrations/15_foto_e_fundo_do_perfil.sql <<<<<<<<<<<<<<<<<<<<
-- =====================================================================
-- ENTRELINHAS · 15 · FOTO E FUNDO DO PERFIL
-- ---------------------------------------------------------------------
-- Cada pessoa pode ter uma foto e um fundo no perfil. O fundo é um dos
-- desenhos prontos do site ou uma imagem enviada por ela.
--   * As imagens ficam no bucket "perfis" (público: aparecem no site).
--   * Cada conta só envia e apaga na própria pasta, até 8 arquivos.
--   * Quem está logado pode denunciar; a equipe vê e remove a imagem.
-- Rode depois da 14. Pode rodar mais de uma vez.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. COLUNAS DO PERFIL (guardam só o caminho dentro do bucket)
-- ---------------------------------------------------------------------
alter table public.perfis
  add column if not exists foto         varchar(120),
  add column if not exists fundo        varchar(20) not null default 'estante',
  add column if not exists fundo_imagem varchar(120),
  add column if not exists fundo_quadro varchar(120),
  add column if not exists fundo_altura smallint not null default 50;

comment on column public.perfis.fundo        is 'Desenho pronto (estante, reticula...) ou "imagem", que usa fundo_imagem.';
comment on column public.perfis.fundo_quadro is 'Primeiro quadro do GIF, mostrado quando a pessoa pausa o movimento.';

-- O caminho precisa ser da pasta da própria conta
alter table public.perfis drop constraint if exists perfis_imagens_validas;
alter table public.perfis add constraint perfis_imagens_validas check (
      (foto is null         or foto         ~ ('^' || id::text || '/foto-[a-z0-9]{1,30}\.jpg$'))
  and (fundo_imagem is null or fundo_imagem ~ ('^' || id::text || '/fundo-[a-z0-9]{1,30}\.(jpg|gif)$'))
  and (fundo_quadro is null or fundo_quadro ~ ('^' || id::text || '/quadro-[a-z0-9]{1,30}\.jpg$'))
  and fundo in ('estante', 'reticula', 'marcador', 'cidade', 'quadros', 'caderno', 'simbolo', 'tinta', 'imagem')
  and (fundo <> 'imagem' or fundo_imagem is not null)
  and fundo_altura between 0 and 100
);

-- ---------------------------------------------------------------------
-- 2. DADOS PÚBLICOS DO PERFIL: agora também a foto e o fundo
-- ---------------------------------------------------------------------
drop function if exists public.perfis_publicos(uuid[]);
create function public.perfis_publicos(ids uuid[])
returns table (
  id uuid, nome varchar, avatar_avela varchar, cargo varchar,
  foto varchar, fundo varchar, fundo_imagem varchar, fundo_quadro varchar, fundo_altura smallint,
  desde smallint
)
language sql
stable
security definer
set search_path = public
as $$
  -- conta desativada volta para a inicial e o fundo padrão
  select p.id, p.nome, p.avatar_avela, p.cargo,
         case when p.ativo then p.foto end,
         case when p.ativo then p.fundo else 'estante' end,
         case when p.ativo then p.fundo_imagem end,
         case when p.ativo then p.fundo_quadro end,
         p.fundo_altura,
         extract(year from p.created_at)::smallint
    from public.perfis p
   where p.id = any(ids);
$$;

grant execute on function public.perfis_publicos(uuid[]) to anon, authenticated, service_role;

-- ---------------------------------------------------------------------
-- 3. BUCKET "perfis"
-- ---------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('perfis', 'perfis', true, 4194304, array['image/jpeg', 'image/gif'])
on conflict (id) do update
  set public             = excluded.public,
      file_size_limit    = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- Conta os arquivos sem esbarrar na própria regra de acesso
create or replace function public.cabe_imagem_perfil()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select count(*) < 8
    from storage.objects o
   where o.bucket_id = 'perfis'
     and o.name like (select auth.uid())::text || '/%';
$$;

revoke execute on function public.cabe_imagem_perfil() from public, anon;
grant execute on function public.cabe_imagem_perfil() to authenticated, service_role;

drop policy if exists "perfis: ver a própria pasta ou equipe" on storage.objects;
create policy "perfis: ver a própria pasta ou equipe"
  on storage.objects for select
  to authenticated
  using (bucket_id = 'perfis' and ((storage.foldername(name))[1] = auth.uid()::text or public.eh_equipe()));

drop policy if exists "perfis: enviar na própria pasta" on storage.objects;
create policy "perfis: enviar na própria pasta"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'perfis'
    and (storage.foldername(name))[1] = auth.uid()::text
    and public.usuario_ativo()
    and public.cabe_imagem_perfil()
  );

drop policy if exists "perfis: apagar da própria pasta ou equipe" on storage.objects;
create policy "perfis: apagar da própria pasta ou equipe"
  on storage.objects for delete
  to authenticated
  using (bucket_id = 'perfis' and ((storage.foldername(name))[1] = auth.uid()::text or public.eh_equipe()));

-- ---------------------------------------------------------------------
-- 4. DENÚNCIAS
-- ---------------------------------------------------------------------
create table if not exists public.denuncias_perfil (
  id            bigint generated always as identity primary key,
  denunciado_id uuid not null references public.perfis (id) on delete cascade,
  autor_id      uuid not null default auth.uid() references public.perfis (id) on delete cascade,
  alvo          varchar(10) not null check (alvo in ('foto', 'fundo')),
  motivo        varchar(300) not null default '',
  created_at    timestamptz not null default now(),
  unique (denunciado_id, autor_id, alvo),
  check (denunciado_id <> autor_id)
);

create index if not exists idx_denuncias_perfil_autor on public.denuncias_perfil (autor_id);

alter table public.denuncias_perfil enable row level security;
revoke all on public.denuncias_perfil from anon, authenticated;
grant select, insert, delete on public.denuncias_perfil to authenticated;
grant all on public.denuncias_perfil to service_role;

drop policy if exists "denuncias: quem está logado envia" on public.denuncias_perfil;
create policy "denuncias: quem está logado envia"
  on public.denuncias_perfil for insert
  to authenticated
  with check (autor_id = auth.uid() and public.usuario_ativo());

drop policy if exists "denuncias: equipe vê" on public.denuncias_perfil;
create policy "denuncias: equipe vê"
  on public.denuncias_perfil for select
  to authenticated
  using (public.eh_equipe());

drop policy if exists "denuncias: equipe encerra" on public.denuncias_perfil;
create policy "denuncias: equipe encerra"
  on public.denuncias_perfil for delete
  to authenticated
  using (public.eh_equipe());

-- A equipe remove a imagem denunciada. Devolve os arquivos a apagar.
create or replace function public.remover_imagem_perfil(p_usuario uuid, p_alvo text)
returns text[]
language plpgsql
security definer
set search_path = public
as $$
declare
  arquivos text[];
begin
  if not public.eh_equipe() then
    raise exception 'Só a equipe pode remover imagens de perfil.' using errcode = '42501';
  end if;

  if p_alvo = 'foto' then
    select array_remove(array[foto::text], null) into arquivos from perfis where id = p_usuario;
    update perfis set foto = null where id = p_usuario;
  elsif p_alvo = 'fundo' then
    select array_remove(array[fundo_imagem::text, fundo_quadro::text], null) into arquivos from perfis where id = p_usuario;
    update perfis
       set fundo = 'estante', fundo_imagem = null, fundo_quadro = null, fundo_altura = 50
     where id = p_usuario;
  else
    raise exception 'Escolha foto ou fundo.' using errcode = '22023';
  end if;

  delete from denuncias_perfil where denunciado_id = p_usuario and alvo = p_alvo;
  return coalesce(arquivos, '{}');
end;
$$;

revoke execute on function public.remover_imagem_perfil(uuid, text) from public, anon;
grant execute on function public.remover_imagem_perfil(uuid, text) to authenticated, service_role;


-- =====================================================================
-- ENTRELINHAS · 16 · ARQUIVO, PROGRESSO E GRIFOS POR VOLUME
-- ---------------------------------------------------------------------
-- Numa série, a pessoa envia o arquivo de um volume por vez
-- (<usuario>/<livro>-v<numero>.json). O ponto da leitura e os grifos
-- passam a ser de cada volume. Volume 0 = obra única (nada muda nela).
-- Rode depois da 15. Pode rodar mais de uma vez.
-- =====================================================================
alter table public.progresso_leitura add column if not exists volume smallint not null default 0;
alter table public.grifos            add column if not exists volume smallint not null default 0;

alter table public.progresso_leitura drop constraint if exists progresso_volume_valido;
alter table public.progresso_leitura add constraint progresso_volume_valido check (volume between 0 and 999);
alter table public.grifos drop constraint if exists grifos_volume_valido;
alter table public.grifos add constraint grifos_volume_valido check (volume between 0 and 999);

alter table public.progresso_leitura drop constraint if exists progresso_leitura_pkey;
alter table public.progresso_leitura add constraint progresso_leitura_pkey primary key (usuario_id, livro_id, volume);

comment on column public.progresso_leitura.volume is 'Volume da série. 0 = obra única.';
comment on column public.grifos.volume is 'Volume da série. 0 = obra única.';


-- =====================================================================
-- ENTRELINHAS · 17 · CLAREAR OU ESCURECER O FUNDO DO PERFIL
-- ---------------------------------------------------------------------
-- fundo_luz vai de -80 (bem escuro) a 80 (bem claro); 0 é o original.
-- Rode depois da 16. Pode rodar mais de uma vez.
-- =====================================================================
alter table public.perfis
  add column if not exists fundo_luz smallint not null default 0;

alter table public.perfis drop constraint if exists perfis_fundo_luz_valida;
alter table public.perfis add constraint perfis_fundo_luz_valida check (fundo_luz between -80 and 80);

comment on column public.perfis.fundo_luz is 'Véu sobre o fundo: negativo escurece, positivo clareia, 0 é o original.';

drop function if exists public.perfis_publicos(uuid[]);
create function public.perfis_publicos(ids uuid[])
returns table (
  id uuid, nome varchar, avatar_avela varchar, cargo varchar,
  foto varchar, fundo varchar, fundo_imagem varchar, fundo_quadro varchar, fundo_altura smallint, fundo_luz smallint,
  desde smallint
)
language sql
stable
security definer
set search_path = public
as $$
  -- conta desativada volta para a inicial e o fundo padrão
  select p.id, p.nome, p.avatar_avela, p.cargo,
         case when p.ativo then p.foto end,
         case when p.ativo then p.fundo else 'estante' end,
         case when p.ativo then p.fundo_imagem end,
         case when p.ativo then p.fundo_quadro end,
         p.fundo_altura,
         case when p.ativo then p.fundo_luz else 0::smallint end,
         extract(year from p.created_at)::smallint
    from public.perfis p
   where p.id = any(ids);
$$;

grant execute on function public.perfis_publicos(uuid[]) to anon, authenticated, service_role;


-- =====================================================================
-- ENTRELINHAS · 18 · PÁGINAS DAS HQs EM DOMÍNIO PÚBLICO
-- ---------------------------------------------------------------------
-- Bucket público "paginas": uma imagem por página, em <pasta>/001.webp.
-- Só obras em domínio público. Todos leem; só a equipe envia.
-- O JSON da obra (bucket "textos") diz a pasta e o tamanho das páginas.
-- Rode depois da 17. Pode rodar mais de uma vez.
-- =====================================================================
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('paginas', 'paginas', true, 3145728, array['image/webp']) -- 3 MB por página
on conflict (id) do update
  set public = true, file_size_limit = 3145728, allowed_mime_types = array['image/webp'];

drop policy if exists "paginas: equipe envia" on storage.objects;
create policy "paginas: equipe envia"
  on storage.objects for insert to authenticated
  with check (bucket_id = 'paginas' and public.eh_equipe());

drop policy if exists "paginas: equipe atualiza" on storage.objects;
create policy "paginas: equipe atualiza"
  on storage.objects for update to authenticated
  using (bucket_id = 'paginas' and public.eh_equipe());

drop policy if exists "paginas: equipe apaga" on storage.objects;
create policy "paginas: equipe apaga"
  on storage.objects for delete to authenticated
  using (bucket_id = 'paginas' and public.eh_equipe());

comment on column public.livros.arquivo_texto is
  'Arquivo JSON no bucket "textos": o texto completo ou, nas HQs, a lista de páginas do bucket "paginas" (só obras em domínio público).';
