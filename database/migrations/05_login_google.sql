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
