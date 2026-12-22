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
