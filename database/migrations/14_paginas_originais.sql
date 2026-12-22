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
