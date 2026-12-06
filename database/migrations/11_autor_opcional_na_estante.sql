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
