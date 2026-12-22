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
