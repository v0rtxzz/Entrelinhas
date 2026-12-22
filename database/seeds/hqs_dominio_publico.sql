-- =====================================================================
-- ENTRELINHAS · HQs EM DOMÍNIO PÚBLICO, COMPLETAS PARA LER NO SITE
-- ---------------------------------------------------------------------
-- No Brasil a obra fica livre 70 anos depois da morte de quem a fez,
-- contados de 1º de janeiro do ano seguinte:
--   Juca e Chico    Wilhelm Busch (1908) e Olavo Bilac, tradutor (1918)
--                   edição de 1911, exemplar da Biblioteca Nacional
--   Nhô-Quim        Angelo Agostini (1910) e Cândido de Faria (1911)
--   Zé Caipora      Angelo Agostini (1910)
--                   páginas da edição do Senado Federal (2013), sem os
--                   textos de apresentação, notas e glossário dela
--   Little Nemo     Winsor McCay (1934), páginas de 1905 e 1906 em inglês,
--                   do Wikimedia Commons
-- As páginas ficam no bucket "paginas" (migration 18). Antes de rodar,
-- envie as imagens (scripts/textos/README.md).
-- Pode rodar mais de uma vez.
-- =====================================================================
insert into livros (codigo_acervo, titulo, autor, ano_publicacao, genero, tematica, classificacao_etaria, capa_url, sinopse, arquivo_texto)
select * from (values
  ('DP-HQ-0001', 'Juca e Chico', 'Wilhelm Busch', 1865, 'HQ', 'Humor', '10', 'https://mcdoyisgxkwymzfoeoru.supabase.co/storage/v1/object/public/paginas/capas/juca-e-chico.webp', 'Dois meninos aprontam sete travessuras contra a vizinhança, cada uma pior que a outra, até a conta chegar. Um dos avós dos quadrinhos, com os versos em português de Olavo Bilac e a grafia da edição de 1911.', 'hq-juca-e-chico.json'),
  ('DP-HQ-0002', 'As Aventuras de Nhô-Quim', 'Angelo Agostini', 1869, 'HQ', 'Humor', '12', 'https://mcdoyisgxkwymzfoeoru.supabase.co/storage/v1/object/public/paginas/capas/nho-quim.webp', 'Um rapaz rico do interior é mandado à Corte para esquecer a namorada pobre e tropeça em tudo o que a cidade tem. É considerada a primeira história em quadrinhos brasileira. Retrata o Rio de 1869, com a escravidão e os preconceitos da época.', 'hq-nho-quim.json'),
  ('DP-HQ-0003', 'As Aventuras de Zé Caipora', 'Angelo Agostini', 1883, 'HQ', 'Aventura', '12', 'https://mcdoyisgxkwymzfoeoru.supabase.co/storage/v1/object/public/paginas/capas/ze-caipora.webp', 'Azarado no amor e na cidade, Zé foge para o mato e encontra onças, rios e a valente Inaiá. Uma das primeiras HQs de aventura do mundo, em 75 capítulos. Traz a visão do século XIX sobre indígenas e negros.', 'hq-ze-caipora.json')
) as nova(codigo_acervo, titulo, autor, ano_publicacao, genero, tematica, classificacao_etaria, capa_url, sinopse, arquivo_texto)
on conflict (codigo_acervo) do update set
  capa_url = excluded.capa_url, sinopse = excluded.sinopse, arquivo_texto = excluded.arquivo_texto;

-- Little Nemo já tinha ficha: ganha a leitura e a sinopse que avisa o idioma
update livros set
  arquivo_texto = 'hq-little-nemo.json',
  sinopse = 'Toda noite o pequeno Nemo é chamado ao Reino dos Sonhos, onde camas andam e cogumelos desabam. Sempre acorda antes de chegar à princesa. No site estão 59 páginas de 1905 e 1906, em inglês, como saíram no jornal.'
where codigo_acervo = 'OL-H-C2128600' and dono_id is null;
