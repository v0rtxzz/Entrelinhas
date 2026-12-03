-- =====================================================================
-- 07 — AVALIAÇÃO ESTILO LETTERBOXD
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
-- avaliacoes? Porque dá para curtir sem dar nota (como no Letterboxd),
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
-- 2. DIÁRIO DE LEITURA ("log" do Letterboxd)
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
