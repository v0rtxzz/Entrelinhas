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
