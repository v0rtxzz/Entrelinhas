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
