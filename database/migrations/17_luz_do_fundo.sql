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
