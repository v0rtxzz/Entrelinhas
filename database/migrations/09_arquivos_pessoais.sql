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
