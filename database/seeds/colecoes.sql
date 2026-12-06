-- =====================================================================
-- SEED · COLEÇÕES OFICIAIS (43 listas; os livros entram pelo codigo_acervo)
-- Requer a migration 10 e os seeds de livros. Idempotente.
-- Os livros são ligados pelo codigo_acervo, então funciona em qualquer banco.
-- =====================================================================

-- 🎓 FUVEST 2027 (9 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('fuvest-2027', 'FUVEST 2027', 'As 9 leituras obrigatórias da FUVEST 2027 — pela primeira vez, só de autoras de língua portuguesa (Brasil, Portugal, Moçambique e Angola). Todas podem cair na 1ª e na 2ª fase.', 'vestibular', '🎓', 0, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'fuvest-2027');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('ENT-0013', 0, null),
  ('ENT-0014', 1, null),
  ('ENT-0015', 2, null),
  ('ENT-0016', 3, null),
  ('ENT-0017', 4, null),
  ('ENT-0018', 5, null),
  ('ENT-0019', 6, null),
  ('ENT-0020', 7, null),
  ('ENT-0021', 8, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'fuvest-2027') c;

-- 📝 ENEM: os clássicos que mais caem (31 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('enem-classicos', 'ENEM: os clássicos que mais caem', 'O ENEM não tem lista oficial, mas estes autores e obras aparecem ano após ano nas questões de literatura. Organizados por escola literária, do Quinhentismo ao Modernismo.', 'vestibular', '📝', 1, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'enem-classicos');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0084', 0, 'Quinhentismo e Arcadismo'),
  ('DP-0086', 1, 'Quinhentismo e Arcadismo'),
  ('DP-0085', 2, 'Quinhentismo e Arcadismo'),
  ('DP-0041', 3, 'Romantismo'),
  ('ENT-0004', 4, 'Romantismo'),
  ('DP-0017', 5, 'Romantismo'),
  ('DP-0018', 6, 'Romantismo'),
  ('DP-0037', 7, 'Romantismo'),
  ('DP-0038', 8, 'Romantismo'),
  ('DP-0047', 9, 'Romantismo'),
  ('DP-0050', 10, 'Romantismo'),
  ('DP-0046', 11, 'Romantismo'),
  ('ENT-0009', 12, 'Realismo e Naturalismo'),
  ('ENT-0001', 13, 'Realismo e Naturalismo'),
  ('ENT-0003', 14, 'Realismo e Naturalismo'),
  ('DP-0001', 15, 'Realismo e Naturalismo'),
  ('DP-0010', 16, 'Realismo e Naturalismo'),
  ('ENT-0002', 17, 'Realismo e Naturalismo'),
  ('DP-0030', 18, 'Realismo e Naturalismo'),
  ('DP-0043', 19, 'Realismo e Naturalismo'),
  ('DP-0054', 20, 'Parnasianismo e Simbolismo'),
  ('DP-0055', 21, 'Parnasianismo e Simbolismo'),
  ('DP-0044', 22, 'Pré-Modernismo'),
  ('ENT-0010', 23, 'Pré-Modernismo'),
  ('DP-0057', 24, 'Pré-Modernismo'),
  ('DP-0061', 25, 'Pré-Modernismo'),
  ('DP-0063', 26, 'Pré-Modernismo'),
  ('DP-0064', 27, 'Modernismo'),
  ('DP-0079', 28, 'Literatura portuguesa'),
  ('DP-0068', 29, 'Literatura portuguesa'),
  ('DP-0080', 30, 'Literatura portuguesa')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'enem-classicos') c;

-- 🇵🇹 Literatura portuguesa para o vestibular (13 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('vestibular-literatura-portuguesa', 'Literatura portuguesa para o vestibular', 'De Gil Vicente a Fernando Pessoa: as obras portuguesas que mais aparecem em provas, em ordem cronológica.', 'vestibular', '🇵🇹', 2, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'vestibular-literatura-portuguesa');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0079', 0, null),
  ('DP-0068', 1, null),
  ('DP-0077', 2, null),
  ('DP-0076', 3, null),
  ('DP-0078', 4, null),
  ('DP-0070', 5, null),
  ('DP-0069', 6, null),
  ('DP-0071', 7, null),
  ('DP-0072', 8, null),
  ('DP-0081', 9, null),
  ('DP-0083', 10, null),
  ('DP-0082', 11, null),
  ('DP-0080', 12, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'vestibular-literatura-portuguesa') c;

-- ⚡ Revisão rápida: clássicos em menos de 2 horas (20 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('revisao-rapida-vestibular', 'Revisão rápida: clássicos em menos de 2 horas', 'Obras cobradas em vestibulares que dá para ler numa tarde. Ideal para a reta final.', 'vestibular', '⚡', 3, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'revisao-rapida-vestibular');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0050', 0, null),
  ('DP-0011', 1, null),
  ('DP-0010', 2, null),
  ('DP-0013', 3, null),
  ('DP-0015', 4, null),
  ('DP-0016', 5, null),
  ('DP-0012', 6, null),
  ('DP-0079', 7, null),
  ('DP-0080', 8, null),
  ('DP-0055', 9, null),
  ('DP-0084', 10, null),
  ('DP-0086', 11, null),
  ('DP-0054', 12, null),
  ('ENT-0003', 13, null),
  ('DP-0063', 14, null),
  ('DP-0057', 15, null),
  ('DP-0046', 16, null),
  ('DP-0074', 17, null),
  ('DP-0053', 18, null),
  ('DP-0024', 19, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'revisao-rapida-vestibular') c;

-- 🧭 Quinhentismo, Barroco e Arcadismo (4 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('quinhentismo-e-arcadismo', 'Quinhentismo, Barroco e Arcadismo', 'Os primeiros textos sobre o Brasil e a poesia árcade: natureza idealizada, pastores e os épicos sobre o território.', 'escolas', '🧭', 4, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'quinhentismo-e-arcadismo');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0084', 0, 'Quinhentismo'),
  ('DP-0086', 1, 'Arcadismo'),
  ('DP-0087', 2, 'Arcadismo'),
  ('DP-0085', 3, 'Arcadismo')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'quinhentismo-e-arcadismo') c;

-- 🌹 Romantismo (28 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('romantismo', 'Romantismo', 'Sentimentalismo, nacionalismo, indianismo e o mal do século. A escola que inventou o romance brasileiro.', 'escolas', '🌹', 5, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'romantismo');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0052', 0, 'Poesia · 1ª geração (indianista)'),
  ('DP-0053', 1, 'Poesia · 1ª geração (indianista)'),
  ('DP-0047', 2, 'Poesia · 2ª geração (ultrarromântica)'),
  ('DP-0046', 3, 'Poesia · 2ª geração (ultrarromântica)'),
  ('DP-0048', 4, 'Poesia · 2ª geração (ultrarromântica)'),
  ('DP-0049', 5, 'Poesia · 3ª geração (condoreira)'),
  ('DP-0050', 6, 'Poesia · 3ª geração (condoreira)'),
  ('DP-0051', 7, 'Poesia · 3ª geração (condoreira)'),
  ('DP-0041', 8, 'Prosa'),
  ('DP-0042', 9, 'Prosa'),
  ('DP-0037', 10, 'Prosa'),
  ('DP-0024', 11, 'Prosa'),
  ('DP-0017', 12, 'Prosa'),
  ('DP-0025', 13, 'Prosa'),
  ('DP-0019', 14, 'Prosa'),
  ('DP-0020', 15, 'Prosa'),
  ('ENT-0004', 16, 'Prosa'),
  ('DP-0039', 17, 'Prosa'),
  ('DP-0040', 18, 'Prosa'),
  ('DP-0038', 19, 'Prosa'),
  ('DP-0018', 20, 'Prosa'),
  ('DP-0022', 21, 'Prosa'),
  ('DP-0021', 22, 'Prosa'),
  ('DP-0066', 23, 'Teatro'),
  ('DP-0065', 24, 'Teatro'),
  ('DP-0077', 25, 'Romantismo português'),
  ('DP-0076', 26, 'Romantismo português'),
  ('DP-0078', 27, 'Romantismo português')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'romantismo') c;

-- 🔍 Realismo (23 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('realismo', 'Realismo', 'A sociedade vista sem idealização: ironia, crítica à burguesia, ao casamento e à Igreja. Machado de Assis no Brasil, Eça de Queirós em Portugal.', 'escolas', '🔍', 6, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'realismo');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('ENT-0009', 0, 'Machado de Assis'),
  ('DP-0001', 1, 'Machado de Assis'),
  ('ENT-0001', 2, 'Machado de Assis'),
  ('DP-0002', 3, 'Machado de Assis'),
  ('DP-0003', 4, 'Machado de Assis'),
  ('ENT-0003', 5, 'Machado de Assis'),
  ('DP-0010', 6, 'Contos de Machado'),
  ('DP-0011', 7, 'Contos de Machado'),
  ('DP-0012', 8, 'Contos de Machado'),
  ('DP-0013', 9, 'Contos de Machado'),
  ('DP-0014', 10, 'Contos de Machado'),
  ('DP-0015', 11, 'Contos de Machado'),
  ('DP-0016', 12, 'Contos de Machado'),
  ('DP-0043', 13, 'Raul Pompeia'),
  ('DP-0070', 14, 'Eça de Queirós'),
  ('DP-0069', 15, 'Eça de Queirós'),
  ('DP-0074', 16, 'Eça de Queirós'),
  ('DP-0073', 17, 'Eça de Queirós'),
  ('DP-0071', 18, 'Eça de Queirós'),
  ('DP-0075', 19, 'Eça de Queirós'),
  ('DP-0072', 20, 'Eça de Queirós'),
  ('DP-0081', 21, 'Poesia realista portuguesa'),
  ('DP-0083', 22, 'Poesia realista portuguesa')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'realismo') c;

-- 🧪 Naturalismo (6 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('naturalismo', 'Naturalismo', 'O ser humano determinado pelo meio, pela raça e pelo instinto. Romances de tese, com cortiços, pensões e personagens levados ao limite.', 'escolas', '🧪', 7, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'naturalismo');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0030', 0, null),
  ('DP-0031', 1, null),
  ('ENT-0002', 2, null),
  ('DP-0060', 3, null),
  ('DP-0059', 4, null),
  ('DP-0058', 5, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'naturalismo') c;

-- ✒️ Parnasianismo e Simbolismo (4 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('parnasianismo-e-simbolismo', 'Parnasianismo e Simbolismo', 'A arte pela arte e a forma perfeita de um lado; a musicalidade, o mistério e o espiritual do outro.', 'escolas', '✒️', 8, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'parnasianismo-e-simbolismo');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0054', 0, 'Parnasianismo'),
  ('DP-0055', 1, 'Simbolismo'),
  ('DP-0056', 2, 'Simbolismo'),
  ('DP-0057', 3, 'Entre escolas')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'parnasianismo-e-simbolismo') c;

-- 🚂 Pré-Modernismo (12 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('pre-modernismo', 'Pré-Modernismo', 'O Brasil real da virada do século XX: sertão, subúrbio, racismo e a República vistos de perto.', 'escolas', '🚂', 9, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'pre-modernismo');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0032', 0, 'Lima Barreto'),
  ('DP-0034', 1, 'Lima Barreto'),
  ('ENT-0010', 2, 'Lima Barreto'),
  ('DP-0035', 3, 'Lima Barreto'),
  ('DP-0036', 4, 'Lima Barreto'),
  ('DP-0033', 5, 'Lima Barreto'),
  ('DP-0044', 6, 'Euclides da Cunha'),
  ('DP-0061', 7, 'Monteiro Lobato'),
  ('DP-0062', 8, 'Monteiro Lobato'),
  ('DP-0063', 9, 'Monteiro Lobato'),
  ('DP-0067', 10, 'João do Rio'),
  ('DP-0057', 11, 'Augusto dos Anjos')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'pre-modernismo') c;

-- 🎨 Modernismo e século XX (9 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('modernismo', 'Modernismo e século XX', 'Ruptura com a tradição, linguagem do cotidiano e novas formas de contar o Brasil e Portugal.', 'escolas', '🎨', 10, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'modernismo');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0064', 0, 'Brasil'),
  ('ENT-0016', 1, 'Brasil'),
  ('ENT-0017', 2, 'Brasil'),
  ('DP-0080', 3, 'Portugal'),
  ('DP-0082', 4, 'Portugal'),
  ('ENT-0018', 5, 'Portugal'),
  ('ENT-0019', 6, 'Literatura africana e contemporânea'),
  ('ENT-0020', 7, 'Literatura africana e contemporânea'),
  ('ENT-0021', 8, 'Literatura africana e contemporânea')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'modernismo') c;

-- 🎩 Machado de Assis completo (19 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('machado-de-assis', 'Machado de Assis completo', 'Toda a obra de Machado no acervo, da fase romântica à realista, mais os contos essenciais.', 'autores', '🎩', 11, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'machado-de-assis');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0007', 0, 'Fase romântica'),
  ('DP-0005', 1, 'Fase romântica'),
  ('DP-0004', 2, 'Fase romântica'),
  ('DP-0006', 3, 'Fase romântica'),
  ('ENT-0009', 4, 'Fase realista'),
  ('ENT-0003', 5, 'Fase realista'),
  ('DP-0001', 6, 'Fase realista'),
  ('ENT-0001', 7, 'Fase realista'),
  ('DP-0002', 8, 'Fase realista'),
  ('DP-0003', 9, 'Fase realista'),
  ('DP-0008', 10, 'Contos'),
  ('DP-0009', 11, 'Contos'),
  ('DP-0010', 12, 'Contos'),
  ('DP-0011', 13, 'Contos'),
  ('DP-0012', 14, 'Contos'),
  ('DP-0013', 15, 'Contos'),
  ('DP-0014', 16, 'Contos'),
  ('DP-0015', 17, 'Contos'),
  ('DP-0016', 18, 'Contos')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'machado-de-assis') c;

-- 🪶 José de Alencar: o Brasil em romances (14 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('jose-de-alencar', 'José de Alencar: o Brasil em romances', 'Alencar quis retratar o país inteiro. Os romances dele se dividem em indianistas, urbanos, regionalistas e históricos — divisão que cai muito em prova.', 'autores', '🪶', 12, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'jose-de-alencar');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0017', 0, 'Indianistas'),
  ('ENT-0004', 1, 'Indianistas'),
  ('DP-0021', 2, 'Indianistas'),
  ('DP-0024', 3, 'Urbanos'),
  ('DP-0025', 4, 'Urbanos'),
  ('DP-0019', 5, 'Urbanos'),
  ('DP-0020', 6, 'Urbanos'),
  ('DP-0026', 7, 'Urbanos'),
  ('DP-0018', 8, 'Urbanos'),
  ('DP-0023', 9, 'Regionalistas'),
  ('DP-0029', 10, 'Regionalistas'),
  ('DP-0028', 11, 'Regionalistas'),
  ('DP-0022', 12, 'Regionalistas'),
  ('DP-0027', 13, 'Históricos')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'jose-de-alencar') c;

-- 🥀 Eça de Queirós (7 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('eca-de-queiros', 'Eça de Queirós', 'O grande realista português: a crítica à Igreja e à burguesia, e depois a volta às origens.', 'autores', '🥀', 13, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'eca-de-queiros');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0070', 0, null),
  ('DP-0069', 1, null),
  ('DP-0074', 2, null),
  ('DP-0073', 3, null),
  ('DP-0071', 4, null),
  ('DP-0075', 5, null),
  ('DP-0072', 6, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'eca-de-queiros') c;

-- 🖋️ Lima Barreto (6 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('lima-barreto', 'Lima Barreto', 'O subúrbio carioca, o racismo e a política da Primeira República pelo olhar mais afiado do Pré-Modernismo.', 'autores', '🖋️', 14, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'lima-barreto');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0032', 0, null),
  ('DP-0034', 1, null),
  ('ENT-0010', 2, null),
  ('DP-0035', 3, null),
  ('DP-0036', 4, null),
  ('DP-0033', 5, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'lima-barreto') c;

-- 👩 Mulheres que escreveram a literatura (11 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('mulheres-escritoras', 'Mulheres que escreveram a literatura', 'Autoras de língua portuguesa do século XIX aos dias de hoje — pioneiras que por muito tempo ficaram fora das listas.', 'autores', '👩', 15, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'mulheres-escritoras');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('ENT-0013', 0, null),
  ('ENT-0014', 1, null),
  ('ENT-0015', 2, null),
  ('DP-0058', 3, null),
  ('DP-0082', 4, null),
  ('ENT-0016', 5, null),
  ('ENT-0017', 6, null),
  ('ENT-0018', 7, null),
  ('ENT-0019', 8, null),
  ('ENT-0020', 9, null),
  ('ENT-0021', 10, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'mulheres-escritoras') c;

-- ⛓️ Escravidão, abolição e racismo (12 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('escravidao-e-abolicao', 'Escravidão, abolição e racismo', 'Como a literatura brasileira enfrentou (ou não) a escravidão e suas marcas depois da Abolição.', 'temas', '⛓️', 16, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'escravidao-e-abolicao');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0052', 0, null),
  ('DP-0050', 1, null),
  ('DP-0051', 2, null),
  ('DP-0038', 3, null),
  ('DP-0030', 4, null),
  ('DP-0016', 5, null),
  ('DP-0059', 6, null),
  ('DP-0063', 7, null),
  ('DP-0032', 8, null),
  ('DP-0033', 9, null),
  ('ENT-0013', 10, null),
  ('ENT-0021', 11, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'escravidao-e-abolicao') c;

-- 🌿 Brasil indígena e a formação do país (9 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('brasil-indigena', 'Brasil indígena e a formação do país', 'Do primeiro olhar europeu ao indianismo romântico e à releitura modernista.', 'temas', '🌿', 17, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'brasil-indigena');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0084', 0, null),
  ('DP-0086', 1, null),
  ('DP-0087', 2, null),
  ('DP-0052', 3, null),
  ('DP-0053', 4, null),
  ('DP-0017', 5, null),
  ('ENT-0004', 6, null),
  ('DP-0021', 7, null),
  ('DP-0064', 8, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'brasil-indigena') c;

-- 🌵 Sertão e interior do Brasil (9 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('sertao-e-interior', 'Sertão e interior do Brasil', 'Seca, guerra, fazendas e cidades esquecidas: o Brasil longe do litoral.', 'temas', '🌵', 18, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'sertao-e-interior');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0044', 0, null),
  ('DP-0045', 1, null),
  ('DP-0022', 2, null),
  ('DP-0023', 3, null),
  ('DP-0040', 4, null),
  ('DP-0028', 5, null),
  ('DP-0029', 6, null),
  ('DP-0061', 7, null),
  ('DP-0062', 8, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'sertao-e-interior') c;

-- 🏙️ O Rio de Janeiro na literatura (12 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('rio-de-janeiro', 'O Rio de Janeiro na literatura', 'Saraus, cortiços, repartições e ruas da capital do Império e da República.', 'temas', '🏙️', 19, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'rio-de-janeiro');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0041', 0, null),
  ('DP-0037', 1, null),
  ('DP-0018', 2, null),
  ('DP-0019', 3, null),
  ('ENT-0009', 4, null),
  ('ENT-0001', 5, null),
  ('ENT-0002', 6, null),
  ('DP-0031', 7, null),
  ('ENT-0010', 8, null),
  ('DP-0032', 9, null),
  ('DP-0067', 10, null),
  ('ENT-0015', 11, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'rio-de-janeiro') c;

-- 💔 Amores impossíveis (12 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('amores-impossiveis', 'Amores impossíveis', 'Paixões proibidas, ciúme, interesse e destino — os grandes dramas amorosos do acervo.', 'temas', '💔', 20, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'amores-impossiveis');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0076', 0, null),
  ('DP-0078', 1, null),
  ('ENT-0004', 2, null),
  ('DP-0017', 3, null),
  ('DP-0018', 4, null),
  ('DP-0019', 5, null),
  ('DP-0004', 6, null),
  ('ENT-0001', 7, null),
  ('DP-0069', 8, null),
  ('DP-0071', 9, null),
  ('DP-0038', 10, null),
  ('ENT-0019', 11, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'amores-impossiveis') c;

-- 🕯️ Mistério, terror e o lado sombrio (8 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('misterio-e-sombrio', 'Mistério, terror e o lado sombrio', 'Tavernas, crimes, loucura e o macabro, de Álvares de Azevedo a Conan Doyle.', 'temas', '🕯️', 21, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'misterio-e-sombrio');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0046', 0, null),
  ('DP-0048', 1, null),
  ('DP-0013', 2, null),
  ('DP-0010', 3, null),
  ('ENT-0003', 4, null),
  ('DP-0012', 5, null),
  ('DP-0057', 6, null),
  ('ENT-0006', 7, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'misterio-e-sombrio') c;

-- 😏 Humor, ironia e sátira (9 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('humor-e-satira', 'Humor, ironia e sátira', 'Para rir (e pensar): comédias de costumes, personagens absurdos e crítica afiada.', 'temas', '😏', 22, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'humor-e-satira');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0066', 0, null),
  ('DP-0065', 1, null),
  ('DP-0037', 2, null),
  ('ENT-0003', 3, null),
  ('DP-0015', 4, null),
  ('ENT-0009', 5, null),
  ('DP-0074', 6, null),
  ('DP-0036', 7, null),
  ('ENT-0010', 8, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'humor-e-satira') c;

-- 🚀 Aventura, fantasia e ficção científica (6 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('aventura-e-ficcao-cientifica', 'Aventura, fantasia e ficção científica', 'Viagens no tempo, ao fundo do mar e ao redor do mundo — clássicos para ler sem parar.', 'temas', '🚀', 23, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'aventura-e-ficcao-cientifica');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('ENT-0008', 0, null),
  ('ENT-0012', 1, null),
  ('ENT-0005', 2, null),
  ('ENT-0007', 3, null),
  ('ENT-0006', 4, null),
  ('DP-0074', 5, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'aventura-e-ficcao-cientifica') c;

-- 🏫 Escola, juventude e formação (7 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('educacao-e-juventude', 'Escola, juventude e formação', 'Internatos, primeiros amores e o difícil caminho de virar adulto.', 'temas', '🏫', 24, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'educacao-e-juventude');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0043', 0, null),
  ('DP-0014', 1, null),
  ('DP-0041', 2, null),
  ('DP-0039', 3, null),
  ('DP-0060', 4, null),
  ('ENT-0015', 5, null),
  ('ENT-0013', 6, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'educacao-e-juventude') c;

-- ☕ Leituras curtas (menos de 1 hora) (21 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('leituras-curtas', 'Leituras curtas (menos de 1 hora)', 'Contos, poemas e peças para ler de uma vez, no intervalo ou antes de dormir.', 'momento', '☕', 25, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'leituras-curtas');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0050', 0, null),
  ('DP-0011', 1, null),
  ('DP-0053', 2, null),
  ('DP-0015', 3, null),
  ('DP-0081', 4, null),
  ('DP-0014', 5, null),
  ('DP-0010', 6, null),
  ('DP-0012', 7, null),
  ('DP-0013', 8, null),
  ('DP-0082', 9, null),
  ('DP-0065', 10, null),
  ('DP-0080', 11, null),
  ('DP-0016', 12, null),
  ('DP-0079', 13, null),
  ('DP-0055', 14, null),
  ('DP-0066', 15, null),
  ('DP-0049', 16, null),
  ('DP-0084', 17, null),
  ('DP-0086', 18, null),
  ('DP-0054', 19, null),
  ('DP-0051', 20, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'leituras-curtas') c;

-- 🌤️ Para ler numa tarde (1 a 3 horas) (25 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('uma-tarde', 'Para ler numa tarde (1 a 3 horas)', 'Novelas e livros curtos que cabem numa tarde de domingo.', 'momento', '🌤️', 26, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'uma-tarde');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0048', 0, null),
  ('DP-0024', 1, null),
  ('DP-0063', 2, null),
  ('DP-0083', 3, null),
  ('DP-0057', 4, null),
  ('ENT-0003', 5, null),
  ('DP-0025', 6, null),
  ('DP-0046', 7, null),
  ('DP-0074', 8, null),
  ('DP-0085', 9, null),
  ('DP-0052', 10, null),
  ('DP-0056', 11, null),
  ('DP-0021', 12, null),
  ('ENT-0004', 13, null),
  ('DP-0035', 14, null),
  ('DP-0020', 15, null),
  ('DP-0047', 16, null),
  ('DP-0026', 17, null),
  ('DP-0005', 18, null),
  ('DP-0059', 19, null),
  ('DP-0007', 20, null),
  ('DP-0062', 21, null),
  ('DP-0039', 22, null),
  ('DP-0045', 23, null),
  ('DP-0036', 24, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'uma-tarde') c;

-- 🏔️ Grandes romances para mergulhar (12 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('grandes-romances', 'Grandes romances para mergulhar', 'Obras longas e densas, para ler com calma ao longo de semanas.', 'momento', '🏔️', 27, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'grandes-romances');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0022', 0, null),
  ('DP-0030', 1, null),
  ('DP-0031', 2, null),
  ('DP-0078', 3, null),
  ('DP-0075', 4, null),
  ('DP-0017', 5, null),
  ('DP-0042', 6, null),
  ('DP-0069', 7, null),
  ('DP-0070', 8, null),
  ('DP-0044', 9, null),
  ('DP-0071', 10, null),
  ('DP-0027', 11, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'grandes-romances') c;

-- 🌱 Para começar nos clássicos (12 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('comecar-nos-classicos', 'Para começar nos clássicos', 'Nunca leu clássicos? Comece por estes: curtos, envolventes e com linguagem mais acessível.', 'momento', '🌱', 28, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'comecar-nos-classicos');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('ENT-0003', 0, null),
  ('DP-0010', 1, null),
  ('DP-0011', 2, null),
  ('DP-0024', 3, null),
  ('DP-0041', 4, null),
  ('ENT-0004', 5, null),
  ('DP-0063', 6, null),
  ('ENT-0005', 7, null),
  ('ENT-0007', 8, null),
  ('ENT-0012', 9, null),
  ('ENT-0001', 10, null),
  ('ENT-0009', 11, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'comecar-nos-classicos') c;

-- 📜 Contos (13 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('contos', 'Contos', 'Histórias curtas dos mestres do conto em língua portuguesa.', 'momento', '📜', 29, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'contos');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0008', 0, 'Machado de Assis'),
  ('DP-0009', 1, 'Machado de Assis'),
  ('DP-0010', 2, 'Machado de Assis'),
  ('DP-0011', 3, 'Machado de Assis'),
  ('DP-0012', 4, 'Machado de Assis'),
  ('DP-0013', 5, 'Machado de Assis'),
  ('DP-0014', 6, 'Machado de Assis'),
  ('DP-0015', 7, 'Machado de Assis'),
  ('DP-0016', 8, 'Machado de Assis'),
  ('DP-0061', 9, 'Monteiro Lobato'),
  ('DP-0062', 10, 'Monteiro Lobato'),
  ('DP-0063', 11, 'Monteiro Lobato'),
  ('DP-0046', 12, 'Álvares de Azevedo')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'contos') c;

-- 🎼 Poesia (20 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('poesia', 'Poesia', 'Do épico de Camões aos sonetos de Florbela, a poesia do acervo em ordem cronológica.', 'momento', '🎼', 30, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'poesia');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0068', 0, null),
  ('DP-0086', 1, null),
  ('DP-0087', 2, null),
  ('DP-0085', 3, null),
  ('DP-0052', 4, null),
  ('DP-0053', 5, null),
  ('DP-0047', 6, null),
  ('DP-0049', 7, null),
  ('DP-0050', 8, null),
  ('DP-0051', 9, null),
  ('DP-0054', 10, null),
  ('DP-0081', 11, null),
  ('DP-0083', 12, null),
  ('DP-0055', 13, null),
  ('DP-0056', 14, null),
  ('DP-0057', 15, null),
  ('DP-0082', 16, null),
  ('DP-0080', 17, null),
  ('ENT-0014', 18, null),
  ('ENT-0018', 19, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'poesia') c;

-- 🎭 Teatro para ler (4 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('teatro', 'Teatro para ler', 'Peças curtas e divertidas, do auto medieval à comédia de costumes.', 'momento', '🎭', 31, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'teatro');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-0079', 0, null),
  ('DP-0066', 1, null),
  ('DP-0065', 2, null),
  ('DP-0048', 3, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'teatro') c;

-- 🧭 Projeto 107 (107 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('projeto-107', 'Projeto 107', 'Uma jornada de conhecimento aplicado: 101 livros principais e 6 técnicos de Dados e IA, em ordem intencional e organizados por ciclos. Ler · Refletir · Aplicar · Revisar · Seguir.', 'estudo', '🧭', 32, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'projeto-107');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('P107-P001', 0, 'Ciclo C00 · Preparação'),
  ('P107-P002', 1, 'Ciclo C01 · Agência e responsabilidade'),
  ('P107-P003', 2, 'Ciclo C01 · Agência e responsabilidade'),
  ('P107-P004', 3, 'Ciclo C01 · Agência e responsabilidade'),
  ('P107-P005', 4, 'Ciclo C01 · Agência e responsabilidade'),
  ('P107-P006', 5, 'Ciclo C01 · Agência e responsabilidade'),
  ('P107-P007', 6, 'Ciclo C01 · Agência e responsabilidade'),
  ('P107-P008', 7, 'Ciclo C01 · Agência e responsabilidade'),
  ('P107-T01', 8, 'Ciclo C01 · Agência e responsabilidade'),
  ('P107-P009', 9, 'Ciclo C02 · Percepção e organização'),
  ('P107-P010', 10, 'Ciclo C02 · Percepção e organização'),
  ('P107-P011', 11, 'Ciclo C02 · Percepção e organização'),
  ('P107-P012', 12, 'Ciclo C02 · Percepção e organização'),
  ('P107-P013', 13, 'Ciclo C02 · Percepção e organização'),
  ('P107-P014', 14, 'Ciclo C02 · Percepção e organização'),
  ('P107-P015', 15, 'Ciclo C02 · Percepção e organização'),
  ('P107-T02', 16, 'Ciclo C02 · Percepção e organização'),
  ('P107-P016', 17, 'Ciclo C03 · Foco, limites e posicionamento'),
  ('P107-P017', 18, 'Ciclo C03 · Foco, limites e posicionamento'),
  ('P107-P018', 19, 'Ciclo C03 · Foco, limites e posicionamento'),
  ('P107-P019', 20, 'Ciclo C03 · Foco, limites e posicionamento'),
  ('P107-P020', 21, 'Ciclo C03 · Foco, limites e posicionamento'),
  ('P107-P021', 22, 'Ciclo C03 · Foco, limites e posicionamento'),
  ('P107-P022', 23, 'Ciclo C03 · Foco, limites e posicionamento'),
  ('P107-T03', 24, 'Ciclo C03 · Foco, limites e posicionamento'),
  ('P107-P023', 25, 'Ciclo C04 · Emoção, conversa e decisão prática'),
  ('P107-P024', 26, 'Ciclo C04 · Emoção, conversa e decisão prática'),
  ('P107-P025', 27, 'Ciclo C04 · Emoção, conversa e decisão prática'),
  ('P107-P026', 28, 'Ciclo C04 · Emoção, conversa e decisão prática'),
  ('P107-P027', 29, 'Ciclo C04 · Emoção, conversa e decisão prática'),
  ('P107-P028', 30, 'Ciclo C04 · Emoção, conversa e decisão prática'),
  ('P107-P029', 31, 'Ciclo C04 · Emoção, conversa e decisão prática'),
  ('P107-T04', 32, 'Ciclo C04 · Emoção, conversa e decisão prática'),
  ('P107-P030', 33, 'Ciclo C05 · Propósito e construção coerente'),
  ('P107-P031', 34, 'Ciclo C05 · Propósito e construção coerente'),
  ('P107-P032', 35, 'Ciclo C05 · Propósito e construção coerente'),
  ('P107-P033', 36, 'Ciclo C05 · Propósito e construção coerente'),
  ('P107-P034', 37, 'Ciclo C05 · Propósito e construção coerente'),
  ('P107-P035', 38, 'Ciclo C05 · Propósito e construção coerente'),
  ('P107-P036', 39, 'Ciclo C05 · Propósito e construção coerente'),
  ('P107-T05', 40, 'Ciclo C05 · Propósito e construção coerente'),
  ('P107-P037', 41, 'Ciclo C06 · Julgamento, influência e alavancagem'),
  ('P107-P038', 42, 'Ciclo C06 · Julgamento, influência e alavancagem'),
  ('P107-P039', 43, 'Ciclo C06 · Julgamento, influência e alavancagem'),
  ('P107-P040', 44, 'Ciclo C06 · Julgamento, influência e alavancagem'),
  ('P107-P041', 45, 'Ciclo C06 · Julgamento, influência e alavancagem'),
  ('P107-P042', 46, 'Ciclo C06 · Julgamento, influência e alavancagem'),
  ('P107-P043', 47, 'Ciclo C06 · Julgamento, influência e alavancagem'),
  ('P107-T06', 48, 'Ciclo C06 · Julgamento, influência e alavancagem'),
  ('P107-P044', 49, 'Ciclo C07 · Atenção, comportamento social e mercado'),
  ('P107-P045', 50, 'Ciclo C07 · Atenção, comportamento social e mercado'),
  ('P107-P046', 51, 'Ciclo C07 · Atenção, comportamento social e mercado'),
  ('P107-P047', 52, 'Ciclo C07 · Atenção, comportamento social e mercado'),
  ('P107-P048', 53, 'Ciclo C07 · Atenção, comportamento social e mercado'),
  ('P107-P049', 54, 'Ciclo C07 · Atenção, comportamento social e mercado'),
  ('P107-P050', 55, 'Ciclo C07 · Atenção, comportamento social e mercado'),
  ('P107-P051', 56, 'Ciclo C08'),
  ('P107-P052', 57, 'Ciclo C08'),
  ('P107-P053', 58, 'Ciclo C08'),
  ('P107-P054', 59, 'Ciclo C08'),
  ('P107-P055', 60, 'Ciclo C08'),
  ('P107-P056', 61, 'Ciclo C08'),
  ('P107-P057', 62, 'Ciclo C08'),
  ('P107-P058', 63, 'Ciclo C09'),
  ('P107-P059', 64, 'Ciclo C09'),
  ('P107-P060', 65, 'Ciclo C09'),
  ('P107-P061', 66, 'Ciclo C09'),
  ('P107-P062', 67, 'Ciclo C09'),
  ('P107-P063', 68, 'Ciclo C09'),
  ('P107-P064', 69, 'Ciclo C09'),
  ('P107-P065', 70, 'Ciclo C10'),
  ('P107-P066', 71, 'Ciclo C10'),
  ('P107-P067', 72, 'Ciclo C10'),
  ('P107-P068', 73, 'Ciclo C10'),
  ('P107-P069', 74, 'Ciclo C10'),
  ('P107-P070', 75, 'Ciclo C10'),
  ('P107-P071', 76, 'Ciclo C10'),
  ('P107-P072', 77, 'Ciclo C11'),
  ('P107-P073', 78, 'Ciclo C11'),
  ('P107-P074', 79, 'Ciclo C11'),
  ('P107-P075', 80, 'Ciclo C11'),
  ('P107-P076', 81, 'Ciclo C11'),
  ('P107-P077', 82, 'Ciclo C11'),
  ('P107-P078', 83, 'Ciclo C11'),
  ('P107-P079', 84, 'Ciclo C12'),
  ('P107-P080', 85, 'Ciclo C12'),
  ('P107-P081', 86, 'Ciclo C12'),
  ('P107-P082', 87, 'Ciclo C12'),
  ('P107-P083', 88, 'Ciclo C12'),
  ('P107-P084', 89, 'Ciclo C12'),
  ('P107-P085', 90, 'Ciclo C12'),
  ('P107-P086', 91, 'Ciclo C13'),
  ('P107-P087', 92, 'Ciclo C13'),
  ('P107-P088', 93, 'Ciclo C13'),
  ('P107-P089', 94, 'Ciclo C13'),
  ('P107-P090', 95, 'Ciclo C13'),
  ('P107-P091', 96, 'Ciclo C13'),
  ('P107-P092', 97, 'Ciclo C13'),
  ('P107-P093', 98, 'Ciclo C14'),
  ('P107-P094', 99, 'Ciclo C14'),
  ('P107-P095', 100, 'Ciclo C14'),
  ('P107-P096', 101, 'Ciclo C14'),
  ('P107-P097', 102, 'Ciclo C14'),
  ('P107-P098', 103, 'Ciclo C14'),
  ('P107-P099', 104, 'Ciclo C14'),
  ('P107-P100', 105, 'Capstone'),
  ('P107-P101', 106, 'Capstone')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'projeto-107') c;

-- 🤖 Trilha de Dados e Inteligência Artificial (8 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('dados-e-ia', 'Trilha de Dados e Inteligência Artificial', 'Do raciocínio estatístico à engenharia de sistemas de IA — a trilha técnica paralela do Projeto 107.', 'estudo', '🤖', 33, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'dados-e-ia');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('ENT-0011', 0, null),
  ('P107-T01', 1, null),
  ('P107-T02', 2, null),
  ('P107-T03', 3, null),
  ('P107-T04', 4, null),
  ('P107-T05', 5, null),
  ('P107-T06', 6, null),
  ('P107-P043', 7, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'dados-e-ia') c;

-- 💰 Finanças pessoais e investimentos (14 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('financas-pessoais', 'Finanças pessoais e investimentos', 'Da organização do orçamento aos clássicos do investimento em valor.', 'estudo', '💰', 34, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'financas-pessoais');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('P107-P011', 0, 'Comece por aqui'),
  ('P107-P004', 1, 'Comece por aqui'),
  ('P107-P025', 2, 'Comece por aqui'),
  ('P107-P018', 3, 'Comece por aqui'),
  ('P107-P032', 4, 'Comece por aqui'),
  ('P107-P099', 5, 'Comece por aqui'),
  ('P107-P039', 6, 'Investimentos'),
  ('P107-P047', 7, 'Investimentos'),
  ('P107-P053', 8, 'Investimentos'),
  ('P107-P060', 9, 'Investimentos'),
  ('P107-P067', 10, 'Investimentos'),
  ('P107-P088', 11, 'Investimentos'),
  ('P107-P082', 12, 'Investimentos'),
  ('P107-P096', 13, 'Investimentos')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'financas-pessoais') c;

-- ⏳ Hábitos, foco e produtividade (10 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('habitos-e-produtividade', 'Hábitos, foco e produtividade', 'Disciplina, energia e atenção: como fazer o que importa todos os dias.', 'estudo', '⏳', 35, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'habitos-e-produtividade');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('P107-P002', 0, null),
  ('P107-P016', 1, null),
  ('P107-P080', 2, null),
  ('P107-P035', 3, null),
  ('P107-P044', 4, null),
  ('P107-P001', 5, null),
  ('P107-P058', 6, null),
  ('P107-P030', 7, null),
  ('P107-P071', 8, null),
  ('P107-P095', 9, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'habitos-e-produtividade') c;

-- 🧑‍💼 Liderança e gestão (20 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('lideranca-e-gestao', 'Liderança e gestão', 'Equipes, cultura, estratégia e execução — para quem lidera pessoas ou projetos.', 'estudo', '🧑‍💼', 36, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'lideranca-e-gestao');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('P107-P031', 0, 'Liderança'),
  ('P107-P036', 1, 'Liderança'),
  ('P107-P055', 2, 'Liderança'),
  ('P107-P059', 3, 'Liderança'),
  ('P107-P063', 4, 'Liderança'),
  ('P107-P073', 5, 'Liderança'),
  ('P107-P077', 6, 'Liderança'),
  ('P107-P062', 7, 'Liderança'),
  ('P107-P041', 8, 'Gestão e execução'),
  ('P107-P057', 9, 'Gestão e execução'),
  ('P107-P056', 10, 'Gestão e execução'),
  ('P107-P085', 11, 'Gestão e execução'),
  ('P107-P081', 12, 'Gestão e execução'),
  ('P107-P090', 13, 'Gestão e execução'),
  ('P107-P091', 14, 'Gestão e execução'),
  ('P107-P013', 15, 'Estratégia'),
  ('P107-P034', 16, 'Estratégia'),
  ('P107-P050', 17, 'Estratégia'),
  ('P107-P084', 18, 'Estratégia'),
  ('P107-P069', 19, 'Estratégia')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'lideranca-e-gestao') c;

-- 📈 Negócios, marketing e vendas (21 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('negocios-marketing-vendas', 'Negócios, marketing e vendas', 'Empreender, posicionar uma marca, crescer e vender bem.', 'estudo', '📈', 37, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'negocios-marketing-vendas');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('P107-P006', 0, 'Empreender'),
  ('P107-P020', 1, 'Empreender'),
  ('P107-P049', 2, 'Empreender'),
  ('P107-P054', 3, 'Empreender'),
  ('P107-P061', 4, 'Empreender'),
  ('P107-P078', 5, 'Empreender'),
  ('P107-P019', 6, 'Marketing'),
  ('P107-P098', 7, 'Marketing'),
  ('P107-P012', 8, 'Marketing'),
  ('P107-P064', 9, 'Marketing'),
  ('P107-P033', 10, 'Marketing'),
  ('P107-P048', 11, 'Marketing'),
  ('P107-P068', 12, 'Marketing'),
  ('P107-P083', 13, 'Marketing'),
  ('P107-P092', 14, 'Marketing'),
  ('P107-P097', 15, 'Marketing'),
  ('P107-P005', 16, 'Vendas e negociação'),
  ('P107-P026', 17, 'Vendas e negociação'),
  ('P107-P040', 18, 'Vendas e negociação'),
  ('P107-P089', 19, 'Vendas e negociação'),
  ('P107-P094', 20, 'Vendas e negociação')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'negocios-marketing-vendas') c;

-- 🫶 Psicologia, emoções e relações (15 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('psicologia-e-relacoes', 'Psicologia, emoções e relações', 'Entender a si mesmo e os outros: emoções, vínculos, conversas difíceis e influência.', 'estudo', '🫶', 38, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'psicologia-e-relacoes');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('P107-P008', 0, null),
  ('P107-P023', 1, null),
  ('P107-P003', 2, null),
  ('P107-P010', 3, null),
  ('P107-P017', 4, null),
  ('P107-P024', 5, null),
  ('P107-P042', 6, null),
  ('P107-P046', 7, null),
  ('P107-P051', 8, null),
  ('P107-P052', 9, null),
  ('P107-P087', 10, null),
  ('P107-P045', 11, null),
  ('P107-P038', 12, null),
  ('P107-P075', 13, null),
  ('P107-P065', 14, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'psicologia-e-relacoes') c;

-- 🗣️ Comunicação, oratória e persuasão (10 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('comunicacao', 'Comunicação, oratória e persuasão', 'Falar, escrever, apresentar e negociar com clareza.', 'estudo', '🗣️', 39, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'comunicacao');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('P107-P003', 0, null),
  ('P107-P010', 1, null),
  ('P107-P024', 2, null),
  ('P107-P087', 3, null),
  ('P107-P048', 4, null),
  ('P107-P033', 5, null),
  ('P107-P070', 6, null),
  ('P107-P043', 7, null),
  ('P107-P038', 8, null),
  ('P107-P094', 9, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'comunicacao') c;

-- 🧠 Cérebro, vieses e decisões (7 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('mente-e-decisao', 'Cérebro, vieses e decisões', 'Como pensamos, por que erramos e como decidir melhor sob incerteza.', 'estudo', '🧠', 40, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'mente-e-decisao');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('P107-P009', 0, null),
  ('P107-P072', 1, null),
  ('P107-P037', 2, null),
  ('P107-P093', 3, null),
  ('P107-P074', 4, null),
  ('P107-P076', 5, null),
  ('P107-P079', 6, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'mente-e-decisao') c;

-- 🏃 Saúde, sono e corpo (5 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('saude-e-corpo', 'Saúde, sono e corpo', 'Movimento, sono, longevidade e trauma: a base física de tudo o mais.', 'estudo', '🏃', 41, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'saude-e-corpo');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('P107-P007', 0, null),
  ('P107-P014', 1, null),
  ('P107-P021', 2, null),
  ('P107-P028', 3, null),
  ('P107-P086', 4, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'saude-e-corpo') c;

-- 🏛️ Filosofia e ética (6 livros)
insert into public.colecoes (slug, titulo, descricao, categoria, emoji, ordem, publica) values ('filosofia-e-etica', 'Filosofia e ética', 'As grandes perguntas sobre a vida boa, a justiça e o sentido — dos gregos ao século XX.', 'estudo', '🏛️', 42, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, emoji = excluded.emoji, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'filosofia-e-etica');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('P107-P101', 0, null),
  ('P107-P100', 1, null),
  ('P107-P022', 2, null),
  ('P107-P015', 3, null),
  ('P107-P029', 4, null),
  ('P107-P008', 5, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'filosofia-e-etica') c;
