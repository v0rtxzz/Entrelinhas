-- =====================================================================
-- SEED · COLEÇÕES GRANDES (Marvel, DC, mangás, sagas, autores, gêneros...)
-- ---------------------------------------------------------------------
-- Gerado por scripts/catalogo/gerar_colecoes.py. Não edite à mão:
-- mude scripts/catalogo/colecoes.txt e gere de novo.
-- Rode depois de catalogo_aberto.sql e colecoes.sql. Pode repetir.
-- Obra que não está no banco é pulada sem erro.
-- =====================================================================
begin;

-- Marvel em ordem cronológica (64)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('marvel-em-ordem', 'Marvel em ordem cronológica', 'Da origem dos heróis até hoje: por onde começar e o que ler depois, separado por época.', 'ordem-hqs', 100, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'marvel-em-ordem');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-C8459971', 0, 'As origens'),
  ('OL-H-OL15528W', 1, 'As origens'),
  ('OL-H-C7469112', 2, 'As origens'),
  ('OL-H-C7474185', 3, 'As origens'),
  ('OL-H-C10881889', 4, 'As origens'),
  ('OL-H-C7611706', 5, 'As origens'),
  ('OL-H-C535727', 6, 'As origens'),
  ('OL-H-OL19348121W', 7, 'Anos 70 e 80'),
  ('OL-H-OL3682386W', 8, 'Anos 70 e 80'),
  ('OL-H-C7761647', 9, 'Anos 70 e 80'),
  ('OL-H-C535780', 10, 'Anos 70 e 80'),
  ('OL-H-OL21255333W', 11, 'Anos 70 e 80'),
  ('OL-H-C15166213', 12, 'Anos 70 e 80'),
  ('OL-H-OL19940654W', 13, 'Anos 70 e 80'),
  ('OL-H-C13639693', 14, 'Anos 70 e 80'),
  ('OL-H-OL17444413W', 15, 'Anos 70 e 80'),
  ('OL-H-C661352', 16, 'Anos 70 e 80'),
  ('OL-H-OL2848718W', 17, 'Anos 70 e 80'),
  ('OL-H-C12794300', 18, 'Anos 70 e 80'),
  ('OL-H-OL20152083W', 19, 'Anos 90'),
  ('OL-H-OL19010395W', 20, 'Anos 90'),
  ('OL-H-OL27813631W', 21, 'Anos 90'),
  ('OL-H-C12414150', 22, 'Anos 90'),
  ('OL-H-OL20167150W', 23, 'Anos 90'),
  ('OL-H-OL19348219W', 24, 'Anos 90'),
  ('OL-H-OL803654W', 25, 'De 2001 a O Cerco'),
  ('OL-H-C6762539', 26, 'De 2001 a O Cerco'),
  ('OL-H-C535779', 27, 'De 2001 a O Cerco'),
  ('OL-H-C13704586', 28, 'De 2001 a O Cerco'),
  ('OL-H-OL21007421W', 29, 'De 2001 a O Cerco'),
  ('OL-H-C15271645', 30, 'De 2001 a O Cerco'),
  ('OL-H-OL21406995W', 31, 'De 2001 a O Cerco'),
  ('OL-H-OL21212543W', 32, 'De 2001 a O Cerco'),
  ('OL-H-C7394677', 33, 'De 2001 a O Cerco'),
  ('OL-H-OL4022339W', 34, 'De 2001 a O Cerco'),
  ('OL-H-OL5749615W', 35, 'De 2001 a O Cerco'),
  ('OL-H-OL679326W', 36, 'De 2001 a O Cerco'),
  ('OL-H-OL19348139W', 37, 'De 2001 a O Cerco'),
  ('OL-H-C2626130', 38, 'De 2001 a O Cerco'),
  ('OL-H-C12952046', 39, 'De 2001 a O Cerco'),
  ('OL-H-OL19348007W', 40, 'De 2001 a O Cerco'),
  ('OL-H-OL19348008W', 41, 'De 2012 em diante'),
  ('OL-H-C10867142', 42, 'De 2012 em diante'),
  ('OL-H-OL45940982W', 43, 'De 2012 em diante'),
  ('OL-H-C8459964', 44, 'De 2012 em diante'),
  ('OL-H-C13793126', 45, 'De 2012 em diante'),
  ('OL-H-OL17410783W', 46, 'De 2012 em diante'),
  ('OL-H-C10157957', 47, 'De 2012 em diante'),
  ('OL-H-C12247771', 48, 'De 2012 em diante'),
  ('OL-H-C8476371', 49, 'De 2012 em diante'),
  ('OL-H-C12818804', 50, 'De 2012 em diante'),
  ('OL-H-OL17876383W', 51, 'De 2012 em diante'),
  ('OL-H-OL20209920W', 52, 'De 2012 em diante'),
  ('OL-H-C12731205', 53, 'De 2012 em diante'),
  ('OL-H-OL20193250W', 54, 'De 2012 em diante'),
  ('OL-H-C8813267', 55, 'De 2012 em diante'),
  ('OL-H-C9409849', 56, 'De 2012 em diante'),
  ('OL-H-C7250987', 57, 'Outras linhas do tempo'),
  ('OL-H-C535527', 58, 'Outras linhas do tempo'),
  ('OL-H-OL5799448W', 59, 'Outras linhas do tempo'),
  ('OL-H-C3360353', 60, 'Outras linhas do tempo'),
  ('OL-H-OL20936422W', 61, 'Outras linhas do tempo'),
  ('OL-H-C13887095', 62, 'Outras linhas do tempo'),
  ('OL-H-OL17381060W', 63, 'Outras linhas do tempo')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'marvel-em-ordem') c;

-- DC em ordem cronológica (58)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('dc-em-ordem', 'DC em ordem cronológica', 'Das primeiras equipes às crises que recomeçaram o universo, separado por época.', 'ordem-hqs', 101, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'dc-em-ordem');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-OL20224855W', 0, 'Os primeiros heróis'),
  ('OL-H-C15271587', 1, 'Os primeiros heróis'),
  ('OL-H-OL2564992W', 2, 'A grande crise'),
  ('OL-H-OL2897784W', 3, 'A grande crise'),
  ('OL-H-OL259477W', 4, 'O recomeço: primeiros anos'),
  ('OL-H-OL818828W', 5, 'O recomeço: primeiros anos'),
  ('OL-H-C6462744', 6, 'O recomeço: primeiros anos'),
  ('OL-H-OL25444193W', 7, 'O recomeço: primeiros anos'),
  ('OL-H-OL5858906W', 8, 'O recomeço: primeiros anos'),
  ('OL-H-C798331', 9, 'O recomeço: primeiros anos'),
  ('OL-H-C798282', 10, 'O recomeço: primeiros anos'),
  ('OL-H-C14566111', 11, 'O recomeço: primeiros anos'),
  ('OL-H-OL631626W', 12, 'O recomeço: primeiros anos'),
  ('OL-H-OL20160228W', 13, 'O recomeço: primeiros anos'),
  ('OL-H-OL4022340W', 14, 'Anos 80 e 90'),
  ('OL-H-C2737891', 15, 'Anos 80 e 90'),
  ('OL-H-C7249255', 16, 'Anos 80 e 90'),
  ('OL-H-C15270949', 17, 'Anos 80 e 90'),
  ('OL-H-OL18858726W', 18, 'Anos 80 e 90'),
  ('OL-H-OL19436889W', 19, 'Anos 80 e 90'),
  ('OL-H-OL2137049W', 20, 'Anos 80 e 90'),
  ('OL-H-C4639548', 21, 'Anos 80 e 90'),
  ('OL-H-C7272035', 22, 'De 2002 a 2011'),
  ('OL-H-OL818837W', 23, 'De 2002 a 2011'),
  ('OL-H-C749260', 24, 'De 2002 a 2011'),
  ('OL-H-OL5747040W', 25, 'De 2002 a 2011'),
  ('OL-H-OL19793804W', 26, 'De 2002 a 2011'),
  ('OL-H-C2737782', 27, 'De 2002 a 2011'),
  ('OL-H-OL20053555W', 28, 'De 2002 a 2011'),
  ('OL-H-C1729381', 29, 'De 2002 a 2011'),
  ('OL-H-C9946543', 30, 'De 2002 a 2011'),
  ('OL-H-C6746474', 31, 'De 2002 a 2011'),
  ('OL-H-C11959951', 32, 'De 2002 a 2011'),
  ('OL-H-C11631691', 33, 'De 2002 a 2011'),
  ('OL-H-OL15167297W', 34, 'De 2002 a 2011'),
  ('OL-H-C6456077', 35, 'De 2002 a 2011'),
  ('OL-H-OL19948408W', 36, 'De 2002 a 2011'),
  ('OL-H-OL20104633W', 37, 'De 2002 a 2011'),
  ('OL-H-OL19982216W', 38, 'Os Novos 52'),
  ('OL-H-C12297587', 39, 'Os Novos 52'),
  ('OL-H-OL24546879W', 40, 'Os Novos 52'),
  ('OL-H-C7861362', 41, 'Os Novos 52'),
  ('OL-H-OL19971578W', 42, 'Os Novos 52'),
  ('OL-H-OL26272002W', 43, 'Os Novos 52'),
  ('OL-H-OL20042287W', 44, 'Renascimento'),
  ('OL-H-OL20160279W', 45, 'Renascimento'),
  ('OL-H-C12649869', 46, 'Renascimento'),
  ('OL-H-OL20187186W', 47, 'Renascimento'),
  ('OL-H-C12489744', 48, 'Outros mundos e futuros'),
  ('OL-H-OL16455211W', 49, 'Outros mundos e futuros'),
  ('OL-H-OL39494789W', 50, 'Outros mundos e futuros'),
  ('OL-H-OL6670905W', 51, 'Outros mundos e futuros'),
  ('OL-H-C15270721', 52, 'Outros mundos e futuros'),
  ('OL-H-C12724010', 53, 'Outros mundos e futuros'),
  ('OL-H-OL3577222W', 54, 'Outros mundos e futuros'),
  ('OL-H-C798734', 55, 'Outros mundos e futuros'),
  ('OL-H-OL1646670W', 56, 'Outros mundos e futuros'),
  ('OL-H-OL3678390W', 57, 'Outros mundos e futuros')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'dc-em-ordem') c;

-- Marvel (72)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('marvel', 'Marvel', 'Homem-Aranha, X-Men, Vingadores, Demolidor, Hulk, Thor e as grandes guerras do universo Marvel, separados por herói.', 'herois', 102, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'marvel');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-C12794300', 0, 'Homem-Aranha'),
  ('OL-H-C535780', 1, 'X-Men e Wolverine'),
  ('OL-H-OL5749615W', 2, 'Vingadores e grandes eventos'),
  ('OL-H-C7474185', 3, 'Demolidor, Elektra e as ruas de Nova York'),
  ('OL-H-OL5799448W', 4, 'Homem-Aranha'),
  ('OL-H-C535727', 5, 'Homem-Aranha'),
  ('OL-H-OL20936422W', 6, 'Homem-Aranha'),
  ('OL-H-C13793126', 7, 'Homem-Aranha'),
  ('OL-H-OL803654W', 8, 'Homem-Aranha'),
  ('OL-H-OL3682386W', 9, 'Homem-Aranha'),
  ('OL-H-OL19010395W', 10, 'Homem-Aranha'),
  ('OL-H-OL27813631W', 11, 'Homem-Aranha'),
  ('OL-H-OL21255333W', 12, 'X-Men e Wolverine'),
  ('OL-H-OL19940654W', 13, 'X-Men e Wolverine'),
  ('OL-H-C12414150', 14, 'X-Men e Wolverine'),
  ('OL-H-C6762539', 15, 'X-Men e Wolverine'),
  ('OL-H-C13704586', 16, 'X-Men e Wolverine'),
  ('OL-H-C9409849', 17, 'X-Men e Wolverine'),
  ('OL-H-OL21406995W', 18, 'X-Men e Wolverine'),
  ('OL-H-OL5749635W', 19, 'X-Men e Wolverine'),
  ('OL-H-C15166213', 20, 'X-Men e Wolverine'),
  ('OL-H-C7469112', 21, 'X-Men e Wolverine'),
  ('OL-H-C8459971', 22, 'X-Men e Wolverine'),
  ('OL-H-OL17381060W', 23, 'X-Men e Wolverine'),
  ('OL-H-OL20152083W', 24, 'Vingadores e grandes eventos'),
  ('OL-H-C13639693', 25, 'Vingadores e grandes eventos'),
  ('OL-H-C12952046', 26, 'Vingadores e grandes eventos'),
  ('OL-H-C10157957', 27, 'Vingadores e grandes eventos'),
  ('OL-H-C3360353', 28, 'Vingadores e grandes eventos'),
  ('OL-H-OL21007421W', 29, 'Vingadores e grandes eventos'),
  ('OL-H-OL20906755W', 30, 'Vingadores e grandes eventos'),
  ('OL-H-OL19348121W', 31, 'Vingadores e grandes eventos'),
  ('OL-H-OL2848718W', 32, 'Vingadores e grandes eventos'),
  ('OL-H-OL20167150W', 33, 'Vingadores e grandes eventos'),
  ('OL-H-OL4022339W', 34, 'Vingadores e grandes eventos'),
  ('OL-H-OL19348008W', 35, 'Vingadores e grandes eventos'),
  ('OL-H-OL17410783W', 36, 'Vingadores e grandes eventos'),
  ('OL-H-OL20193250W', 37, 'Vingadores e grandes eventos'),
  ('OL-H-C15271645', 38, 'Vingadores e grandes eventos'),
  ('OL-H-C7761647', 39, 'Vingadores e grandes eventos'),
  ('OL-H-OL21015963W', 40, 'Vingadores e grandes eventos'),
  ('OL-H-C8459964', 41, 'Vingadores e grandes eventos'),
  ('OL-H-C8476371', 42, 'Vingadores e grandes eventos'),
  ('OL-H-C7394677', 43, 'Vingadores e grandes eventos'),
  ('OL-H-C2626130', 44, 'Vingadores e grandes eventos'),
  ('OL-H-C7611706', 45, 'Vingadores e grandes eventos'),
  ('OL-H-C8813267', 46, 'Vingadores e grandes eventos'),
  ('OL-H-C10867142', 47, 'Vingadores e grandes eventos'),
  ('OL-H-C12818804', 48, 'Vingadores e grandes eventos'),
  ('OL-H-OL21212543W', 49, 'Vingadores e grandes eventos'),
  ('OL-H-OL19348007W', 50, 'Vingadores e grandes eventos'),
  ('OL-H-OL45940982W', 51, 'Vingadores e grandes eventos'),
  ('OL-H-OL20209920W', 52, 'Vingadores e grandes eventos'),
  ('OL-H-C10881889', 53, 'Demolidor, Elektra e as ruas de Nova York'),
  ('OL-H-C661352', 54, 'Demolidor, Elektra e as ruas de Nova York'),
  ('OL-H-C14206723', 55, 'Demolidor, Elektra e as ruas de Nova York'),
  ('OL-H-C535779', 56, 'Demolidor, Elektra e as ruas de Nova York'),
  ('OL-H-C12731205', 57, 'Demolidor, Elektra e as ruas de Nova York'),
  ('OL-H-OL17444413W', 58, 'Demolidor, Elektra e as ruas de Nova York'),
  ('OL-H-C12247771', 59, 'Outros heróis'),
  ('OL-H-C8831611', 60, 'Outros heróis'),
  ('OL-H-OL17494245W', 61, 'Outros heróis'),
  ('OL-H-OL17876383W', 62, 'Outros heróis'),
  ('OL-H-OL19348139W', 63, 'Outros heróis'),
  ('OL-H-OL3411894W', 64, 'Outros heróis'),
  ('OL-H-OL19348219W', 65, 'Outros heróis'),
  ('OL-H-OL679326W', 66, 'Outros heróis'),
  ('OL-H-OL20056500W', 67, 'Outros heróis'),
  ('OL-H-OL15528W', 68, 'Outros mundos da Marvel'),
  ('OL-H-C7250987', 69, 'Outros mundos da Marvel'),
  ('OL-H-C535527', 70, 'Outros mundos da Marvel'),
  ('OL-H-C13887095', 71, 'Outros mundos da Marvel')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'marvel') c;

-- DC (81)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('dc', 'DC', 'Batman, Superman, Mulher-Maravilha, Liga da Justiça e as crises que mudaram o universo DC, separados por herói.', 'herois', 103, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'dc');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-C6462744', 0, 'Batman e Gotham'),
  ('OL-H-OL6670905W', 1, 'Superman'),
  ('OL-H-OL2564992W', 2, 'Liga da Justiça e grandes crises'),
  ('OL-H-C7861362', 3, 'Outros heróis'),
  ('OL-H-C798282', 4, 'Batman e Gotham'),
  ('OL-H-OL3577222W', 5, 'Batman e Gotham'),
  ('OL-H-OL24546879W', 6, 'Batman e Gotham'),
  ('OL-H-C14566111', 7, 'Batman e Gotham'),
  ('OL-H-C7272035', 8, 'Batman e Gotham'),
  ('OL-H-C7249255', 9, 'Batman e Gotham'),
  ('OL-H-C2737891', 10, 'Batman e Gotham'),
  ('OL-H-C15270949', 11, 'Batman e Gotham'),
  ('OL-H-C1729381', 12, 'Batman e Gotham'),
  ('OL-H-C6746474', 13, 'Batman e Gotham'),
  ('OL-H-C12723929', 14, 'Batman e Gotham'),
  ('OL-H-C12724010', 15, 'Batman e Gotham'),
  ('OL-H-C798734', 16, 'Batman e Gotham'),
  ('OL-H-C11164823', 17, 'Batman e Gotham'),
  ('OL-H-C10322478', 18, 'Batman e Gotham'),
  ('OL-H-OL16455211W', 19, 'Batman e Gotham'),
  ('OL-H-OL818835W', 20, 'Batman e Gotham'),
  ('OL-H-OL19436889W', 21, 'Batman e Gotham'),
  ('OL-H-OL631626W', 22, 'Batman e Gotham'),
  ('OL-H-OL20160228W', 23, 'Batman e Gotham'),
  ('OL-H-OL19793804W', 24, 'Batman e Gotham'),
  ('OL-H-OL19971578W', 25, 'Batman e Gotham'),
  ('OL-H-OL19982216W', 26, 'Batman e Gotham'),
  ('OL-H-OL818837W', 27, 'Batman e Gotham'),
  ('OL-H-OL5753162W', 28, 'Batman e Gotham'),
  ('OL-H-OL20000755W', 29, 'Batman e Gotham'),
  ('OL-H-OL20015473W', 30, 'Batman e Gotham'),
  ('OL-H-OL16673213W', 31, 'Batman e Gotham'),
  ('OL-H-OL26239012W', 32, 'Batman e Gotham'),
  ('OL-H-OL646609W', 33, 'Batman e Gotham'),
  ('OL-H-OL631632W', 34, 'Batman e Gotham'),
  ('OL-H-OL818828W', 35, 'Superman'),
  ('OL-H-OL18858726W', 36, 'Superman'),
  ('OL-H-OL39494789W', 37, 'Superman'),
  ('OL-H-C748915', 38, 'Superman'),
  ('OL-H-C12489744', 39, 'Superman'),
  ('OL-H-C11959951', 40, 'Superman'),
  ('OL-H-C15270250', 41, 'Superman'),
  ('OL-H-OL2897784W', 42, 'Superman'),
  ('OL-H-OL259477W', 43, 'Superman'),
  ('OL-H-OL19960434W', 44, 'Superman'),
  ('OL-H-C12297587', 45, 'Liga da Justiça e grandes crises'),
  ('OL-H-C4639548', 46, 'Liga da Justiça e grandes crises'),
  ('OL-H-C798331', 47, 'Liga da Justiça e grandes crises'),
  ('OL-H-C15271587', 48, 'Liga da Justiça e grandes crises'),
  ('OL-H-OL1646670W', 49, 'Liga da Justiça e grandes crises'),
  ('OL-H-C15270721', 50, 'Liga da Justiça e grandes crises'),
  ('OL-H-OL4022340W', 51, 'Liga da Justiça e grandes crises'),
  ('OL-H-OL20224855W', 52, 'Liga da Justiça e grandes crises'),
  ('OL-H-OL3678390W', 53, 'Liga da Justiça e grandes crises'),
  ('OL-H-OL26272002W', 54, 'Liga da Justiça e grandes crises'),
  ('OL-H-OL3038467W', 55, 'Liga da Justiça e grandes crises'),
  ('OL-H-C749260', 56, 'Liga da Justiça e grandes crises'),
  ('OL-H-C2737782', 57, 'Liga da Justiça e grandes crises'),
  ('OL-H-C11631691', 58, 'Liga da Justiça e grandes crises'),
  ('OL-H-C6456077', 59, 'Liga da Justiça e grandes crises'),
  ('OL-H-OL20104633W', 60, 'Liga da Justiça e grandes crises'),
  ('OL-H-C12649869', 61, 'Liga da Justiça e grandes crises'),
  ('OL-H-OL2137049W', 62, 'Liga da Justiça e grandes crises'),
  ('OL-H-OL20053555W', 63, 'Liga da Justiça e grandes crises'),
  ('OL-H-OL19948408W', 64, 'Liga da Justiça e grandes crises'),
  ('OL-H-OL20042287W', 65, 'Liga da Justiça e grandes crises'),
  ('OL-H-OL20160279W', 66, 'Liga da Justiça e grandes crises'),
  ('OL-H-OL20187186W', 67, 'Liga da Justiça e grandes crises'),
  ('OL-H-C8805644', 68, 'Outros heróis'),
  ('OL-H-C7720166', 69, 'Outros heróis'),
  ('OL-H-C10551713', 70, 'Outros heróis'),
  ('OL-H-C797928', 71, 'Outros heróis'),
  ('OL-H-OL5747040W', 72, 'Outros heróis'),
  ('OL-H-OL15167297W', 73, 'Outros heróis'),
  ('OL-H-OL5858906W', 74, 'Outros heróis'),
  ('OL-H-OL25444193W', 75, 'Outros heróis'),
  ('OL-H-C9946543', 76, 'Outros heróis'),
  ('OL-H-OL543272W', 77, 'Outros heróis'),
  ('OL-H-OL5747037W', 78, 'Outros heróis'),
  ('OL-H-OL2897798W', 79, 'Clássicos para adultos'),
  ('OL-H-OL2897797W', 80, 'Clássicos para adultos')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'dc') c;

-- Homem-Aranha (9)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('homem-aranha', 'Homem-Aranha', 'Peter Parker e Miles Morales: os recomeços, os amores e as caçadas do herói de Nova York.', 'herois', 104, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'homem-aranha');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-OL5799448W', 0, null),
  ('OL-H-C12794300', 1, null),
  ('OL-H-C535727', 2, null),
  ('OL-H-OL20936422W', 3, null),
  ('OL-H-C13793126', 4, null),
  ('OL-H-OL803654W', 5, null),
  ('OL-H-OL3682386W', 6, null),
  ('OL-H-OL19010395W', 7, null),
  ('OL-H-OL27813631W', 8, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'homem-aranha') c;

-- Batman e Gotham (32)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('batman', 'Batman e Gotham', 'Da origem à velhice: as histórias essenciais do Cavaleiro das Trevas e da cidade que ele protege.', 'herois', 105, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'batman');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-C6462744', 0, null),
  ('OL-H-C798282', 1, null),
  ('OL-H-OL3577222W', 2, null),
  ('OL-H-OL24546879W', 3, null),
  ('OL-H-C14566111', 4, null),
  ('OL-H-C7272035', 5, null),
  ('OL-H-C7249255', 6, null),
  ('OL-H-C2737891', 7, null),
  ('OL-H-C15270949', 8, null),
  ('OL-H-C1729381', 9, null),
  ('OL-H-C6746474', 10, null),
  ('OL-H-C12723929', 11, null),
  ('OL-H-C12724010', 12, null),
  ('OL-H-C798734', 13, null),
  ('OL-H-C11164823', 14, null),
  ('OL-H-C10322478', 15, null),
  ('OL-H-OL16455211W', 16, null),
  ('OL-H-OL818835W', 17, null),
  ('OL-H-OL19436889W', 18, null),
  ('OL-H-OL631626W', 19, null),
  ('OL-H-OL20160228W', 20, null),
  ('OL-H-OL19793804W', 21, null),
  ('OL-H-OL19971578W', 22, null),
  ('OL-H-OL19982216W', 23, null),
  ('OL-H-OL818837W', 24, null),
  ('OL-H-OL5753162W', 25, null),
  ('OL-H-OL20000755W', 26, null),
  ('OL-H-OL20015473W', 27, null),
  ('OL-H-OL16673213W', 28, null),
  ('OL-H-OL26239012W', 29, null),
  ('OL-H-OL646609W', 30, null),
  ('OL-H-OL631632W', 31, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'batman') c;

-- Superman (12)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('superman', 'Superman', 'O último filho de Krypton em suas melhores fases, da fazenda no Kansas à morte nas mãos de Apocalypse.', 'herois', 106, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'superman');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-OL6670905W', 0, null),
  ('OL-H-OL818828W', 1, null),
  ('OL-H-OL18858726W', 2, null),
  ('OL-H-OL39494789W', 3, null),
  ('OL-H-C748915', 4, null),
  ('OL-H-C12489744', 5, null),
  ('OL-H-C11959951', 6, null),
  ('OL-H-C15270250', 7, null),
  ('OL-H-OL2897784W', 8, null),
  ('OL-H-OL259477W', 9, null),
  ('OL-H-OL818837W', 10, null),
  ('OL-H-OL19960434W', 11, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'superman') c;

-- X-Men e Wolverine (13)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('x-men', 'X-Men e Wolverine', 'Mutantes odiados pelo mundo que defendem: da Fênix Negra à era de Krakoa, com as histórias solo do Wolverine.', 'herois', 107, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'x-men');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-C535780', 0, 'X-Men'),
  ('OL-H-OL21255333W', 1, 'X-Men'),
  ('OL-H-OL19940654W', 2, 'X-Men'),
  ('OL-H-C12414150', 3, 'X-Men'),
  ('OL-H-C6762539', 4, 'X-Men'),
  ('OL-H-C13704586', 5, 'X-Men'),
  ('OL-H-C9409849', 6, 'X-Men'),
  ('OL-H-OL21406995W', 7, 'X-Men'),
  ('OL-H-OL5749635W', 8, 'X-Men'),
  ('OL-H-C15166213', 9, 'Wolverine'),
  ('OL-H-C7469112', 10, 'Wolverine'),
  ('OL-H-C8459971', 11, 'Wolverine'),
  ('OL-H-OL17381060W', 12, 'Wolverine')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'x-men') c;

-- Vingadores e as guerras da Marvel (31)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('vingadores', 'Vingadores e as guerras da Marvel', 'Capitão América, Homem de Ferro, Thor, Hulk e os eventos que colocaram todos os heróis na mesma briga.', 'herois', 108, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'vingadores');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-OL5749615W', 0, 'Grandes eventos'),
  ('OL-H-OL20152083W', 1, 'Grandes eventos'),
  ('OL-H-C13639693', 2, 'Grandes eventos'),
  ('OL-H-C12952046', 3, 'Grandes eventos'),
  ('OL-H-C10157957', 4, 'Grandes eventos'),
  ('OL-H-C3360353', 5, 'Grandes eventos'),
  ('OL-H-OL21406995W', 6, 'Grandes eventos'),
  ('OL-H-OL21007421W', 7, 'Grandes eventos'),
  ('OL-H-OL20906755W', 8, 'Grandes eventos'),
  ('OL-H-OL19348121W', 9, 'Grandes eventos'),
  ('OL-H-OL2848718W', 10, 'Grandes eventos'),
  ('OL-H-OL20167150W', 11, 'Grandes eventos'),
  ('OL-H-OL4022339W', 12, 'Grandes eventos'),
  ('OL-H-OL19348008W', 13, 'Grandes eventos'),
  ('OL-H-OL17410783W', 14, 'Grandes eventos'),
  ('OL-H-OL20193250W', 15, 'Grandes eventos'),
  ('OL-H-C15271645', 16, 'Capitão América e Homem de Ferro'),
  ('OL-H-C7761647', 17, 'Capitão América e Homem de Ferro'),
  ('OL-H-OL21015963W', 18, 'Capitão América e Homem de Ferro'),
  ('OL-H-C8459964', 19, 'Thor'),
  ('OL-H-C8476371', 20, 'Thor'),
  ('OL-H-C7394677', 21, 'Hulk'),
  ('OL-H-C2626130', 22, 'Hulk'),
  ('OL-H-C7611706', 23, 'Hulk'),
  ('OL-H-C8813267', 24, 'Hulk'),
  ('OL-H-C10867142', 25, 'Gavião Arqueiro e Visão'),
  ('OL-H-C12818804', 26, 'Gavião Arqueiro e Visão'),
  ('OL-H-OL21212543W', 27, 'Gavião Arqueiro e Visão'),
  ('OL-H-OL19348007W', 28, 'Gavião Arqueiro e Visão'),
  ('OL-H-OL45940982W', 29, 'Gavião Arqueiro e Visão'),
  ('OL-H-OL20209920W', 30, 'Gavião Arqueiro e Visão')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'vingadores') c;

-- Liga da Justiça e as grandes crises (24)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('liga-da-justica', 'Liga da Justiça e as grandes crises', 'Os maiores heróis da DC juntos, e as crises que destruíram e refizeram o universo deles.', 'herois', 109, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'liga-da-justica');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-C12297587', 0, 'Liga da Justiça'),
  ('OL-H-C4639548', 1, 'Liga da Justiça'),
  ('OL-H-C798331', 2, 'Liga da Justiça'),
  ('OL-H-C15271587', 3, 'Liga da Justiça'),
  ('OL-H-OL1646670W', 4, 'Liga da Justiça'),
  ('OL-H-C15270721', 5, 'Liga da Justiça'),
  ('OL-H-OL4022340W', 6, 'Liga da Justiça'),
  ('OL-H-OL20224855W', 7, 'Liga da Justiça'),
  ('OL-H-OL3678390W', 8, 'Liga da Justiça'),
  ('OL-H-OL26272002W', 9, 'Liga da Justiça'),
  ('OL-H-OL3038467W', 10, 'Liga da Justiça'),
  ('OL-H-OL2564992W', 11, 'Crises'),
  ('OL-H-C749260', 12, 'Crises'),
  ('OL-H-C2737782', 13, 'Crises'),
  ('OL-H-C11631691', 14, 'Crises'),
  ('OL-H-C6456077', 15, 'Crises'),
  ('OL-H-OL20104633W', 16, 'Crises'),
  ('OL-H-C12649869', 17, 'Crises'),
  ('OL-H-OL2137049W', 18, 'Crises'),
  ('OL-H-OL20053555W', 19, 'Crises'),
  ('OL-H-OL19948408W', 20, 'Crises'),
  ('OL-H-OL20042287W', 21, 'Crises'),
  ('OL-H-OL20160279W', 22, 'Crises'),
  ('OL-H-OL20187186W', 23, 'Crises')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'liga-da-justica') c;

-- Outros super-heróis (21)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('outros-herois', 'Outros super-heróis', 'Heróis e vigilantes que vivem fora dos universos principais da Marvel e da DC.', 'herois', 110, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'outros-herois');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-OL34935101W', 0, null),
  ('OL-H-C7770912', 1, null),
  ('OL-H-OL20982033W', 2, null),
  ('OL-H-C15120639', 3, null),
  ('OL-H-C934840', 4, null),
  ('OL-H-OL21008180W', 5, null),
  ('OL-H-OL19348099W', 6, null),
  ('OL-H-OL858550W', 7, null),
  ('OL-H-C9106434', 8, null),
  ('OL-H-C798487', 9, null),
  ('OL-H-C12259104', 10, null),
  ('OL-H-OL34999467W', 11, null),
  ('OL-H-C798493', 12, null),
  ('OL-H-C882821', 13, null),
  ('OL-H-C749213', 14, null),
  ('OL-H-OL1871528W', 15, null),
  ('OL-H-C672610', 16, null),
  ('OL-H-C924660', 17, null),
  ('OL-H-OL17444737W', 18, null),
  ('OL-H-OL861444W', 19, null),
  ('OL-H-OL33785156W', 20, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'outros-herois') c;

-- Turma da Mônica (9)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('turma-da-monica', 'Turma da Mônica', 'Os gibis do bairro do Limoeiro e as versões da turma feitas por outros artistas brasileiros.', 'quadrinhos', 111, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'turma-da-monica');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-C7388197', 0, 'Gibis'),
  ('OL-H-OL46111735W', 1, 'Gibis'),
  ('OL-H-C15266771', 2, 'Gibis'),
  ('OL-H-OL16994971W', 3, 'Gibis'),
  ('OL-H-OL24351549W', 4, 'Gibis'),
  ('OL-H-OL24515533W', 5, 'Gibis'),
  ('OL-H-C10836102', 6, 'Graphic MSP'),
  ('OL-H-C10835475', 7, 'Graphic MSP'),
  ('OL-H-C10837885', 8, 'Graphic MSP')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'turma-da-monica') c;

-- HQs para ler aqui (4)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('hqs-para-ler-aqui', 'HQs para ler aqui', 'Os quadrinhos que abriram caminho para todos os outros. Já são de domínio público e abrem aqui no site, sem pagar nada.', 'quadrinhos', 112, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'hqs-para-ler-aqui');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-HQ-0001', 0, null),
  ('DP-HQ-0002', 1, null),
  ('DP-HQ-0003', 2, null),
  ('OL-H-C2128600', 3, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'hqs-para-ler-aqui') c;

-- HQs brasileiras (23)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('hqs-brasileiras', 'HQs brasileiras', 'Quadrinhos feitos por brasileiros: da resistência de Palmares ao cotidiano de hoje, passando pelos gibis de infância.', 'quadrinhos', 113, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'hqs-brasileiras');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('DP-HQ-0002', 0, 'As primeiras'),
  ('DP-HQ-0003', 1, 'As primeiras'),
  ('OL-H-OL24343941W', 2, 'Graphic novels'),
  ('OL-H-OL21191943W', 3, 'Graphic novels'),
  ('OL-H-OL19725747W', 4, 'Graphic novels'),
  ('OL-H-C12554062', 5, 'Graphic novels'),
  ('OL-H-OL24344876W', 6, 'Graphic novels'),
  ('OL-H-OL17318275W', 7, 'Graphic novels'),
  ('OL-H-C869460', 8, 'Graphic novels'),
  ('OL-H-C12369801', 9, 'Graphic novels'),
  ('OL-H-C10835504', 10, 'Graphic novels'),
  ('OL-H-C11455712', 11, 'Graphic novels'),
  ('OL-H-OL1731328W', 12, 'Para todas as idades'),
  ('OL-H-OL26415098W', 13, 'Para todas as idades'),
  ('OL-H-C7388197', 14, 'Para todas as idades'),
  ('OL-H-OL46111735W', 15, 'Para todas as idades'),
  ('OL-H-C15266771', 16, 'Para todas as idades'),
  ('OL-H-OL16994971W', 17, 'Para todas as idades'),
  ('OL-H-OL24351549W', 18, 'Para todas as idades'),
  ('OL-H-OL24515533W', 19, 'Para todas as idades'),
  ('OL-H-C10836102', 20, 'Para todas as idades'),
  ('OL-H-C10835475', 21, 'Para todas as idades'),
  ('OL-H-C10837885', 22, 'Para todas as idades')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'hqs-brasileiras') c;

-- Tirinhas e humor (25)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('tirinhas', 'Tirinhas e humor', 'Calvin, Mafalda, Garfield, Snoopy e outros personagens que nasceram nas páginas dos jornais.', 'quadrinhos', 114, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'tirinhas');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-OL3004166W', 0, null),
  ('OL-H-C1052097', 1, null),
  ('OL-H-C701781', 2, null),
  ('OL-H-OL25897W', 3, null),
  ('OL-H-C1052104', 4, null),
  ('OL-H-C6886621', 5, null),
  ('OL-H-C793564', 6, null),
  ('OL-H-C12619857', 7, null),
  ('OL-H-C12335145', 8, null),
  ('OL-H-C873606', 9, null),
  ('OL-H-C497392', 10, null),
  ('OL-H-C10866765', 11, null),
  ('OL-H-C2128600', 12, null),
  ('OL-H-OL16067408W', 13, null),
  ('OL-H-OL6812930W', 14, null),
  ('OL-H-OL18571841W', 15, null),
  ('OL-H-OL34956588W', 16, null),
  ('OL-H-OL5295775W', 17, null),
  ('OL-H-OL31748657W', 18, null),
  ('OL-H-OL4969190W', 19, null),
  ('OL-H-OL5729328W', 20, null),
  ('OL-H-OL15552542W', 21, null),
  ('OL-H-OL8556051W', 22, null),
  ('OL-H-OL2196060W', 23, null),
  ('OL-H-OL20190519W', 24, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'tirinhas') c;

-- Astérix, Tintim e os clássicos franco-belgas (10)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('asterix-e-tintim', 'Astérix, Tintim e os clássicos franco-belgas', 'Gauleses, repórteres, caubóis e viajantes do espaço: a escola de quadrinhos da França e da Bélgica.', 'quadrinhos', 115, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'asterix-e-tintim');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-OL17463775W', 0, null),
  ('OL-H-OL151089W', 1, null),
  ('OL-H-OL14936269W', 2, null),
  ('OL-H-C6466472', 3, null),
  ('OL-OL4383670W', 4, null),
  ('OL-OL267643W', 5, null),
  ('OL-H-C3235281', 6, null),
  ('OL-H-C987195', 7, null),
  ('OL-H-C10871443', 8, null),
  ('OL-H-C7756861', 9, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'asterix-e-tintim') c;

-- HQs da Europa (45)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('hqs-europeias', 'HQs da Europa', 'França, Itália, Espanha e Reino Unido: aventura, ficção científica e histórias de vida.', 'quadrinhos', 116, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'hqs-europeias');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-OL17463775W', 0, 'França e Bélgica'),
  ('OL-H-OL2499796W', 1, 'Itália'),
  ('OL-H-C877144', 2, 'Espanha'),
  ('OL-H-C12011964', 3, 'Reino Unido'),
  ('OL-H-OL5137687W', 4, 'França e Bélgica'),
  ('OL-H-OL17556605W', 5, 'França e Bélgica'),
  ('OL-H-OL151089W', 6, 'França e Bélgica'),
  ('OL-H-OL14936269W', 7, 'França e Bélgica'),
  ('OL-H-C6466472', 8, 'França e Bélgica'),
  ('OL-OL4383670W', 9, 'França e Bélgica'),
  ('OL-OL267643W', 10, 'França e Bélgica'),
  ('OL-H-C3235281', 11, 'França e Bélgica'),
  ('OL-H-C987195', 12, 'França e Bélgica'),
  ('OL-H-C10871443', 13, 'França e Bélgica'),
  ('OL-H-C7756861', 14, 'França e Bélgica'),
  ('OL-H-C814678', 15, 'França e Bélgica'),
  ('OL-H-C13860986', 16, 'França e Bélgica'),
  ('OL-H-OL21257669W', 17, 'França e Bélgica'),
  ('OL-H-C8849269', 18, 'França e Bélgica'),
  ('OL-H-C13162245', 19, 'França e Bélgica'),
  ('OL-H-C7436711', 20, 'França e Bélgica'),
  ('OL-H-C226917', 21, 'França e Bélgica'),
  ('OL-H-OL5735175W', 22, 'França e Bélgica'),
  ('OL-H-OL19671562W', 23, 'França e Bélgica'),
  ('OL-H-C8255284', 24, 'França e Bélgica'),
  ('OL-H-C226943', 25, 'França e Bélgica'),
  ('OL-H-C10845931', 26, 'França e Bélgica'),
  ('OL-H-C10533287', 27, 'França e Bélgica'),
  ('OL-H-OL9052552W', 28, 'Suíça'),
  ('OL-H-OL17556489W', 29, 'Suíça'),
  ('OL-H-C12140583', 30, 'Itália'),
  ('OL-H-C873636', 31, 'Itália'),
  ('OL-H-C7533006', 32, 'Itália'),
  ('OL-H-OL20702197W', 33, 'Itália'),
  ('OL-H-C7445643', 34, 'Espanha'),
  ('OL-H-C10886401', 35, 'Espanha'),
  ('OL-H-C12363001', 36, 'Espanha'),
  ('OL-H-C749210', 37, 'Reino Unido'),
  ('OL-H-C138728', 38, 'Reino Unido'),
  ('OL-OL17616846W', 39, 'Reino Unido'),
  ('OL-H-C12465478', 40, 'Reino Unido'),
  ('DP-HQ-0001', 41, 'Reino Unido'),
  ('OL-H-OL462804W', 42, 'Reino Unido'),
  ('OL-H-OL19355424W', 43, 'Reino Unido'),
  ('OL-H-OL3021337W', 44, 'Reino Unido')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'hqs-europeias') c;

-- HQs argentinas (4)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('hqs-argentinas', 'HQs argentinas', 'Da Mafalda ao Eternauta: humor e ficção científica dos nossos vizinhos.', 'quadrinhos', 117, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'hqs-argentinas');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-OL31241309W', 0, null),
  ('OL-H-C1052097', 1, null),
  ('OL-H-C9122589', 2, null),
  ('OL-H-C1052104', 3, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'hqs-argentinas') c;

-- Vertigo e o lado adulto da DC (27)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('vertigo', 'Vertigo e o lado adulto da DC', 'Fábulas, magia, guerra e fim do mundo: séries que saíram pelo selo Vertigo ou abriram caminho para ele.', 'quadrinhos', 118, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'vertigo');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-OL5748322W', 0, null),
  ('OL-H-C11277469', 1, null),
  ('OL-H-C797955', 2, null),
  ('OL-H-C749486', 3, null),
  ('OL-H-C7508162', 4, null),
  ('OL-H-C10551713', 5, null),
  ('OL-H-OL2897797W', 6, null),
  ('OL-H-OL858565W', 7, null),
  ('OL-H-OL5753154W', 8, null),
  ('OL-H-C12665868', 9, null),
  ('OL-H-C8523247', 10, null),
  ('OL-H-C1729413', 11, null),
  ('OL-H-C12947291', 12, null),
  ('OL-H-C748907', 13, null),
  ('OL-H-C13880794', 14, null),
  ('OL-H-C749131', 15, null),
  ('OL-H-C749516', 16, null),
  ('OL-H-C9258371', 17, null),
  ('OL-H-OL24343941W', 18, null),
  ('OL-H-C2737752', 19, null),
  ('OL-H-C7720166', 20, null),
  ('OL-H-C797928', 21, null),
  ('OL-H-OL679275W', 22, null),
  ('OL-H-OL5858907W', 23, null),
  ('OL-H-OL679322W', 24, null),
  ('OL-H-OL17091429W', 25, null),
  ('OL-H-OL858597W', 26, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'vertigo') c;

-- Alan Moore (11)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('alan-moore', 'Alan Moore', 'O roteirista inglês que mudou o que se esperava de uma história em quadrinhos.', 'quadrinhos', 119, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'alan-moore');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-OL2897798W', 0, null),
  ('OL-H-OL2897797W', 1, null),
  ('OL-H-OL2897784W', 2, null),
  ('OL-H-C9106434', 3, null),
  ('OL-H-C749210', 4, null),
  ('OL-H-C10551713', 5, null),
  ('OL-H-C2737891', 6, null),
  ('OL-H-C652474', 7, null),
  ('OL-H-OL34999467W', 8, null),
  ('OL-H-C798493', 9, null),
  ('OL-H-C882821', 10, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'alan-moore') c;

-- Frank Miller (9)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('frank-miller', 'Frank Miller', 'Sombra, chuva e violência: o autor que redefiniu o Batman e o Demolidor.', 'quadrinhos', 120, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'frank-miller');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-OL3577222W', 0, null),
  ('OL-H-C6462744', 1, null),
  ('OL-H-C7474185', 2, null),
  ('OL-H-OL17444413W', 3, null),
  ('OL-H-OL253462W', 4, null),
  ('OL-H-C661352', 5, null),
  ('OL-H-OL24616733W', 6, null),
  ('OL-H-C13749227', 7, null),
  ('OL-H-C798734', 8, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'frank-miller') c;

-- Jeff Lemire (7)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('jeff-lemire', 'Jeff Lemire', 'Do interior do Canadá ao espaço: famílias quebradas, solidão e ficção científica.', 'quadrinhos', 121, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'jeff-lemire');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-C11277469', 0, null),
  ('OL-H-C12649533', 1, null),
  ('OL-H-C15120639', 2, null),
  ('OL-H-C3033499', 3, null),
  ('OL-H-C7456321', 4, null),
  ('OL-H-C12731205', 5, null),
  ('OL-H-C10488823', 6, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'jeff-lemire') c;

-- Star Wars em ordem cronológica (21)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('star-wars', 'Star Wars em ordem cronológica', 'Da Alta República à queda do Império e além, na ordem em que a história acontece.', 'ordem-livros', 122, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'star-wars');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL24228313W', 0, 'Antes dos filmes'),
  ('OL-OL20077655W', 1, 'Antes dos filmes'),
  ('OL-C8084626', 2, 'A queda da República e o Império'),
  ('OL-OL17843491W', 3, 'A queda da República e o Império'),
  ('OL-OL20001829W', 4, 'A queda da República e o Império'),
  ('OL-OL17615042W', 5, 'A queda da República e o Império'),
  ('OL-OL17867847W', 6, 'A queda da República e o Império'),
  ('OL-OL19324556W', 7, 'A queda da República e o Império'),
  ('OL-C8571199', 8, 'A queda da República e o Império'),
  ('OL-OL19369714W', 9, 'Durante a guerra contra o Império'),
  ('OL-OL20131501W', 10, 'Durante a guerra contra o Império'),
  ('OL-H-C13956821', 11, 'Durante a guerra contra o Império'),
  ('OL-OL29402358W', 12, 'Depois da vitória'),
  ('OL-OL17340195W', 13, 'Depois da vitória'),
  ('OL-OL19627215W', 14, 'Depois da vitória'),
  ('OL-C10885187', 15, 'Legends: a outra linha do tempo'),
  ('OL-OL16576791W', 16, 'Legends: a outra linha do tempo'),
  ('OL-OL19090047W', 17, 'Legends: a outra linha do tempo'),
  ('OL-OL3093029W', 18, 'Legends: a outra linha do tempo'),
  ('OL-H-C9833301', 19, 'Legends: a outra linha do tempo'),
  ('OL-OL17081053W', 20, 'Para rir')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'star-wars') c;

-- Ficção científica em HQ (26)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('hqs-ficcao-cientifica', 'Ficção científica em HQ', 'Viagens no tempo, robôs, naves e futuros que deram errado.', 'quadrinhos', 123, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'hqs-ficcao-cientifica');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-OL20026390W', 0, null),
  ('OL-H-C12649533', 1, null),
  ('OL-H-OL24344304W', 2, null),
  ('OL-H-OL31241309W', 3, null),
  ('OL-H-C7865727', 4, null),
  ('OL-H-C11368837', 5, null),
  ('OL-H-C12750523', 6, null),
  ('OL-H-C9254455', 7, null),
  ('OL-H-C7436711', 8, null),
  ('OL-H-C7756861', 9, null),
  ('OL-H-OL21257669W', 10, null),
  ('OL-H-C13860986', 11, null),
  ('OL-H-C814678', 12, null),
  ('OL-H-C749210', 13, null),
  ('OL-H-C12011964', 14, null),
  ('OL-OL17616846W', 15, null),
  ('OL-H-C11277469', 16, null),
  ('OL-H-C749516', 17, null),
  ('OL-H-C7397111', 18, null),
  ('OL-H-OL253462W', 19, null),
  ('OL-H-OL19761147W', 20, null),
  ('OL-H-OL640819W', 21, null),
  ('OL-H-OL22298080W', 22, null),
  ('OL-H-OL17551145W', 23, null),
  ('OL-H-OL17091429W', 24, null),
  ('OL-H-OL15668870W', 25, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'hqs-ficcao-cientifica') c;

-- Fantasia e aventura em HQ (26)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('hqs-fantasia', 'Fantasia e aventura em HQ', 'Espadas, deuses, dragões e mundos inventados.', 'quadrinhos', 124, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'hqs-fantasia');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-OL15728824W', 0, null),
  ('OL-H-C8795714', 1, null),
  ('OL-H-C2420582', 2, null),
  ('OL-H-OL5748322W', 3, null),
  ('OL-H-C8746080', 4, null),
  ('OL-H-OL17274040W', 5, null),
  ('OL-H-C12154751', 6, null),
  ('OL-H-C8987819', 7, null),
  ('OL-H-C7639627', 8, null),
  ('OL-H-C13749227', 9, null),
  ('OL-H-C797955', 10, null),
  ('OL-H-C798493', 11, null),
  ('OL-H-C7533006', 12, null),
  ('OL-H-OL16484573W', 13, null),
  ('OL-H-C2128600', 14, null),
  ('OL-H-C7368687', 15, null),
  ('OL-H-OL2499796W', 16, null),
  ('OL-H-OL5295775W', 17, null),
  ('OL-H-OL2128696W', 18, null),
  ('OL-H-OL8556051W', 19, null),
  ('OL-H-OL16665845W', 20, null),
  ('OL-H-OL19714040W', 21, null),
  ('OL-H-OL22298080W', 22, null),
  ('OL-H-OL24219093W', 23, null),
  ('OL-H-OL8505490W', 24, null),
  ('OL-H-OL17061398W', 25, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'hqs-fantasia') c;

-- Terror, crime e mistério em HQ (33)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('hqs-terror-e-crime', 'Terror, crime e mistério em HQ', 'Detetives, cidades malditas, monstros e conspirações.', 'quadrinhos', 125, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'hqs-terror-e-crime');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-C10488823', 0, 'Terror e sobrenatural'),
  ('OL-H-C12705638', 1, 'Terror e sobrenatural'),
  ('OL-H-C8263418', 2, 'Terror e sobrenatural'),
  ('OL-H-OL8548335W', 3, 'Terror e sobrenatural'),
  ('OL-H-OL13453816W', 4, 'Terror e sobrenatural'),
  ('OL-H-C12705637', 5, 'Terror e sobrenatural'),
  ('OL-H-C12247778', 6, 'Terror e sobrenatural'),
  ('OL-H-C10950024', 7, 'Terror e sobrenatural'),
  ('OL-H-C8982849', 8, 'Terror e sobrenatural'),
  ('OL-H-C873636', 9, 'Terror e sobrenatural'),
  ('OL-H-C9122589', 10, 'Terror e sobrenatural'),
  ('OL-H-OL679358W', 11, 'Terror e sobrenatural'),
  ('OL-H-C10551713', 12, 'Terror e sobrenatural'),
  ('OL-H-C9258371', 13, 'Terror e sobrenatural'),
  ('OL-H-OL17321978W', 14, 'Terror e sobrenatural'),
  ('OL-H-OL19765030W', 15, 'Terror e sobrenatural'),
  ('OL-H-OL858597W', 16, 'Terror e sobrenatural'),
  ('OL-H-C877144', 17, 'Crime e conspiração'),
  ('OL-H-C10833148', 18, 'Crime e conspiração'),
  ('OL-H-C11164823', 19, 'Crime e conspiração'),
  ('OL-H-C652474', 20, 'Crime e conspiração'),
  ('OL-H-OL24616733W', 21, 'Crime e conspiração'),
  ('OL-H-C1464857', 22, 'Crime e conspiração'),
  ('OL-H-C7784324', 23, 'Crime e conspiração'),
  ('OL-H-C8890988', 24, 'Crime e conspiração'),
  ('OL-H-C14321288', 25, 'Crime e conspiração'),
  ('OL-H-C7866728', 26, 'Crime e conspiração'),
  ('OL-H-C181855', 27, 'Crime e conspiração'),
  ('OL-H-C14388898', 28, 'Crime e conspiração'),
  ('OL-H-OL6812930W', 29, 'Crime e conspiração'),
  ('OL-H-OL5858907W', 30, 'Crime e conspiração'),
  ('OL-H-OL24343840W', 31, 'Crime e conspiração'),
  ('OL-H-OL3021337W', 32, 'Crime e conspiração')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'hqs-terror-e-crime') c;

-- Faroeste em HQ (5)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('hqs-faroeste', 'Faroeste em HQ', 'Duelos, poeira e estrada: do faroeste clássico ao fantástico.', 'quadrinhos', 126, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'hqs-faroeste');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-C12140583', 0, null),
  ('OL-H-C10871443', 1, null),
  ('OL-H-OL14936269W', 2, null),
  ('OL-H-C7865725', 3, null),
  ('OL-H-C12750523', 4, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'hqs-faroeste') c;

-- Memórias e reportagens em HQ (54)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('hqs-vida-real', 'Memórias e reportagens em HQ', 'Histórias reais desenhadas: guerras, prisões, doenças, famílias e viagens.', 'quadrinhos', 127, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'hqs-vida-real');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-OL2056818W', 0, 'Guerra, política e história'),
  ('OL-H-OL5735175W', 1, 'Guerra, política e história'),
  ('OL-H-C9245184', 2, 'Guerra, política e história'),
  ('OL-OL19880287W', 3, 'Guerra, política e história'),
  ('OL-H-C10485730', 4, 'Guerra, política e história'),
  ('OL-H-C943967', 5, 'Guerra, política e história'),
  ('OL-H-C11881150', 6, 'Guerra, política e história'),
  ('OL-H-C10886401', 7, 'Guerra, política e história'),
  ('OL-H-OL2056812W', 8, 'Guerra, política e história'),
  ('OL-H-OL462804W', 9, 'Guerra, política e história'),
  ('OL-H-OL26416223W', 10, 'Guerra, política e história'),
  ('OL-H-OL17556605W', 11, 'Guerra, política e história'),
  ('OL-H-OL1871582W', 12, 'Guerra, política e história'),
  ('OL-H-OL17333000W', 13, 'Guerra, política e história'),
  ('OL-H-OL21068428W', 14, 'Guerra, política e história'),
  ('OL-H-OL5876901W', 15, 'Reportagem e viagem'),
  ('OL-H-C9347628', 16, 'Reportagem e viagem'),
  ('OL-H-C10010615', 17, 'Reportagem e viagem'),
  ('OL-H-C6873537', 18, 'Reportagem e viagem'),
  ('OL-H-C943963', 19, 'Reportagem e viagem'),
  ('OL-H-C8044487', 20, 'Reportagem e viagem'),
  ('OL-H-OL16807979W', 21, 'Reportagem e viagem'),
  ('OL-H-OL20702197W', 22, 'Reportagem e viagem'),
  ('OL-H-OL8026699W', 23, 'Reportagem e viagem'),
  ('OL-H-OL1835957W', 24, 'Memórias'),
  ('OL-H-OL5754211W', 25, 'Memórias'),
  ('OL-H-C7246401', 26, 'Memórias'),
  ('OL-H-OL19671562W', 27, 'Memórias'),
  ('OL-H-C226943', 28, 'Memórias'),
  ('OL-H-OL9052552W', 29, 'Memórias'),
  ('OL-H-C10845931', 30, 'Memórias'),
  ('OL-H-C7337268', 31, 'Memórias'),
  ('OL-H-C12354379', 32, 'Memórias'),
  ('OL-OL21337755W', 33, 'Memórias'),
  ('OL-H-C138728', 34, 'Memórias'),
  ('OL-H-C13964969', 35, 'Memórias'),
  ('OL-H-OL8756330W', 36, 'Memórias'),
  ('OL-H-C7370154', 37, 'Memórias'),
  ('OL-H-C8788696', 38, 'Memórias'),
  ('OL-H-C14388898', 39, 'Memórias'),
  ('OL-H-C7246060', 40, 'Memórias'),
  ('OL-H-OL5735184W', 41, 'Memórias'),
  ('OL-H-OL27043624W', 42, 'Memórias'),
  ('OL-H-OL5429009W', 43, 'Memórias'),
  ('OL-H-OL24343840W', 44, 'Memórias'),
  ('OL-H-OL19707626W', 45, 'Memórias'),
  ('OL-H-OL20757578W', 46, 'Memórias'),
  ('OL-H-OL3469982W', 47, 'Memórias'),
  ('OL-H-OL19668251W', 48, 'Memórias'),
  ('OL-H-OL2979890W', 49, 'Memórias'),
  ('OL-H-OL17063121W', 50, 'Memórias'),
  ('OL-H-OL19717197W', 51, 'Memórias'),
  ('OL-H-OL20438019W', 52, 'Memórias'),
  ('OL-H-OL20017169W', 53, 'Memórias')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'hqs-vida-real') c;

-- HQs para jovens leitores (44)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('hqs-jovens', 'HQs para jovens leitores', 'Escola, amizade, primeiro amor e aventura, para quem está começando nos quadrinhos.', 'quadrinhos', 128, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'hqs-jovens');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-OL8756330W', 0, 'Escola e amizade'),
  ('OL-H-C12355597', 1, 'Escola e amizade'),
  ('OL-H-C11327078', 2, 'Escola e amizade'),
  ('OL-H-C7337268', 3, 'Escola e amizade'),
  ('OL-H-C12360868', 4, 'Escola e amizade'),
  ('OL-H-C7370154', 5, 'Escola e amizade'),
  ('OL-H-C8788696', 6, 'Escola e amizade'),
  ('OL-H-C10134498', 7, 'Escola e amizade'),
  ('OL-H-OL17635402W', 8, 'Escola e amizade'),
  ('OL-H-OL20757578W', 9, 'Escola e amizade'),
  ('OL-H-OL19664911W', 10, 'Escola e amizade'),
  ('OL-H-OL17063121W', 11, 'Escola e amizade'),
  ('OL-H-OL17814971W', 12, 'Escola e amizade'),
  ('OL-H-OL20454313W', 13, 'Escola e amizade'),
  ('OL-H-OL20438019W', 14, 'Escola e amizade'),
  ('OL-H-C2420582', 15, 'Aventura e fantasia'),
  ('OL-H-OL15728824W', 16, 'Aventura e fantasia'),
  ('OL-H-OL17274040W', 17, 'Aventura e fantasia'),
  ('OL-H-C7368687', 18, 'Aventura e fantasia'),
  ('OL-H-C7894142', 19, 'Aventura e fantasia'),
  ('OL-H-C7888940', 20, 'Aventura e fantasia'),
  ('OL-H-OL679358W', 21, 'Aventura e fantasia'),
  ('OL-H-C7411146', 22, 'Aventura e fantasia'),
  ('OL-H-C8765380', 23, 'Aventura e fantasia'),
  ('OL-H-OL17112701W', 24, 'Aventura e fantasia'),
  ('OL-H-OL679344W', 25, 'Aventura e fantasia'),
  ('OL-H-OL640819W', 26, 'Aventura e fantasia'),
  ('OL-H-OL19714040W', 27, 'Aventura e fantasia'),
  ('OL-H-OL2196060W', 28, 'Aventura e fantasia'),
  ('OL-H-OL21334300W', 29, 'Aventura e fantasia'),
  ('OL-H-OL15668870W', 30, 'Aventura e fantasia'),
  ('OL-H-OL21865438W', 31, 'Aventura e fantasia'),
  ('OL-H-OL17061398W', 32, 'Aventura e fantasia'),
  ('OL-H-OL20354498W', 33, 'Primeiro amor e vida adulta'),
  ('OL-H-C12293430', 34, 'Primeiro amor e vida adulta'),
  ('OL-OL20155012W', 35, 'Primeiro amor e vida adulta'),
  ('OL-H-C15162174', 36, 'Primeiro amor e vida adulta'),
  ('OL-H-OL5859250W', 37, 'Primeiro amor e vida adulta'),
  ('OL-H-C9395952', 38, 'Primeiro amor e vida adulta'),
  ('OL-H-C9254455', 39, 'Primeiro amor e vida adulta'),
  ('OL-H-OL17539123W', 40, 'Primeiro amor e vida adulta'),
  ('OL-H-OL20026956W', 41, 'Primeiro amor e vida adulta'),
  ('OL-H-OL24219093W', 42, 'Primeiro amor e vida adulta'),
  ('OL-H-OL20760827W', 43, 'Primeiro amor e vida adulta')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'hqs-jovens') c;

-- Graphic novels autorais (29)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('graphic-novels', 'Graphic novels autorais', 'Livros em quadrinhos sobre gente comum, memória, cidades e solidão, de autores com voz própria.', 'quadrinhos', 129, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'graphic-novels');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-H-C7401081', 0, null),
  ('OL-H-C5984628', 1, null),
  ('OL-H-C1230299', 2, null),
  ('OL-H-OL1871604W', 3, null),
  ('OL-H-C873630', 4, null),
  ('OL-H-C791370', 5, null),
  ('OL-H-C10151081', 6, null),
  ('OL-H-C8502530', 7, null),
  ('OL-H-OL24343941W', 8, null),
  ('OL-H-C3033499', 9, null),
  ('OL-H-C7456321', 10, null),
  ('OL-H-C11978682', 11, null),
  ('OL-H-C8993851', 12, null),
  ('OL-H-C9247144', 13, null),
  ('OL-H-C8838123', 14, null),
  ('OL-H-C2102050', 15, null),
  ('OL-H-C6392248', 16, null),
  ('OL-H-C139070', 17, null),
  ('OL-H-C12514768', 18, null),
  ('OL-H-C9324384', 19, null),
  ('OL-H-C12363001', 20, null),
  ('OL-H-C12369801', 21, null),
  ('OL-H-C6285319', 22, null),
  ('OL-H-C181855', 23, null),
  ('OL-H-OL276032W', 24, null),
  ('OL-H-OL5429009W', 25, null),
  ('OL-H-OL26416223W', 26, null),
  ('OL-H-OL19707626W', 27, null),
  ('OL-H-OL35729334W', 28, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'graphic-novels') c;

-- Sucessos da Shonen Jump (59)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('shonen-jump', 'Sucessos da Shonen Jump', 'Séries que saíram na revista mais famosa do Japão, da era de Dragon Ball à de Jujutsu Kaisen.', 'mangas', 130, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'shonen-jump');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-M-C1020563', 0, 'Fenômenos'),
  ('OL-M-OL17549291W', 1, 'Fenômenos'),
  ('OL-M-OL5752790W', 2, 'Fenômenos'),
  ('OL-M-C9364005', 3, 'Fenômenos'),
  ('OL-M-OL8756207W', 4, 'Fenômenos'),
  ('OL-M-OL8756309W', 5, 'Fenômenos'),
  ('OL-M-OL20644916W', 6, 'Fenômenos'),
  ('OL-M-OL19664578W', 7, 'Fenômenos'),
  ('OL-M-C2231165', 8, 'Fenômenos'),
  ('OL-M-OL34314636W', 9, 'Fenômenos'),
  ('OL-M-C5274348', 10, 'Anos 80 e 90'),
  ('OL-M-OL8215114W', 11, 'Anos 80 e 90'),
  ('OL-M-C8537510', 12, 'Anos 80 e 90'),
  ('OL-M-OL8783725W', 13, 'Anos 80 e 90'),
  ('OL-M-OL8756154W', 14, 'Anos 80 e 90'),
  ('OL-M-C10605816', 15, 'Anos 80 e 90'),
  ('OL-M-C738313', 16, 'Anos 80 e 90'),
  ('OL-M-OL34935177W', 17, 'Anos 80 e 90'),
  ('OL-M-C11416604', 18, 'Anos 80 e 90'),
  ('OL-M-C13756124', 19, 'Anos 80 e 90'),
  ('OL-M-C3235041', 20, 'Anos 80 e 90'),
  ('OL-M-OL8400756W', 21, 'Anos 80 e 90'),
  ('OL-M-OL8215842W', 22, 'Anos 80 e 90'),
  ('OL-M-C765558', 23, 'Anos 80 e 90'),
  ('OL-M-C863188', 24, 'Anos 80 e 90'),
  ('OL-M-C863495', 25, 'Anos 80 e 90'),
  ('OL-M-OL34755060W', 26, 'Anos 80 e 90'),
  ('OL-M-C765557', 27, 'Anos 2000'),
  ('OL-M-C765281', 28, 'Anos 2000'),
  ('OL-M-OL8783636W', 29, 'Anos 2000'),
  ('OL-M-C863551', 30, 'Anos 2000'),
  ('OL-M-OL15350750W', 31, 'Anos 2000'),
  ('OL-M-C14023104', 32, 'Anos 2000'),
  ('OL-M-C13270588', 33, 'Anos 2000'),
  ('OL-M-C765226', 34, 'Anos 2000'),
  ('OL-M-C2806170', 35, 'Anos 2000'),
  ('OL-M-C863163', 36, 'Anos 2000'),
  ('OL-M-OL8783142W', 37, 'Anos 2000'),
  ('OL-M-OL9017508W', 38, 'Anos 2000'),
  ('OL-M-OL17376391W', 39, 'Anos 2000'),
  ('OL-M-C10053189', 40, 'De 2010 em diante'),
  ('OL-M-C15245589', 41, 'De 2010 em diante'),
  ('OL-M-OL19743710W', 42, 'De 2010 em diante'),
  ('OL-M-OL37805541W', 43, 'De 2010 em diante'),
  ('OL-M-C8536178', 44, 'De 2010 em diante'),
  ('OL-M-C12102647', 45, 'De 2010 em diante'),
  ('OL-M-C12748278', 46, 'De 2010 em diante'),
  ('OL-M-C13914479', 47, 'De 2010 em diante'),
  ('OL-M-C13007378', 48, 'De 2010 em diante'),
  ('OL-M-C13481476', 49, 'De 2010 em diante'),
  ('OL-M-OL20846536W', 50, 'De 2010 em diante'),
  ('OL-M-OL3936552W', 51, 'De 2010 em diante'),
  ('OL-M-OL20033436W', 52, 'De 2010 em diante'),
  ('OL-M-OL34848204W', 53, 'De 2010 em diante'),
  ('OL-M-OL38010701W', 54, 'De 2010 em diante'),
  ('OL-M-OL26664167W', 55, 'De 2010 em diante'),
  ('OL-M-OL25316194W', 56, 'De 2010 em diante'),
  ('OL-M-OL38406047W', 57, 'De 2010 em diante'),
  ('OL-M-OL21715062W', 58, 'De 2010 em diante')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'shonen-jump') c;

-- Ação e batalhas (67)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('mangas-de-acao', 'Ação e batalhas', 'Lutas, poderes e equipes improváveis, de séries que saíram em outras revistas.', 'mangas', 131, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'mangas-de-acao');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-M-C7471058', 0, null),
  ('OL-M-C863658', 1, null),
  ('OL-M-OL34757318W', 2, null),
  ('OL-M-OL27275924W', 3, null),
  ('OL-M-OL5854143W', 4, null),
  ('OL-M-OL28774007W', 5, null),
  ('OL-M-C15098056', 6, null),
  ('OL-M-OL28182294W', 7, null),
  ('OL-M-OL34934506W', 8, null),
  ('OL-M-C11887712', 9, null),
  ('OL-M-OL17436362W', 10, null),
  ('OL-M-OL20078191W', 11, null),
  ('OL-M-OL31956405W', 12, null),
  ('OL-M-OL26265537W', 13, null),
  ('OL-M-C8538470', 14, null),
  ('OL-M-OL21194021W', 15, null),
  ('OL-M-C1992662', 16, null),
  ('OL-M-OL8211773W', 17, null),
  ('OL-M-C4981251', 18, null),
  ('OL-M-C13986207', 19, null),
  ('OL-M-C13351444', 20, null),
  ('OL-M-C1321078', 21, null),
  ('OL-M-C14061876', 22, null),
  ('OL-M-C863071', 23, null),
  ('OL-M-C863642', 24, null),
  ('OL-M-C15226684', 25, null),
  ('OL-M-C7667541', 26, null),
  ('OL-M-C9026634', 27, null),
  ('OL-M-OL8494042W', 28, null),
  ('OL-M-C758621', 29, null),
  ('OL-M-C1040817', 30, null),
  ('OL-M-C865427', 31, null),
  ('OL-M-C863220', 32, null),
  ('OL-M-C13945698', 33, null),
  ('OL-M-C10509811', 34, null),
  ('OL-M-C12044993', 35, null),
  ('OL-M-OL17562060W', 36, null),
  ('OL-M-C14055733', 37, null),
  ('OL-M-C765229', 38, null),
  ('OL-M-OL8494153W', 39, null),
  ('OL-M-C7845205', 40, null),
  ('OL-M-C14435483', 41, null),
  ('OL-M-C869453', 42, null),
  ('OL-M-OL34753253W', 43, null),
  ('OL-M-OL24355041W', 44, null),
  ('OL-M-OL37874137W', 45, null),
  ('OL-M-OL20033436W', 46, null),
  ('OL-M-OL38056565W', 47, null),
  ('OL-M-OL34755068W', 48, null),
  ('OL-M-OL8981645W', 49, null),
  ('OL-M-OL37439927W', 50, null),
  ('OL-M-OL17440430W', 51, null),
  ('OL-M-OL9017508W', 52, null),
  ('OL-M-OL38010701W', 53, null),
  ('OL-M-OL8783659W', 54, null),
  ('OL-M-OL5855357W', 55, null),
  ('OL-M-OL5855009W', 56, null),
  ('OL-M-OL15267703W', 57, null),
  ('OL-M-OL8897521W', 58, null),
  ('OL-M-OL35247912W', 59, null),
  ('OL-M-OL8783829W', 60, null),
  ('OL-M-OL34262479W', 61, null),
  ('OL-M-OL35077918W', 62, null),
  ('OL-M-OL21715062W', 63, null),
  ('OL-M-OL17526743W', 64, null),
  ('OL-M-OL24166342W', 65, null),
  ('OL-M-OL17540489W', 66, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'mangas-de-acao') c;

-- Dragon Ball e Akira Toriyama (4)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('dragon-ball', 'Dragon Ball e Akira Toriyama', 'Goku, a robô Arale e o deserto de Sand Land: os mundos de Akira Toriyama.', 'mangas', 132, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'dragon-ball');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-M-OL5752790W', 0, null),
  ('OL-M-OL5752944W', 1, null),
  ('OL-M-OL34935177W', 2, null),
  ('OL-M-C863163', 3, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'dragon-ball') c;

-- Fantasia e outros mundos (76)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('mangas-de-fantasia', 'Fantasia e outros mundos', 'Masmorras, magia, deuses e gente comum que acorda em outro mundo.', 'mangas', 133, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'mangas-de-fantasia');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-M-OL24468510W', 0, 'Magia e aventura'),
  ('OL-M-C13007388', 1, 'Magia e aventura'),
  ('OL-M-C8793296', 2, 'Magia e aventura'),
  ('OL-M-OL19755550W', 3, 'Magia e aventura'),
  ('OL-M-OL8988597W', 4, 'Magia e aventura'),
  ('OL-M-OL19625957W', 5, 'Magia e aventura'),
  ('OL-M-C13482133', 6, 'Magia e aventura'),
  ('OL-M-C11898369', 7, 'Magia e aventura'),
  ('OL-M-C765558', 8, 'Magia e aventura'),
  ('OL-M-C5259774', 9, 'Magia e aventura'),
  ('OL-M-C13749582', 10, 'Magia e aventura'),
  ('OL-M-C13195542', 11, 'Magia e aventura'),
  ('OL-M-OL25746967W', 12, 'Magia e aventura'),
  ('OL-M-OL8993346W', 13, 'Magia e aventura'),
  ('OL-M-OL8214693W', 14, 'Magia e aventura'),
  ('OL-M-OL9786483W', 15, 'Magia e aventura'),
  ('OL-M-OL20007237W', 16, 'Magia e aventura'),
  ('OL-M-OL8783659W', 17, 'Magia e aventura'),
  ('OL-M-OL34312054W', 18, 'Magia e aventura'),
  ('OL-M-OL19712076W', 19, 'Magia e aventura'),
  ('OL-M-OL25316194W', 20, 'Magia e aventura'),
  ('OL-M-OL5769568W', 21, 'Magia e aventura'),
  ('OL-M-OL19731995W', 22, 'Magia e aventura'),
  ('OL-M-OL34755084W', 23, 'Magia e aventura'),
  ('OL-M-OL38406047W', 24, 'Magia e aventura'),
  ('OL-M-OL8783829W', 25, 'Magia e aventura'),
  ('OL-M-OL19751435W', 26, 'Magia e aventura'),
  ('OL-M-OL5750858W', 27, 'Magia e aventura'),
  ('OL-M-OL24166342W', 28, 'Magia e aventura'),
  ('OL-M-OL19751209W', 29, 'Magia e aventura'),
  ('OL-M-OL35032977W', 30, 'Magia e aventura'),
  ('OL-M-OL19728128W', 31, 'Magia e aventura'),
  ('OL-M-OL35247032W', 32, 'Magia e aventura'),
  ('OL-M-OL20006893W', 33, 'Magia e aventura'),
  ('OL-M-OL17927793W', 34, 'Magia e aventura'),
  ('OL-M-C8220584', 35, 'Preso em outro mundo'),
  ('OL-M-C15262569', 36, 'Preso em outro mundo'),
  ('OL-M-C8778453', 37, 'Preso em outro mundo'),
  ('OL-M-C8537565', 38, 'Preso em outro mundo'),
  ('OL-M-C13151345', 39, 'Preso em outro mundo'),
  ('OL-M-C10168934', 40, 'Preso em outro mundo'),
  ('OL-M-OL24564982W', 41, 'Preso em outro mundo'),
  ('OL-M-OL28712827W', 42, 'Preso em outro mundo'),
  ('OL-M-C6948451', 43, 'Espíritos, vampiros e demônios'),
  ('OL-M-C6392280', 44, 'Espíritos, vampiros e demônios'),
  ('OL-M-C7708111', 45, 'Espíritos, vampiros e demônios'),
  ('OL-M-C13260273', 46, 'Espíritos, vampiros e demônios'),
  ('OL-M-C8747742', 47, 'Espíritos, vampiros e demônios'),
  ('OL-M-C765337', 48, 'Espíritos, vampiros e demônios'),
  ('OL-M-C12039964', 49, 'Espíritos, vampiros e demônios'),
  ('OL-M-C9639079', 50, 'Espíritos, vampiros e demônios'),
  ('OL-M-OL8211773W', 51, 'Espíritos, vampiros e demônios'),
  ('OL-M-C813422', 52, 'Espíritos, vampiros e demônios'),
  ('OL-M-C13133807', 53, 'Espíritos, vampiros e demônios'),
  ('OL-M-C3064406', 54, 'Espíritos, vampiros e demônios'),
  ('OL-M-C11251124', 55, 'Espíritos, vampiros e demônios'),
  ('OL-M-C8951360', 56, 'Espíritos, vampiros e demônios'),
  ('OL-M-C5274407', 57, 'Espíritos, vampiros e demônios'),
  ('OL-M-OL9213483W', 58, 'Espíritos, vampiros e demônios'),
  ('OL-M-OL46962131W', 59, 'Espíritos, vampiros e demônios'),
  ('OL-M-OL19283473W', 60, 'Espíritos, vampiros e demônios'),
  ('OL-M-OL26050012W', 61, 'Espíritos, vampiros e demônios'),
  ('OL-M-OL19717764W', 62, 'Espíritos, vampiros e demônios'),
  ('OL-M-OL8783045W', 63, 'Espíritos, vampiros e demônios'),
  ('OL-M-OL34989133W', 64, 'Espíritos, vampiros e demônios'),
  ('OL-M-OL17376391W', 65, 'Espíritos, vampiros e demônios'),
  ('OL-M-OL5855009W', 66, 'Espíritos, vampiros e demônios'),
  ('OL-M-OL20009103W', 67, 'Espíritos, vampiros e demônios'),
  ('OL-M-OL9496056W', 68, 'Espíritos, vampiros e demônios'),
  ('OL-M-OL9000793W', 69, 'Espíritos, vampiros e demônios'),
  ('OL-M-OL34262479W', 70, 'Espíritos, vampiros e demônios'),
  ('OL-M-OL35077918W', 71, 'Espíritos, vampiros e demônios'),
  ('OL-M-OL17526743W', 72, 'Espíritos, vampiros e demônios'),
  ('OL-M-OL26084076W', 73, 'Espíritos, vampiros e demônios'),
  ('OL-M-OL8214685W', 74, 'Espíritos, vampiros e demônios'),
  ('OL-M-OL25316193W', 75, 'Espíritos, vampiros e demônios')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'mangas-de-fantasia') c;

-- Ficção científica e robôs (47)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('mangas-de-ficcao-cientifica', 'Ficção científica e robôs', 'Do primeiro robô de Tezuka à Neo-Tóquio de Akira: máquinas, espaço e futuro.', 'mangas', 134, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'mangas-de-ficcao-cientifica');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-M-OL8463012W', 0, null),
  ('OL-M-C863333', 1, null),
  ('OL-M-OL8860064W', 2, null),
  ('OL-M-C1020574', 3, null),
  ('OL-M-C957027', 4, null),
  ('OL-M-OL3963416W', 5, null),
  ('OL-M-OL20014938W', 6, null),
  ('OL-M-C7578556', 7, null),
  ('OL-M-OL37805541W', 8, null),
  ('OL-M-C7836156', 9, null),
  ('OL-M-C12656630', 10, null),
  ('OL-M-C8750524', 11, null),
  ('OL-M-OL8494042W', 12, null),
  ('OL-M-OL15114954W', 13, null),
  ('OL-M-C5274021', 14, null),
  ('OL-M-C865752', 15, null),
  ('OL-M-C14433237', 16, null),
  ('OL-M-C2958408', 17, null),
  ('OL-M-C2958415', 18, null),
  ('OL-M-C992332', 19, null),
  ('OL-M-C758565', 20, null),
  ('OL-M-OL5750784W', 21, null),
  ('OL-M-OL22706333W', 22, null),
  ('OL-M-C874491', 23, null),
  ('OL-M-C13926492', 24, null),
  ('OL-M-C8746604', 25, null),
  ('OL-M-C10205805', 26, null),
  ('OL-M-OL20033436W', 27, null),
  ('OL-M-OL20078213W', 28, null),
  ('OL-M-OL20049306W', 29, null),
  ('OL-M-OL8752813W', 30, null),
  ('OL-M-OL8897529W', 31, null),
  ('OL-M-OL20148690W', 32, null),
  ('OL-M-OL8752718W', 33, null),
  ('OL-M-OL27281407W', 34, null),
  ('OL-M-OL17440430W', 35, null),
  ('OL-M-OL29354098W', 36, null),
  ('OL-M-OL8783407W', 37, null),
  ('OL-M-OL5769568W', 38, null),
  ('OL-M-OL19731995W', 39, null),
  ('OL-M-OL22449026W', 40, null),
  ('OL-M-OL9061743W', 41, null),
  ('OL-M-OL34262420W', 42, null),
  ('OL-M-OL34755060W', 43, null),
  ('OL-M-OL9000769W', 44, null),
  ('OL-M-OL19728128W', 45, null),
  ('OL-M-OL8699516W', 46, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'mangas-de-ficcao-cientifica') c;

-- Junji Ito e o terror japonês (26)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('junji-ito-e-terror', 'Junji Ito e o terror japonês', 'Espirais, fantasmas e pesadelos: mangás para ler com a luz acesa.', 'mangas', 135, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'junji-ito-e-terror');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-M-C10509676', 0, 'Junji Ito'),
  ('OL-M-OL8897694W', 1, 'Junji Ito'),
  ('OL-M-OL8897691W', 2, 'Junji Ito'),
  ('OL-M-C813974', 3, 'Junji Ito'),
  ('OL-M-C10865338', 4, 'Junji Ito'),
  ('OL-M-C14816615', 5, 'Junji Ito'),
  ('OL-M-C11549055', 6, 'Junji Ito'),
  ('OL-M-C8805162', 7, 'Junji Ito'),
  ('OL-M-C15144813', 8, 'Outros mestres do terror'),
  ('OL-M-C765316', 9, 'Outros mestres do terror'),
  ('OL-M-C813823', 10, 'Outros mestres do terror'),
  ('OL-M-OL8463031W', 11, 'Outros mestres do terror'),
  ('OL-M-C14603608', 12, 'Outros mestres do terror'),
  ('OL-M-C7900452', 13, 'Outros mestres do terror'),
  ('OL-M-OL8911317W', 14, 'Outros mestres do terror'),
  ('OL-M-OL35078310W', 15, 'Outros mestres do terror'),
  ('OL-M-C13915785', 16, 'Outros mestres do terror'),
  ('OL-M-C11995164', 17, 'Outros mestres do terror'),
  ('OL-M-C8536820', 18, 'Outros mestres do terror'),
  ('OL-M-OL34755223W', 19, 'Outros mestres do terror'),
  ('OL-M-OL35032943W', 20, 'Outros mestres do terror'),
  ('OL-M-OL24235606W', 21, 'Outros mestres do terror'),
  ('OL-M-OL20644911W', 22, 'Outros mestres do terror'),
  ('OL-M-OL9000769W', 23, 'Outros mestres do terror'),
  ('OL-M-OL24335379W', 24, 'Outros mestres do terror'),
  ('OL-M-OL28182324W', 25, 'Outros mestres do terror')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'junji-ito-e-terror') c;

-- Suspense e mistério (34)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('mangas-de-suspense', 'Suspense e mistério', 'Assassinos, conspirações e jogos mentais que prendem até o último capítulo.', 'mangas', 136, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'mangas-de-suspense');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-M-OL8756309W', 0, null),
  ('OL-M-OL34756935W', 1, null),
  ('OL-M-C10521307', 2, null),
  ('OL-M-C14411718', 3, null),
  ('OL-M-OL19743710W', 4, null),
  ('OL-M-C8432532', 5, null),
  ('OL-M-C10530486', 6, null),
  ('OL-M-C7578556', 7, null),
  ('OL-M-OL25294318W', 8, null),
  ('OL-M-C14603608', 9, null),
  ('OL-M-C738313', 10, null),
  ('OL-M-C13479983', 11, null),
  ('OL-M-C7502947', 12, null),
  ('OL-M-C12116480', 13, null),
  ('OL-M-OL25518265W', 14, null),
  ('OL-M-C4932814', 15, null),
  ('OL-M-C12187644', 16, null),
  ('OL-M-C944790', 17, null),
  ('OL-M-OL34753253W', 18, null),
  ('OL-M-OL24355041W', 19, null),
  ('OL-M-OL19742034W', 20, null),
  ('OL-M-OL8752718W', 21, null),
  ('OL-M-OL35051894W', 22, null),
  ('OL-M-OL21684763W', 23, null),
  ('OL-M-OL35032943W', 24, null),
  ('OL-M-OL13741585W', 25, null),
  ('OL-M-OL19271992W', 26, null),
  ('OL-M-OL35247912W', 27, null),
  ('OL-M-OL35033527W', 28, null),
  ('OL-M-OL34262420W', 29, null),
  ('OL-M-OL20617272W', 30, null),
  ('OL-M-OL34907138W', 31, null),
  ('OL-M-OL25316193W', 32, null),
  ('OL-M-OL9065270W', 33, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'mangas-de-suspense') c;

-- Romance (90)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('mangas-de-romance', 'Romance', 'Primeiros amores, triângulos e comédias românticas.', 'mangas', 137, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'mangas-de-romance');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-M-OL46911922W', 0, 'Primeiro amor e drama'),
  ('OL-M-C13302034', 1, 'Primeiro amor e drama'),
  ('OL-M-OL45663504W', 2, 'Primeiro amor e drama'),
  ('OL-M-C11136049', 3, 'Primeiro amor e drama'),
  ('OL-M-OL37879631W', 4, 'Primeiro amor e drama'),
  ('OL-M-OL17929598W', 5, 'Primeiro amor e drama'),
  ('OL-M-C1042580', 6, 'Primeiro amor e drama'),
  ('OL-M-C2806193', 7, 'Primeiro amor e drama'),
  ('OL-M-C7807372', 8, 'Primeiro amor e drama'),
  ('OL-M-C10179506', 9, 'Primeiro amor e drama'),
  ('OL-M-C15342210', 10, 'Primeiro amor e drama'),
  ('OL-M-C956997', 11, 'Primeiro amor e drama'),
  ('OL-M-C14269079', 12, 'Primeiro amor e drama'),
  ('OL-M-C863184', 13, 'Primeiro amor e drama'),
  ('OL-M-C991976', 14, 'Primeiro amor e drama'),
  ('OL-M-OL20168916W', 15, 'Primeiro amor e drama'),
  ('OL-M-OL8211698W', 16, 'Primeiro amor e drama'),
  ('OL-M-C13195542', 17, 'Primeiro amor e drama'),
  ('OL-M-OL21665277W', 18, 'Primeiro amor e drama'),
  ('OL-M-OL37443145W', 19, 'Primeiro amor e drama'),
  ('OL-M-OL28353585W', 20, 'Primeiro amor e drama'),
  ('OL-M-OL15974431W', 21, 'Primeiro amor e drama'),
  ('OL-M-OL27281407W', 22, 'Primeiro amor e drama'),
  ('OL-M-OL8699558W', 23, 'Primeiro amor e drama'),
  ('OL-M-OL47037497W', 24, 'Primeiro amor e drama'),
  ('OL-M-OL25484063W', 25, 'Primeiro amor e drama'),
  ('OL-M-OL35033566W', 26, 'Primeiro amor e drama'),
  ('OL-M-OL19994374W', 27, 'Primeiro amor e drama'),
  ('OL-M-OL8783407W', 28, 'Primeiro amor e drama'),
  ('OL-M-OL24241610W', 29, 'Primeiro amor e drama'),
  ('OL-M-OL19737644W', 30, 'Primeiro amor e drama'),
  ('OL-M-OL20032998W', 31, 'Primeiro amor e drama'),
  ('OL-M-OL20554260W', 32, 'Primeiro amor e drama'),
  ('OL-M-OL17399589W', 33, 'Primeiro amor e drama'),
  ('OL-M-OL20978125W', 34, 'Primeiro amor e drama'),
  ('OL-M-OL5854526W', 35, 'Primeiro amor e drama'),
  ('OL-M-OL19751209W', 36, 'Primeiro amor e drama'),
  ('OL-M-OL8783019W', 37, 'Primeiro amor e drama'),
  ('OL-M-OL34848655W', 38, 'Primeiro amor e drama'),
  ('OL-M-OL8699516W', 39, 'Primeiro amor e drama'),
  ('OL-M-OL20566643W', 40, 'Comédia romântica'),
  ('OL-M-OL24347707W', 41, 'Comédia romântica'),
  ('OL-M-OL8782983W', 42, 'Comédia romântica'),
  ('OL-M-C7464096', 43, 'Comédia romântica'),
  ('OL-M-C765552', 44, 'Comédia romântica'),
  ('OL-M-C863287', 45, 'Comédia romântica'),
  ('OL-M-OL20890986W', 46, 'Comédia romântica'),
  ('OL-M-C8820474', 47, 'Comédia romântica'),
  ('OL-M-C13007378', 48, 'Comédia romântica'),
  ('OL-M-C10253929', 49, 'Comédia romântica'),
  ('OL-M-C13481476', 50, 'Comédia romântica'),
  ('OL-M-C8820152', 51, 'Comédia romântica'),
  ('OL-M-C12747408', 52, 'Comédia romântica'),
  ('OL-M-C7630919', 53, 'Comédia romântica'),
  ('OL-M-C212351', 54, 'Comédia romântica'),
  ('OL-M-C13756124', 55, 'Comédia romântica'),
  ('OL-M-C3235041', 56, 'Comédia romântica'),
  ('OL-M-OL8211846W', 57, 'Comédia romântica'),
  ('OL-M-C4915412', 58, 'Comédia romântica'),
  ('OL-M-OL9769923W', 59, 'Comédia romântica'),
  ('OL-M-OL21884644W', 60, 'Comédia romântica'),
  ('OL-M-OL21684771W', 61, 'Comédia romântica'),
  ('OL-M-OL34989133W', 62, 'Comédia romântica'),
  ('OL-M-OL20699247W', 63, 'Comédia romântica'),
  ('OL-M-OL20011853W', 64, 'Comédia romântica'),
  ('OL-M-OL19751444W', 65, 'Comédia romântica'),
  ('OL-M-OL38038639W', 66, 'Comédia romântica'),
  ('OL-M-OL19971176W', 67, 'Comédia romântica'),
  ('OL-M-OL19702304W', 68, 'Comédia romântica'),
  ('OL-M-OL19983658W', 69, 'Comédia romântica'),
  ('OL-M-OL21911000W', 70, 'Comédia romântica'),
  ('OL-M-OL20172779W', 71, 'Comédia romântica'),
  ('OL-M-OL26664184W', 72, 'Comédia romântica'),
  ('OL-M-OL20009103W', 73, 'Comédia romântica'),
  ('OL-M-OL34952769W', 74, 'Comédia romântica'),
  ('OL-M-OL5859525W', 75, 'Comédia romântica'),
  ('OL-M-OL9000793W', 76, 'Comédia romântica'),
  ('OL-M-OL25450871W', 77, 'Comédia romântica'),
  ('OL-M-OL26084076W', 78, 'Comédia romântica'),
  ('OL-M-C10078866', 79, 'Amor entre iguais'),
  ('OL-M-C11730757', 80, 'Amor entre iguais'),
  ('OL-M-C10894504', 81, 'Amor entre iguais'),
  ('OL-M-OL5798934W', 82, 'Amor entre iguais'),
  ('OL-M-OL20686232W', 83, 'Amor entre iguais'),
  ('OL-M-OL16574630W', 84, 'Amor entre iguais'),
  ('OL-M-OL22160341W', 85, 'Amor entre iguais'),
  ('OL-M-OL44691347W', 86, 'Amor entre iguais'),
  ('OL-M-OL8214685W', 87, 'Amor entre iguais'),
  ('OL-M-OL19720985W', 88, 'Amor entre iguais'),
  ('OL-M-OL8809154W', 89, 'Amor entre iguais')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'mangas-de-romance') c;

-- Garotas mágicas (10)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('garotas-magicas', 'Garotas mágicas', 'Transformações, cartas e amizade: as heroínas que marcaram os anos 90 e as que vieram depois.', 'mangas', 138, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'garotas-magicas');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-M-C8432501', 0, null),
  ('OL-M-C941164', 1, null),
  ('OL-M-C13749675', 2, null),
  ('OL-M-C15264709', 3, null),
  ('OL-M-C15253905', 4, null),
  ('OL-M-OL5759361W', 5, null),
  ('OL-M-OL12284356W', 6, null),
  ('OL-M-OL8897790W', 7, null),
  ('OL-M-OL9167496W', 8, null),
  ('OL-M-OL5855140W', 9, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'garotas-magicas') c;

-- Esporte e competição (26)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('mangas-de-esporte', 'Esporte e competição', 'Quadra, campo, tatame e tabuleiro: treino, derrota e revanche.', 'mangas', 139, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'mangas-de-esporte');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-M-C10053189', 0, null),
  ('OL-M-OL8783725W', 1, null),
  ('OL-M-C10605816', 2, null),
  ('OL-M-C10759812', 3, null),
  ('OL-M-C863551', 4, null),
  ('OL-M-C7464605', 5, null),
  ('OL-M-C8432962', 6, null),
  ('OL-M-C863495', 7, null),
  ('OL-M-C10459228', 8, null),
  ('OL-M-C13078543', 9, null),
  ('OL-M-C9026634', 10, null),
  ('OL-M-C863188', 11, null),
  ('OL-M-OL38056565W', 12, null),
  ('OL-M-OL37874137W', 13, null),
  ('OL-M-OL8783142W', 14, null),
  ('OL-M-OL19664882W', 15, null),
  ('OL-M-OL34848204W', 16, null),
  ('OL-M-OL34755068W', 17, null),
  ('OL-M-OL38047966W', 18, null),
  ('OL-M-OL28353585W', 19, null),
  ('OL-M-OL17825796W', 20, null),
  ('OL-M-OL15974431W', 21, null),
  ('OL-M-OL16016856W', 22, null),
  ('OL-M-OL34755087W', 23, null),
  ('OL-M-OL20475809W', 24, null),
  ('OL-M-OL20873604W', 25, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'mangas-de-esporte') c;

-- Cotidiano e comédia (68)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('mangas-do-cotidiano', 'Cotidiano e comédia', 'Histórias leves sobre escola, comida, trabalho, arte e família.', 'mangas', 140, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'mangas-do-cotidiano');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-M-OL8752663W', 0, null),
  ('OL-M-C7898468', 1, null),
  ('OL-M-C13006971', 2, null),
  ('OL-M-C758564', 3, null),
  ('OL-M-C6452797', 4, null),
  ('OL-M-C10861190', 5, null),
  ('OL-M-C10529216', 6, null),
  ('OL-M-C14642438', 7, null),
  ('OL-M-OL15350750W', 8, null),
  ('OL-M-C13128890', 9, null),
  ('OL-M-C13480250', 10, null),
  ('OL-M-OL34930508W', 11, null),
  ('OL-M-C14135132', 12, null),
  ('OL-M-C9366092', 13, null),
  ('OL-M-OL28774007W', 14, null),
  ('OL-M-C765557', 15, null),
  ('OL-M-OL34935177W', 16, null),
  ('OL-M-C8666402', 17, null),
  ('OL-M-C9330855', 18, null),
  ('OL-M-OL19992020W', 19, null),
  ('OL-M-C12913381', 20, null),
  ('OL-M-OL3936552W', 21, null),
  ('OL-M-OL20094066W', 22, null),
  ('OL-M-OL20862644W', 23, null),
  ('OL-M-OL13705436W', 24, null),
  ('OL-M-OL15307144W', 25, null),
  ('OL-M-OL8809116W', 26, null),
  ('OL-M-OL16486695W', 27, null),
  ('OL-M-OL20049306W', 28, null),
  ('OL-M-OL15640477W', 29, null),
  ('OL-M-OL35753085W', 30, null),
  ('OL-M-OL8752813W', 31, null),
  ('OL-M-OL15378106W', 32, null),
  ('OL-M-OL19731395W', 33, null),
  ('OL-M-OL25550837W', 34, null),
  ('OL-M-OL20154844W', 35, null),
  ('OL-M-OL19706307W', 36, null),
  ('OL-M-OL9065715W', 37, null),
  ('OL-M-OL8783683W', 38, null),
  ('OL-M-OL725953W', 39, null),
  ('OL-M-OL16016856W', 40, null),
  ('OL-M-OL25484063W', 41, null),
  ('OL-M-OL19086631W', 42, null),
  ('OL-M-OL24235606W', 43, null),
  ('OL-M-OL17455308W', 44, null),
  ('OL-M-OL24798924W', 45, null),
  ('OL-M-OL20644911W', 46, null),
  ('OL-M-OL19749183W', 47, null),
  ('OL-M-OL20172169W', 48, null),
  ('OL-M-OL22706107W', 49, null),
  ('OL-M-OL8898462W', 50, null),
  ('OL-M-OL20007261W', 51, null),
  ('OL-M-OL20892206W', 52, null),
  ('OL-M-OL19712076W', 53, null),
  ('OL-M-OL9061743W', 54, null),
  ('OL-M-OL16574630W', 55, null),
  ('OL-M-OL25450871W', 56, null),
  ('OL-M-OL19751435W', 57, null),
  ('OL-M-OL8753019W', 58, null),
  ('OL-M-OL39253344W', 59, null),
  ('OL-M-OL43449278W', 60, null),
  ('OL-M-OL17485068W', 61, null),
  ('OL-M-OL35078436W', 62, null),
  ('OL-M-OL8783418W', 63, null),
  ('OL-M-OL24348094W', 64, null),
  ('OL-M-OL21670344W', 65, null),
  ('OL-M-OL8809154W', 66, null),
  ('OL-M-OL19702067W', 67, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'mangas-do-cotidiano') c;

-- Samurais e história (31)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('mangas-historicos', 'Samurais e história', 'Do Japão feudal à Segunda Guerra, com passagens pela China, pela Ásia Central e pela Inglaterra.', 'mangas', 141, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'mangas-historicos');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-M-OL8756154W', 0, 'Samurais e guerreiros'),
  ('OL-M-C13480439', 1, 'Samurais e guerreiros'),
  ('OL-M-C865440', 2, 'Samurais e guerreiros'),
  ('OL-M-OL8783776W', 3, 'Samurais e guerreiros'),
  ('OL-M-C8443603', 4, 'Samurais e guerreiros'),
  ('OL-M-C10534224', 5, 'Samurais e guerreiros'),
  ('OL-M-OL34755064W', 6, 'Samurais e guerreiros'),
  ('OL-M-C8872818', 7, 'Samurais e guerreiros'),
  ('OL-M-C13348455', 8, 'Samurais e guerreiros'),
  ('OL-M-C13128909', 9, 'Samurais e guerreiros'),
  ('OL-M-C3064406', 10, 'Samurais e guerreiros'),
  ('OL-M-OL8981645W', 11, 'Samurais e guerreiros'),
  ('OL-M-OL26664167W', 12, 'Samurais e guerreiros'),
  ('OL-M-OL17540489W', 13, 'Samurais e guerreiros'),
  ('OL-M-OL17397368W', 14, 'Samurais e guerreiros'),
  ('OL-M-C658287', 15, 'Guerra e século 20'),
  ('OL-M-C813428', 16, 'Guerra e século 20'),
  ('OL-M-C10299341', 17, 'Guerra e século 20'),
  ('OL-M-C12175609', 18, 'Guerra e século 20'),
  ('OL-M-C10299597', 19, 'Guerra e século 20'),
  ('OL-M-OL19731992W', 20, 'Guerra e século 20'),
  ('OL-M-OL9466750W', 21, 'Guerra e século 20'),
  ('OL-M-C7829100', 22, 'Outros povos e épocas'),
  ('OL-M-OL5769514W', 23, 'Outros povos e épocas'),
  ('OL-M-C10588636', 24, 'Outros povos e épocas'),
  ('OL-M-OL21665277W', 25, 'Outros povos e épocas'),
  ('OL-M-OL8699558W', 26, 'Outros povos e épocas'),
  ('OL-M-OL17455308W', 27, 'Outros povos e épocas'),
  ('OL-M-OL24570104W', 28, 'Outros povos e épocas'),
  ('OL-M-OL8783019W', 29, 'Outros povos e épocas'),
  ('OL-M-OL17321210W', 30, 'Outros povos e épocas')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'mangas-historicos') c;

-- CLAMP (12)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('clamp', 'CLAMP', 'O quarteto de autoras de Sakura, Chobits e Tsubasa, com histórias que se cruzam entre si.', 'mangas', 142, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'clamp');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-M-C941164', 0, null),
  ('OL-M-OL5750784W', 1, null),
  ('OL-M-C8747742', 2, null),
  ('OL-M-C13749582', 3, null),
  ('OL-M-OL5750858W', 4, null),
  ('OL-M-C13748749', 5, null),
  ('OL-M-OL8214693W', 6, null),
  ('OL-M-C13749675', 7, null),
  ('OL-M-OL8214685W', 8, null),
  ('OL-M-C4918014', 9, null),
  ('OL-M-C1020634', 10, null),
  ('OL-M-C8746613', 11, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'clamp') c;

-- Osamu Tezuka (12)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('osamu-tezuka', 'Osamu Tezuka', 'O autor que deu forma ao mangá moderno, do menino robô às histórias para adultos.', 'mangas', 143, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'osamu-tezuka');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-M-OL15114954W', 0, null),
  ('OL-M-OL5769510W', 1, null),
  ('OL-M-OL5769514W', 2, null),
  ('OL-M-C15253905', 3, null),
  ('OL-M-C5274021', 4, null),
  ('OL-M-C3064406', 5, null),
  ('OL-M-OL5769568W', 6, null),
  ('OL-M-C11597588', 7, null),
  ('OL-M-C958992', 8, null),
  ('OL-M-C14022835', 9, null),
  ('OL-M-C959005', 10, null),
  ('OL-M-C813428', 11, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'osamu-tezuka') c;

-- Naoki Urasawa (6)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('naoki-urasawa', 'Naoki Urasawa', 'Suspense de fôlego longo, com personagens que ninguém esquece.', 'mangas', 144, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'naoki-urasawa');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-M-OL34756935W', 0, null),
  ('OL-M-C10521307', 1, null),
  ('OL-M-C7578556', 2, null),
  ('OL-M-C10459228', 3, null),
  ('OL-M-C10530486', 4, null),
  ('OL-M-C8432532', 5, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'naoki-urasawa') c;

-- Rumiko Takahashi (7)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('rumiko-takahashi', 'Rumiko Takahashi', 'Comédia, romance e folclore pela autora de Inuyasha e Ranma.', 'mangas', 145, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'rumiko-takahashi');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-M-OL8211773W', 0, null),
  ('OL-M-C4981251', 1, null),
  ('OL-M-OL8211846W', 2, null),
  ('OL-M-C4915412', 3, null),
  ('OL-M-C813422', 4, null),
  ('OL-M-OL34989133W', 5, null),
  ('OL-M-OL25316193W', 6, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'rumiko-takahashi') c;

-- Mestres do mangá (27)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('mestres-do-manga', 'Mestres do mangá', 'Autores com obra própria reconhecível, reunidos por nome.', 'mangas', 146, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'mestres-do-manga');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-M-OL8463031W', 0, 'Katsuhiro Otomo'),
  ('OL-M-OL8463012W', 1, 'Katsuhiro Otomo'),
  ('OL-M-C14642438', 2, 'Jiro Taniguchi'),
  ('OL-M-C7470986', 3, 'Jiro Taniguchi'),
  ('OL-M-C13133807', 4, 'Shigeru Mizuki'),
  ('OL-M-C12175609', 5, 'Shigeru Mizuki'),
  ('OL-M-C10299597', 6, 'Shigeru Mizuki'),
  ('OL-M-C10299341', 7, 'Shigeru Mizuki'),
  ('OL-M-C14435483', 8, 'Tatsuki Fujimoto'),
  ('OL-M-OL34314636W', 9, 'Tatsuki Fujimoto'),
  ('OL-M-OL34930508W', 10, 'Tatsuki Fujimoto'),
  ('OL-M-C14135132', 11, 'Tatsuki Fujimoto'),
  ('OL-M-C2958408', 12, 'Masamune Shirow'),
  ('OL-M-C2958415', 13, 'Masamune Shirow'),
  ('OL-M-OL8860064W', 14, 'Masamune Shirow'),
  ('OL-M-C992332', 15, 'Masamune Shirow'),
  ('OL-M-OL8783725W', 16, 'Takehiko Inoue'),
  ('OL-M-OL8783776W', 17, 'Takehiko Inoue'),
  ('OL-M-C10759812', 18, 'Takehiko Inoue'),
  ('OL-M-C863658', 19, 'Hiromu Arakawa'),
  ('OL-M-C13006971', 20, 'Hiromu Arakawa'),
  ('OL-M-OL34262479W', 21, 'Hiromu Arakawa'),
  ('OL-M-C1042580', 22, 'Ai Yazawa'),
  ('OL-M-OL45663504W', 23, 'Ai Yazawa'),
  ('OL-M-C1992662', 24, 'Hiro Mashima'),
  ('OL-M-OL5854143W', 25, 'Hiro Mashima'),
  ('OL-M-OL21194021W', 26, 'Hiro Mashima')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'mestres-do-manga') c;

-- Harry Potter e o mundo bruxo (11)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('harry-potter', 'Harry Potter e o mundo bruxo', 'Os sete livros na ordem, a peça e os livros da biblioteca de Hogwarts.', 'ordem-livros', 147, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'harry-potter');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL82563W', 0, 'Os sete livros'),
  ('OL-OL82537W', 1, 'Os sete livros'),
  ('OL-OL82536W', 2, 'Os sete livros'),
  ('OL-OL82560W', 3, 'Os sete livros'),
  ('OL-OL82548W', 4, 'Os sete livros'),
  ('OL-OL82565W', 5, 'Os sete livros'),
  ('OL-OL82586W', 6, 'Os sete livros'),
  ('OL-OL17360811W', 7, 'Depois de Hogwarts e outros livros'),
  ('OL-OL17597666W', 8, 'Depois de Hogwarts e outros livros'),
  ('OL-OL18011053W', 9, 'Depois de Hogwarts e outros livros'),
  ('OL-OL13716951W', 10, 'Depois de Hogwarts e outros livros')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'harry-potter') c;

-- Percy Jackson e os mundos de Rick Riordan (27)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('percy-jackson', 'Percy Jackson e os mundos de Rick Riordan', 'Deuses gregos, romanos, egípcios e nórdicos soltos no mundo de hoje, com cada série na ordem.', 'ordem-livros', 148, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'percy-jackson');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL492658W', 0, 'Percy Jackson e os Olimpianos'),
  ('OL-OL492646W', 1, 'Percy Jackson e os Olimpianos'),
  ('OL-OL492647W', 2, 'Percy Jackson e os Olimpianos'),
  ('OL-OL492640W', 3, 'Percy Jackson e os Olimpianos'),
  ('OL-OL15270622W', 4, 'Percy Jackson e os Olimpianos'),
  ('OL-OL17054790W', 5, 'Percy Jackson e os Olimpianos'),
  ('OL-OL15401200W', 6, 'Os Heróis do Olimpo'),
  ('OL-OL15980243W', 7, 'Os Heróis do Olimpo'),
  ('OL-OL16664287W', 8, 'Os Heróis do Olimpo'),
  ('OL-OL16807730W', 9, 'Os Heróis do Olimpo'),
  ('OL-OL17059943W', 10, 'Os Heróis do Olimpo'),
  ('OL-OL34025404W', 11, 'O último ano de escola'),
  ('OL-OL17364743W', 12, 'As Provações de Apolo'),
  ('OL-OL17710050W', 13, 'As Provações de Apolo'),
  ('OL-OL17868260W', 14, 'As Provações de Apolo'),
  ('OL-OL20140593W', 15, 'As Provações de Apolo'),
  ('OL-OL20780974W', 16, 'As Provações de Apolo'),
  ('OL-OL28868481W', 17, 'Do mesmo mundo'),
  ('OL-OL20218895W', 18, 'Do mesmo mundo'),
  ('OL-OL15183119W', 19, 'As Crônicas dos Kane'),
  ('OL-OL15946464W', 20, 'As Crônicas dos Kane'),
  ('OL-OL16571997W', 21, 'As Crônicas dos Kane'),
  ('OL-OL17181541W', 22, 'Magnus Chase e os Deuses de Asgard'),
  ('OL-OL17634924W', 23, 'Magnus Chase e os Deuses de Asgard'),
  ('OL-OL17817705W', 24, 'Magnus Chase e os Deuses de Asgard'),
  ('OL-OL17932982W', 25, 'Magnus Chase e os Deuses de Asgard'),
  ('OL-OL492645W', 26, 'The 39 Clues')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'percy-jackson') c;

-- Tolkien e a Terra-média (15)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('terra-media', 'Tolkien e a Terra-média', 'Da criação do mundo à queda de Sauron, na ordem em que a história acontece. Para começar, muita gente prefere O Hobbit.', 'ordem-livros', 149, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'terra-media');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL27495W', 0, 'Os Dias Antigos'),
  ('OL-OL17755218W', 1, 'Os Dias Antigos'),
  ('OL-OL27471W', 2, 'Os Dias Antigos'),
  ('OL-OL8997784W', 3, 'Os Dias Antigos'),
  ('OL-OL27466W', 4, 'Os Dias Antigos'),
  ('OL-OL27482W', 5, 'A Terceira Era'),
  ('OL-OL27513W', 6, 'A Terceira Era'),
  ('OL-OL27479W', 7, 'A Terceira Era'),
  ('OL-OL27455W', 8, 'A Terceira Era'),
  ('OL-OL27448W', 9, 'Outras edições e textos'),
  ('OL-OL27512W', 10, 'Outras edições e textos'),
  ('OL-OL27503W', 11, 'Outras edições e textos'),
  ('OL-OL27517W', 12, 'Outras edições e textos'),
  ('OL-OL27510W', 13, 'Outras edições e textos'),
  ('OL-OL27435W', 14, 'Outras edições e textos')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'terra-media') c;

-- Duna (7)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('duna', 'Duna', 'A saga de Arrakis na ordem em que a história acontece. Se for a sua primeira vez, comece por Duna.', 'ordem-livros', 150, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'duna');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL16450971W', 0, 'Milênios antes'),
  ('OL-OL893414W', 1, 'A saga'),
  ('OL-OL893461W', 2, 'A saga'),
  ('OL-OL893516W', 3, 'A saga'),
  ('OL-OL893515W', 4, 'A saga'),
  ('OL-OL893502W', 5, 'A saga'),
  ('OL-OL893508W', 6, 'A saga')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'duna') c;

-- Jogos Vorazes (4)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('jogos-vorazes', 'Jogos Vorazes', 'Panem na ordem em que a história acontece, da juventude de Snow à revolta.', 'ordem-livros', 151, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'jogos-vorazes');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL20716197W', 0, 'Antes de Katniss'),
  ('OL-OL5735363W', 1, 'A trilogia'),
  ('OL-OL5735360W', 2, 'A trilogia'),
  ('OL-OL14908941W', 3, 'A trilogia')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'jogos-vorazes') c;

-- O Guia do Mochileiro das Galáxias (6)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('mochileiro-das-galaxias', 'O Guia do Mochileiro das Galáxias', 'A trilogia de seis livros: cinco de Douglas Adams e o que Eoin Colfer escreveu depois.', 'sagas', 152, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'mochileiro-das-galaxias');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL2163649W', 0, null),
  ('OL-OL2163655W', 1, null),
  ('OL-OL2163623W', 2, null),
  ('OL-OL2163719W', 3, null),
  ('OL-OL2163638W', 4, null),
  ('OL-OL5725953W', 5, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'mochileiro-das-galaxias') c;

-- A Torre Negra (8)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('torre-negra', 'A Torre Negra', 'O pistoleiro Roland atrás do homem de preto, na saga mais longa de Stephen King.', 'ordem-livros', 153, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'torre-negra');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL81628W', 0, null),
  ('OL-OL81616W', 1, null),
  ('OL-OL81625W', 2, null),
  ('OL-OL81615W', 3, null),
  ('OL-OL16451416W', 4, null),
  ('OL-OL81594W', 5, null),
  ('OL-OL149200W', 6, null),
  ('OL-OL81600W', 7, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'torre-negra') c;

-- Terry Pratchett e o Discworld (9)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('discworld', 'Terry Pratchett e o Discworld', 'Um mundo em forma de disco, bruxas teimosas e a Morte com senso de humor.', 'sagas', 154, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'discworld');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL453657W', 0, null),
  ('OL-OL453680W', 1, null),
  ('OL-OL453670W', 2, null),
  ('OL-OL453658W', 3, null),
  ('OL-OL453661W', 4, null),
  ('OL-OL453936W', 5, null),
  ('OL-OL453697W', 6, null),
  ('OL-OL453748W', 7, null),
  ('OL-OL453885W', 8, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'discworld') c;

-- Vampiros e lobisomens (31)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('vampiros-e-lobisomens', 'Vampiros e lobisomens', 'Crepúsculo, Diários do Vampiro e outras séries de sangue, presas e lua cheia.', 'sagas', 155, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'vampiros-e-lobisomens');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL5720023W', 0, 'Crepúsculo'),
  ('OL-OL5720027W', 1, 'Crepúsculo'),
  ('OL-OL5720022W', 2, 'Crepúsculo'),
  ('OL-OL15166934W', 3, 'Crepúsculo'),
  ('OL-OL277730W', 4, 'Diários do Vampiro'),
  ('OL-OL4444230W', 5, 'Diários do Vampiro'),
  ('OL-OL4444210W', 6, 'Diários do Vampiro'),
  ('OL-OL14982396W', 7, 'Diários do Vampiro'),
  ('OL-OL15621360W', 8, 'Diários do Vampiro'),
  ('OL-OL16099563W', 9, 'Diários do Vampiro'),
  ('OL-OL5682781W', 10, 'Mercy Thompson'),
  ('OL-OL5682778W', 11, 'Mercy Thompson'),
  ('OL-OL5682786W', 12, 'Mercy Thompson'),
  ('OL-OL14906097W', 13, 'Mercy Thompson'),
  ('OL-OL15672855W', 14, 'Mercy Thompson'),
  ('OL-OL19754723W', 15, 'Outros vampiros'),
  ('OL-OL24210358W', 16, 'Outros vampiros'),
  ('OL-OL77819W', 17, 'Outros vampiros'),
  ('OL-OL20148554W', 18, 'Outros vampiros'),
  ('OL-OL81632W', 19, 'Outros vampiros'),
  ('OL-OL3521974W', 20, 'Outros vampiros'),
  ('OL-OL85892W', 21, 'Outros vampiros'),
  ('OL-OL2895536W', 22, 'Outros vampiros'),
  ('OL-OL77826W', 23, 'Outros vampiros'),
  ('OL-OL77842W', 24, 'Outros vampiros'),
  ('OL-OL77832W', 25, 'Outros vampiros'),
  ('OL-OL5727076W', 26, 'Outros vampiros'),
  ('OL-OL3552895W', 27, 'Outros vampiros'),
  ('OL-OL17348294W', 28, 'Outros vampiros'),
  ('OL-OL77848W', 29, 'Outros vampiros'),
  ('OL-OL5805254W', 30, 'Outros vampiros')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'vampiros-e-lobisomens') c;

-- Outras sagas de fantasia (68)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('sagas-de-fantasia', 'Outras sagas de fantasia', 'Séries para quem quer morar num mundo inventado por muitos livros.', 'sagas', 156, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'sagas-de-fantasia');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL17356883W', 0, 'A Rainha Vermelha'),
  ('OL-OL17356842W', 1, 'A Rainha Vermelha'),
  ('OL-OL20148038W', 2, 'A Rainha Vermelha'),
  ('OL-OL24172568W', 3, 'A Rainha Vermelha'),
  ('OL-OL15520718W', 4, 'A Saga do Tigre'),
  ('OL-OL16212228W', 5, 'A Saga do Tigre'),
  ('OL-OL19649044W', 6, 'A Saga do Tigre'),
  ('OL-OL16607165W', 7, 'A Saga do Tigre'),
  ('OL-OL16239519W', 8, 'Grishaverso, de Leigh Bardugo'),
  ('OL-OL17332479W', 9, 'Grishaverso, de Leigh Bardugo'),
  ('OL-OL19070821W', 10, 'Grishaverso, de Leigh Bardugo'),
  ('OL-OL21710664W', 11, 'Grishaverso, de Leigh Bardugo'),
  ('OL-OL5738148W', 12, 'Os livros de Brandon Sanderson'),
  ('OL-OL15358691W', 13, 'Os livros de Brandon Sanderson'),
  ('OL-OL16813053W', 14, 'Os livros de Brandon Sanderson'),
  ('OL-OL20842226W', 15, 'Os livros de Brandon Sanderson'),
  ('OL-OL17834026W', 16, 'Os livros de Brandon Sanderson'),
  ('OL-OL17363125W', 17, 'A Terra Partida'),
  ('OL-OL17842279W', 18, 'A Terra Partida'),
  ('OL-OL17881901W', 19, 'A Terra Partida'),
  ('OL-OL28988W', 20, 'Fronteiras do Universo'),
  ('OL-OL29020W', 21, 'Fronteiras do Universo'),
  ('OL-OL17827992W', 22, 'Fronteiras do Universo'),
  ('OL-OL8479867W', 23, 'A Crônica do Matador do Rei'),
  ('OL-OL8479869W', 24, 'A Crônica do Matador do Rei'),
  ('OL-OL5819895W', 25, 'Ciclo A Herança'),
  ('OL-OL5819886W', 26, 'Ciclo A Herança'),
  ('OL-OL5819884W', 27, 'Ciclo A Herança'),
  ('OL-OL16175854W', 28, 'Ciclo A Herança'),
  ('OL-OL59801W', 29, 'Terramar'),
  ('OL-OL59812W', 30, 'Terramar'),
  ('OL-OL59798W', 31, 'Terramar'),
  ('OL-OL554711W', 32, 'Mago'),
  ('OL-OL554678W', 33, 'Mago'),
  ('OL-OL554688W', 34, 'Mago'),
  ('OL-OL5725956W', 35, 'Artemis Fowl'),
  ('OL-OL5725964W', 36, 'Artemis Fowl'),
  ('OL-OL5725977W', 37, 'Artemis Fowl'),
  ('OL-OL16151508W', 38, 'As crianças peculiares'),
  ('OL-OL19755108W', 39, 'As crianças peculiares'),
  ('OL-OL20637387W', 40, 'As crianças peculiares'),
  ('OL-OL19622246W', 41, 'As crianças peculiares'),
  ('OL-OL13691568W', 42, 'Beautiful Creatures'),
  ('OL-OL15399863W', 43, 'Beautiful Creatures'),
  ('OL-OL16482203W', 44, 'Beautiful Creatures'),
  ('OL-OL19075624W', 45, 'Crônicas da Quase-Noite'),
  ('OL-OL20913736W', 46, 'Crônicas da Quase-Noite'),
  ('OL-OL257943W', 47, 'As Crônicas de Gelo e Fogo'),
  ('OL-OL257939W', 48, 'As Crônicas de Gelo e Fogo'),
  ('OL-OL257914W', 49, 'As Crônicas de Gelo e Fogo'),
  ('OL-OL257948W', 50, 'As Crônicas de Gelo e Fogo'),
  ('OL-OL1955906W', 51, 'As Crônicas de Gelo e Fogo'),
  ('OL-OL17553509W', 52, 'As Crônicas de Gelo e Fogo'),
  ('OL-OL18016709W', 53, 'As Crônicas de Gelo e Fogo'),
  ('OL-OL16607146W', 54, 'Trono de Vidro'),
  ('OL-OL16809980W', 55, 'Trono de Vidro'),
  ('OL-OL17718538W', 56, 'Trono de Vidro'),
  ('OL-OL17625829W', 57, 'Trono de Vidro'),
  ('OL-OL17352669W', 58, 'Corte de Espinhos e Rosas'),
  ('OL-OL17860744W', 59, 'Corte de Espinhos e Rosas'),
  ('OL-OL19655889W', 60, 'Corte de Espinhos e Rosas'),
  ('OL-OL21726006W', 61, 'Os Instrumentos Mortais'),
  ('OL-OL18154960W', 62, 'Os Instrumentos Mortais'),
  ('OL-OL21716833W', 63, 'Os Instrumentos Mortais'),
  ('OL-OL2577482W', 64, 'The Witcher'),
  ('OL-OL2577486W', 65, 'The Witcher'),
  ('OL-OL28996W', 66, 'Outros mundos'),
  ('OL-OL17715454W', 67, 'Outros mundos')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'sagas-de-fantasia') c;

-- Séries para rir e dar susto (38)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('series-infantis', 'Séries para rir e dar susto', 'Diário de um Banana, Goosebumps, Capitão Cueca e outras séries que fazem criança pedir o próximo.', 'sagas', 157, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'series-infantis');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL8483260W', 0, 'Diário de um Banana'),
  ('OL-OL15505465W', 1, 'Diário de um Banana'),
  ('OL-OL5682519W', 2, 'Diário de um Banana'),
  ('OL-OL16224122W', 3, 'Diário de um Banana'),
  ('OL-OL16797312W', 4, 'Diário de um Banana'),
  ('OL-OL17267509W', 5, 'Diário de um Banana'),
  ('OL-OL72428W', 6, 'Goosebumps'),
  ('OL-OL72431W', 7, 'Goosebumps'),
  ('OL-OL72362W', 8, 'Goosebumps'),
  ('OL-OL72229W', 9, 'Goosebumps'),
  ('OL-OL72273W', 10, 'Goosebumps'),
  ('OL-OL15094235W', 11, 'Goosebumps'),
  ('OL-OL14871228W', 12, 'Capitão Cueca'),
  ('OL-OL8119758W', 13, 'Capitão Cueca'),
  ('OL-OL14871259W', 14, 'Capitão Cueca'),
  ('OL-OL261368W', 15, 'Paddington'),
  ('OL-OL10490647W', 16, 'Paddington'),
  ('OL-OL261370W', 17, 'Paddington'),
  ('OL-OL5759972W', 18, 'Elefante e Porquinha'),
  ('OL-OL5759995W', 19, 'Elefante e Porquinha'),
  ('OL-OL5759992W', 20, 'Elefante e Porquinha'),
  ('OL-OL5759979W', 21, 'Elefante e Porquinha'),
  ('OL-OL5759974W', 22, 'Elefante e Porquinha'),
  ('OL-OL16450822W', 23, 'Elefante e Porquinha'),
  ('OL-OL15739796W', 24, 'Diários e escola'),
  ('OL-OL15440338W', 25, 'Diários e escola'),
  ('OL-OL104358W', 26, 'Diários e escola'),
  ('OL-OL19799583W', 27, 'Diários e escola'),
  ('OL-OL17546010W', 28, 'Diários e escola'),
  ('OL-OL46186381W', 29, 'Verade'),
  ('OL-OL46186119W', 30, 'Verade'),
  ('OL-OL46186772W', 31, 'Verade'),
  ('OL-OL46569414W', 32, 'Verade'),
  ('OL-OL8116429W', 33, 'Animorphs'),
  ('OL-OL27772W', 34, 'Animorphs'),
  ('OL-OL8115229W', 35, 'Animorphs'),
  ('OL-OL15104144W', 36, 'Animorphs'),
  ('OL-OL27422475W', 37, 'Animorphs')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'series-infantis') c;

-- Livros de jogos, filmes e séries (12)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('jogos-e-telas', 'Livros de jogos, filmes e séries', 'Histórias que nasceram no videogame, no cinema, na TV ou na mesa de RPG.', 'sagas', 158, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'jogos-e-telas');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL17793648W', 0, null),
  ('OL-OL5804777W', 1, null),
  ('OL-OL43304946W', 2, null),
  ('OL-OL44200690W', 3, null),
  ('OL-OL8955527W', 4, null),
  ('OL-OL102605W', 5, null),
  ('OL-OL5354800W', 6, null),
  ('OL-OL102561W', 7, null),
  ('OL-OL20112278W', 8, null),
  ('OL-OL24228313W', 9, null),
  ('OL-OL4201255W', 10, null),
  ('OL-OL17722004W', 11, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'jogos-e-telas') c;

-- Stephen King (39)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('stephen-king', 'Stephen King', 'Terror, suspense e nostalgia: do primeiro romance, Carrie, aos casos de Holly Gibney.', 'autores', 159, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'stephen-king');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL81626W', 0, 'Terror'),
  ('OL-OL81633W', 1, 'Terror'),
  ('OL-OL81613W', 2, 'Terror'),
  ('OL-OL81631W', 3, 'Terror'),
  ('OL-OL81632W', 4, 'Terror'),
  ('OL-OL81634W', 5, 'Terror'),
  ('OL-OL81618W', 6, 'Terror'),
  ('OL-OL9973101W', 7, 'Terror'),
  ('OL-OL81630W', 8, 'Terror'),
  ('OL-OL81610W', 9, 'Terror'),
  ('OL-OL81619W', 10, 'Terror'),
  ('OL-OL149210W', 11, 'Terror'),
  ('OL-OL81599W', 12, 'Terror'),
  ('OL-OL81607W', 13, 'Terror'),
  ('OL-OL81614W', 14, 'Terror'),
  ('OL-OL81611W', 15, 'Terror'),
  ('OL-OL81609W', 16, 'Terror'),
  ('OL-OL81596W', 17, 'Terror'),
  ('OL-OL81597W', 18, 'Terror'),
  ('OL-OL149119W', 19, 'Terror'),
  ('OL-OL81629W', 20, 'Suspense e outros mundos'),
  ('OL-OL16002468W', 21, 'Suspense e outros mundos'),
  ('OL-OL14917748W', 22, 'Suspense e outros mundos'),
  ('OL-OL149171W', 23, 'Suspense e outros mundos'),
  ('OL-OL17937105W', 24, 'Suspense e outros mundos'),
  ('OL-OL24229351W', 25, 'Suspense e outros mundos'),
  ('OL-OL34057778W', 26, 'Suspense e outros mundos'),
  ('OL-OL81584W', 27, 'Contos e novelas'),
  ('OL-OL81588W', 28, 'Contos e novelas'),
  ('OL-OL20663157W', 29, 'Contos e novelas'),
  ('OL-OL81628W', 30, 'A Torre Negra'),
  ('OL-OL81616W', 31, 'A Torre Negra'),
  ('OL-OL81625W', 32, 'A Torre Negra'),
  ('OL-OL81615W', 33, 'A Torre Negra'),
  ('OL-OL16451416W', 34, 'A Torre Negra'),
  ('OL-OL81594W', 35, 'A Torre Negra'),
  ('OL-OL149200W', 36, 'A Torre Negra'),
  ('OL-OL81600W', 37, 'A Torre Negra'),
  ('OL-OL81601W', 38, 'Sobre o ofício')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'stephen-king') c;

-- Agatha Christie (15)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('agatha-christie', 'Agatha Christie', 'A rainha do crime: venenos, mansões e o detetive Hercule Poirot.', 'autores', 160, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'agatha-christie');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL471576W', 0, null),
  ('OL-OL471565W', 1, null),
  ('OL-OL471932W', 2, null),
  ('OL-OL472470W', 3, null),
  ('OL-OL472715W', 4, null),
  ('OL-OL471947W', 5, null),
  ('OL-OL471895W', 6, null),
  ('OL-OL471509W', 7, null),
  ('OL-OL471724W', 8, null),
  ('OL-OL471841W', 9, null),
  ('OL-OL471702W', 10, null),
  ('OL-OL471891W', 11, null),
  ('OL-OL472145W', 12, null),
  ('OL-OL471776W', 13, null),
  ('OL-OL15845689W', 14, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'agatha-christie') c;

-- Sherlock Holmes (8)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('sherlock-holmes', 'Sherlock Holmes', 'O detetive da Baker Street nos livros de Arthur Conan Doyle.', 'autores', 161, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'sherlock-holmes');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL262496W', 0, null),
  ('OL-OL262421W', 1, null),
  ('OL-OL262438W', 2, null),
  ('OL-OL262454W', 3, null),
  ('OL-OL262554W', 4, null),
  ('ENT-0006', 5, null),
  ('OL-OL262505W', 6, null),
  ('OL-OL262452W', 7, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'sherlock-holmes') c;

-- Isaac Asimov (23)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('isaac-asimov', 'Isaac Asimov', 'Fundação, robôs e império: a história do futuro em ordem de série.', 'autores', 162, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'isaac-asimov');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL46172W', 0, 'Fundação'),
  ('OL-OL46299W', 1, 'Fundação'),
  ('OL-OL46125W', 2, 'Fundação'),
  ('OL-OL46224W', 3, 'Fundação'),
  ('OL-OL46309W', 4, 'Fundação'),
  ('OL-OL46390W', 5, 'Fundação'),
  ('OL-OL46302W', 6, 'Fundação'),
  ('OL-OL46347W', 7, 'Fundação'),
  ('OL-OL46241W', 8, 'Robôs'),
  ('OL-OL46401W', 9, 'Robôs'),
  ('OL-OL46398W', 10, 'Robôs'),
  ('OL-OL46377W', 11, 'Robôs'),
  ('OL-OL46178W', 12, 'Robôs'),
  ('OL-OL46337W', 13, 'Robôs'),
  ('OL-OL46375W', 14, 'Robôs'),
  ('OL-OL46402W', 15, 'Império e outros livros'),
  ('OL-OL46399W', 16, 'Império e outros livros'),
  ('OL-OL46385W', 17, 'Império e outros livros'),
  ('OL-OL46108W', 18, 'Império e outros livros'),
  ('OL-OL14959508W', 19, 'Império e outros livros'),
  ('OL-OL46374W', 20, 'Império e outros livros'),
  ('OL-OL46395W', 21, 'Império e outros livros'),
  ('OL-OL46283W', 22, 'Império e outros livros')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'isaac-asimov') c;

-- Neil Gaiman (17)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('neil-gaiman', 'Neil Gaiman', 'Deuses, sonhos e portas secretas, em livros e em quadrinhos.', 'autores', 163, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'neil-gaiman');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL679360W', 0, 'Livros'),
  ('OL-OL679358W', 1, 'Livros'),
  ('OL-OL16804661W', 2, 'Livros'),
  ('OL-OL679348W', 3, 'Livros'),
  ('OL-OL679333W', 4, 'Livros'),
  ('OL-OL15833328W', 5, 'Livros'),
  ('OL-OL679266W', 6, 'Livros'),
  ('OL-OL679359W', 7, 'Livros'),
  ('OL-OL679342W', 8, 'Livros'),
  ('OL-OL16814352W', 9, 'Livros'),
  ('OL-OL20000175W', 10, 'Livros'),
  ('OL-OL17619634W', 11, 'Livros'),
  ('OL-OL453936W', 12, 'Livros'),
  ('OL-H-C7508162', 13, 'Quadrinhos'),
  ('OL-H-C797955', 14, 'Quadrinhos'),
  ('OL-H-OL679358W', 15, 'Quadrinhos'),
  ('OL-H-C7250987', 16, 'Quadrinhos')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'neil-gaiman') c;

-- Clarice Lispector (11)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('clarice-lispector', 'Clarice Lispector', 'Romances e contos sobre o instante em que tudo muda por dentro.', 'autores', 164, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'clarice-lispector');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL1002120W', 0, null),
  ('ENT-0017', 1, null),
  ('OL-OL1002171W', 2, null),
  ('OL-OL1002139W', 3, null),
  ('OL-OL1002164W', 4, null),
  ('OL-OL1002131W', 5, null),
  ('OL-OL1002166W', 6, null),
  ('OL-OL1002119W', 7, null),
  ('OL-OL1002156W', 8, null),
  ('OL-OL1002150W', 9, null),
  ('OL-OL1002169W', 10, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'clarice-lispector') c;

-- Jorge Amado (8)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('jorge-amado', 'Jorge Amado', 'A Bahia de pescadores, meninos de rua, cozinheiras e santos.', 'autores', 165, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'jorge-amado');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL1248157W', 0, null),
  ('OL-OL1248178W', 1, null),
  ('OL-OL1248164W', 2, null),
  ('OL-OL1248244W', 3, null),
  ('OL-OL1248288W', 4, null),
  ('OL-OL1248289W', 5, null),
  ('OL-OL1248287W', 6, null),
  ('OL-OL28964437W', 7, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'jorge-amado') c;

-- Paulo Coelho (14)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('paulo-coelho', 'Paulo Coelho', 'Peregrinações, sinais e escolhas, do autor de O Alquimista.', 'autores', 166, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'paulo-coelho');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL796465W', 0, null),
  ('OL-OL796597W', 1, null),
  ('OL-OL796480W', 2, null),
  ('OL-OL796473W', 3, null),
  ('OL-OL796580W', 4, null),
  ('OL-OL796533W', 5, null),
  ('OL-OL796575W', 6, null),
  ('OL-OL796598W', 7, null),
  ('OL-OL796581W', 8, null),
  ('OL-OL796514W', 9, null),
  ('OL-OL24396402W', 10, null),
  ('OL-OL29317160W', 11, null),
  ('OL-OL796582W', 12, null),
  ('OL-OL17917962W', 13, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'paulo-coelho') c;

-- Gabriel García Márquez (5)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('gabriel-garcia-marquez', 'Gabriel García Márquez', 'Macondo e outros lugares onde o impossível é contado com naturalidade.', 'autores', 167, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'gabriel-garcia-marquez');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL274505W', 0, null),
  ('OL-OL274518W', 1, null),
  ('OL-OL468808W', 2, null),
  ('OL-OL274574W', 3, null),
  ('OL-OL15949216W', 4, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'gabriel-garcia-marquez') c;

-- Mario Vargas Llosa (10)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('mario-vargas-llosa', 'Mario Vargas Llosa', 'O Peru, o poder e o desejo nos romances do Nobel de 2010.', 'autores', 168, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'mario-vargas-llosa');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL857600W', 0, null),
  ('OL-OL857552W', 1, null),
  ('OL-OL857606W', 2, null),
  ('OL-OL857601W', 3, null),
  ('OL-OL857544W', 4, null),
  ('OL-OL857541W', 5, null),
  ('OL-OL857652W', 6, null),
  ('OL-OL857555W', 7, null),
  ('OL-OL857587W', 8, null),
  ('OL-OL857660W', 9, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'mario-vargas-llosa') c;

-- Isabel Allende (8)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('isabel-allende', 'Isabel Allende', 'Famílias, fantasmas e a história do Chile.', 'autores', 169, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'isabel-allende');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL1905255W', 0, null),
  ('OL-OL1905303W', 1, null),
  ('OL-OL1905374W', 2, null),
  ('OL-OL1905313W', 3, null),
  ('OL-OL1905373W', 4, null),
  ('OL-OL1905298W', 5, null),
  ('OL-OL1905349W', 6, null),
  ('OL-OL17357601W', 7, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'isabel-allende') c;

-- José Saramago (8)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('jose-saramago', 'José Saramago', 'O Nobel português e as suas perguntas: e se todo mundo ficasse cego?', 'autores', 170, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'jose-saramago');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL27420W', 0, null),
  ('OL-OL27414W', 1, null),
  ('OL-OL27417W', 2, null),
  ('OL-OL27415W', 3, null),
  ('OL-OL9255537W', 4, null),
  ('OL-OL7923009W', 5, null),
  ('OL-OL27416W', 6, null),
  ('OL-OL24282654W', 7, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'jose-saramago') c;

-- Jane Austen (7)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('jane-austen', 'Jane Austen', 'Casamento, dinheiro e ironia na Inglaterra de 1800.', 'autores', 171, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'jane-austen');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL15165350W', 0, null),
  ('OL-OL66562W', 1, null),
  ('OL-OL66513W', 2, null),
  ('OL-OL66544W', 3, null),
  ('OL-OL66530W', 4, null),
  ('OL-OL66534W', 5, null),
  ('OL-OL66614W', 6, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'jane-austen') c;

-- Virginia Woolf (9)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('virginia-woolf', 'Virginia Woolf', 'O tempo e a consciência em romances que renovaram a prosa inglesa.', 'autores', 172, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'virginia-woolf');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL39360W', 0, null),
  ('OL-OL39396W', 1, null),
  ('OL-OL27064817W', 2, null),
  ('OL-OL39571W', 3, null),
  ('OL-OL39329W', 4, null),
  ('OL-OL39349W', 5, null),
  ('OL-OL39316W', 6, null),
  ('OL-OL39575W', 7, null),
  ('OL-OL39567W', 8, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'virginia-woolf') c;

-- Margaret Atwood (6)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('margaret-atwood', 'Margaret Atwood', 'Gilead, mitos revistos e futuros possíveis demais.', 'autores', 173, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'margaret-atwood');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL675783W', 0, null),
  ('OL-OL20129837W', 1, null),
  ('OL-OL675685W', 2, null),
  ('OL-OL675713W', 3, null),
  ('OL-OL675722W', 4, null),
  ('OL-OL675737W', 5, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'margaret-atwood') c;

-- Dan Brown (7)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('dan-brown', 'Dan Brown', 'Códigos, sociedades secretas e um professor que nunca dorme.', 'autores', 174, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'dan-brown');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL76837W', 0, null),
  ('OL-OL76833W', 1, null),
  ('OL-OL16804289W', 2, null),
  ('OL-OL17878702W', 3, null),
  ('OL-OL76836W', 4, null),
  ('OL-OL76835W', 5, null),
  ('OL-OL14873315W', 6, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'dan-brown') c;

-- Freida McFadden (7)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('freida-mcfadden', 'Freida McFadden', 'Suspense doméstico para ler numa sentada.', 'autores', 175, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'freida-mcfadden');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL27729743W', 0, null),
  ('OL-OL37534151W', 1, null),
  ('OL-OL34224558W', 2, null),
  ('OL-OL34612213W', 3, null),
  ('OL-OL35781509W', 4, null),
  ('OL-OL37576476W', 5, null),
  ('OL-OL44800712W', 6, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'freida-mcfadden') c;

-- Harlan Coben (9)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('harlan-coben', 'Harlan Coben', 'Gente comum, segredos antigos e uma reviravolta por capítulo.', 'autores', 176, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'harlan-coben');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL79319W', 0, null),
  ('OL-OL79324W', 1, null),
  ('OL-OL79339W', 2, null),
  ('OL-OL79323W', 3, null),
  ('OL-OL14963222W', 4, null),
  ('OL-OL79329W', 5, null),
  ('OL-OL79343W', 6, null),
  ('OL-OL79327W', 7, null),
  ('OL-OL22297473W', 8, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'harlan-coben') c;

-- Patricia Cornwell (7)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('patricia-cornwell', 'Patricia Cornwell', 'A legista Kay Scarpetta e os casos que só o corpo da vítima explica.', 'autores', 177, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'patricia-cornwell');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL134372W', 0, null),
  ('OL-OL134383W', 1, null),
  ('OL-OL134375W', 2, null),
  ('OL-OL263809W', 3, null),
  ('OL-OL134376W', 4, null),
  ('OL-OL134365W', 5, null),
  ('OL-OL134378W', 6, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'patricia-cornwell') c;

-- Comissário Maigret, de Georges Simenon (6)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('georges-simenon', 'Comissário Maigret, de Georges Simenon', 'O comissário de cachimbo que entende o criminoso antes de prendê-lo.', 'autores', 178, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'georges-simenon');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL1242942W', 0, null),
  ('OL-OL1242903W', 1, null),
  ('OL-OL1242691W', 2, null),
  ('OL-OL1242947W', 3, null),
  ('OL-OL1242922W', 4, null),
  ('OL-OL1242927W', 5, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'georges-simenon') c;

-- John Grisham (8)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('john-grisham', 'John Grisham', 'Advogados, júris e dinheiro sujo.', 'autores', 179, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'john-grisham');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL76984W', 0, null),
  ('OL-OL76974W', 1, null),
  ('OL-OL76980W', 2, null),
  ('OL-OL77013W', 3, null),
  ('OL-OL77015W', 4, null),
  ('OL-OL15369653W', 5, null),
  ('OL-OL19987302W', 6, null),
  ('OL-OL17362473W', 7, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'john-grisham') c;

-- Nicholas Sparks (8)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('nicholas-sparks', 'Nicholas Sparks', 'Cartas, cidades pequenas e finais que pedem lenço.', 'autores', 180, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'nicholas-sparks');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL54797W', 0, null),
  ('OL-OL54813W', 1, null),
  ('OL-OL25691188W', 2, null),
  ('OL-OL14873874W', 3, null),
  ('OL-OL21231981W', 4, null),
  ('OL-OL54809W', 5, null),
  ('OL-OL15250292W', 6, null),
  ('OL-OL18189723W', 7, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'nicholas-sparks') c;

-- Nora Roberts (6)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('nora-roberts', 'Nora Roberts', 'Romance com suspense, família e recomeço.', 'autores', 181, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'nora-roberts');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL111446W', 0, null),
  ('OL-OL111439W', 1, null),
  ('OL-OL111471W', 2, null),
  ('OL-OL111510W', 3, null),
  ('OL-OL15673515W', 4, null),
  ('OL-OL111472W', 5, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'nora-roberts') c;

-- John Green (5)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('john-green', 'John Green', 'Adolescentes que pensam demais, se apaixonam e pegam a estrada.', 'autores', 182, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'john-green');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL16444438W', 0, null),
  ('OL-OL11822690W', 1, null),
  ('OL-OL2130549W', 2, null),
  ('OL-OL16071235W', 3, null),
  ('OL-OL17842319W', 4, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'john-green') c;

-- Philip K. Dick (10)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('philip-k-dick', 'Philip K. Dick', 'O que é real? As histórias que inspiraram Blade Runner e O Homem do Castelo Alto.', 'autores', 183, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'philip-k-dick');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL2172356W', 0, null),
  ('OL-OL2172403W', 1, null),
  ('OL-OL2172454W', 2, null),
  ('OL-OL2172523W', 3, null),
  ('OL-OL2172521W', 4, null),
  ('OL-OL2172502W', 5, null),
  ('OL-OL2172402W', 6, null),
  ('OL-OL2172519W', 7, null),
  ('OL-OL2172352W', 8, null),
  ('OL-OL2172518W', 9, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'philip-k-dick') c;

-- William Gibson (8)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('william-gibson', 'William Gibson', 'O inventor do ciberespaço, de Neuromancer aos futuros de Agência.', 'autores', 184, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'william-gibson');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL27258W', 0, null),
  ('OL-OL27256W', 1, null),
  ('OL-OL27253W', 2, null),
  ('OL-OL27252W', 3, null),
  ('OL-OL27255W', 4, null),
  ('OL-OL15014715W', 5, null),
  ('OL-OL17268037W', 6, null),
  ('OL-OL20639851W', 7, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'william-gibson') c;

-- Arthur C. Clarke (10)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('arthur-c-clarke', 'Arthur C. Clarke', 'Da Odisseia no Espaço ao fim da infância da humanidade.', 'autores', 185, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'arthur-c-clarke');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL17365W', 0, null),
  ('OL-OL17391W', 1, null),
  ('OL-OL17408W', 2, null),
  ('OL-OL17409W', 3, null),
  ('OL-OL17406W', 4, null),
  ('OL-OL17415W', 5, null),
  ('OL-OL17400W', 6, null),
  ('OL-OL17402W', 7, null),
  ('OL-OL17417W', 8, null),
  ('OL-OL17404W', 9, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'arthur-c-clarke') c;

-- Ursula K. Le Guin (8)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('ursula-k-le-guin', 'Ursula K. Le Guin', 'Antropologia de outros planetas e a magia de Terramar.', 'autores', 186, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'ursula-k-le-guin');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL59800W', 0, null),
  ('OL-OL59863W', 1, null),
  ('OL-OL59798W', 2, null),
  ('OL-OL59801W', 3, null),
  ('OL-OL59797W', 4, null),
  ('OL-OL15056584W', 5, null),
  ('OL-OL59834W', 6, null),
  ('OL-OL59812W', 7, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'ursula-k-le-guin') c;

-- Brandon Sanderson (12)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('brandon-sanderson', 'Brandon Sanderson', 'Sistemas de magia, reviravoltas e naves, separados por série.', 'autores', 187, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'brandon-sanderson');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL5738148W', 0, 'Mistborn'),
  ('OL-OL15358691W', 1, 'Os Relatos da Guerra das Tempestades'),
  ('OL-OL16813053W', 2, 'Os Relatos da Guerra das Tempestades'),
  ('OL-OL20842226W', 3, 'Os Relatos da Guerra das Tempestades'),
  ('OL-OL5738150W', 4, 'Outros livros'),
  ('OL-OL5738154W', 5, 'Outros livros'),
  ('OL-OL5738149W', 6, 'Outros livros'),
  ('OL-OL16807297W', 7, 'Outros livros'),
  ('OL-OL17615005W', 8, 'Outros livros'),
  ('OL-OL17834026W', 9, 'Outros livros'),
  ('OL-OL18191919W', 10, 'Outros livros'),
  ('OL-OL19075470W', 11, 'Outros livros')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'brandon-sanderson') c;

-- Michael Crichton (5)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('michael-crichton', 'Michael Crichton', 'Ciência de ponta que sai do controle, com ou sem dinossauros.', 'autores', 188, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'michael-crichton');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL46881W', 0, null),
  ('OL-OL46876W', 1, null),
  ('OL-OL46873W', 2, null),
  ('OL-OL46913W', 3, null),
  ('OL-OL46917W', 4, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'michael-crichton') c;

-- Júlio Verne (15)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('julio-verne', 'Júlio Verne', 'Ao fundo do mar, ao centro da Terra e em volta do mundo.', 'autores', 189, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'julio-verne');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('ENT-0008', 0, null),
  ('OL-OL1099513W', 1, null),
  ('ENT-0012', 2, null),
  ('OL-OL20940863W', 3, null),
  ('OL-OL1099915W', 4, null),
  ('OL-OL1100020W', 5, null),
  ('OL-OL35120170W', 6, null),
  ('OL-OL1100005W', 7, null),
  ('OL-OL24203947W', 8, null),
  ('OL-OL1099995W', 9, null),
  ('OL-OL22503924W', 10, null),
  ('OL-OL1099976W', 11, null),
  ('OL-OL1099693W', 12, null),
  ('OL-OL1100004W', 13, null),
  ('OL-OL35080560W', 14, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'julio-verne') c;

-- Kurt Vonnegut (4)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('kurt-vonnegut', 'Kurt Vonnegut', 'Humor triste contra a guerra e a estupidez.', 'autores', 190, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'kurt-vonnegut');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL98459W', 0, null),
  ('OL-OL98471W', 1, null),
  ('OL-OL98485W', 2, null),
  ('OL-OL98454W', 3, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'kurt-vonnegut') c;

-- Roald Dahl (7)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('roald-dahl', 'Roald Dahl', 'Chocolate, gigantes e bruxas: crianças espertas contra adultos horríveis.', 'autores', 191, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'roald-dahl');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL45790W', 0, null),
  ('OL-OL45886W', 1, null),
  ('OL-OL45885W', 2, null),
  ('OL-OL45793W', 3, null),
  ('OL-OL45866W', 4, null),
  ('OL-OL45878W', 5, null),
  ('OL-OL45846W', 6, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'roald-dahl') c;

-- Carl Sagan (10)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('carl-sagan', 'Carl Sagan', 'O astrônomo que ensinou milhões de pessoas a olhar para cima.', 'autores', 192, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'carl-sagan');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL15829966W', 0, null),
  ('OL-OL2950948W', 1, null),
  ('OL-OL2950942W', 2, null),
  ('OL-OL2950903W', 3, null),
  ('OL-OL4452631W', 4, null),
  ('OL-OL2950952W', 5, null),
  ('OL-OL2950913W', 6, null),
  ('OL-OL2950945W', 7, null),
  ('OL-OL2950928W', 8, null),
  ('OL-OL2950946W', 9, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'carl-sagan') c;

-- Oliver Sacks (5)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('oliver-sacks', 'Oliver Sacks', 'Casos clínicos contados como histórias humanas.', 'autores', 193, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'oliver-sacks');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL1811898W', 0, null),
  ('OL-OL1811905W', 1, null),
  ('OL-OL277255W', 2, null),
  ('OL-OL15424083W', 3, null),
  ('OL-OL17196751W', 4, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'oliver-sacks') c;

-- Suspense e policial (247)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('suspense-e-policial', 'Suspense e policial', 'Detetives, assassinos, espiões e tribunais, dos clássicos aos lançamentos.', 'generos', 194, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'suspense-e-policial');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL19096402W', 0, 'Suspense psicológico'),
  ('OL-OL27729743W', 1, 'Suspense psicológico'),
  ('OL-OL18147682W', 2, 'Suspense psicológico'),
  ('OL-OL20646061W', 3, 'Suspense psicológico'),
  ('OL-OL19715138W', 4, 'Suspense psicológico'),
  ('OL-OL19352876W', 5, 'Suspense psicológico'),
  ('OL-OL17606520W', 6, 'Suspense psicológico'),
  ('OL-OL17797857W', 7, 'Suspense psicológico'),
  ('OL-OL20742637W', 8, 'Suspense psicológico'),
  ('OL-OL24783640W', 9, 'Suspense psicológico'),
  ('OL-OL24554831W', 10, 'Suspense psicológico'),
  ('OL-OL19761909W', 11, 'Suspense psicológico'),
  ('OL-OL19363160W', 12, 'Suspense psicológico'),
  ('OL-OL38056236W', 13, 'Suspense psicológico'),
  ('OL-OL21692056W', 14, 'Suspense psicológico'),
  ('OL-OL19716691W', 15, 'Suspense psicológico'),
  ('OL-OL24212743W', 16, 'Suspense psicológico'),
  ('OL-OL37827517W', 17, 'Suspense psicológico'),
  ('OL-OL17200W', 18, 'Suspense psicológico'),
  ('OL-OL20068530W', 19, 'Suspense psicológico'),
  ('OL-OL16239762W', 20, 'Suspense psicológico'),
  ('OL-OL17112428W', 21, 'Suspense psicológico'),
  ('OL-OL5842017W', 22, 'Suspense psicológico'),
  ('OL-OL19353453W', 23, 'Suspense psicológico'),
  ('OL-OL34612213W', 24, 'Suspense psicológico'),
  ('OL-OL34224558W', 25, 'Suspense psicológico'),
  ('OL-OL35781509W', 26, 'Suspense psicológico'),
  ('OL-OL37576476W', 27, 'Suspense psicológico'),
  ('OL-OL37534151W', 28, 'Suspense psicológico'),
  ('OL-OL44800712W', 29, 'Suspense psicológico'),
  ('OL-OL79339W', 30, 'Suspense psicológico'),
  ('OL-OL79323W', 31, 'Suspense psicológico'),
  ('OL-OL79319W', 32, 'Suspense psicológico'),
  ('OL-OL79324W', 33, 'Suspense psicológico'),
  ('OL-OL14963222W', 34, 'Suspense psicológico'),
  ('OL-OL79329W', 35, 'Suspense psicológico'),
  ('OL-OL79343W', 36, 'Suspense psicológico'),
  ('OL-OL79327W', 37, 'Suspense psicológico'),
  ('OL-OL22297473W', 38, 'Suspense psicológico'),
  ('OL-OL59447W', 39, 'Suspense psicológico'),
  ('OL-OL15411739W', 40, 'Suspense psicológico'),
  ('OL-OL29699W', 41, 'Suspense psicológico'),
  ('OL-OL1881765W', 42, 'Suspense psicológico'),
  ('OL-OL59432W', 43, 'Suspense psicológico'),
  ('OL-OL1881774W', 44, 'Suspense psicológico'),
  ('OL-OL1881770W', 45, 'Suspense psicológico'),
  ('OL-OL15164135W', 46, 'Suspense psicológico'),
  ('OL-OL19761911W', 47, 'Suspense psicológico'),
  ('OL-OL17765039W', 48, 'Suspense psicológico'),
  ('OL-OL29259530W', 49, 'Suspense psicológico'),
  ('OL-OL1881764W', 50, 'Suspense psicológico'),
  ('OL-OL262438W', 51, 'Detetives clássicos'),
  ('OL-OL471576W', 52, 'Detetives clássicos'),
  ('OL-OL471565W', 53, 'Detetives clássicos'),
  ('OL-OL471932W', 54, 'Detetives clássicos'),
  ('OL-OL472470W', 55, 'Detetives clássicos'),
  ('OL-OL472715W', 56, 'Detetives clássicos'),
  ('OL-OL471947W', 57, 'Detetives clássicos'),
  ('OL-OL471895W', 58, 'Detetives clássicos'),
  ('OL-OL471509W', 59, 'Detetives clássicos'),
  ('OL-OL471724W', 60, 'Detetives clássicos'),
  ('OL-OL471841W', 61, 'Detetives clássicos'),
  ('OL-OL471702W', 62, 'Detetives clássicos'),
  ('OL-OL471891W', 63, 'Detetives clássicos'),
  ('OL-OL472145W', 64, 'Detetives clássicos'),
  ('OL-OL471776W', 65, 'Detetives clássicos'),
  ('OL-OL15845689W', 66, 'Detetives clássicos'),
  ('OL-OL262496W', 67, 'Detetives clássicos'),
  ('OL-OL262421W', 68, 'Detetives clássicos'),
  ('OL-OL262454W', 69, 'Detetives clássicos'),
  ('OL-OL262554W', 70, 'Detetives clássicos'),
  ('ENT-0006', 71, 'Detetives clássicos'),
  ('OL-OL262505W', 72, 'Detetives clássicos'),
  ('OL-OL262452W', 73, 'Detetives clássicos'),
  ('OL-OL1242942W', 74, 'Detetives clássicos'),
  ('OL-OL1242903W', 75, 'Detetives clássicos'),
  ('OL-OL1242691W', 76, 'Detetives clássicos'),
  ('OL-OL1242947W', 77, 'Detetives clássicos'),
  ('OL-OL1242922W', 78, 'Detetives clássicos'),
  ('OL-OL1242927W', 79, 'Detetives clássicos'),
  ('OL-OL79766W', 80, 'Detetives clássicos'),
  ('OL-OL76341W', 81, 'Detetives clássicos'),
  ('OL-OL1064287W', 82, 'Detetives clássicos'),
  ('OL-OL1064277W', 83, 'Detetives clássicos'),
  ('OL-OL1064284W', 84, 'Detetives clássicos'),
  ('OL-OL47266W', 85, 'Detetives clássicos'),
  ('OL-OL176045W', 86, 'Detetives clássicos'),
  ('OL-OL3297229W', 87, 'Detetives clássicos'),
  ('OL-OL5591844W', 88, 'Detetives clássicos'),
  ('OL-OL5784622W', 89, 'Investigação e crime'),
  ('OL-OL14909364W', 90, 'Investigação e crime'),
  ('OL-OL20112566W', 91, 'Investigação e crime'),
  ('OL-OL23480W', 92, 'Investigação e crime'),
  ('OL-OL23478W', 93, 'Investigação e crime'),
  ('OL-OL16805041W', 94, 'Investigação e crime'),
  ('OL-OL17887580W', 95, 'Investigação e crime'),
  ('OL-OL24662687W', 96, 'Investigação e crime'),
  ('OL-OL17929558W', 97, 'Investigação e crime'),
  ('OL-OL17929039W', 98, 'Investigação e crime'),
  ('OL-OL1002087W', 99, 'Investigação e crime'),
  ('OL-OL23481W', 100, 'Investigação e crime'),
  ('OL-OL20734286W', 101, 'Investigação e crime'),
  ('OL-OL34671996W', 102, 'Investigação e crime'),
  ('OL-OL20878311W', 103, 'Investigação e crime'),
  ('OL-OL134372W', 104, 'Investigação e crime'),
  ('OL-OL134383W', 105, 'Investigação e crime'),
  ('OL-OL134375W', 106, 'Investigação e crime'),
  ('OL-OL263809W', 107, 'Investigação e crime'),
  ('OL-OL134376W', 108, 'Investigação e crime'),
  ('OL-OL134365W', 109, 'Investigação e crime'),
  ('OL-OL134378W', 110, 'Investigação e crime'),
  ('OL-OL510886W', 111, 'Investigação e crime'),
  ('OL-OL510890W', 112, 'Investigação e crime'),
  ('OL-OL510905W', 113, 'Investigação e crime'),
  ('OL-OL510942W', 114, 'Investigação e crime'),
  ('OL-OL17210W', 115, 'Investigação e crime'),
  ('OL-OL17206W', 116, 'Investigação e crime'),
  ('OL-OL17211W', 117, 'Investigação e crime'),
  ('OL-OL14871616W', 118, 'Investigação e crime'),
  ('OL-OL14871608W', 119, 'Investigação e crime'),
  ('OL-OL16183846W', 120, 'Investigação e crime'),
  ('OL-OL20261658W', 121, 'Investigação e crime'),
  ('OL-OL158657W', 122, 'Investigação e crime'),
  ('OL-OL15178392W', 123, 'Investigação e crime'),
  ('OL-OL553839W', 124, 'Investigação e crime'),
  ('OL-OL17420025W', 125, 'Investigação e crime'),
  ('OL-OL21575925W', 126, 'Investigação e crime'),
  ('OL-OL111686W', 127, 'Investigação e crime'),
  ('OL-OL15723140W', 128, 'Espionagem, conspiração e tribunal'),
  ('OL-OL76524W', 129, 'Espionagem, conspiração e tribunal'),
  ('OL-OL76837W', 130, 'Espionagem, conspiração e tribunal'),
  ('OL-OL76833W', 131, 'Espionagem, conspiração e tribunal'),
  ('OL-OL16804289W', 132, 'Espionagem, conspiração e tribunal'),
  ('OL-OL17878702W', 133, 'Espionagem, conspiração e tribunal'),
  ('OL-OL76836W', 134, 'Espionagem, conspiração e tribunal'),
  ('OL-OL76835W', 135, 'Espionagem, conspiração e tribunal'),
  ('OL-OL14873315W', 136, 'Espionagem, conspiração e tribunal'),
  ('OL-OL7923819W', 137, 'Espionagem, conspiração e tribunal'),
  ('OL-OL10498290W', 138, 'Espionagem, conspiração e tribunal'),
  ('OL-OL85747W', 139, 'Espionagem, conspiração e tribunal'),
  ('OL-OL85750W', 140, 'Espionagem, conspiração e tribunal'),
  ('OL-OL80763W', 141, 'Espionagem, conspiração e tribunal'),
  ('OL-OL157617W', 142, 'Espionagem, conspiração e tribunal'),
  ('OL-OL76974W', 143, 'Espionagem, conspiração e tribunal'),
  ('OL-OL76980W', 144, 'Espionagem, conspiração e tribunal'),
  ('OL-OL15369653W', 145, 'Espionagem, conspiração e tribunal'),
  ('OL-OL17362473W', 146, 'Espionagem, conspiração e tribunal'),
  ('OL-OL15723131W', 147, 'Espionagem, conspiração e tribunal'),
  ('OL-OL15723135W', 148, 'Espionagem, conspiração e tribunal'),
  ('OL-OL2664705W', 149, 'Espionagem, conspiração e tribunal'),
  ('OL-OL894071W', 150, 'Espionagem, conspiração e tribunal'),
  ('OL-OL85748W', 151, 'Espionagem, conspiração e tribunal'),
  ('OL-OL449013W', 152, 'Espionagem, conspiração e tribunal'),
  ('OL-OL448924W', 153, 'Espionagem, conspiração e tribunal'),
  ('OL-OL77013W', 154, 'Espionagem, conspiração e tribunal'),
  ('OL-OL181821W', 155, 'Espionagem, conspiração e tribunal'),
  ('OL-OL29776W', 156, 'Espionagem, conspiração e tribunal'),
  ('OL-OL15723132W', 157, 'Espionagem, conspiração e tribunal'),
  ('OL-OL1673194W', 158, 'Espionagem, conspiração e tribunal'),
  ('OL-OL1881769W', 159, 'Espionagem, conspiração e tribunal'),
  ('OL-OL1881761W', 160, 'Espionagem, conspiração e tribunal'),
  ('OL-OL19987302W', 161, 'Espionagem, conspiração e tribunal'),
  ('OL-OL8257433W', 162, 'Espionagem, conspiração e tribunal'),
  ('OL-OL1881759W', 163, 'Espionagem, conspiração e tribunal'),
  ('OL-OL15398323W', 164, 'Espionagem, conspiração e tribunal'),
  ('OL-OL16047848W', 165, 'Espionagem, conspiração e tribunal'),
  ('OL-OL21180743W', 166, 'Espionagem, conspiração e tribunal'),
  ('OL-OL18821822W', 167, 'Espionagem, conspiração e tribunal'),
  ('OL-OL20869042W', 168, 'Espionagem, conspiração e tribunal'),
  ('OL-OL40875W', 169, 'Mais suspense'),
  ('OL-OL13537898W', 170, 'Mais suspense'),
  ('OL-OL76487W', 171, 'Mais suspense'),
  ('OL-OL106075W', 172, 'Mais suspense'),
  ('OL-OL5591827W', 173, 'Mais suspense'),
  ('OL-OL36633W', 174, 'Mais suspense'),
  ('OL-OL3295516W', 175, 'Mais suspense'),
  ('OL-OL85753W', 176, 'Mais suspense'),
  ('OL-OL2446116W', 177, 'Mais suspense'),
  ('OL-OL85745W', 178, 'Mais suspense'),
  ('OL-OL15008W', 179, 'Mais suspense'),
  ('OL-OL15028W', 180, 'Mais suspense'),
  ('OL-OL149171W', 181, 'Mais suspense'),
  ('OL-OL1807144W', 182, 'Mais suspense'),
  ('OL-OL134834W', 183, 'Mais suspense'),
  ('OL-OL46913W', 184, 'Mais suspense'),
  ('OL-OL8996439W', 185, 'Mais suspense'),
  ('OL-OL1673260W', 186, 'Mais suspense'),
  ('OL-OL263301W', 187, 'Mais suspense'),
  ('OL-OL46881W', 188, 'Mais suspense'),
  ('OL-OL4321141W', 189, 'Mais suspense'),
  ('OL-OL12989W', 190, 'Mais suspense'),
  ('OL-OL50450W', 191, 'Mais suspense'),
  ('OL-OL3754941W', 192, 'Mais suspense'),
  ('OL-OL1001981W', 193, 'Mais suspense'),
  ('OL-OL46876W', 194, 'Mais suspense'),
  ('OL-OL553752W', 195, 'Mais suspense'),
  ('OL-OL76984W', 196, 'Mais suspense'),
  ('OL-OL81629W', 197, 'Mais suspense'),
  ('OL-OL81609W', 198, 'Mais suspense'),
  ('OL-OL41243W', 199, 'Mais suspense'),
  ('OL-OL111471W', 200, 'Mais suspense'),
  ('OL-OL32195W', 201, 'Mais suspense'),
  ('OL-OL15673515W', 202, 'Mais suspense'),
  ('OL-OL81596W', 203, 'Mais suspense'),
  ('OL-OL278437W', 204, 'Mais suspense'),
  ('OL-OL1902467W', 205, 'Mais suspense'),
  ('OL-OL22914W', 206, 'Mais suspense'),
  ('OL-OL167160W', 207, 'Mais suspense'),
  ('OL-OL1902472W', 208, 'Mais suspense'),
  ('OL-OL15014715W', 209, 'Mais suspense'),
  ('OL-OL5962664W', 210, 'Mais suspense'),
  ('OL-OL6036830W', 211, 'Mais suspense'),
  ('OL-OL111472W', 212, 'Mais suspense'),
  ('OL-OL1914078W', 213, 'Mais suspense'),
  ('OL-OL3968346W', 214, 'Mais suspense'),
  ('OL-OL1909144W', 215, 'Mais suspense'),
  ('OL-OL1807045W', 216, 'Mais suspense'),
  ('OL-OL119430W', 217, 'Mais suspense'),
  ('OL-OL276726W', 218, 'Mais suspense'),
  ('OL-OL5842018W', 219, 'Mais suspense'),
  ('OL-OL3475315W', 220, 'Mais suspense'),
  ('OL-OL15165640W', 221, 'Mais suspense'),
  ('OL-OL41251W', 222, 'Mais suspense'),
  ('OL-OL15119838W', 223, 'Mais suspense'),
  ('OL-OL14917748W', 224, 'Mais suspense'),
  ('OL-OL17351965W', 225, 'Mais suspense'),
  ('OL-OL2636648W', 226, 'Mais suspense'),
  ('OL-OL16151508W', 227, 'Mais suspense'),
  ('OL-OL16803046W', 228, 'Mais suspense'),
  ('OL-OL16802476W', 229, 'Mais suspense'),
  ('OL-OL16806416W', 230, 'Mais suspense'),
  ('OL-OL16810597W', 231, 'Mais suspense'),
  ('OL-OL17268007W', 232, 'Mais suspense'),
  ('OL-OL17268037W', 233, 'Mais suspense'),
  ('OL-OL19669891W', 234, 'Mais suspense'),
  ('OL-OL17358795W', 235, 'Mais suspense'),
  ('OL-OL20036652W', 236, 'Mais suspense'),
  ('OL-OL20022567W', 237, 'Mais suspense'),
  ('OL-OL19333591W', 238, 'Mais suspense'),
  ('OL-OL19330477W', 239, 'Mais suspense'),
  ('OL-OL17937105W', 240, 'Mais suspense'),
  ('OL-OL21693958W', 241, 'Mais suspense'),
  ('OL-OL20663157W', 242, 'Mais suspense'),
  ('OL-OL20650641W', 243, 'Mais suspense'),
  ('OL-OL24229351W', 244, 'Mais suspense'),
  ('OL-OL36213841W', 245, 'Mais suspense'),
  ('OL-OL34057778W', 246, 'Mais suspense')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'suspense-e-policial') c;

-- Terror (95)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('terror', 'Terror', 'Casas assombradas, vampiros, possessões e medo de verdade.', 'generos', 195, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'terror');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL450063W', 0, 'Clássicos do medo'),
  ('OL-OL927199W', 1, 'Clássicos do medo'),
  ('OL-OL3171069W', 2, 'Clássicos do medo'),
  ('OL-OL28313W', 3, 'Clássicos do medo'),
  ('OL-OL11374287W', 4, 'Clássicos do medo'),
  ('OL-OL1833989W', 5, 'Clássicos do medo'),
  ('OL-OL276386W', 6, 'Clássicos do medo'),
  ('OL-OL13537898W', 7, 'Clássicos do medo'),
  ('DP-0046', 8, 'Clássicos do medo'),
  ('OL-OL85892W', 9, 'Clássicos do medo'),
  ('OL-OL24156W', 10, 'Clássicos do medo'),
  ('OL-OL2895536W', 11, 'Clássicos do medo'),
  ('OL-OL8127201W', 12, 'Clássicos do medo'),
  ('OL-OL3171087W', 13, 'Clássicos do medo'),
  ('OL-OL41078W', 14, 'Clássicos do medo'),
  ('OL-OL41068W', 15, 'Clássicos do medo'),
  ('OL-OL41050W', 16, 'Clássicos do medo'),
  ('OL-OL695211W', 17, 'Clássicos do medo'),
  ('OL-OL3388961W', 18, 'Clássicos do medo'),
  ('OL-OL2772007W', 19, 'Clássicos do medo'),
  ('OL-OL15330907W', 20, 'Clássicos do medo'),
  ('OL-OL152269W', 21, 'Clássicos do medo'),
  ('OL-OL8083835W', 22, 'Clássicos do medo'),
  ('OL-OL777848W', 23, 'Clássicos do medo'),
  ('OL-OL117164W', 24, 'Clássicos do medo'),
  ('OL-OL3389031W', 25, 'Clássicos do medo'),
  ('OL-OL17857318W', 26, 'Terror de hoje'),
  ('OL-OL24320550W', 27, 'Terror de hoje'),
  ('OL-OL16802476W', 28, 'Terror de hoje'),
  ('OL-OL32195W', 29, 'Terror de hoje'),
  ('OL-OL17638650W', 30, 'Terror de hoje'),
  ('OL-OL19333591W', 31, 'Terror de hoje'),
  ('OL-OL27963469W', 32, 'Terror de hoje'),
  ('OL-OL77826W', 33, 'Terror de hoje'),
  ('OL-OL5969057W', 34, 'Terror de hoje'),
  ('OL-OL15093171W', 35, 'Terror de hoje'),
  ('OL-OL3552895W', 36, 'Terror de hoje'),
  ('OL-OL14990655W', 37, 'Terror de hoje'),
  ('OL-OL278110W', 38, 'Terror de hoje'),
  ('OL-OL6437366W', 39, 'Terror de hoje'),
  ('OL-OL1963316W', 40, 'Terror de hoje'),
  ('OL-OL17722004W', 41, 'Terror de hoje'),
  ('OL-OL81626W', 42, 'Stephen King'),
  ('OL-OL81633W', 43, 'Stephen King'),
  ('OL-OL81613W', 44, 'Stephen King'),
  ('OL-OL81631W', 45, 'Stephen King'),
  ('OL-OL81632W', 46, 'Stephen King'),
  ('OL-OL81634W', 47, 'Stephen King'),
  ('OL-OL81618W', 48, 'Stephen King'),
  ('OL-OL9973101W', 49, 'Stephen King'),
  ('OL-OL81630W', 50, 'Stephen King'),
  ('OL-OL81610W', 51, 'Stephen King'),
  ('OL-OL81619W', 52, 'Stephen King'),
  ('OL-OL149210W', 53, 'Stephen King'),
  ('OL-OL81599W', 54, 'Stephen King'),
  ('OL-OL81607W', 55, 'Stephen King'),
  ('OL-OL81614W', 56, 'Stephen King'),
  ('OL-OL81611W', 57, 'Stephen King'),
  ('OL-OL81597W', 58, 'Stephen King'),
  ('OL-OL81584W', 59, 'Stephen King'),
  ('OL-OL81588W', 60, 'Stephen King'),
  ('OL-OL16806877W', 61, 'Stephen King'),
  ('OL-OL20126932W', 62, 'Stephen King'),
  ('OL-OL679358W', 63, 'Para os mais novos'),
  ('OL-OL72428W', 64, 'Para os mais novos'),
  ('OL-OL72431W', 65, 'Para os mais novos'),
  ('OL-OL72362W', 66, 'Para os mais novos'),
  ('OL-OL72229W', 67, 'Para os mais novos'),
  ('OL-OL72273W', 68, 'Para os mais novos'),
  ('OL-OL15094235W', 69, 'Para os mais novos'),
  ('OL-OL5727076W', 70, 'Para os mais novos'),
  ('OL-OL183675W', 71, 'Mais terror'),
  ('OL-OL273550W', 72, 'Mais terror'),
  ('OL-OL41059W', 73, 'Mais terror'),
  ('OL-OL27299426W', 74, 'Mais terror'),
  ('OL-OL872225W', 75, 'Mais terror'),
  ('OL-OL28319W', 76, 'Mais terror'),
  ('OL-OL4201255W', 77, 'Mais terror'),
  ('OL-OL4444230W', 78, 'Mais terror'),
  ('OL-OL277730W', 79, 'Mais terror'),
  ('OL-OL77842W', 80, 'Mais terror'),
  ('OL-OL4444210W', 81, 'Mais terror'),
  ('OL-OL77819W', 82, 'Mais terror'),
  ('OL-OL77832W', 83, 'Mais terror'),
  ('OL-OL8955527W', 84, 'Mais terror'),
  ('OL-OL77848W', 85, 'Mais terror'),
  ('OL-OL15621360W', 86, 'Mais terror'),
  ('OL-OL14982396W', 87, 'Mais terror'),
  ('OL-OL16099563W', 88, 'Mais terror'),
  ('OL-OL19330481W', 89, 'Mais terror'),
  ('OL-OL17793648W', 90, 'Mais terror'),
  ('OL-OL20148554W', 91, 'Mais terror'),
  ('OL-OL19754723W', 92, 'Mais terror'),
  ('OL-OL43304946W', 93, 'Mais terror'),
  ('OL-OL44200690W', 94, 'Mais terror')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'terror') c;

-- Ficção científica (222)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('ficcao-cientifica', 'Ficção científica', 'Futuros, máquinas, outros planetas e o que eles dizem sobre nós.', 'generos', 196, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'ficcao-cientifica');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL1168083W', 0, 'Distopias e fim do mundo'),
  ('OL-OL103123W', 1, 'Distopias e fim do mundo'),
  ('OL-OL64365W', 2, 'Distopias e fim do mundo'),
  ('OL-OL675783W', 3, 'Distopias e fim do mundo'),
  ('OL-OL20129837W', 4, 'Distopias e fim do mundo'),
  ('OL-OL261794W', 5, 'Distopias e fim do mundo'),
  ('OL-OL675722W', 6, 'Distopias e fim do mundo'),
  ('OL-OL35616W', 7, 'Distopias e fim do mundo'),
  ('OL-OL40873W', 8, 'Distopias e fim do mundo'),
  ('OL-OL2626638W', 9, 'Distopias e fim do mundo'),
  ('OL-OL2046154W', 10, 'Distopias e fim do mundo'),
  ('OL-OL102360W', 11, 'Distopias e fim do mundo'),
  ('OL-OL11334034W', 12, 'Distopias e fim do mundo'),
  ('OL-OL510890W', 13, 'Distopias e fim do mundo'),
  ('OL-OL29243926W', 14, 'Distopias e fim do mundo'),
  ('OL-OL35623W', 15, 'Distopias e fim do mundo'),
  ('OL-OL17202418W', 16, 'Distopias e fim do mundo'),
  ('OL-OL59038W', 17, 'Distopias e fim do mundo'),
  ('OL-OL731737W', 18, 'Distopias e fim do mundo'),
  ('OL-OL51145W', 19, 'Distopias e fim do mundo'),
  ('OL-OL74485W', 20, 'Distopias e fim do mundo'),
  ('OL-OL450124W', 21, 'Distopias e fim do mundo'),
  ('OL-OL575639W', 22, 'Distopias e fim do mundo'),
  ('OL-OL2172518W', 23, 'Distopias e fim do mundo'),
  ('OL-OL2172502W', 24, 'Distopias e fim do mundo'),
  ('OL-OL893414W', 25, 'Espaço e outros planetas'),
  ('OL-OL17091839W', 26, 'Espaço e outros planetas'),
  ('OL-OL21745884W', 27, 'Espaço e outros planetas'),
  ('OL-OL49488W', 28, 'Espaço e outros planetas'),
  ('OL-OL109524W', 29, 'Espaço e outros planetas'),
  ('OL-OL1963268W', 30, 'Espaço e outros planetas'),
  ('OL-OL1963251W', 31, 'Espaço e outros planetas'),
  ('OL-OL1963279W', 32, 'Espaço e outros planetas'),
  ('OL-OL17716925W', 33, 'Espaço e outros planetas'),
  ('OL-OL17062644W', 34, 'Espaço e outros planetas'),
  ('OL-OL17358701W', 35, 'Espaço e outros planetas'),
  ('OL-OL271163W', 36, 'Espaço e outros planetas'),
  ('OL-OL59740W', 37, 'Espaço e outros planetas'),
  ('OL-OL46515196W', 38, 'Espaço e outros planetas'),
  ('OL-OL17417W', 39, 'Espaço e outros planetas'),
  ('OL-OL103134W', 40, 'Espaço e outros planetas'),
  ('OL-OL7967812W', 41, 'Espaço e outros planetas'),
  ('OL-OL5734645W', 42, 'Espaço e outros planetas'),
  ('OL-OL5734646W', 43, 'Espaço e outros planetas'),
  ('OL-OL24337701W', 44, 'Espaço e outros planetas'),
  ('OL-OL17914663W', 45, 'Espaço e outros planetas'),
  ('OL-OL19747311W', 46, 'Espaço e outros planetas'),
  ('OL-OL19753589W', 47, 'Espaço e outros planetas'),
  ('OL-OL19763338W', 48, 'Espaço e outros planetas'),
  ('OL-OL1319418W', 49, 'Espaço e outros planetas'),
  ('OL-OL1639191W', 50, 'Espaço e outros planetas'),
  ('OL-OL14951012W', 51, 'Espaço e outros planetas'),
  ('OL-OL16114008W', 52, 'Espaço e outros planetas'),
  ('OL-OL90571W', 53, 'Espaço e outros planetas'),
  ('OL-OL71163W', 54, 'Espaço e outros planetas'),
  ('OL-OL71165W', 55, 'Espaço e outros planetas'),
  ('OL-OL1100005W', 56, 'Espaço e outros planetas'),
  ('OL-OL7477971W', 57, 'Espaço e outros planetas'),
  ('OL-OL17406W', 58, 'Espaço e outros planetas'),
  ('OL-OL17404W', 59, 'Espaço e outros planetas'),
  ('OL-OL31248W', 60, 'Espaço e outros planetas'),
  ('OL-OL2172521W', 61, 'Espaço e outros planetas'),
  ('OL-OL27258W', 62, 'Realidade virtual e ciberespaço'),
  ('OL-OL15936512W', 63, 'Realidade virtual e ciberespaço'),
  ('OL-OL20907281W', 64, 'Realidade virtual e ciberespaço'),
  ('OL-OL38501W', 65, 'Realidade virtual e ciberespaço'),
  ('OL-OL29914687W', 66, 'Realidade virtual e ciberespaço'),
  ('OL-OL5735363W', 67, 'Para jovens'),
  ('OL-OL15719630W', 68, 'Para jovens'),
  ('OL-OL16820266W', 69, 'Para jovens'),
  ('OL-OL17876096W', 70, 'Para jovens'),
  ('OL-OL17852712W', 71, 'Para jovens'),
  ('OL-OL18191919W', 72, 'Para jovens'),
  ('OL-OL19075470W', 73, 'Para jovens'),
  ('OL-OL17615005W', 74, 'Para jovens'),
  ('OL-OL17076473W', 75, 'Para jovens'),
  ('OL-OL5826881W', 76, 'Para jovens'),
  ('OL-OL17799557W', 77, 'Para jovens'),
  ('OL-OL17394009W', 78, 'Para jovens'),
  ('OL-OL15280980W', 79, 'Para jovens'),
  ('OL-OL17343072W', 80, 'Para jovens'),
  ('OL-OL16807297W', 81, 'Para jovens'),
  ('ENT-0005', 82, 'Clássicos'),
  ('OL-OL52266W', 83, 'Clássicos'),
  ('OL-OL515754W', 84, 'Clássicos'),
  ('OL-OL44105249W', 85, 'Clássicos'),
  ('OL-OL24156W', 86, 'Clássicos'),
  ('OL-OL46172W', 87, 'Clássicos'),
  ('OL-OL46299W', 88, 'Clássicos'),
  ('OL-OL46125W', 89, 'Clássicos'),
  ('OL-OL46224W', 90, 'Clássicos'),
  ('OL-OL46309W', 91, 'Clássicos'),
  ('OL-OL46390W', 92, 'Clássicos'),
  ('OL-OL46302W', 93, 'Clássicos'),
  ('OL-OL46347W', 94, 'Clássicos'),
  ('OL-OL46241W', 95, 'Clássicos'),
  ('OL-OL46401W', 96, 'Clássicos'),
  ('OL-OL46398W', 97, 'Clássicos'),
  ('OL-OL46377W', 98, 'Clássicos'),
  ('OL-OL46178W', 99, 'Clássicos'),
  ('OL-OL46337W', 100, 'Clássicos'),
  ('OL-OL46375W', 101, 'Clássicos'),
  ('OL-OL46402W', 102, 'Clássicos'),
  ('OL-OL46399W', 103, 'Clássicos'),
  ('OL-OL46385W', 104, 'Clássicos'),
  ('OL-OL46108W', 105, 'Clássicos'),
  ('OL-OL14959508W', 106, 'Clássicos'),
  ('OL-OL46374W', 107, 'Clássicos'),
  ('OL-OL46395W', 108, 'Clássicos'),
  ('OL-OL46283W', 109, 'Clássicos'),
  ('OL-OL17365W', 110, 'Clássicos'),
  ('OL-OL17391W', 111, 'Clássicos'),
  ('OL-OL17408W', 112, 'Clássicos'),
  ('OL-OL17409W', 113, 'Clássicos'),
  ('OL-OL17415W', 114, 'Clássicos'),
  ('OL-OL17400W', 115, 'Clássicos'),
  ('OL-OL17402W', 116, 'Clássicos'),
  ('OL-OL2172356W', 117, 'Clássicos'),
  ('OL-OL2172403W', 118, 'Clássicos'),
  ('OL-OL2172454W', 119, 'Clássicos'),
  ('OL-OL2172523W', 120, 'Clássicos'),
  ('OL-OL2172402W', 121, 'Clássicos'),
  ('OL-OL2172519W', 122, 'Clássicos'),
  ('OL-OL2172352W', 123, 'Clássicos'),
  ('OL-OL98459W', 124, 'Clássicos'),
  ('OL-OL98471W', 125, 'Clássicos'),
  ('OL-OL98485W', 126, 'Clássicos'),
  ('OL-OL98454W', 127, 'Clássicos'),
  ('OL-OL59800W', 128, 'Clássicos'),
  ('OL-OL59863W', 129, 'Clássicos'),
  ('OL-OL59798W', 130, 'Clássicos'),
  ('OL-OL59801W', 131, 'Clássicos'),
  ('OL-OL59797W', 132, 'Clássicos'),
  ('OL-OL15056584W', 133, 'Clássicos'),
  ('OL-OL59834W', 134, 'Clássicos'),
  ('OL-OL59812W', 135, 'Clássicos'),
  ('OL-OL2163649W', 136, 'Clássicos'),
  ('OL-OL2163655W', 137, 'Clássicos'),
  ('OL-OL2163623W', 138, 'Clássicos'),
  ('OL-OL2163719W', 139, 'Clássicos'),
  ('OL-OL2163638W', 140, 'Clássicos'),
  ('OL-OL5725953W', 141, 'Clássicos'),
  ('OL-OL16450971W', 142, 'Clássicos'),
  ('OL-OL893461W', 143, 'Clássicos'),
  ('OL-OL893516W', 144, 'Clássicos'),
  ('OL-OL893515W', 145, 'Clássicos'),
  ('OL-OL893502W', 146, 'Clássicos'),
  ('OL-OL893508W', 147, 'Clássicos'),
  ('OL-OL1100020W', 148, 'Clássicos'),
  ('OL-OL103128W', 149, 'Clássicos'),
  ('OL-OL71166W', 150, 'Clássicos'),
  ('OL-OL74497W', 151, 'Clássicos'),
  ('OL-OL52114W', 152, 'Clássicos'),
  ('OL-OL1819353W', 153, 'Clássicos'),
  ('OL-OL32439117W', 154, 'Clássicos'),
  ('OL-OL14944456W', 155, 'Clássicos'),
  ('OL-OL2132807W', 156, 'Clássicos'),
  ('OL-OL1737320W', 157, 'Clássicos'),
  ('OL-OL61825W', 158, 'Clássicos'),
  ('OL-OL6904242W', 159, 'Clássicos'),
  ('OL-OL827243W', 160, 'Clássicos'),
  ('ENT-0008', 161, 'Mais ficção científica'),
  ('OL-OL118388W', 162, 'Mais ficção científica'),
  ('OL-OL52195W', 163, 'Mais ficção científica'),
  ('OL-OL1265023W', 164, 'Mais ficção científica'),
  ('OL-OL56834W', 165, 'Mais ficção científica'),
  ('OL-OL13992W', 166, 'Mais ficção científica'),
  ('OL-OL102561W', 167, 'Mais ficção científica'),
  ('OL-OL46917W', 168, 'Mais ficção científica'),
  ('OL-OL84116W', 169, 'Mais ficção científica'),
  ('OL-OL5354800W', 170, 'Mais ficção científica'),
  ('OL-OL2950903W', 171, 'Mais ficção científica'),
  ('OL-OL27256W', 172, 'Mais ficção científica'),
  ('OL-OL49580W', 173, 'Mais ficção científica'),
  ('OL-OL1955929W', 174, 'Mais ficção científica'),
  ('OL-OL14871974W', 175, 'Mais ficção científica'),
  ('OL-OL27252W', 176, 'Mais ficção científica'),
  ('OL-OL3093029W', 177, 'Mais ficção científica'),
  ('OL-OL102605W', 178, 'Mais ficção científica'),
  ('OL-OL35621W', 179, 'Mais ficção científica'),
  ('OL-OL27255W', 180, 'Mais ficção científica'),
  ('OL-OL5804777W', 181, 'Mais ficção científica'),
  ('OL-C10885187', 182, 'Mais ficção científica'),
  ('OL-OL16314245W', 183, 'Mais ficção científica'),
  ('OL-OL5843809W', 184, 'Mais ficção científica'),
  ('OL-OL5735360W', 185, 'Mais ficção científica'),
  ('OL-OL6027236W', 186, 'Mais ficção científica'),
  ('OL-OL14908941W', 187, 'Mais ficção científica'),
  ('OL-OL15395372W', 188, 'Mais ficção científica'),
  ('OL-OL15414803W', 189, 'Mais ficção científica'),
  ('OL-OL16099103W', 190, 'Mais ficção científica'),
  ('OL-OL16002468W', 191, 'Mais ficção científica'),
  ('OL-OL16325201W', 192, 'Mais ficção científica'),
  ('OL-OL16576791W', 193, 'Mais ficção científica'),
  ('OL-OL17081053W', 194, 'Mais ficção científica'),
  ('OL-OL16808471W', 195, 'Mais ficção científica'),
  ('OL-OL19090047W', 196, 'Mais ficção científica'),
  ('OL-OL17453058W', 197, 'Mais ficção científica'),
  ('OL-OL20760166W', 198, 'Mais ficção científica'),
  ('OL-OL17615042W', 199, 'Mais ficção científica'),
  ('OL-OL17867847W', 200, 'Mais ficção científica'),
  ('OL-OL20131501W', 201, 'Mais ficção científica'),
  ('OL-OL19369714W', 202, 'Mais ficção científica'),
  ('OL-OL20001829W', 203, 'Mais ficção científica'),
  ('OL-OL29402358W', 204, 'Mais ficção científica'),
  ('OL-OL17897265W', 205, 'Mais ficção científica'),
  ('OL-OL17843491W', 206, 'Mais ficção científica'),
  ('OL-C8084626', 207, 'Mais ficção científica'),
  ('OL-OL17340195W', 208, 'Mais ficção científica'),
  ('OL-OL17837968W', 209, 'Mais ficção científica'),
  ('OL-OL17937993W', 210, 'Mais ficção científica'),
  ('OL-C8571199', 211, 'Mais ficção científica'),
  ('OL-OL19627215W', 212, 'Mais ficção científica'),
  ('OL-OL19324556W', 213, 'Mais ficção científica'),
  ('OL-OL19649739W', 214, 'Mais ficção científica'),
  ('OL-OL20883297W', 215, 'Mais ficção científica'),
  ('OL-OL20077655W', 216, 'Mais ficção científica'),
  ('OL-OL19859295W', 217, 'Mais ficção científica'),
  ('OL-OL20716197W', 218, 'Mais ficção científica'),
  ('OL-OL20639851W', 219, 'Mais ficção científica'),
  ('OL-OL22561871W', 220, 'Mais ficção científica'),
  ('OL-OL24228313W', 221, 'Mais ficção científica')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'ficcao-cientifica') c;

-- Fantasia (265)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('fantasia', 'Fantasia', 'Magia, mitos e mundos paralelos, além das grandes sagas.', 'generos', 197, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'fantasia');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL27482W', 0, 'Para entrar em outro mundo'),
  ('OL-OL679360W', 1, 'Para entrar em outro mundo'),
  ('OL-OL2271589W', 2, 'Para entrar em outro mundo'),
  ('OL-OL8479867W', 3, 'Para entrar em outro mundo'),
  ('OL-OL20965973W', 4, 'Para entrar em outro mundo'),
  ('OL-OL20796936W', 5, 'Para entrar em outro mundo'),
  ('OL-OL18012166W', 6, 'Para entrar em outro mundo'),
  ('OL-OL16086747W', 7, 'Para entrar em outro mundo'),
  ('OL-OL5703422W', 8, 'Para entrar em outro mundo'),
  ('OL-OL26443093W', 9, 'Para entrar em outro mundo'),
  ('OL-OL19351054W', 10, 'Para entrar em outro mundo'),
  ('OL-OL21213411W', 11, 'Para entrar em outro mundo'),
  ('OL-OL941669W', 12, 'Para entrar em outro mundo'),
  ('OL-OL453936W', 13, 'Para entrar em outro mundo'),
  ('OL-OL71037W', 14, 'Para entrar em outro mundo'),
  ('OL-OL59798W', 15, 'Para entrar em outro mundo'),
  ('OL-OL60149W', 16, 'Para entrar em outro mundo'),
  ('OL-OL486967W', 17, 'Para entrar em outro mundo'),
  ('OL-OL15833328W', 18, 'Para entrar em outro mundo'),
  ('OL-OL20893680W', 19, 'Para entrar em outro mundo'),
  ('OL-OL20157354W', 20, 'Para entrar em outro mundo'),
  ('OL-OL22485031W', 21, 'Para entrar em outro mundo'),
  ('OL-OL17850410W', 22, 'Para entrar em outro mundo'),
  ('OL-OL8455255W', 23, 'Para entrar em outro mundo'),
  ('OL-OL24158665W', 24, 'Para entrar em outro mundo'),
  ('OL-OL20918935W', 25, 'Para entrar em outro mundo'),
  ('OL-OL46862929W', 26, 'Para entrar em outro mundo'),
  ('OL-OL679266W', 27, 'Para entrar em outro mundo'),
  ('OL-OL27479W', 28, 'Para entrar em outro mundo'),
  ('OL-OL27455W', 29, 'Para entrar em outro mundo'),
  ('OL-OL46905835W', 30, 'Para entrar em outro mundo'),
  ('OL-OL71132W', 31, 'Para entrar em outro mundo'),
  ('OL-OL15449W', 32, 'Para entrar em outro mundo'),
  ('OL-OL18396W', 33, 'Para entrar em outro mundo'),
  ('OL-OL18415W', 34, 'Para entrar em outro mundo'),
  ('OL-OL26459W', 35, 'Para entrar em outro mundo'),
  ('OL-OL15351W', 36, 'Para entrar em outro mundo'),
  ('OL-OL14992013W', 37, 'Para entrar em outro mundo'),
  ('OL-OL60141W', 38, 'Para entrar em outro mundo'),
  ('OL-OL16341254W', 39, 'Para entrar em outro mundo'),
  ('OL-OL5738149W', 40, 'Para entrar em outro mundo'),
  ('OL-OL14372W', 41, 'Para entrar em outro mundo'),
  ('OL-OL17357379W', 42, 'Para entrar em outro mundo'),
  ('OL-OL23761W', 43, 'Para entrar em outro mundo'),
  ('OL-OL82563W', 44, 'Hogwarts'),
  ('OL-OL82537W', 45, 'Hogwarts'),
  ('OL-OL82536W', 46, 'Hogwarts'),
  ('OL-OL82560W', 47, 'Hogwarts'),
  ('OL-OL82548W', 48, 'Hogwarts'),
  ('OL-OL82565W', 49, 'Hogwarts'),
  ('OL-OL82586W', 50, 'Hogwarts'),
  ('OL-OL17360811W', 51, 'Hogwarts'),
  ('OL-OL17597666W', 52, 'Hogwarts'),
  ('OL-OL18011053W', 53, 'Hogwarts'),
  ('OL-OL13716951W', 54, 'Hogwarts'),
  ('OL-OL27495W', 55, 'Terra-média'),
  ('OL-OL17755218W', 56, 'Terra-média'),
  ('OL-OL27471W', 57, 'Terra-média'),
  ('OL-OL8997784W', 58, 'Terra-média'),
  ('OL-OL27466W', 59, 'Terra-média'),
  ('OL-OL27513W', 60, 'Terra-média'),
  ('OL-OL27448W', 61, 'Terra-média'),
  ('OL-OL27512W', 62, 'Terra-média'),
  ('OL-OL27503W', 63, 'Terra-média'),
  ('OL-OL27517W', 64, 'Terra-média'),
  ('OL-OL27510W', 65, 'Terra-média'),
  ('OL-OL27435W', 66, 'Terra-média'),
  ('OL-OL492658W', 67, 'Deuses entre nós'),
  ('OL-OL492646W', 68, 'Deuses entre nós'),
  ('OL-OL492647W', 69, 'Deuses entre nós'),
  ('OL-OL492640W', 70, 'Deuses entre nós'),
  ('OL-OL15270622W', 71, 'Deuses entre nós'),
  ('OL-OL17054790W', 72, 'Deuses entre nós'),
  ('OL-OL15401200W', 73, 'Deuses entre nós'),
  ('OL-OL15980243W', 74, 'Deuses entre nós'),
  ('OL-OL16664287W', 75, 'Deuses entre nós'),
  ('OL-OL16807730W', 76, 'Deuses entre nós'),
  ('OL-OL17059943W', 77, 'Deuses entre nós'),
  ('OL-OL34025404W', 78, 'Deuses entre nós'),
  ('OL-OL17364743W', 79, 'Deuses entre nós'),
  ('OL-OL17710050W', 80, 'Deuses entre nós'),
  ('OL-OL17868260W', 81, 'Deuses entre nós'),
  ('OL-OL20140593W', 82, 'Deuses entre nós'),
  ('OL-OL20780974W', 83, 'Deuses entre nós'),
  ('OL-OL28868481W', 84, 'Deuses entre nós'),
  ('OL-OL20218895W', 85, 'Deuses entre nós'),
  ('OL-OL15183119W', 86, 'Deuses entre nós'),
  ('OL-OL15946464W', 87, 'Deuses entre nós'),
  ('OL-OL16571997W', 88, 'Deuses entre nós'),
  ('OL-OL17181541W', 89, 'Deuses entre nós'),
  ('OL-OL17634924W', 90, 'Deuses entre nós'),
  ('OL-OL17817705W', 91, 'Deuses entre nós'),
  ('OL-OL17932982W', 92, 'Deuses entre nós'),
  ('OL-OL492645W', 93, 'Deuses entre nós'),
  ('OL-OL453657W', 94, 'Discworld'),
  ('OL-OL453680W', 95, 'Discworld'),
  ('OL-OL453670W', 96, 'Discworld'),
  ('OL-OL453658W', 97, 'Discworld'),
  ('OL-OL453661W', 98, 'Discworld'),
  ('OL-OL453697W', 99, 'Discworld'),
  ('OL-OL453748W', 100, 'Discworld'),
  ('OL-OL453885W', 101, 'Discworld'),
  ('OL-OL81628W', 102, 'A Torre Negra'),
  ('OL-OL81616W', 103, 'A Torre Negra'),
  ('OL-OL81625W', 104, 'A Torre Negra'),
  ('OL-OL81615W', 105, 'A Torre Negra'),
  ('OL-OL16451416W', 106, 'A Torre Negra'),
  ('OL-OL81594W', 107, 'A Torre Negra'),
  ('OL-OL149200W', 108, 'A Torre Negra'),
  ('OL-OL81600W', 109, 'A Torre Negra'),
  ('OL-OL17356883W', 110, 'Outras sagas'),
  ('OL-OL17356842W', 111, 'Outras sagas'),
  ('OL-OL20148038W', 112, 'Outras sagas'),
  ('OL-OL24172568W', 113, 'Outras sagas'),
  ('OL-OL15520718W', 114, 'Outras sagas'),
  ('OL-OL16212228W', 115, 'Outras sagas'),
  ('OL-OL19649044W', 116, 'Outras sagas'),
  ('OL-OL16607165W', 117, 'Outras sagas'),
  ('OL-OL16239519W', 118, 'Outras sagas'),
  ('OL-OL17332479W', 119, 'Outras sagas'),
  ('OL-OL19070821W', 120, 'Outras sagas'),
  ('OL-OL21710664W', 121, 'Outras sagas'),
  ('OL-OL5738148W', 122, 'Outras sagas'),
  ('OL-OL15358691W', 123, 'Outras sagas'),
  ('OL-OL16813053W', 124, 'Outras sagas'),
  ('OL-OL20842226W', 125, 'Outras sagas'),
  ('OL-OL17834026W', 126, 'Outras sagas'),
  ('OL-OL17363125W', 127, 'Outras sagas'),
  ('OL-OL17842279W', 128, 'Outras sagas'),
  ('OL-OL17881901W', 129, 'Outras sagas'),
  ('OL-OL28988W', 130, 'Outras sagas'),
  ('OL-OL29020W', 131, 'Outras sagas'),
  ('OL-OL17827992W', 132, 'Outras sagas'),
  ('OL-OL8479869W', 133, 'Outras sagas'),
  ('OL-OL5819895W', 134, 'Outras sagas'),
  ('OL-OL5819886W', 135, 'Outras sagas'),
  ('OL-OL5819884W', 136, 'Outras sagas'),
  ('OL-OL16175854W', 137, 'Outras sagas'),
  ('OL-OL59801W', 138, 'Outras sagas'),
  ('OL-OL59812W', 139, 'Outras sagas'),
  ('OL-OL554711W', 140, 'Outras sagas'),
  ('OL-OL554678W', 141, 'Outras sagas'),
  ('OL-OL554688W', 142, 'Outras sagas'),
  ('OL-OL5725956W', 143, 'Outras sagas'),
  ('OL-OL5725964W', 144, 'Outras sagas'),
  ('OL-OL5725977W', 145, 'Outras sagas'),
  ('OL-OL16151508W', 146, 'Outras sagas'),
  ('OL-OL19755108W', 147, 'Outras sagas'),
  ('OL-OL20637387W', 148, 'Outras sagas'),
  ('OL-OL19622246W', 149, 'Outras sagas'),
  ('OL-OL13691568W', 150, 'Outras sagas'),
  ('OL-OL15399863W', 151, 'Outras sagas'),
  ('OL-OL16482203W', 152, 'Outras sagas'),
  ('OL-OL19075624W', 153, 'Outras sagas'),
  ('OL-OL20913736W', 154, 'Outras sagas'),
  ('OL-OL257943W', 155, 'Outras sagas'),
  ('OL-OL257939W', 156, 'Outras sagas'),
  ('OL-OL257914W', 157, 'Outras sagas'),
  ('OL-OL257948W', 158, 'Outras sagas'),
  ('OL-OL1955906W', 159, 'Outras sagas'),
  ('OL-OL17553509W', 160, 'Outras sagas'),
  ('OL-OL18016709W', 161, 'Outras sagas'),
  ('OL-OL16607146W', 162, 'Outras sagas'),
  ('OL-OL16809980W', 163, 'Outras sagas'),
  ('OL-OL17718538W', 164, 'Outras sagas'),
  ('OL-OL17625829W', 165, 'Outras sagas'),
  ('OL-OL17352669W', 166, 'Outras sagas'),
  ('OL-OL17860744W', 167, 'Outras sagas'),
  ('OL-OL19655889W', 168, 'Outras sagas'),
  ('OL-OL21726006W', 169, 'Outras sagas'),
  ('OL-OL18154960W', 170, 'Outras sagas'),
  ('OL-OL21716833W', 171, 'Outras sagas'),
  ('OL-OL2577482W', 172, 'Outras sagas'),
  ('OL-OL2577486W', 173, 'Outras sagas'),
  ('OL-OL28996W', 174, 'Outras sagas'),
  ('OL-OL17715454W', 175, 'Outras sagas'),
  ('OL-OL15450151W', 176, 'Mais fantasia'),
  ('OL-OL3593545W', 177, 'Mais fantasia'),
  ('OL-OL5413630W', 178, 'Mais fantasia'),
  ('OL-OL777848W', 179, 'Mais fantasia'),
  ('OL-OL33358708W', 180, 'Mais fantasia'),
  ('ENT-0007', 181, 'Mais fantasia'),
  ('OL-OL151381W', 182, 'Mais fantasia'),
  ('OL-OL99541W', 183, 'Mais fantasia'),
  ('OL-OL83871W', 184, 'Mais fantasia'),
  ('OL-OL39360W', 185, 'Mais fantasia'),
  ('OL-OL262141W', 186, 'Mais fantasia'),
  ('OL-OL1737453W', 187, 'Mais fantasia'),
  ('OL-OL3384310W', 188, 'Mais fantasia'),
  ('OL-OL46720152W', 189, 'Mais fantasia'),
  ('OL-OL2096536W', 190, 'Mais fantasia'),
  ('OL-OL2271626W', 191, 'Mais fantasia'),
  ('OL-OL16804939W', 192, 'Mais fantasia'),
  ('OL-OL73385W', 193, 'Mais fantasia'),
  ('OL-OL46873W', 194, 'Mais fantasia'),
  ('OL-OL60091W', 195, 'Mais fantasia'),
  ('OL-OL60106W', 196, 'Mais fantasia'),
  ('OL-OL45886W', 197, 'Mais fantasia'),
  ('OL-OL5683593W', 198, 'Mais fantasia'),
  ('OL-OL1923074W', 199, 'Mais fantasia'),
  ('OL-OL7924135W', 200, 'Mais fantasia'),
  ('OL-OL796480W', 201, 'Mais fantasia'),
  ('OL-OL457172W', 202, 'Mais fantasia'),
  ('OL-OL7924103W', 203, 'Mais fantasia'),
  ('OL-OL73339W', 204, 'Mais fantasia'),
  ('OL-OL29013W', 205, 'Mais fantasia'),
  ('OL-OL48905W', 206, 'Mais fantasia'),
  ('OL-OL2707183W', 207, 'Mais fantasia'),
  ('OL-OL2577481W', 208, 'Mais fantasia'),
  ('OL-OL8116429W', 209, 'Mais fantasia'),
  ('OL-OL679333W', 210, 'Mais fantasia'),
  ('OL-OL2707184W', 211, 'Mais fantasia'),
  ('OL-OL5612469W', 212, 'Mais fantasia'),
  ('OL-OL71868W', 213, 'Mais fantasia'),
  ('OL-OL14920182W', 214, 'Mais fantasia'),
  ('OL-OL5734770W', 215, 'Mais fantasia'),
  ('OL-OL17348294W', 216, 'Mais fantasia'),
  ('OL-OL43499026W', 217, 'Mais fantasia'),
  ('OL-OL20406W', 218, 'Mais fantasia'),
  ('OL-OL85675W', 219, 'Mais fantasia'),
  ('OL-OL1905349W', 220, 'Mais fantasia'),
  ('OL-OL7988545W', 221, 'Mais fantasia'),
  ('OL-OL675737W', 222, 'Mais fantasia'),
  ('OL-OL5720023W', 223, 'Mais fantasia'),
  ('OL-OL5682781W', 224, 'Mais fantasia'),
  ('OL-OL5720027W', 225, 'Mais fantasia'),
  ('OL-OL278290W', 226, 'Mais fantasia'),
  ('OL-OL5846671W', 227, 'Mais fantasia'),
  ('OL-OL16482797W', 228, 'Mais fantasia'),
  ('OL-OL5805254W', 229, 'Mais fantasia'),
  ('OL-OL5738150W', 230, 'Mais fantasia'),
  ('OL-OL3521974W', 231, 'Mais fantasia'),
  ('OL-OL5720022W', 232, 'Mais fantasia'),
  ('OL-OL5682778W', 233, 'Mais fantasia'),
  ('OL-OL5738154W', 234, 'Mais fantasia'),
  ('OL-OL679348W', 235, 'Mais fantasia'),
  ('OL-OL5682786W', 236, 'Mais fantasia'),
  ('OL-OL15367649W', 237, 'Mais fantasia'),
  ('OL-OL13775226W', 238, 'Mais fantasia'),
  ('OL-OL16653954W', 239, 'Mais fantasia'),
  ('OL-OL15166934W', 240, 'Mais fantasia'),
  ('OL-OL13731150W', 241, 'Mais fantasia'),
  ('OL-OL24326568W', 242, 'Mais fantasia'),
  ('OL-OL15672855W', 243, 'Mais fantasia'),
  ('OL-OL19086316W', 244, 'Mais fantasia'),
  ('OL-OL16804661W', 245, 'Mais fantasia'),
  ('OL-OL21102858W', 246, 'Mais fantasia'),
  ('OL-OL20000175W', 247, 'Mais fantasia'),
  ('OL-OL17332803W', 248, 'Mais fantasia'),
  ('OL-OL17356063W', 249, 'Mais fantasia'),
  ('OL-OL17619634W', 250, 'Mais fantasia'),
  ('OL-OL19860497W', 251, 'Mais fantasia'),
  ('OL-OL20651342W', 252, 'Mais fantasia'),
  ('OL-OL24210358W', 253, 'Mais fantasia'),
  ('OL-OL20197660W', 254, 'Mais fantasia'),
  ('OL-OL20112278W', 255, 'Mais fantasia'),
  ('OL-OL20760219W', 256, 'Mais fantasia'),
  ('OL-OL21676651W', 257, 'Mais fantasia'),
  ('OL-OL24848193W', 258, 'Mais fantasia'),
  ('OL-OL21101115W', 259, 'Mais fantasia'),
  ('OL-OL34840408W', 260, 'Mais fantasia'),
  ('OL-OL34774028W', 261, 'Mais fantasia'),
  ('OL-OL29226517W', 262, 'Mais fantasia'),
  ('OL-OL42487406W', 263, 'Mais fantasia'),
  ('OL-OL42397860W', 264, 'Mais fantasia')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'fantasia') c;

-- Romances de amor (83)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('romances-de-amor', 'Romances de amor', 'Casais que se odeiam, reencontros, cartas e finais felizes ou nem tanto.', 'generos', 198, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'romances-de-amor');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL15165350W', 0, 'Para suspirar'),
  ('OL-OL54797W', 1, 'Para suspirar'),
  ('OL-OL20742467W', 2, 'Para suspirar'),
  ('OL-OL20840329W', 3, 'Para suspirar'),
  ('OL-OL18021055W', 4, 'Para suspirar'),
  ('OL-OL21703286W', 5, 'Para suspirar'),
  ('OL-OL24151602W', 6, 'Para suspirar'),
  ('OL-OL20885951W', 7, 'Para suspirar'),
  ('OL-OL27783560W', 8, 'Para suspirar'),
  ('OL-OL28347181W', 9, 'Para suspirar'),
  ('OL-OL26308702W', 10, 'Para suspirar'),
  ('OL-OL547745W', 11, 'Para suspirar'),
  ('OL-OL547743W', 12, 'Para suspirar'),
  ('OL-OL14174W', 13, 'Para suspirar'),
  ('OL-OL134619W', 14, 'Para suspirar'),
  ('OL-OL18203673W', 15, 'Para suspirar'),
  ('OL-OL953162W', 16, 'Para suspirar'),
  ('OL-OL267933W', 17, 'Para suspirar'),
  ('OL-OL7920331W', 18, 'Para suspirar'),
  ('OL-OL17370186W', 19, 'Para suspirar'),
  ('OL-OL28353073W', 20, 'Para suspirar'),
  ('OL-OL5727029W', 21, 'Para suspirar'),
  ('OL-OL15424701W', 22, 'Para suspirar'),
  ('OL-OL16813583W', 23, 'Para suspirar'),
  ('OL-OL20150260W', 24, 'Para suspirar'),
  ('OL-OL54813W', 25, 'Para suspirar'),
  ('OL-OL25691188W', 26, 'Para suspirar'),
  ('OL-OL14873874W', 27, 'Para suspirar'),
  ('OL-OL21231981W', 28, 'Para suspirar'),
  ('OL-OL54809W', 29, 'Para suspirar'),
  ('OL-OL15250292W', 30, 'Para suspirar'),
  ('OL-OL18189723W', 31, 'Para suspirar'),
  ('OL-OL24178205W', 32, 'Para suspirar'),
  ('OL-OL18020194W', 33, 'Para suspirar'),
  ('OL-OL27733867W', 34, 'Para suspirar'),
  ('OL-OL20577143W', 35, 'Para suspirar'),
  ('OL-OL19747970W', 36, 'Para suspirar'),
  ('OL-OL20090688W', 37, 'Para suspirar'),
  ('OL-OL8034526W', 38, 'Para suspirar'),
  ('OL-OL42430111W', 39, 'Para suspirar'),
  ('OL-OL22057778W', 40, 'Para suspirar'),
  ('OL-OL26416675W', 41, 'Para suspirar'),
  ('OL-OL35351151W', 42, 'Para suspirar'),
  ('OL-OL230965W', 43, 'Para suspirar'),
  ('OL-OL8453885W', 44, 'Para suspirar'),
  ('OL-OL16726733W', 45, 'Para suspirar'),
  ('OL-OL15332749W', 46, 'De época'),
  ('OL-OL16639868W', 47, 'De época'),
  ('OL-OL16442546W', 48, 'De época'),
  ('OL-OL1095427W', 49, 'De época'),
  ('OL-OL21177W', 50, 'De época'),
  ('OL-OL66562W', 51, 'De época'),
  ('OL-OL66513W', 52, 'De época'),
  ('OL-OL66544W', 53, 'De época'),
  ('OL-OL66530W', 54, 'De época'),
  ('OL-OL66534W', 55, 'De época'),
  ('OL-OL66614W', 56, 'De época'),
  ('OL-OL3773917W', 57, 'De época'),
  ('OL-OL11327987W', 58, 'De época'),
  ('OL-OL1902267W', 59, 'Clássicos de banca e séries'),
  ('OL-OL1902490W', 60, 'Clássicos de banca e séries'),
  ('OL-OL1902479W', 61, 'Clássicos de banca e séries'),
  ('OL-OL1902327W', 62, 'Clássicos de banca e séries'),
  ('OL-OL1902467W', 63, 'Clássicos de banca e séries'),
  ('OL-OL1902472W', 64, 'Clássicos de banca e séries'),
  ('OL-OL111446W', 65, 'Clássicos de banca e séries'),
  ('OL-OL111439W', 66, 'Clássicos de banca e séries'),
  ('OL-OL111471W', 67, 'Clássicos de banca e séries'),
  ('OL-OL111510W', 68, 'Clássicos de banca e séries'),
  ('OL-OL15673515W', 69, 'Clássicos de banca e séries'),
  ('OL-OL111472W', 70, 'Clássicos de banca e séries'),
  ('OL-OL19742W', 71, 'Clássicos de banca e séries'),
  ('OL-OL19747W', 72, 'Clássicos de banca e séries'),
  ('OL-OL14862438W', 73, 'Clássicos de banca e séries'),
  ('OL-OL3472938W', 74, 'Clássicos de banca e séries'),
  ('OL-OL4981168W', 75, 'Clássicos de banca e séries'),
  ('OL-OL4161393W', 76, 'Clássicos de banca e séries'),
  ('OL-OL3467599W', 77, 'Clássicos de banca e séries'),
  ('OL-OL4225413W', 78, 'Clássicos de banca e séries'),
  ('OL-OL3754941W', 79, 'Clássicos de banca e séries'),
  ('OL-OL3261155W', 80, 'Clássicos de banca e séries'),
  ('OL-OL554620W', 81, 'Clássicos de banca e séries'),
  ('OL-OL8464993W', 82, 'Clássicos de banca e séries')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'romances-de-amor') c;

-- Para jovens leitores (63)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('jovens-leitores', 'Para jovens leitores', 'Escola, primeira vez, luto e identidade, em histórias de quem tem a sua idade.', 'generos', 199, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'jovens-leitores');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL16444438W', 0, 'Primeiro amor e amizade'),
  ('OL-OL17203233W', 1, 'Primeiro amor e amizade'),
  ('OL-OL5819962W', 2, 'Primeiro amor e amizade'),
  ('OL-OL17357353W', 3, 'Primeiro amor e amizade'),
  ('OL-OL16596099W', 4, 'Primeiro amor e amizade'),
  ('OL-OL17323489W', 5, 'Primeiro amor e amizade'),
  ('OL-OL19713513W', 6, 'Primeiro amor e amizade'),
  ('OL-OL2130549W', 7, 'Primeiro amor e amizade'),
  ('OL-OL11822690W', 8, 'Primeiro amor e amizade'),
  ('OL-OL16071235W', 9, 'Primeiro amor e amizade'),
  ('OL-OL24136457W', 10, 'Primeiro amor e amizade'),
  ('OL-OL15191494W', 11, 'Primeiro amor e amizade'),
  ('OL-OL5712523W', 12, 'Primeiro amor e amizade'),
  ('OL-OL5712517W', 13, 'Primeiro amor e amizade'),
  ('OL-OL14961809W', 14, 'Primeiro amor e amizade'),
  ('OL-OL276726W', 15, 'Primeiro amor e amizade'),
  ('OL-OL20234863W', 16, 'Primeiro amor e amizade'),
  ('OL-OL13775226W', 17, 'Primeiro amor e amizade'),
  ('OL-OL21915364W', 18, 'Primeiro amor e amizade'),
  ('OL-OL16142094W', 19, 'Crescer não é fácil'),
  ('OL-OL17714701W', 20, 'Crescer não é fácil'),
  ('OL-OL19781737W', 21, 'Crescer não é fácil'),
  ('OL-OL5819456W', 22, 'Crescer não é fácil'),
  ('OL-OL5819463W', 23, 'Crescer não é fácil'),
  ('OL-OL19755561W', 24, 'Crescer não é fácil'),
  ('OL-OL3335245W', 25, 'Crescer não é fácil'),
  ('OL-OL2965102W', 26, 'Crescer não é fácil'),
  ('OL-OL15920488W', 27, 'Crescer não é fácil'),
  ('OL-OL549598W', 28, 'Crescer não é fácil'),
  ('OL-OL35609W', 29, 'Crescer não é fácil'),
  ('OL-OL17332150W', 30, 'Crescer não é fácil'),
  ('OL-OL16814595W', 31, 'Crescer não é fácil'),
  ('OL-OL5734718W', 32, 'Crescer não é fácil'),
  ('OL-OL922430W', 33, 'Crescer não é fácil'),
  ('OL-OL4250550W', 34, 'Crescer não é fácil'),
  ('OL-OL29983W', 35, 'Crescer não é fácil'),
  ('OL-OL77746W', 36, 'Crescer não é fácil'),
  ('OL-OL5840870W', 37, 'Crescer não é fácil'),
  ('OL-OL875437W', 38, 'Crescer não é fácil'),
  ('OL-OL9264548W', 39, 'Crescer não é fácil'),
  ('OL-OL2718328W', 40, 'Crescer não é fácil'),
  ('OL-OL77748W', 41, 'Crescer não é fácil'),
  ('OL-OL17842319W', 42, 'Crescer não é fácil'),
  ('OL-OL492872W', 43, 'Crescer não é fácil'),
  ('OL-OL18180896W', 44, 'Crescer não é fácil'),
  ('OL-OL7988545W', 45, 'Aventura e fantasia'),
  ('OL-OL15367649W', 46, 'Aventura e fantasia'),
  ('OL-OL20406W', 47, 'Aventura e fantasia'),
  ('OL-OL17867102W', 48, 'Aventura e fantasia'),
  ('OL-OL14920182W', 49, 'Aventura e fantasia'),
  ('OL-OL16804939W', 50, 'Aventura e fantasia'),
  ('OL-OL20021510W', 51, 'Aventura e fantasia'),
  ('OL-OL34774028W', 52, 'Aventura e fantasia'),
  ('OL-OL42487406W', 53, 'Aventura e fantasia'),
  ('OL-OL20651342W', 54, 'Aventura e fantasia'),
  ('OL-OL16239519W', 55, 'Aventura e fantasia'),
  ('OL-OL80763W', 56, 'Aventura e fantasia'),
  ('OL-OL6027236W', 57, 'Aventura e fantasia'),
  ('OL-OL15414803W', 58, 'Aventura e fantasia'),
  ('OL-OL16099103W', 59, 'Aventura e fantasia'),
  ('OL-OL16325201W', 60, 'Aventura e fantasia'),
  ('OL-OL16808471W', 61, 'Aventura e fantasia'),
  ('OL-OL21726006W', 62, 'Aventura e fantasia')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'jovens-leitores') c;

-- Para crianças (138)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('infantil', 'Para crianças', 'Livros ilustrados, contos de fadas e clássicos para ler junto ou começar a ler sozinho.', 'generos', 200, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'infantil');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL10263W', 0, 'Clássicos da infância'),
  ('OL-OL45790W', 1, 'Clássicos da infância'),
  ('ENT-0007', 2, 'Clássicos da infância'),
  ('OL-OL462007W', 3, 'Clássicos da infância'),
  ('OL-OL262141W', 4, 'Clássicos da infância'),
  ('OL-OL1737453W', 5, 'Clássicos da infância'),
  ('OL-OL14872925W', 6, 'Clássicos da infância'),
  ('OL-OL483391W', 7, 'Clássicos da infância'),
  ('OL-OL23869W', 8, 'Clássicos da infância'),
  ('OL-OL151381W', 9, 'Clássicos da infância'),
  ('OL-OL1719792W', 10, 'Clássicos da infância'),
  ('OL-OL1948670W', 11, 'Clássicos da infância'),
  ('OL-OL970122W', 12, 'Clássicos da infância'),
  ('OL-OL2271626W', 13, 'Clássicos da infância'),
  ('OL-OL43499026W', 14, 'Clássicos da infância'),
  ('OL-OL20760219W', 15, 'Clássicos da infância'),
  ('OL-OL77751W', 16, 'Clássicos da infância'),
  ('OL-OL1012089W', 17, 'Clássicos da infância'),
  ('OL-OL29318192W', 18, 'Clássicos da infância'),
  ('OL-OL24357735W', 19, 'Clássicos da infância'),
  ('OL-OL18417W', 20, 'Clássicos da infância'),
  ('OL-OL69612W', 21, 'Clássicos da infância'),
  ('OL-OL476641W', 22, 'Clássicos da infância'),
  ('OL-OL77746W', 23, 'Clássicos da infância'),
  ('OL-OL17887141W', 24, 'Clássicos da infância'),
  ('OL-OL71037W', 25, 'Clássicos da infância'),
  ('OL-OL2775807W', 26, 'Clássicos da infância'),
  ('OL-OL15040856W', 27, 'Clássicos da infância'),
  ('OL-OL108735W', 28, 'Clássicos da infância'),
  ('OL-OL20228219W', 29, 'Clássicos da infância'),
  ('OL-OL8347356W', 30, 'Clássicos da infância'),
  ('OL-OL77781W', 31, 'Clássicos da infância'),
  ('OL-OL71132W', 32, 'Clássicos da infância'),
  ('OL-OL15449W', 33, 'Clássicos da infância'),
  ('OL-OL18396W', 34, 'Clássicos da infância'),
  ('OL-OL18415W', 35, 'Clássicos da infância'),
  ('OL-OL77748W', 36, 'Clássicos da infância'),
  ('OL-OL1115809W', 37, 'Clássicos da infância'),
  ('OL-OL14877868W', 38, 'Clássicos da infância'),
  ('OL-OL2775806W', 39, 'Clássicos da infância'),
  ('OL-OL17317976W', 40, 'Clássicos da infância'),
  ('OL-OL476471W', 41, 'Clássicos da infância'),
  ('OL-OL34789192W', 42, 'Clássicos da infância'),
  ('OL-OL17081542W', 43, 'Ilustrados para os pequenos'),
  ('OL-OL10619251W', 44, 'Ilustrados para os pequenos'),
  ('OL-OL1938211W', 45, 'Ilustrados para os pequenos'),
  ('OL-OL1938304W', 46, 'Ilustrados para os pequenos'),
  ('OL-OL1938270W', 47, 'Ilustrados para os pequenos'),
  ('OL-OL15335451W', 48, 'Ilustrados para os pequenos'),
  ('OL-OL3368231W', 49, 'Ilustrados para os pequenos'),
  ('OL-OL5823167W', 50, 'Ilustrados para os pequenos'),
  ('OL-OL19663638W', 51, 'Ilustrados para os pequenos'),
  ('OL-OL19990529W', 52, 'Ilustrados para os pequenos'),
  ('OL-OL20637409W', 53, 'Ilustrados para os pequenos'),
  ('OL-OL1703970W', 54, 'Ilustrados para os pequenos'),
  ('OL-OL42759W', 55, 'Ilustrados para os pequenos'),
  ('OL-OL9221272W', 56, 'Ilustrados para os pequenos'),
  ('OL-OL61084W', 57, 'Ilustrados para os pequenos'),
  ('OL-OL44162605W', 58, 'Ilustrados para os pequenos'),
  ('OL-OL46985240W', 59, 'Ilustrados para os pequenos'),
  ('OL-OL5759972W', 60, 'Ilustrados para os pequenos'),
  ('OL-OL5759995W', 61, 'Ilustrados para os pequenos'),
  ('OL-OL5759992W', 62, 'Ilustrados para os pequenos'),
  ('OL-OL5759979W', 63, 'Ilustrados para os pequenos'),
  ('OL-OL5759974W', 64, 'Ilustrados para os pequenos'),
  ('OL-OL16450822W', 65, 'Ilustrados para os pequenos'),
  ('OL-OL31405253W', 66, 'Ilustrados para os pequenos'),
  ('OL-OL4649312W', 67, 'Ilustrados para os pequenos'),
  ('OL-OL3743769W', 68, 'Ilustrados para os pequenos'),
  ('OL-OL151377W', 69, 'Ilustrados para os pequenos'),
  ('OL-OL1742438W', 70, 'Ilustrados para os pequenos'),
  ('OL-OL45846W', 71, 'Para ler sozinho'),
  ('OL-OL34748952W', 72, 'Para ler sozinho'),
  ('OL-OL4250550W', 73, 'Para ler sozinho'),
  ('OL-OL50231W', 74, 'Para ler sozinho'),
  ('OL-OL468677W', 75, 'Para ler sozinho'),
  ('OL-OL18234319W', 76, 'Para ler sozinho'),
  ('OL-OL45361W', 77, 'Para ler sozinho'),
  ('OL-OL33244044W', 78, 'Para ler sozinho'),
  ('OL-OL24416347W', 79, 'Para ler sozinho'),
  ('OL-OL8210406W', 80, 'Para ler sozinho'),
  ('OL-OL26436318W', 81, 'Para ler sozinho'),
  ('OL-OL151406W', 82, 'Para ler sozinho'),
  ('OL-OL15854658W', 83, 'Para ler sozinho'),
  ('OL-OL1455042W', 84, 'Para ler sozinho'),
  ('OL-OL19870W', 85, 'Para ler sozinho'),
  ('OL-OL17604700W', 86, 'Para ler sozinho'),
  ('OL-OL15706484W', 87, 'Para ler sozinho'),
  ('OL-OL261368W', 88, 'Para ler sozinho'),
  ('OL-OL10490647W', 89, 'Para ler sozinho'),
  ('OL-OL261370W', 90, 'Para ler sozinho'),
  ('OL-OL45793W', 91, 'Para ler sozinho'),
  ('OL-OL45866W', 92, 'Para ler sozinho'),
  ('OL-OL45885W', 93, 'Para ler sozinho'),
  ('OL-OL464834W', 94, 'Para ler sozinho'),
  ('OL-OL18500W', 95, 'Para ler sozinho'),
  ('OL-OL27772W', 96, 'Para ler sozinho'),
  ('OL-OL8115229W', 97, 'Para ler sozinho'),
  ('OL-OL14871228W', 98, 'Para ler sozinho'),
  ('OL-OL19340W', 99, 'Para ler sozinho'),
  ('OL-OL14372W', 100, 'Para ler sozinho'),
  ('OL-OL27422475W', 101, 'Para ler sozinho'),
  ('OL-OL15104144W', 102, 'Para ler sozinho'),
  ('OL-OL469098W', 103, 'Para ler sozinho'),
  ('OL-OL104358W', 104, 'Para ler sozinho'),
  ('OL-OL15104047W', 105, 'Para ler sozinho'),
  ('OL-OL17546010W', 106, 'Para ler sozinho'),
  ('OL-OL14871259W', 107, 'Para ler sozinho'),
  ('OL-OL8483260W', 108, 'Para ler sozinho'),
  ('OL-OL679342W', 109, 'Para ler sozinho'),
  ('OL-OL46862929W', 110, 'Para ler sozinho'),
  ('OL-OL15739796W', 111, 'Para ler sozinho'),
  ('OL-OL15176554W', 112, 'Para ler sozinho'),
  ('OL-OL15505465W', 113, 'Para ler sozinho'),
  ('OL-OL5682519W', 114, 'Para ler sozinho'),
  ('OL-OL15440338W', 115, 'Para ler sozinho'),
  ('OL-OL16224122W', 116, 'Para ler sozinho'),
  ('OL-OL16797312W', 117, 'Para ler sozinho'),
  ('OL-OL16142094W', 118, 'Para ler sozinho'),
  ('OL-OL16465449W', 119, 'Para ler sozinho'),
  ('OL-OL16814595W', 120, 'Para ler sozinho'),
  ('OL-OL16814352W', 121, 'Para ler sozinho'),
  ('OL-OL17834483W', 122, 'Para ler sozinho'),
  ('OL-OL17332150W', 123, 'Para ler sozinho'),
  ('OL-OL17267509W', 124, 'Para ler sozinho'),
  ('OL-OL19799583W', 125, 'Para ler sozinho'),
  ('OL-OL17351997W', 126, 'Para ler sozinho'),
  ('OL-OL21208765W', 127, 'Para ler sozinho'),
  ('OL-OL46186381W', 128, 'Para ler sozinho'),
  ('OL-OL46186772W', 129, 'Para ler sozinho'),
  ('OL-OL46186119W', 130, 'Para ler sozinho'),
  ('OL-OL46569414W', 131, 'Para ler sozinho'),
  ('OL-OL8119758W', 132, 'Para ler sozinho'),
  ('OL-OL16810853W', 133, 'Para ler sozinho'),
  ('OL-OL5714583W', 134, 'Para ler sozinho'),
  ('OL-OL5714585W', 135, 'Para ler sozinho'),
  ('OL-OL45878W', 136, 'Para ler sozinho'),
  ('OL-OL45886W', 137, 'Para ler sozinho')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'infantil') c;

-- Aventura (57)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('aventura', 'Aventura', 'Ilhas, tesouros, selva, mar e estrada.', 'generos', 201, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'aventura');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL53919W', 0, null),
  ('OL-OL1418251W', 1, null),
  ('OL-OL36287W', 2, null),
  ('OL-OL1099915W', 3, null),
  ('OL-OL63073W', 4, null),
  ('OL-OL455327W', 5, null),
  ('OL-OL26799707W', 6, null),
  ('OL-OL102749W', 7, null),
  ('OL-OL45089W', 8, null),
  ('OL-OL20600W', 9, null),
  ('OL-OL24034W', 10, null),
  ('OL-OL53908W', 11, null),
  ('OL-OL37769986W', 12, null),
  ('OL-OL8303085W', 13, null),
  ('OL-OL15202027W', 14, null),
  ('OL-OL20780756W', 15, null),
  ('OL-OL863808W', 16, null),
  ('OL-OL77958W', 17, null),
  ('OL-OL699228W', 18, null),
  ('OL-OL40962W', 19, null),
  ('OL-OL102748W', 20, null),
  ('OL-OL20940863W', 21, null),
  ('OL-OL1099513W', 22, null),
  ('ENT-0012', 23, null),
  ('OL-OL35120170W', 24, null),
  ('OL-OL24203947W', 25, null),
  ('OL-OL1099995W', 26, null),
  ('OL-OL25649164W', 27, null),
  ('OL-OL22503924W', 28, null),
  ('OL-OL24166W', 29, null),
  ('OL-OL1099693W', 30, null),
  ('OL-OL17453W', 31, null),
  ('OL-OL1100004W', 32, null),
  ('OL-OL35080560W', 33, null),
  ('OL-OL38532687W', 34, null),
  ('OL-OL102746W', 35, null),
  ('OL-OL14942956W', 36, null),
  ('OL-OL144824W', 37, null),
  ('OL-OL74504W', 38, null),
  ('OL-OL1253285W', 39, null),
  ('OL-OL1064284W', 40, null),
  ('OL-OL1064277W', 41, null),
  ('OL-OL7989922W', 42, null),
  ('OL-OL5846465W', 43, null),
  ('OL-OL2455093W', 44, null),
  ('OL-OL17744561W', 45, null),
  ('OL-OL1948670W', 46, null),
  ('OL-OL14872925W', 47, null),
  ('OL-OL84918W', 48, null),
  ('OL-OL18180896W', 49, null),
  ('OL-OL23272W', 50, null),
  ('OL-OL23318W', 51, null),
  ('OL-OL2827199W', 52, null),
  ('OL-OL492645W', 53, null),
  ('OL-OL20021510W', 54, null),
  ('OL-OL17634924W', 55, null),
  ('OL-OL17867102W', 56, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'aventura') c;

-- Literatura brasileira moderna e de hoje (93)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('literatura-brasileira-de-hoje', 'Literatura brasileira moderna e de hoje', 'Do romance de 1930 aos premiados dos últimos anos.', 'generos', 202, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'literatura-brasileira-de-hoje');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL24141556W', 0, 'Contemporâneos'),
  ('OL-OL21464434W', 1, 'Contemporâneos'),
  ('OL-OL26416237W', 2, 'Contemporâneos'),
  ('OL-OL26415554W', 3, 'Contemporâneos'),
  ('OL-OL23315573W', 4, 'Contemporâneos'),
  ('OL-OL24344364W', 5, 'Contemporâneos'),
  ('OL-OL32312514W', 6, 'Contemporâneos'),
  ('OL-OL24241767W', 7, 'Contemporâneos'),
  ('OL-OL28587934W', 8, 'Contemporâneos'),
  ('OL-OL24339087W', 9, 'Contemporâneos'),
  ('OL-OL26439354W', 10, 'Contemporâneos'),
  ('OL-OL34308120W', 11, 'Contemporâneos'),
  ('OL-OL32129398W', 12, 'Contemporâneos'),
  ('OL-OL27963469W', 13, 'Contemporâneos'),
  ('OL-OL15572881W', 14, 'Contemporâneos'),
  ('OL-OL19363160W', 15, 'Contemporâneos'),
  ('OL-OL23425329W', 16, 'Contemporâneos'),
  ('OL-OL26415522W', 17, 'Contemporâneos'),
  ('OL-OL32085050W', 18, 'Contemporâneos'),
  ('OL-OL24125426W', 19, 'Contemporâneos'),
  ('OL-OL15982605W', 20, 'Contemporâneos'),
  ('OL-OL22617668W', 21, 'Contemporâneos'),
  ('OL-OL5866579W', 22, 'Contemporâneos'),
  ('OL-OL25840070W', 23, 'Contemporâneos'),
  ('OL-OL23941810W', 24, 'Contemporâneos'),
  ('OL-OL26415491W', 25, 'Contemporâneos'),
  ('OL-OL15998759W', 26, 'Contemporâneos'),
  ('OL-OL19966251W', 27, 'Contemporâneos'),
  ('OL-OL24843675W', 28, 'Contemporâneos'),
  ('OL-OL24338042W', 29, 'Contemporâneos'),
  ('OL-OL24734178W', 30, 'Contemporâneos'),
  ('OL-OL24108250W', 31, 'Contemporâneos'),
  ('OL-OL29306948W', 32, 'Contemporâneos'),
  ('OL-OL24326568W', 33, 'Contemporâneos'),
  ('OL-OL27963555W', 34, 'Contemporâneos'),
  ('OL-OL24315440W', 35, 'Contemporâneos'),
  ('OL-OL8693152W', 36, 'Contemporâneos'),
  ('OL-OL24035935W', 37, 'Contemporâneos'),
  ('OL-OL24320977W', 38, 'Contemporâneos'),
  ('OL-OL24315486W', 39, 'Contemporâneos'),
  ('OL-OL1001981W', 40, 'Contemporâneos'),
  ('OL-OL31247718W', 41, 'Século 20'),
  ('OL-OL1002120W', 42, 'Século 20'),
  ('OL-OL1248157W', 43, 'Século 20'),
  ('OL-OL15745018W', 44, 'Século 20'),
  ('OL-OL4001836W', 45, 'Século 20'),
  ('OL-OL5665045W', 46, 'Século 20'),
  ('OL-OL1755913W', 47, 'Século 20'),
  ('OL-OL1002087W', 48, 'Século 20'),
  ('OL-OL17156188W', 49, 'Século 20'),
  ('OL-OL2166615W', 50, 'Século 20'),
  ('OL-OL25072064W', 51, 'Século 20'),
  ('OL-OL17910857W', 52, 'Século 20'),
  ('OL-OL25852295W', 53, 'Século 20'),
  ('OL-OL32828249W', 54, 'Século 20'),
  ('OL-OL24319566W', 55, 'Século 20'),
  ('OL-OL35372942W', 56, 'Século 20'),
  ('OL-OL2900597W', 57, 'Século 20'),
  ('OL-OL10443714W', 58, 'Século 20'),
  ('OL-OL1003585W', 59, 'Século 20'),
  ('OL-OL17316894W', 60, 'Século 20'),
  ('OL-C14361555', 61, 'Século 20'),
  ('OL-OL10342477W', 62, 'Século 20'),
  ('OL-C6506475', 63, 'Século 20'),
  ('OL-OL4250550W', 64, 'Século 20'),
  ('OL-OL1248289W', 65, 'Século 20'),
  ('OL-OL1002164W', 66, 'Século 20'),
  ('OL-OL1011741W', 67, 'Século 20'),
  ('OL-OL1756166W', 68, 'Século 20'),
  ('ENT-0017', 69, 'Século 20'),
  ('OL-OL1002171W', 70, 'Século 20'),
  ('OL-OL1002139W', 71, 'Século 20'),
  ('OL-OL1002131W', 72, 'Século 20'),
  ('OL-OL1002166W', 73, 'Século 20'),
  ('OL-OL1002119W', 74, 'Século 20'),
  ('OL-OL1002156W', 75, 'Século 20'),
  ('OL-OL1002150W', 76, 'Século 20'),
  ('OL-OL1002169W', 77, 'Século 20'),
  ('OL-OL1248178W', 78, 'Século 20'),
  ('OL-OL1248164W', 79, 'Século 20'),
  ('OL-OL1248244W', 80, 'Século 20'),
  ('OL-OL1248288W', 81, 'Século 20'),
  ('OL-OL1248287W', 82, 'Século 20'),
  ('OL-OL28964437W', 83, 'Século 20'),
  ('OL-OL15706484W', 84, 'Século 20'),
  ('OL-OL16482797W', 85, 'Século 20'),
  ('OL-OL19930101W', 86, 'Século 20'),
  ('OL-OL15318478W', 87, 'Século 20'),
  ('OL-OL20363737W', 88, 'Século 20'),
  ('OL-OL2305990W', 89, 'Século 20'),
  ('OL-OL5491433W', 90, 'Século 20'),
  ('OL-OL28769060W', 91, 'Século 20'),
  ('OL-OL16800371W', 92, 'Século 20')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'literatura-brasileira-de-hoje') c;

-- Literatura latino-americana (52)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('literatura-latino-americana', 'Literatura latino-americana', 'Da Macondo de García Márquez às vozes novas da Argentina, do Chile e do México.', 'generos', 203, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'literatura-latino-americana');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL274505W', 0, 'O boom e os clássicos'),
  ('OL-OL14860424W', 1, 'O boom e os clássicos'),
  ('OL-OL110971W', 2, 'O boom e os clássicos'),
  ('OL-OL110969W', 3, 'O boom e os clássicos'),
  ('OL-OL104863W', 4, 'O boom e os clássicos'),
  ('OL-OL8971526W', 5, 'O boom e os clássicos'),
  ('OL-OL1731074W', 6, 'O boom e os clássicos'),
  ('OL-OL617847W', 7, 'O boom e os clássicos'),
  ('OL-OL872225W', 8, 'O boom e os clássicos'),
  ('OL-OL44237703W', 9, 'O boom e os clássicos'),
  ('OL-OL741876W', 10, 'O boom e os clássicos'),
  ('OL-OL1905255W', 11, 'O boom e os clássicos'),
  ('OL-OL953162W', 12, 'O boom e os clássicos'),
  ('OL-OL1731119W', 13, 'O boom e os clássicos'),
  ('OL-OL274518W', 14, 'O boom e os clássicos'),
  ('OL-OL468808W', 15, 'O boom e os clássicos'),
  ('OL-OL274574W', 16, 'O boom e os clássicos'),
  ('OL-OL15949216W', 17, 'O boom e os clássicos'),
  ('OL-OL857600W', 18, 'O boom e os clássicos'),
  ('OL-OL857552W', 19, 'O boom e os clássicos'),
  ('OL-OL857606W', 20, 'O boom e os clássicos'),
  ('OL-OL857601W', 21, 'O boom e os clássicos'),
  ('OL-OL857544W', 22, 'O boom e os clássicos'),
  ('OL-OL857541W', 23, 'O boom e os clássicos'),
  ('OL-OL857652W', 24, 'O boom e os clássicos'),
  ('OL-OL857555W', 25, 'O boom e os clássicos'),
  ('OL-OL857587W', 26, 'O boom e os clássicos'),
  ('OL-OL857660W', 27, 'O boom e os clássicos'),
  ('OL-OL1905303W', 28, 'O boom e os clássicos'),
  ('OL-OL1905374W', 29, 'O boom e os clássicos'),
  ('OL-OL1905313W', 30, 'O boom e os clássicos'),
  ('OL-OL1905373W', 31, 'O boom e os clássicos'),
  ('OL-OL1905298W', 32, 'O boom e os clássicos'),
  ('OL-OL1905349W', 33, 'O boom e os clássicos'),
  ('OL-OL17357601W', 34, 'O boom e os clássicos'),
  ('OL-OL17317216W', 35, 'De hoje'),
  ('OL-OL18725336W', 36, 'De hoje'),
  ('OL-OL20760166W', 37, 'De hoje'),
  ('OL-OL17638650W', 38, 'De hoje'),
  ('OL-OL17792692W', 39, 'De hoje'),
  ('OL-OL22272750W', 40, 'De hoje'),
  ('OL-OL17867077W', 41, 'De hoje'),
  ('OL-OL21896301W', 42, 'De hoje'),
  ('OL-OL22705884W', 43, 'De hoje'),
  ('OL-OL116089W', 44, 'De hoje'),
  ('OL-OL28769111W', 45, 'De hoje'),
  ('OL-OL979517W', 46, 'De hoje'),
  ('OL-OL712032W', 47, 'De hoje'),
  ('OL-OL872224W', 48, 'De hoje'),
  ('OL-OL27238W', 49, 'De hoje'),
  ('OL-OL14944456W', 50, 'De hoje'),
  ('OL-OL979573W', 51, 'De hoje')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'literatura-latino-americana') c;

-- Literaturas africanas (22)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('literatura-africana', 'Literaturas africanas', 'Romances e contos da Nigéria, de Moçambique, de Angola, do Senegal e de outros países do continente.', 'generos', 204, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'literatura-africana');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL5731542W', 0, null),
  ('OL-OL891786W', 1, null),
  ('OL-OL954637W', 2, null),
  ('OL-OL5731541W', 3, null),
  ('OL-OL954638W', 4, null),
  ('OL-OL2161323W', 5, null),
  ('OL-OL954817W', 6, null),
  ('ENT-0019', 7, null),
  ('OL-OL169091W', 8, null),
  ('OL-OL22761101W', 9, null),
  ('OL-OL21678662W', 10, null),
  ('OL-OL19711761W', 11, null),
  ('OL-OL20642154W', 12, null),
  ('OL-OL20649783W', 13, null),
  ('OL-OL19761909W', 14, null),
  ('OL-OL3075656W', 15, null),
  ('OL-OL24607185W', 16, null),
  ('OL-OL16805415W', 17, null),
  ('OL-OL5731538W', 18, null),
  ('OL-OL2970107W', 19, null),
  ('OL-OL10471901W', 20, null),
  ('OL-OL17841200W', 21, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'literatura-africana') c;

-- Histórias da Ásia (57)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('literatura-asiatica', 'Histórias da Ásia', 'Coreia, China, Índia, Japão, Afeganistão, Turquia e Omã em romances para viajar sem sair do lugar.', 'generos', 205, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'literatura-asiatica');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL17334243W', 0, null),
  ('OL-OL5781992W', 1, null),
  ('OL-OL1856675W', 2, null),
  ('OL-OL5782000W', 3, null),
  ('OL-OL16804912W', 4, null),
  ('OL-OL17764836W', 5, null),
  ('OL-OL20034706W', 6, null),
  ('OL-OL1019598W', 7, null),
  ('OL-OL16064734W', 8, null),
  ('OL-OL20544257W', 9, null),
  ('OL-OL1054090W', 10, null),
  ('OL-OL1843703W', 11, null),
  ('OL-OL1140109W', 12, null),
  ('OL-OL1140192W', 13, null),
  ('OL-OL457170W', 14, null),
  ('OL-OL457172W', 15, null),
  ('OL-OL17426388W', 16, null),
  ('OL-OL19860497W', 17, null),
  ('OL-OL15845961W', 18, null),
  ('OL-OL121492W', 19, null),
  ('OL-OL21572510W', 20, null),
  ('OL-C4982600', 21, null),
  ('OL-OL46986232W', 22, null),
  ('OL-C7852099', 23, null),
  ('OL-OL46565713W', 24, null),
  ('OL-OL2625171W', 25, null),
  ('OL-OL46905835W', 26, null),
  ('OL-OL29049148W', 27, null),
  ('OL-OL17762217W', 28, null),
  ('OL-OL34584015W', 29, null),
  ('OL-C14586112', 30, null),
  ('OL-OL46515196W', 31, null),
  ('OL-OL668682W', 32, null),
  ('OL-OL2564006W', 33, null),
  ('OL-OL3593545W', 34, null),
  ('OL-OL8065661W', 35, null),
  ('OL-OL1174971W', 36, null),
  ('OL-OL21202214W', 37, null),
  ('OL-OL808821W', 38, null),
  ('OL-OL7095112W', 39, null),
  ('OL-OL8303085W', 40, null),
  ('OL-OL2637599W', 41, null),
  ('OL-OL19744024W', 42, null),
  ('OL-OL17744561W', 43, null),
  ('OL-OL8996285W', 44, null),
  ('OL-OL260530W', 45, null),
  ('OL-OL25346737W', 46, null),
  ('OL-OL2625415W', 47, null),
  ('OL-OL11930W', 48, null),
  ('OL-OL998027W', 49, null),
  ('OL-OL1148493W', 50, null),
  ('OL-OL319529W', 51, null),
  ('OL-OL2533488W', 52, null),
  ('OL-OL117164W', 53, null),
  ('OL-OL1963435W', 54, null),
  ('OL-OL27816355W', 55, null),
  ('OL-OL21575925W', 56, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'literatura-asiatica') c;

-- Literatura portuguesa (43)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('literatura-portuguesa', 'Literatura portuguesa', 'De Camões e Eça a Saramago e Valter Hugo Mãe.', 'generos', 206, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'literatura-portuguesa');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL27420W', 0, 'Séculos 20 e 21'),
  ('OL-OL16625718W', 1, 'Séculos 20 e 21'),
  ('OL-OL847061W', 2, 'Séculos 20 e 21'),
  ('OL-OL15928557W', 3, 'Séculos 20 e 21'),
  ('OL-OL32086650W', 4, 'Séculos 20 e 21'),
  ('OL-OL2071845W', 5, 'Séculos 20 e 21'),
  ('OL-OL23343269W', 6, 'Séculos 20 e 21'),
  ('OL-OL24320952W', 7, 'Séculos 20 e 21'),
  ('OL-OL37347181W', 8, 'Séculos 20 e 21'),
  ('ENT-0018', 9, 'Séculos 20 e 21'),
  ('OL-OL3150546W', 10, 'Séculos 20 e 21'),
  ('DP-0080', 11, 'Séculos 20 e 21'),
  ('OL-OL3566497W', 12, 'Séculos 20 e 21'),
  ('OL-OL32086660W', 13, 'Séculos 20 e 21'),
  ('OL-OL15636059W', 14, 'Séculos 20 e 21'),
  ('OL-OL27414W', 15, 'Séculos 20 e 21'),
  ('OL-OL27417W', 16, 'Séculos 20 e 21'),
  ('OL-OL27415W', 17, 'Séculos 20 e 21'),
  ('OL-OL9255537W', 18, 'Séculos 20 e 21'),
  ('OL-OL7923009W', 19, 'Séculos 20 e 21'),
  ('OL-OL27416W', 20, 'Séculos 20 e 21'),
  ('OL-OL24282654W', 21, 'Séculos 20 e 21'),
  ('DP-0068', 22, 'Clássicos'),
  ('DP-0076', 23, 'Clássicos'),
  ('OL-OL1246422W', 24, 'Clássicos'),
  ('DP-0078', 25, 'Clássicos'),
  ('DP-0077', 26, 'Clássicos'),
  ('OL-OL4887883W', 27, 'Clássicos'),
  ('DP-0070', 28, 'Clássicos'),
  ('DP-0069', 29, 'Clássicos'),
  ('DP-0074', 30, 'Clássicos'),
  ('DP-0073', 31, 'Clássicos'),
  ('DP-0071', 32, 'Clássicos'),
  ('DP-0075', 33, 'Clássicos'),
  ('OL-OL846513W', 34, 'Clássicos'),
  ('DP-0072', 35, 'Clássicos'),
  ('OL-OL2590859W', 36, 'Clássicos'),
  ('OL-OL2786478W', 37, 'Clássicos'),
  ('OL-OL1246633W', 38, 'Clássicos'),
  ('OL-OL2873741W', 39, 'Clássicos'),
  ('OL-OL15119838W', 40, 'Clássicos'),
  ('OL-OL167684W', 41, 'Clássicos'),
  ('OL-OL27703267W', 42, 'Clássicos')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'literatura-portuguesa') c;

-- Clássicos do mundo (298)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('classicos-do-mundo', 'Clássicos do mundo', 'Romances que atravessaram séculos e fronteiras.', 'generos', 207, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'classicos-do-mundo');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL1063588W', 0, 'Século 19 e antes'),
  ('OL-OL15165350W', 1, 'Século 19 e antes'),
  ('OL-OL267096W', 2, 'Século 19 e antes'),
  ('OL-OL8193416W', 3, 'Século 19 e antes'),
  ('OL-OL267174W', 4, 'Século 19 e antes'),
  ('OL-OL15698346W', 5, 'Século 19 e antes'),
  ('OL-OL15724251W', 6, 'Século 19 e antes'),
  ('OL-OL166961W', 7, 'Século 19 e antes'),
  ('OL-OL43370W', 8, 'Século 19 e antes'),
  ('OL-OL85241W', 9, 'Século 19 e antes'),
  ('OL-OL52556W', 10, 'Século 19 e antes'),
  ('OL-OL52449W', 11, 'Século 19 e antes'),
  ('OL-OL52456W', 12, 'Século 19 e antes'),
  ('OL-OL93082W', 13, 'Século 19 e antes'),
  ('OL-OL810991W', 14, 'Século 19 e antes'),
  ('OL-OL15366912W', 15, 'Século 19 e antes'),
  ('OL-OL2462427W', 16, 'Século 19 e antes'),
  ('OL-OL141870W', 17, 'Século 19 e antes'),
  ('OL-OL276469W', 18, 'Século 19 e antes'),
  ('OL-OL102732W', 19, 'Século 19 e antes'),
  ('OL-OL102746W', 20, 'Século 19 e antes'),
  ('OL-OL61849W', 21, 'Século 19 e antes'),
  ('OL-OL54041W', 22, 'Século 19 e antes'),
  ('OL-OL15202027W', 23, 'Século 19 e antes'),
  ('OL-OL9170454W', 24, 'Século 19 e antes'),
  ('OL-OL258963W', 25, 'Século 19 e antes'),
  ('OL-OL362699W', 26, 'Século 19 e antes'),
  ('OL-OL44630947W', 27, 'Século 19 e antes'),
  ('OL-OL45224198W', 28, 'Século 19 e antes'),
  ('OL-OL26415779W', 29, 'Século 19 e antes'),
  ('OL-OL47267320W', 30, 'Século 19 e antes'),
  ('OL-C10445973', 31, 'Século 19 e antes'),
  ('OL-OL267171W', 32, 'Século 19 e antes'),
  ('OL-OL21177W', 33, 'Século 19 e antes'),
  ('OL-OL1095427W', 34, 'Século 19 e antes'),
  ('OL-OL29983W', 35, 'Século 19 e antes'),
  ('OL-OL26799707W', 36, 'Século 19 e antes'),
  ('OL-OL102749W', 37, 'Século 19 e antes'),
  ('OL-OL8721462W', 38, 'Século 19 e antes'),
  ('OL-OL8193465W', 39, 'Século 19 e antes'),
  ('OL-OL8193478W', 40, 'Século 19 e antes'),
  ('OL-OL32466W', 41, 'Século 19 e antes'),
  ('OL-OL893707W', 42, 'Século 19 e antes'),
  ('OL-OL17736010W', 43, 'Século 19 e antes'),
  ('OL-OL37769986W', 44, 'Século 19 e antes'),
  ('OL-OL20600W', 45, 'Século 19 e antes'),
  ('OL-OL53908W', 46, 'Século 19 e antes'),
  ('OL-OL20660615W', 47, 'Século 19 e antes'),
  ('OL-OL24347091W', 48, 'Século 19 e antes'),
  ('OL-OL20867W', 49, 'Século 19 e antes'),
  ('OL-OL16313W', 50, 'Século 19 e antes'),
  ('OL-OL107195W', 51, 'Século 19 e antes'),
  ('OL-OL45139W', 52, 'Século 19 e antes'),
  ('OL-OL16040440W', 53, 'Século 19 e antes'),
  ('OL-OL1244914W', 54, 'Século 19 e antes'),
  ('OL-OL2156811W', 55, 'Século 19 e antes'),
  ('OL-OL31582045W', 56, 'Século 19 e antes'),
  ('OL-OL273392W', 57, 'Século 19 e antes'),
  ('OL-OL14868510W', 58, 'Século 19 e antes'),
  ('OL-OL13114895W', 59, 'Século 19 e antes'),
  ('OL-OL14869215W', 60, 'Século 19 e antes'),
  ('OL-OL13162727W', 61, 'Século 19 e antes'),
  ('OL-OL14869242W', 62, 'Século 19 e antes'),
  ('OL-OL14868861W', 63, 'Século 19 e antes'),
  ('OL-OL20874W', 64, 'Século 19 e antes'),
  ('OL-OL44986W', 65, 'Século 19 e antes'),
  ('OL-OL893958W', 66, 'Século 19 e antes'),
  ('OL-OL17378010W', 67, 'Século 19 e antes'),
  ('OL-OL85143W', 68, 'Século 19 e antes'),
  ('OL-OL7999501W', 69, 'Século 19 e antes'),
  ('OL-OL7982341W', 70, 'Século 19 e antes'),
  ('OL-OL118977W', 71, 'Século 19 e antes'),
  ('OL-OL2239396W', 72, 'Século 19 e antes'),
  ('OL-OL276328W', 73, 'Século 19 e antes'),
  ('OL-OL20844W', 74, 'Século 19 e antes'),
  ('OL-OL38684W', 75, 'Século 19 e antes'),
  ('OL-OL26668762W', 76, 'Século 19 e antes'),
  ('OL-OL1099976W', 77, 'Século 19 e antes'),
  ('OL-OL16444720W', 78, 'Século 19 e antes'),
  ('OL-OL166968W', 79, 'Século 19 e antes'),
  ('OL-OL10419085W', 80, 'Século 19 e antes'),
  ('OL-OL43298W', 81, 'Século 19 e antes'),
  ('OL-OL166970W', 82, 'Século 19 e antes'),
  ('OL-OL1098085W', 83, 'Século 19 e antes'),
  ('OL-OL8300174W', 84, 'Século 19 e antes'),
  ('OL-OL20935W', 85, 'Século 19 e antes'),
  ('OL-OL1249891W', 86, 'Século 19 e antes'),
  ('OL-OL27130975W', 87, 'Século 19 e antes'),
  ('OL-OL24774483W', 88, 'Século 19 e antes'),
  ('OL-OL20780756W', 89, 'Século 19 e antes'),
  ('OL-OL20933W', 90, 'Século 19 e antes'),
  ('OL-OL38815W', 91, 'Século 19 e antes'),
  ('OL-OL276315W', 92, 'Século 19 e antes'),
  ('OL-OL450120W', 93, 'Século 19 e antes'),
  ('OL-OL276314W', 94, 'Século 19 e antes'),
  ('OL-OL8085001W', 95, 'Século 19 e antes'),
  ('OL-OL25645504W', 96, 'Século 19 e antes'),
  ('OL-OL15245304W', 97, 'Século 19 e antes'),
  ('OL-OL8470737W', 98, 'Século 19 e antes'),
  ('OL-OL457419W', 99, 'Século 19 e antes'),
  ('OL-OL21808596W', 100, 'Século 19 e antes'),
  ('OL-OL660397W', 101, 'Século 19 e antes'),
  ('OL-OL8083835W', 102, 'Século 19 e antes'),
  ('OL-OL8303085W', 103, 'Século 19 e antes'),
  ('OL-OL2989199W', 104, 'Século 19 e antes'),
  ('OL-OL11465755W', 105, 'Século 19 e antes'),
  ('OL-OL1437469W', 106, 'Século 19 e antes'),
  ('OL-OL26688W', 107, 'Século 19 e antes'),
  ('OL-OL24422040W', 108, 'Século 19 e antes'),
  ('OL-OL230965W', 109, 'Século 19 e antes'),
  ('OL-OL455336W', 110, 'Século 19 e antes'),
  ('OL-OL85235W', 111, 'Século 19 e antes'),
  ('OL-OL43364W', 112, 'Século 19 e antes'),
  ('OL-OL15225349W', 113, 'Século 19 e antes'),
  ('OL-OL102721W', 114, 'Século 19 e antes'),
  ('OL-OL118937W', 115, 'Século 19 e antes'),
  ('OL-OL118958W', 116, 'Século 19 e antes'),
  ('OL-OL733637W', 117, 'Século 19 e antes'),
  ('OL-OL276379W', 118, 'Século 19 e antes'),
  ('OL-OL815453W', 119, 'Século 19 e antes'),
  ('OL-OL85196W', 120, 'Século 19 e antes'),
  ('OL-OL15225691W', 121, 'Século 19 e antes'),
  ('OL-OL498556W', 122, 'Século 20'),
  ('OL-OL1230613W', 123, 'Século 20'),
  ('OL-OL468431W', 124, 'Século 20'),
  ('OL-OL1168007W', 125, 'Século 20'),
  ('OL-OL3140822W', 126, 'Século 20'),
  ('OL-OL3335245W', 127, 'Século 20'),
  ('OL-OL23204W', 128, 'Século 20'),
  ('OL-OL63073W', 129, 'Século 20'),
  ('OL-OL62979W', 130, 'Século 20'),
  ('OL-OL86343W', 131, 'Século 20'),
  ('OL-OL86320W', 132, 'Século 20'),
  ('OL-OL1330246W', 133, 'Século 20'),
  ('OL-OL82928W', 134, 'Século 20'),
  ('OL-OL65906W', 135, 'Século 20'),
  ('OL-OL3511459W', 136, 'Século 20'),
  ('OL-OL106837W', 137, 'Século 20'),
  ('OL-OL1992167W', 138, 'Século 20'),
  ('OL-OL28429W', 139, 'Século 20'),
  ('OL-OL873092W', 140, 'Século 20'),
  ('OL-OL963341W', 141, 'Século 20'),
  ('OL-OL505740W', 142, 'Século 20'),
  ('OL-OL85509W', 143, 'Século 20'),
  ('OL-OL136820W', 144, 'Século 20'),
  ('OL-OL8996439W', 145, 'Século 20'),
  ('OL-OL15164672W', 146, 'Século 20'),
  ('OL-OL627069W', 147, 'Século 20'),
  ('OL-OL6233414W', 148, 'Século 20'),
  ('OL-OL46722509W', 149, 'Século 20'),
  ('OL-OL46797772W', 150, 'Século 20'),
  ('OL-OL46722086W', 151, 'Século 20'),
  ('OL-OL30457295W', 152, 'Século 20'),
  ('OL-OL21009648W', 153, 'Século 20'),
  ('OL-OL872932W', 154, 'Século 20'),
  ('OL-OL39349W', 155, 'Século 20'),
  ('OL-OL46720152W', 156, 'Século 20'),
  ('OL-OL63072W', 157, 'Século 20'),
  ('OL-OL63009W', 158, 'Século 20'),
  ('OL-OL23205W', 159, 'Século 20'),
  ('OL-OL23166W', 160, 'Século 20'),
  ('OL-OL82870W', 161, 'Século 20'),
  ('OL-OL86318W', 162, 'Século 20'),
  ('OL-C115978', 163, 'Século 20'),
  ('OL-OL228702W', 164, 'Século 20'),
  ('OL-OL39360W', 165, 'Século 20'),
  ('OL-OL39396W', 166, 'Século 20'),
  ('OL-OL27064817W', 167, 'Século 20'),
  ('OL-OL39571W', 168, 'Século 20'),
  ('OL-OL39329W', 169, 'Século 20'),
  ('OL-OL39316W', 170, 'Século 20'),
  ('OL-OL39575W', 171, 'Século 20'),
  ('OL-OL39567W', 172, 'Século 20'),
  ('OL-OL85047W', 173, 'Século 20'),
  ('OL-OL733640W', 174, 'Século 20'),
  ('OL-OL81180W', 175, 'Século 20'),
  ('OL-OL455305W', 176, 'Século 20'),
  ('OL-OL118986W', 177, 'Século 20'),
  ('OL-OL8763776W', 178, 'Século 20'),
  ('OL-OL1157252W', 179, 'Século 20'),
  ('OL-OL63069W', 180, 'Século 20'),
  ('OL-OL85243W', 181, 'Século 20'),
  ('OL-OL81295W', 182, 'Século 20'),
  ('OL-OL8193387W', 183, 'Século 20'),
  ('OL-OL14869167W', 184, 'Século 20'),
  ('OL-OL1095403W', 185, 'Século 20'),
  ('OL-OL20938W', 186, 'Século 20'),
  ('OL-OL30053009W', 187, 'Século 20'),
  ('OL-OL106865W', 188, 'Século 20'),
  ('OL-OL23200W', 189, 'Século 20'),
  ('OL-OL23196W', 190, 'Século 20'),
  ('OL-OL631009W', 191, 'Século 20'),
  ('OL-OL80356W', 192, 'Século 20'),
  ('OL-OL152161W', 193, 'Século 20'),
  ('OL-OL1209288W', 194, 'Século 20'),
  ('OL-OL38663W', 195, 'Século 20'),
  ('OL-OL835204W', 196, 'Século 20'),
  ('OL-OL276798W', 197, 'Século 20'),
  ('OL-OL14867081W', 198, 'Século 20'),
  ('OL-OL14866824W', 199, 'Século 20'),
  ('OL-OL14867072W', 200, 'Século 20'),
  ('OL-OL20159687W', 201, 'Século 20'),
  ('OL-OL573193W', 202, 'Século 20'),
  ('OL-OL44927W', 203, 'Século 20'),
  ('OL-OL893802W', 204, 'Século 20'),
  ('OL-OL1865528W', 205, 'Século 20'),
  ('OL-OL24154963W', 206, 'Século 20'),
  ('OL-OL2944469W', 207, 'Século 20'),
  ('OL-OL468485W', 208, 'Século 20'),
  ('OL-OL733285W', 209, 'Século 20'),
  ('OL-OL38700W', 210, 'Século 20'),
  ('OL-OL276470W', 211, 'Século 20'),
  ('OL-OL16335026W', 212, 'Século 20'),
  ('OL-OL631007W', 213, 'Século 20'),
  ('OL-OL88881W', 214, 'Século 20'),
  ('OL-OL114967W', 215, 'Século 20'),
  ('OL-OL98491W', 216, 'Século 20'),
  ('OL-OL51117W', 217, 'Século 20'),
  ('OL-OL51148W', 218, 'Século 20'),
  ('OL-OL468362W', 219, 'Século 20'),
  ('OL-OL88877W', 220, 'Século 20'),
  ('OL-OL498774W', 221, 'Século 20'),
  ('OL-OL10340970W', 222, 'Século 20'),
  ('OL-OL1434640W', 223, 'Século 20'),
  ('OL-OL82929W', 224, 'Século 20'),
  ('OL-OL873100W', 225, 'Século 20'),
  ('OL-OL466942W', 226, 'Século 20'),
  ('OL-OL23197W', 227, 'Século 20'),
  ('OL-OL5036952W', 228, 'Século 20'),
  ('OL-OL1168015W', 229, 'Século 20'),
  ('OL-OL1168017W', 230, 'Século 20'),
  ('OL-OL23201W', 231, 'Século 20'),
  ('OL-OL1168209W', 232, 'Século 20'),
  ('OL-OL51145W', 233, 'Século 20'),
  ('OL-OL2269514W', 234, 'Século 20'),
  ('OL-OL11081469W', 235, 'Século 20'),
  ('OL-OL804246W', 236, 'Século 20'),
  ('OL-OL23199W', 237, 'Século 20'),
  ('OL-OL5721394W', 238, 'Século 20'),
  ('OL-OL708597W', 239, 'Século 20'),
  ('OL-OL14867080W', 240, 'Século 20'),
  ('OL-OL584333W', 241, 'Século 20'),
  ('OL-OL65897W', 242, 'Século 20'),
  ('OL-OL2531979W', 243, 'Século 20'),
  ('OL-OL1174971W', 244, 'Século 20'),
  ('OL-OL1287903W', 245, 'Século 20'),
  ('OL-OL86319W', 246, 'Século 20'),
  ('OL-OL573191W', 247, 'Século 20'),
  ('OL-OL258134W', 248, 'Século 20'),
  ('OL-OL12795W', 249, 'Século 20'),
  ('OL-OL50453W', 250, 'Século 20'),
  ('OL-OL4413233W', 251, 'Século 20'),
  ('OL-OL989065W', 252, 'Século 20'),
  ('OL-OL3800614W', 253, 'Século 20'),
  ('OL-OL31188770W', 254, 'Século 20'),
  ('OL-OL64465W', 255, 'Século 20'),
  ('OL-OL23190W', 256, 'Século 20'),
  ('OL-OL627077W', 257, 'Século 20'),
  ('OL-OL630975W', 258, 'Século 20'),
  ('OL-OL501911W', 259, 'Século 20'),
  ('OL-OL44259373W', 260, 'Século 20'),
  ('OL-OL115071W', 261, 'Século 20'),
  ('OL-OL14867039W', 262, 'Século 20'),
  ('OL-OL276349W', 263, 'Século 20'),
  ('OL-OL64461W', 264, 'Século 20'),
  ('OL-OL106828W', 265, 'Século 20'),
  ('OL-OL15696323W', 266, 'Século 20'),
  ('OL-OL50457W', 267, 'Século 20'),
  ('OL-OL52269W', 268, 'Século 20'),
  ('OL-OL14866651W', 269, 'Século 20'),
  ('OL-OL62974W', 270, 'Século 20'),
  ('OL-OL12830W', 271, 'Século 20'),
  ('OL-OL50442W', 272, 'Século 20'),
  ('OL-OL51147W', 273, 'Século 20'),
  ('OL-OL52261W', 274, 'Século 20'),
  ('OL-OL1725491W', 275, 'Século 20'),
  ('OL-OL51144W', 276, 'Século 20'),
  ('OL-OL1140133W', 277, 'Século 20'),
  ('OL-OL1438050W', 278, 'Século 20'),
  ('OL-OL1673261W', 279, 'Século 20'),
  ('OL-OL16273321W', 280, 'Século 20'),
  ('OL-OL65938W', 281, 'Século 20'),
  ('OL-OL626985W', 282, 'Século 20'),
  ('OL-OL23198W', 283, 'Século 20'),
  ('OL-OL48302W', 284, 'Século 20'),
  ('OL-OL37208W', 285, 'Século 20'),
  ('OL-OL468454W', 286, 'Século 20'),
  ('OL-OL5721561W', 287, 'Século 20'),
  ('OL-OL15301292W', 288, 'Século 20'),
  ('OL-OL627073W', 289, 'Século 20'),
  ('OL-OL24314848W', 290, 'Século 20'),
  ('OL-OL751417W', 291, 'Século 20'),
  ('OL-OL1992161W', 292, 'Século 20'),
  ('OL-OL1326304W', 293, 'Século 20'),
  ('OL-OL1446723W', 294, 'Século 20'),
  ('OL-OL584283W', 295, 'Século 20'),
  ('OL-OL3219073W', 296, 'Século 20'),
  ('OL-OL85539W', 297, 'Século 20')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'classicos-do-mundo') c;

-- Ficção histórica (61)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('ficcao-historica', 'Ficção histórica', 'Guerras, reis, catedrais e gente comum no meio da História.', 'generos', 208, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'ficcao-historica');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL1914022W', 0, null),
  ('OL-OL5819456W', 1, null),
  ('OL-OL16821606W', 2, null),
  ('OL-OL8996439W', 3, null),
  ('OL-OL8995682W', 4, null),
  ('OL-OL16547664W', 5, null),
  ('OL-OL16509148W', 6, null),
  ('OL-OL23758W', 7, null),
  ('OL-OL4985229W', 8, null),
  ('OL-OL106837W', 9, null),
  ('OL-OL74202W', 10, null),
  ('OL-OL23246W', 11, null),
  ('OL-OL23315W', 12, null),
  ('OL-OL278437W', 13, null),
  ('OL-OL6036830W', 14, null),
  ('OL-OL12940733W', 15, null),
  ('OL-OL16810597W', 16, null),
  ('OL-OL1855944W', 17, null),
  ('OL-OL7920331W', 18, null),
  ('OL-OL278572W', 19, null),
  ('OL-OL267933W', 20, null),
  ('OL-OL15947234W', 21, null),
  ('OL-OL116089W', 22, null),
  ('OL-OL19669891W', 23, null),
  ('OL-OL20022567W', 24, null),
  ('OL-OL19661009W', 25, null),
  ('OL-OL5840870W', 26, null),
  ('OL-OL17762217W', 27, null),
  ('OL-OL8193465W', 28, null),
  ('OL-OL37769986W', 29, null),
  ('OL-OL24895764W', 30, null),
  ('OL-OL24035935W', 31, null),
  ('OL-OL8075832W', 32, null),
  ('OL-OL464512W', 33, null),
  ('OL-OL5036952W', 34, null),
  ('OL-OL1815447W', 35, null),
  ('OL-OL86543W', 36, null),
  ('OL-OL893958W', 37, null),
  ('OL-OL11999891W', 38, null),
  ('OL-OL699228W', 39, null),
  ('OL-OL1253285W', 40, null),
  ('OL-OL10619574W', 41, null),
  ('OL-OL20743965W', 42, null),
  ('OL-OL3244616W', 43, null),
  ('OL-OL32608624W', 44, null),
  ('OL-OL20780756W', 45, null),
  ('OL-OL989065W', 46, null),
  ('OL-OL8300174W', 47, null),
  ('OL-OL17797130W', 48, null),
  ('OL-OL17744561W', 49, null),
  ('OL-OL17187702W', 50, null),
  ('OL-OL1963316W', 51, null),
  ('OL-OL86542W', 52, null),
  ('OL-OL1673259W', 53, null),
  ('OL-OL59933W', 54, null),
  ('OL-OL23272W', 55, null),
  ('OL-OL7974922W', 56, null),
  ('OL-OL59941W', 57, null),
  ('OL-OL23318W', 58, null),
  ('OL-OL18821822W', 59, null),
  ('OL-OL14909595W', 60, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'ficcao-historica') c;

-- Contos do mundo (74)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('contos-do-mundo', 'Contos do mundo', 'Histórias curtas de várias línguas, para ler uma por noite.', 'generos', 209, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'contos-do-mundo');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL1002119W', 0, null),
  ('OL-OL8971526W', 1, null),
  ('OL-OL63053W', 2, null),
  ('OL-OL468384W', 3, null),
  ('OL-OL14875886W', 4, null),
  ('OL-OL39113026W', 5, null),
  ('OL-OL32466W', 6, null),
  ('OL-OL24315440W', 7, null),
  ('OL-OL24319566W', 8, null),
  ('OL-OL1148493W', 9, null),
  ('OL-OL1133520W', 10, null),
  ('OL-OL249192W', 11, null),
  ('OL-OL7180368W', 12, null),
  ('OL-OL531767W', 13, null),
  ('OL-OL1147931W', 14, null),
  ('OL-OL273392W', 15, null),
  ('OL-OL24324023W', 16, null),
  ('OL-OL808821W', 17, null),
  ('OL-OL117164W', 18, null),
  ('OL-OL63985W', 19, null),
  ('OL-OL8791626W', 20, null),
  ('OL-OL7999561W', 21, null),
  ('OL-OL40983W', 22, null),
  ('DP-0046', 23, null),
  ('OL-OL166919W', 24, null),
  ('OL-OL166885W', 25, null),
  ('OL-OL166882W', 26, null),
  ('DP-0012', 27, null),
  ('DP-0008', 28, null),
  ('DP-0015', 29, null),
  ('DP-0010', 30, null),
  ('DP-0014', 31, null),
  ('DP-0013', 32, null),
  ('OL-OL267174W', 33, null),
  ('OL-OL14877871W', 34, null),
  ('OL-OL2772007W', 35, null),
  ('DP-0011', 36, null),
  ('DP-0009', 37, null),
  ('OL-OL27792187W', 38, null),
  ('OL-OL7973273W', 39, null),
  ('DP-0016', 40, null),
  ('OL-OL86320W', 41, null),
  ('DP-0061', 42, null),
  ('DP-0062', 43, null),
  ('OL-OL498719W', 44, null),
  ('DP-0063', 45, null),
  ('OL-OL110971W', 46, null),
  ('OL-OL3171085W', 47, null),
  ('OL-OL110969W', 48, null),
  ('OL-OL1731074W', 49, null),
  ('OL-OL37256713W', 50, null),
  ('OL-OL35372942W', 51, null),
  ('OL-OL1002166W', 52, null),
  ('OL-OL1737320W', 53, null),
  ('OL-OL50428W', 54, null),
  ('OL-OL468808W', 55, null),
  ('OL-OL15056584W', 56, null),
  ('OL-OL104863W', 57, null),
  ('OL-OL675685W', 58, null),
  ('OL-OL2625415W', 59, null),
  ('OL-OL25072064W', 60, null),
  ('OL-OL17910857W', 61, null),
  ('OL-OL23941810W', 62, null),
  ('OL-OL5866579W', 63, null),
  ('OL-OL679359W', 64, null),
  ('OL-OL16071235W', 65, null),
  ('OL-OL18725336W', 66, null),
  ('OL-OL5731541W', 67, null),
  ('OL-OL17638650W', 68, null),
  ('OL-OL15982605W', 69, null),
  ('OL-OL22617668W', 70, null),
  ('OL-OL25852295W', 71, null),
  ('OL-OL29306948W', 72, null),
  ('OL-OL32129398W', 73, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'contos-do-mundo') c;

-- Poesia de ontem e de hoje (80)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('poesia-de-ontem-e-de-hoje', 'Poesia de ontem e de hoje', 'De Dante a Leminski, do cordel aos versos que nasceram na internet.', 'generos', 210, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'poesia-de-ontem-e-de-hoje');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL19966243W', 0, 'Brasil'),
  ('OL-OL28757276W', 1, 'Brasil'),
  ('OL-OL19966249W', 2, 'Brasil'),
  ('OL-OL1708672W', 3, 'Brasil'),
  ('OL-OL26174212W', 4, 'Brasil'),
  ('OL-OL25867827W', 5, 'Brasil'),
  ('OL-OL24317978W', 6, 'Brasil'),
  ('OL-OL13227456W', 7, 'Brasil'),
  ('OL-OL32067099W', 8, 'Brasil'),
  ('OL-OL32270935W', 9, 'Brasil'),
  ('OL-OL31831130W', 10, 'Brasil'),
  ('OL-OL1002260W', 11, 'Brasil'),
  ('OL-OL32422403W', 12, 'Brasil'),
  ('OL-OL22712460W', 13, 'Brasil'),
  ('OL-OL23341104W', 14, 'Brasil'),
  ('OL-OL20660615W', 15, 'Mais poesia'),
  ('OL-OL24347091W', 16, 'Mais poesia'),
  ('OL-OL16333W', 17, 'Mais poesia'),
  ('OL-OL17606111W', 18, 'Mais poesia'),
  ('OL-OL8303207W', 19, 'Mais poesia'),
  ('OL-OL1548597W', 20, 'Mais poesia'),
  ('OL-OL17405200W', 21, 'Mais poesia'),
  ('OL-OL2566239W', 22, 'Mais poesia'),
  ('OL-OL15292640W', 23, 'Mais poesia'),
  ('OL-OL602616W', 24, 'Mais poesia'),
  ('OL-OL602585W', 25, 'Mais poesia'),
  ('OL-OL998027W', 26, 'Mais poesia'),
  ('OL-OL34828616W', 27, 'Mais poesia'),
  ('OL-OL93082W', 28, 'Mais poesia'),
  ('OL-OL15469822W', 29, 'Mais poesia'),
  ('OL-OL15693876W', 30, 'Mais poesia'),
  ('DP-0068', 31, 'Mais poesia'),
  ('OL-OL810991W', 32, 'Mais poesia'),
  ('DP-0086', 33, 'Mais poesia'),
  ('OL-OL15742884W', 34, 'Mais poesia'),
  ('DP-0087', 35, 'Mais poesia'),
  ('OL-OL575441W', 36, 'Mais poesia'),
  ('DP-0085', 37, 'Mais poesia'),
  ('OL-OL575442W', 38, 'Mais poesia'),
  ('OL-OL26130W', 39, 'Mais poesia'),
  ('OL-OL623236W', 40, 'Mais poesia'),
  ('OL-OL41081W', 41, 'Mais poesia'),
  ('DP-0052', 42, 'Mais poesia'),
  ('OL-OL1198482W', 43, 'Mais poesia'),
  ('DP-0053', 44, 'Mais poesia'),
  ('DP-0047', 45, 'Mais poesia'),
  ('OL-OL1158921W', 46, 'Mais poesia'),
  ('OL-OL8970736W', 47, 'Mais poesia'),
  ('OL-OL886738W', 48, 'Mais poesia'),
  ('DP-0050', 49, 'Mais poesia'),
  ('OL-OL31381093W', 50, 'Mais poesia'),
  ('DP-0049', 51, 'Mais poesia'),
  ('OL-OL151377W', 52, 'Mais poesia'),
  ('ENT-0014', 53, 'Mais poesia'),
  ('OL-OL156814W', 54, 'Mais poesia'),
  ('OL-OL151447W', 55, 'Mais poesia'),
  ('DP-0051', 56, 'Mais poesia'),
  ('DP-0081', 57, 'Mais poesia'),
  ('DP-0083', 58, 'Mais poesia'),
  ('DP-0054', 59, 'Mais poesia'),
  ('DP-0055', 60, 'Mais poesia'),
  ('DP-0056', 61, 'Mais poesia'),
  ('OL-OL8271329W', 62, 'Mais poesia'),
  ('OL-OL3800819W', 63, 'Mais poesia'),
  ('DP-0057', 64, 'Mais poesia'),
  ('OL-OL35093658W', 65, 'Mais poesia'),
  ('DP-0082', 66, 'Mais poesia'),
  ('OL-OL3801010W', 67, 'Mais poesia'),
  ('OL-OL318900W', 68, 'Mais poesia'),
  ('OL-OL979517W', 69, 'Mais poesia'),
  ('DP-0080', 70, 'Mais poesia'),
  ('OL-OL102487W', 71, 'Mais poesia'),
  ('OL-OL979573W', 72, 'Mais poesia'),
  ('OL-OL27503W', 73, 'Mais poesia'),
  ('OL-OL29318192W', 74, 'Mais poesia'),
  ('ENT-0018', 75, 'Mais poesia'),
  ('OL-OL45878W', 76, 'Mais poesia'),
  ('OL-OL7062418W', 77, 'Mais poesia'),
  ('OL-OL20048204W', 78, 'Mais poesia'),
  ('OL-OL20158615W', 79, 'Mais poesia')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'poesia-de-ontem-e-de-hoje') c;

-- Teatro do mundo (53)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('teatro-do-mundo', 'Teatro do mundo', 'Shakespeare, Goethe e Beckett para ler, e livros para quem quer subir no palco.', 'generos', 211, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'teatro-do-mundo');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL9170454W', 0, null),
  ('OL-OL258963W', 1, null),
  ('OL-OL362699W', 2, null),
  ('OL-OL52456W', 3, null),
  ('OL-OL15164672W', 4, null),
  ('OL-OL1004450W', 5, null),
  ('OL-OL15705886W', 6, null),
  ('OL-OL258902W', 7, null),
  ('OL-OL258850W', 8, null),
  ('OL-OL259010W', 9, null),
  ('OL-OL26394185W', 10, null),
  ('OL-OL26415417W', 11, null),
  ('OL-OL1011741W', 12, null),
  ('OL-OL1756166W', 13, null),
  ('OL-OL66346W', 14, null),
  ('OL-OL14877882W', 15, null),
  ('OL-OL167684W', 16, null),
  ('OL-OL24278210W', 17, null),
  ('OL-OL38690664W', 18, null),
  ('OL-OL551668W', 19, null),
  ('OL-OL30294W', 20, null),
  ('OL-OL30292W', 21, null),
  ('OL-OL30293W', 22, null),
  ('OL-OL66347W', 23, null),
  ('OL-OL2460221W', 24, null),
  ('OL-OL10437143W', 25, null),
  ('OL-OL722545W', 26, null),
  ('OL-OL3802456W', 27, null),
  ('OL-OL3802685W', 28, null),
  ('OL-OL789537W', 29, null),
  ('OL-OL1230575W', 30, null),
  ('OL-OL1142217W', 31, null),
  ('OL-OL15724776W', 32, null),
  ('OL-OL207633W', 33, null),
  ('OL-OL45757W', 34, null),
  ('OL-OL8026147W', 35, null),
  ('OL-OL20263239W', 36, null),
  ('OL-OL851882W', 37, null),
  ('OL-OL15834448W', 38, null),
  ('OL-OL15381600W', 39, null),
  ('OL-OL9072682W', 40, null),
  ('OL-OL26452095W', 41, null),
  ('OL-OL66345W', 42, null),
  ('OL-OL789571W', 43, null),
  ('OL-OL9920245W', 44, null),
  ('OL-OL7435395W', 45, null),
  ('OL-OL2199219W', 46, null),
  ('OL-OL8972886W', 47, null),
  ('OL-OL457787W', 48, null),
  ('OL-OL34311207W', 49, null),
  ('OL-OL30287W', 50, null),
  ('OL-OL722544W', 51, null),
  ('OL-OL7947611W', 52, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'teatro-do-mundo') c;

-- Romances contemporâneos (175)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('romances-contemporaneos', 'Romances contemporâneos', 'Família, casamento, perda e recomeço em romances das últimas décadas.', 'generos', 212, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'romances-contemporaneos');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL1822312W', 0, null),
  ('OL-OL9475257W', 1, null),
  ('OL-OL20002195W', 2, null),
  ('OL-OL20884629W', 3, null),
  ('OL-OL30838W', 4, null),
  ('OL-OL3951520W', 5, null),
  ('OL-OL3951517W', 6, null),
  ('OL-OL17889978W', 7, null),
  ('OL-OL15026613W', 8, null),
  ('OL-OL891953W', 9, null),
  ('OL-OL891923W', 10, null),
  ('OL-OL50548W', 11, null),
  ('OL-OL59038W', 12, null),
  ('OL-OL59048W', 13, null),
  ('OL-OL17333499W', 14, null),
  ('OL-OL20150260W', 15, null),
  ('OL-OL17887575W', 16, null),
  ('OL-OL34947113W', 17, null),
  ('OL-OL17762217W', 18, null),
  ('OL-OL19922194W', 19, null),
  ('OL-OL22135561W', 20, null),
  ('OL-OL16813583W', 21, null),
  ('OL-OL19781733W', 22, null),
  ('OL-OL46915677W', 23, null),
  ('OL-OL20793817W', 24, null),
  ('OL-OL13351631W', 25, null),
  ('OL-OL46989059W', 26, null),
  ('OL-OL21784995W', 27, null),
  ('OL-OL16805415W', 28, null),
  ('OL-OL500451W', 29, null),
  ('OL-OL16809803W', 30, null),
  ('OL-OL2934591W', 31, null),
  ('OL-OL4720160W', 32, null),
  ('OL-OL11999891W', 33, null),
  ('OL-OL2636665W', 34, null),
  ('OL-OL1925470W', 35, null),
  ('OL-OL1815447W', 36, null),
  ('OL-OL86543W', 37, null),
  ('OL-OL24396402W', 38, null),
  ('OL-OL712032W', 39, null),
  ('OL-OL40879W', 40, null),
  ('OL-OL2636675W', 41, null),
  ('OL-OL15137662W', 42, null),
  ('OL-OL14858722W', 43, null),
  ('OL-OL4082696W', 44, null),
  ('OL-OL17842319W', 45, null),
  ('OL-OL18939W', 46, null),
  ('OL-OL40882W', 47, null),
  ('OL-OL11930W', 48, null),
  ('OL-OL1993508W', 49, null),
  ('OL-OL17345497W', 50, null),
  ('OL-OL21008331W', 51, null),
  ('OL-OL15522407W', 52, null),
  ('OL-OL17187702W', 53, null),
  ('OL-OL5813796W', 54, null),
  ('OL-OL115647W', 55, null),
  ('OL-OL20470196W', 56, null),
  ('OL-OL29050559W', 57, null),
  ('OL-OL74669W', 58, null),
  ('OL-OL50563W', 59, null),
  ('OL-OL2182299W', 60, null),
  ('OL-OL15646520W', 61, null),
  ('OL-OL2466636W', 62, null),
  ('OL-OL17797130W', 63, null),
  ('OL-OL17821431W', 64, null),
  ('OL-OL922426W', 65, null),
  ('OL-OL27052926W', 66, null),
  ('OL-OL931863W', 67, null),
  ('OL-OL16807901W', 68, null),
  ('OL-OL17081245W', 69, null),
  ('OL-OL17264238W', 70, null),
  ('OL-OL2937539W', 71, null),
  ('OL-OL14950852W', 72, null),
  ('OL-OL17323554W', 73, null),
  ('OL-OL1682221W', 74, null),
  ('OL-OL963872W', 75, null),
  ('OL-OL963870W', 76, null),
  ('OL-OL20743965W', 77, null),
  ('OL-OL1682233W', 78, null),
  ('OL-OL27816355W', 79, null),
  ('OL-OL20805383W', 80, null),
  ('OL-OL5814543W', 81, null),
  ('OL-OL17295077W', 82, null),
  ('OL-OL14854130W', 83, null),
  ('OL-OL15843891W', 84, null),
  ('OL-OL1905313W', 85, null),
  ('OL-OL16805771W', 86, null),
  ('OL-OL20935205W', 87, null),
  ('OL-OL15996625W', 88, null),
  ('OL-OL74656W', 89, null),
  ('OL-OL500450W', 90, null),
  ('OL-OL992482W', 91, null),
  ('OL-OL483502W', 92, null),
  ('OL-OL88002W', 93, null),
  ('OL-OL17841200W', 94, null),
  ('OL-OL19749360W', 95, null),
  ('OL-OL1815835W', 96, null),
  ('OL-OL24796408W', 97, null),
  ('OL-OL17917962W', 98, null),
  ('OL-OL8958588W', 99, null),
  ('OL-OL11981W', 100, null),
  ('OL-OL1338186W', 101, null),
  ('OL-OL106013W', 102, null),
  ('OL-OL1863530W', 103, null),
  ('OL-OL627084W', 104, null),
  ('OL-OL106080W', 105, null),
  ('OL-OL1449798W', 106, null),
  ('OL-OL62073W', 107, null),
  ('OL-OL1815831W', 108, null),
  ('OL-OL228720W', 109, null),
  ('OL-OL2457396W', 110, null),
  ('OL-OL98027W', 111, null),
  ('OL-OL2737320W', 112, null),
  ('OL-OL1338306W', 113, null),
  ('OL-OL106066W', 114, null),
  ('OL-OL3591989W', 115, null),
  ('OL-OL61787W', 116, null),
  ('OL-OL1230596W', 117, null),
  ('OL-OL2712926W', 118, null),
  ('OL-OL2068449W', 119, null),
  ('OL-OL2943602W', 120, null),
  ('OL-OL33810W', 121, null),
  ('OL-OL74658W', 122, null),
  ('OL-OL134852W', 123, null),
  ('OL-OL457174W', 124, null),
  ('OL-OL8958583W', 125, null),
  ('OL-OL15149509W', 126, null),
  ('OL-OL20472181W', 127, null),
  ('OL-OL74664W', 128, null),
  ('OL-OL48961W', 129, null),
  ('OL-OL15916948W', 130, null),
  ('OL-OL5685183W', 131, null),
  ('OL-OL1855940W', 132, null),
  ('OL-OL3773902W', 133, null),
  ('OL-OL5688724W', 134, null),
  ('OL-OL545415W', 135, null),
  ('OL-OL3773965W', 136, null),
  ('OL-OL3773929W', 137, null),
  ('OL-OL1682214W', 138, null),
  ('OL-OL3773919W', 139, null),
  ('OL-OL14933038W', 140, null),
  ('OL-OL3773972W', 141, null),
  ('OL-OL16805135W', 142, null),
  ('OL-OL15369740W', 143, null),
  ('OL-OL14995536W', 144, null),
  ('OL-OL14919749W', 145, null),
  ('OL-OL16099125W', 146, null),
  ('OL-OL17441636W', 147, null),
  ('OL-OL16796166W', 148, null),
  ('OL-OL17541036W', 149, null),
  ('OL-OL17408479W', 150, null),
  ('OL-OL17873642W', 151, null),
  ('OL-OL19352049W', 152, null),
  ('OL-OL38075794W', 153, null),
  ('OL-OL21564699W', 154, null),
  ('OL-OL19352053W', 155, null),
  ('OL-OL21564676W', 156, null),
  ('OL-OL17106654W', 157, null),
  ('OL-OL21570653W', 158, null),
  ('OL-OL17639948W', 159, null),
  ('OL-OL19740451W', 160, null),
  ('OL-OL25803688W', 161, null),
  ('OL-OL20645179W', 162, null),
  ('OL-OL24210931W', 163, null),
  ('OL-OL24181730W', 164, null),
  ('OL-OL25920588W', 165, null),
  ('OL-OL24766943W', 166, null),
  ('OL-OL25345096W', 167, null),
  ('OL-OL38128674W', 168, null),
  ('OL-OL457175W', 169, null),
  ('OL-OL1921196W', 170, null),
  ('OL-OL7657493W', 171, null),
  ('OL-OL23020966W', 172, null),
  ('OL-OL987501W', 173, null),
  ('OL-OL14871157W', 174, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'romances-contemporaneos') c;

-- Ciência para curiosos (71)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('ciencia', 'Ciência para curiosos', 'Universo, evolução, matemática, corpo e cérebro explicados por quem entende.', 'conhecimento', 213, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'ciencia');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL15829966W', 0, 'Universo e física'),
  ('OL-OL1892617W', 1, 'Universo e física'),
  ('OL-OL17710047W', 2, 'Universo e física'),
  ('OL-OL2950948W', 3, 'Universo e física'),
  ('OL-OL20481168W', 4, 'Universo e física'),
  ('OL-OL1892622W', 5, 'Universo e física'),
  ('OL-OL19552275W', 6, 'Universo e física'),
  ('OL-OL19730256W', 7, 'Universo e física'),
  ('OL-OL1214190W', 8, 'Universo e física'),
  ('OL-OL1214251W', 9, 'Universo e física'),
  ('OL-OL2950945W', 10, 'Universo e física'),
  ('OL-OL4452631W', 11, 'Universo e física'),
  ('OL-OL74128W', 12, 'Universo e física'),
  ('OL-OL5458375W', 13, 'Universo e física'),
  ('OL-OL514629W', 14, 'Universo e física'),
  ('OL-OL19710012W', 15, 'Universo e física'),
  ('OL-OL16806156W', 16, 'Universo e física'),
  ('OL-OL20678657W', 17, 'Universo e física'),
  ('OL-OL4325174W', 18, 'Universo e física'),
  ('OL-OL15550776W', 19, 'Universo e física'),
  ('OL-OL1966480W', 20, 'Vida e evolução'),
  ('OL-OL1966487W', 21, 'Vida e evolução'),
  ('OL-OL515065W', 22, 'Vida e evolução'),
  ('OL-OL2950928W', 23, 'Vida e evolução'),
  ('OL-OL1884862W', 24, 'Vida e evolução'),
  ('OL-OL21667536W', 25, 'Vida e evolução'),
  ('OL-OL24217656W', 26, 'Vida e evolução'),
  ('OL-OL17078342W', 27, 'Vida e evolução'),
  ('OL-OL1966488W', 28, 'Vida e evolução'),
  ('OL-OL21347460W', 29, 'Vida e evolução'),
  ('OL-OL17778893W', 30, 'Vida e evolução'),
  ('OL-OL17630208W', 31, 'Vida e evolução'),
  ('OL-OL1811898W', 32, 'Cérebro e medicina'),
  ('OL-OL477829W', 33, 'Cérebro e medicina'),
  ('OL-OL1811905W', 34, 'Cérebro e medicina'),
  ('OL-OL277255W', 35, 'Cérebro e medicina'),
  ('OL-OL15424083W', 36, 'Cérebro e medicina'),
  ('OL-OL2950913W', 37, 'Cérebro e medicina'),
  ('OL-OL2950952W', 38, 'Cérebro e medicina'),
  ('OL-OL17340176W', 39, 'Cérebro e medicina'),
  ('OL-OL15540668W', 40, 'Cérebro e medicina'),
  ('OL-OL13850788W', 41, 'Cérebro e medicina'),
  ('OL-OL7989229W', 42, 'Cérebro e medicina'),
  ('OL-OL20177518W', 43, 'Cérebro e medicina'),
  ('OL-OL17079567W', 44, 'Cérebro e medicina'),
  ('OL-OL16599242W', 45, 'Cérebro e medicina'),
  ('OL-OL2950942W', 46, 'Matemática, química e pensamento científico'),
  ('OL-OL12404493W', 47, 'Matemática, química e pensamento científico'),
  ('OL-OL17062668W', 48, 'Matemática, química e pensamento científico'),
  ('OL-OL15530846W', 49, 'Matemática, química e pensamento científico'),
  ('OL-OL15180063W', 50, 'Matemática, química e pensamento científico'),
  ('OL-OL4274440W', 51, 'Matemática, química e pensamento científico'),
  ('OL-OL2975846W', 52, 'Matemática, química e pensamento científico'),
  ('OL-OL15899W', 53, 'Matemática, química e pensamento científico'),
  ('OL-OL15586927W', 54, 'Matemática, química e pensamento científico'),
  ('OL-OL3737036W', 55, 'Matemática, química e pensamento científico'),
  ('OL-OL15368067W', 56, 'Matemática, química e pensamento científico'),
  ('OL-OL15175439W', 57, 'Matemática, química e pensamento científico'),
  ('OL-OL2950946W', 58, 'Matemática, química e pensamento científico'),
  ('OL-OL3259254W', 59, 'Matemática, química e pensamento científico'),
  ('OL-OL455919W', 60, 'Matemática, química e pensamento científico'),
  ('OL-OL528896W', 61, 'Matemática, química e pensamento científico'),
  ('OL-OL4569830W', 62, 'Matemática, química e pensamento científico'),
  ('OL-OL31155W', 63, 'Matemática, química e pensamento científico'),
  ('OL-OL69399W', 64, 'Matemática, química e pensamento científico'),
  ('OL-OL16700318W', 65, 'Matemática, química e pensamento científico'),
  ('OL-OL811195W', 66, 'Matemática, química e pensamento científico'),
  ('OL-OL2538490W', 67, 'Livros de estudo'),
  ('OL-OL8010160W', 68, 'Livros de estudo'),
  ('OL-OL15130687W', 69, 'Livros de estudo'),
  ('OL-OL1827302W', 70, 'Livros de estudo')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'ciencia') c;

-- História do mundo (54)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('historia-do-mundo', 'História do mundo', 'Impérios, revoluções, guerras e a longa história da humanidade.', 'conhecimento', 214, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'historia-do-mundo');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL17075811W', 0, null),
  ('OL-OL276558W', 1, null),
  ('OL-OL17340134W', 2, null),
  ('OL-OL495649W', 3, null),
  ('OL-OL495659W', 4, null),
  ('OL-OL495656W', 5, null),
  ('OL-OL495653W', 6, null),
  ('OL-OL17641518W', 7, null),
  ('OL-OL14959508W', 8, null),
  ('OL-OL16509817W', 9, null),
  ('OL-OL15947840W', 10, null),
  ('OL-OL478554W', 11, null),
  ('OL-OL1386647W', 12, null),
  ('OL-OL17363624W', 13, null),
  ('OL-OL5785658W', 14, null),
  ('OL-OL284442W', 15, null),
  ('OL-OL14872792W', 16, null),
  ('OL-OL14872794W', 17, null),
  ('OL-OL505084W', 18, null),
  ('OL-OL24663287W', 19, null),
  ('OL-OL27816119W', 20, null),
  ('OL-OL20010115W', 21, null),
  ('OL-OL2424285W', 22, null),
  ('OL-OL1831957W', 23, null),
  ('OL-OL17081272W', 24, null),
  ('OL-OL17877260W', 25, null),
  ('OL-OL3491697W', 26, null),
  ('OL-OL1285005W', 27, null),
  ('OL-OL47181W', 28, null),
  ('OL-OL827976W', 29, null),
  ('OL-OL1168169W', 30, null),
  ('OL-OL3477595W', 31, null),
  ('OL-OL687015W', 32, null),
  ('OL-OL9194061W', 33, null),
  ('OL-OL1108320W', 34, null),
  ('OL-OL14864823W', 35, null),
  ('OL-OL1322922W', 36, null),
  ('OL-OL4193739W', 37, null),
  ('OL-OL8297612W', 38, null),
  ('OL-OL7982126W', 39, null),
  ('OL-OL137580W', 40, null),
  ('OL-OL151501W', 41, null),
  ('OL-OL134333W', 42, null),
  ('OL-OL1108523W', 43, null),
  ('OL-OL801421W', 44, null),
  ('OL-OL2974718W', 45, null),
  ('OL-OL52264W', 46, null),
  ('OL-OL3378547W', 47, null),
  ('OL-OL2183242W', 48, null),
  ('OL-OL4103951W', 49, null),
  ('OL-OL3384738W', 50, null),
  ('OL-OL1828973W', 51, null),
  ('OL-OL548260W', 52, null),
  ('OL-OL1904332W', 53, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'historia-do-mundo') c;

-- Entender o Brasil e a América Latina (22)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('brasil-e-america-latina', 'Entender o Brasil e a América Latina', 'Formação, escravidão, ditadura, cultura e cotidiano do nosso canto do mundo.', 'conhecimento', 215, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'brasil-e-america-latina');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL10959245W', 0, null),
  ('OL-OL698173W', 1, null),
  ('OL-OL1183191W', 2, null),
  ('OL-OL32642395W', 3, null),
  ('OL-OL20059655W', 4, null),
  ('OL-OL1009861W', 5, null),
  ('OL-OL1755822W', 6, null),
  ('OL-OL18858274W', 7, null),
  ('OL-OL6226865W', 8, null),
  ('OL-OL17736502W', 9, null),
  ('OL-OL1223871W', 10, null),
  ('OL-OL1223856W', 11, null),
  ('OL-OL13288360W', 12, null),
  ('OL-OL1010185W', 13, null),
  ('OL-OL6356738W', 14, null),
  ('OL-OL6054396W', 15, null),
  ('OL-OL15949216W', 16, null),
  ('DP-0044', 17, null),
  ('OL-OL22004806W', 18, null),
  ('OL-OL35216133W', 19, null),
  ('OL-OL1755883W', 20, null),
  ('OL-OL43180158W', 21, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'brasil-e-america-latina') c;

-- Sociedade e política (85)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('sociedade-e-politica', 'Sociedade e política', 'Trabalho, poder, mídia, prisão e desigualdade, da direita à esquerda.', 'conhecimento', 216, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'sociedade-e-politica');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL629052W', 0, 'Clássicos do pensamento social'),
  ('OL-OL628450W', 1, 'Clássicos do pensamento social'),
  ('OL-OL16231770W', 2, 'Clássicos do pensamento social'),
  ('OL-OL628474W', 3, 'Clássicos do pensamento social'),
  ('OL-OL1362905W', 4, 'Clássicos do pensamento social'),
  ('OL-OL606930W', 5, 'Clássicos do pensamento social'),
  ('OL-OL3617884W', 6, 'Clássicos do pensamento social'),
  ('OL-OL960281W', 7, 'Clássicos do pensamento social'),
  ('OL-OL1105375W', 8, 'Clássicos do pensamento social'),
  ('OL-OL528199W', 9, 'Clássicos do pensamento social'),
  ('OL-OL55631W', 10, 'Clássicos do pensamento social'),
  ('OL-OL255841W', 11, 'Clássicos do pensamento social'),
  ('OL-OL1595934W', 12, 'Clássicos do pensamento social'),
  ('OL-OL301143W', 13, 'Clássicos do pensamento social'),
  ('OL-OL301486W', 14, 'Clássicos do pensamento social'),
  ('OL-OL1089297W', 15, 'Clássicos do pensamento social'),
  ('OL-OL45038903W', 16, 'Clássicos do pensamento social'),
  ('OL-OL64448W', 17, 'Clássicos do pensamento social'),
  ('OL-OL60359W', 18, 'Clássicos do pensamento social'),
  ('OL-OL303509W', 19, 'Clássicos do pensamento social'),
  ('OL-OL303640W', 20, 'Clássicos do pensamento social'),
  ('OL-OL606917W', 21, 'Clássicos do pensamento social'),
  ('OL-OL1165001W', 22, 'Clássicos do pensamento social'),
  ('OL-OL98205W', 23, 'Clássicos do pensamento social'),
  ('OL-OL1089260W', 24, 'Clássicos do pensamento social'),
  ('OL-OL301491W', 25, 'Clássicos do pensamento social'),
  ('OL-OL606925W', 26, 'Clássicos do pensamento social'),
  ('OL-OL15179844W', 27, 'Clássicos do pensamento social'),
  ('OL-OL796394W', 28, 'Clássicos do pensamento social'),
  ('OL-OL319529W', 29, 'Clássicos do pensamento social'),
  ('OL-OL345423W', 30, 'Clássicos do pensamento social'),
  ('OL-OL151501W', 31, 'Clássicos do pensamento social'),
  ('OL-OL67541W', 32, 'Clássicos do pensamento social'),
  ('OL-OL14877866W', 33, 'Clássicos do pensamento social'),
  ('OL-OL63448W', 34, 'Clássicos do pensamento social'),
  ('OL-OL678544W', 35, 'Clássicos do pensamento social'),
  ('OL-OL2983646W', 36, 'Clássicos do pensamento social'),
  ('OL-OL20173100W', 37, 'Clássicos do pensamento social'),
  ('OL-OL538910W', 38, 'Clássicos do pensamento social'),
  ('OL-OL8321818W', 39, 'Clássicos do pensamento social'),
  ('OL-OL1904332W', 40, 'Clássicos do pensamento social'),
  ('OL-OL26841W', 41, 'Mundo de hoje'),
  ('OL-OL3160238W', 42, 'Mundo de hoje'),
  ('OL-OL15683250W', 43, 'Mundo de hoje'),
  ('OL-OL26772542W', 44, 'Mundo de hoje'),
  ('OL-OL6017245W', 45, 'Mundo de hoje'),
  ('OL-OL71710W', 46, 'Mundo de hoje'),
  ('OL-OL116534W', 47, 'Mundo de hoje'),
  ('P107-P029', 48, 'Mundo de hoje'),
  ('OL-OL15186104W', 49, 'Mundo de hoje'),
  ('OL-OL15445387W', 50, 'Mundo de hoje'),
  ('OL-OL8063402W', 51, 'Mundo de hoje'),
  ('OL-OL93641W', 52, 'Mundo de hoje'),
  ('OL-OL20345069W', 53, 'Mundo de hoje'),
  ('OL-OL42340805W', 54, 'Mundo de hoje'),
  ('OL-OL2674332W', 55, 'Mundo de hoje'),
  ('OL-OL2693772W', 56, 'Mundo de hoje'),
  ('OL-OL278022W', 57, 'Mundo de hoje'),
  ('OL-OL1006795W', 58, 'Mundo de hoje'),
  ('OL-OL1870556W', 59, 'Mundo de hoje'),
  ('OL-OL22004806W', 60, 'Mundo de hoje'),
  ('OL-OL17319838W', 61, 'Mundo de hoje'),
  ('OL-OL1105382W', 62, 'Mundo de hoje'),
  ('OL-OL6017238W', 63, 'Mundo de hoje'),
  ('OL-OL17917961W', 64, 'Mundo de hoje'),
  ('OL-OL1168030W', 65, 'Mundo de hoje'),
  ('OL-OL6037024W', 66, 'Mundo de hoje'),
  ('OL-OL19853191W', 67, 'Mundo de hoje'),
  ('OL-OL18139175W', 68, 'Mundo de hoje'),
  ('OL-OL27689776W', 69, 'Mundo de hoje'),
  ('OL-OL527259W', 70, 'Mundo de hoje'),
  ('OL-OL20080323W', 71, 'Mundo de hoje'),
  ('OL-OL1003890W', 72, 'Mundo de hoje'),
  ('OL-OL17830805W', 73, 'Mundo de hoje'),
  ('OL-OL801421W', 74, 'Mundo de hoje'),
  ('OL-OL2504288W', 75, 'Mundo de hoje'),
  ('OL-OL624826W', 76, 'Mundo de hoje'),
  ('OL-OL71679W', 77, 'Mundo de hoje'),
  ('OL-OL2520811W', 78, 'Mundo de hoje'),
  ('OL-OL71680W', 79, 'Mundo de hoje'),
  ('OL-OL3816927W', 80, 'Mundo de hoje'),
  ('OL-OL16819228W', 81, 'Mundo de hoje'),
  ('OL-OL8053028W', 82, 'Mundo de hoje'),
  ('OL-OL20228215W', 83, 'Mundo de hoje'),
  ('OL-OL16263026W', 84, 'Mundo de hoje')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'sociedade-e-politica') c;

-- Racismo, colonialismo e resistência (34)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('antirracismo', 'Racismo, colonialismo e resistência', 'Ensaios e memórias sobre raça, colônia e liberdade.', 'conhecimento', 217, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'antirracismo');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL32139504W', 0, null),
  ('OL-OL1323771W', 1, null),
  ('OL-OL31677379W', 2, null),
  ('OL-OL1810404W', 3, null),
  ('OL-OL13826369W', 4, null),
  ('OL-OL2709370W', 5, null),
  ('OL-OL2709380W', 6, null),
  ('OL-OL16025665W', 7, null),
  ('OL-OL1323777W', 8, null),
  ('OL-OL27405W', 9, null),
  ('OL-OL48136W', 10, null),
  ('OL-OL19354079W', 11, null),
  ('OL-OL4975846W', 12, null),
  ('OL-OL1945953W', 13, null),
  ('OL-OL28623W', 14, null),
  ('OL-OL80021W', 15, null),
  ('OL-OL17824318W', 16, null),
  ('OL-OL15636059W', 17, null),
  ('OL-OL16185328W', 18, null),
  ('OL-OL25070972W', 19, null),
  ('OL-OL24317646W', 20, null),
  ('OL-OL27963555W', 21, null),
  ('OL-OL50548W', 22, null),
  ('OL-OL24035935W', 23, null),
  ('OL-OL24315440W', 24, null),
  ('OL-OL8693152W', 25, null),
  ('OL-OL17598637W', 26, null),
  ('OL-OL80019W', 27, null),
  ('OL-OL27130975W', 28, null),
  ('OL-OL2970107W', 29, null),
  ('OL-OL37208W', 30, null),
  ('OL-OL86542W', 31, null),
  ('OL-OL10471901W', 32, null),
  ('OL-OL1815835W', 33, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'antirracismo') c;

-- Mulheres e feminismo (31)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('feminismo-e-mulheres', 'Mulheres e feminismo', 'Ensaios, memórias e romances sobre ser mulher ontem e hoje.', 'conhecimento', 218, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'feminismo-e-mulheres');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL277280W', 0, null),
  ('OL-OL31111W', 1, null),
  ('OL-OL675783W', 2, null),
  ('OL-OL19669045W', 3, null),
  ('OL-OL17930367W', 4, null),
  ('OL-OL2709380W', 5, null),
  ('OL-OL1872814W', 6, null),
  ('OL-OL102400W', 7, null),
  ('OL-OL102389W', 8, null),
  ('OL-OL50565W', 9, null),
  ('OL-OL273644W', 10, null),
  ('OL-OL20642154W', 11, null),
  ('OL-OL954817W', 12, null),
  ('OL-OL20084541W', 13, null),
  ('OL-OL3206093W', 14, null),
  ('OL-OL17081272W', 15, null),
  ('ENT-0013', 16, null),
  ('OL-OL17319838W', 17, null),
  ('OL-OL45038903W', 18, null),
  ('OL-OL2960639W', 19, null),
  ('OL-OL34584015W', 20, null),
  ('OL-OL2590859W', 21, null),
  ('OL-OL2772007W', 22, null),
  ('OL-OL24340124W', 23, null),
  ('OL-OL17573878W', 24, null),
  ('OL-OL5450225W', 25, null),
  ('OL-OL17778893W', 26, null),
  ('OL-OL2191767W', 27, null),
  ('OL-OL2983646W', 28, null),
  ('OL-OL2983647W', 29, null),
  ('OL-OL14951921W', 30, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'feminismo-e-mulheres') c;

-- Filosofia (75)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('filosofia', 'Filosofia', 'Dos diálogos de Platão ao existencialismo, com portas de entrada para quem está começando.', 'conhecimento', 219, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'filosofia');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL922430W', 0, 'Para começar'),
  ('OL-OL24248991W', 1, 'Para começar'),
  ('P107-P022', 2, 'Para começar'),
  ('P107-P015', 3, 'Para começar'),
  ('P107-P101', 4, 'Os clássicos'),
  ('OL-OL51815W', 5, 'Os clássicos'),
  ('OL-OL51805W', 6, 'Os clássicos'),
  ('P107-P100', 7, 'Os clássicos'),
  ('OL-OL24935931W', 8, 'Os clássicos'),
  ('OL-OL12651151W', 9, 'Os clássicos'),
  ('OL-OL1089297W', 10, 'Os clássicos'),
  ('OL-OL24528372W', 11, 'Os clássicos'),
  ('OL-OL38219431W', 12, 'Os clássicos'),
  ('OL-OL34781469W', 13, 'Os clássicos'),
  ('OL-C13201519', 14, 'Os clássicos'),
  ('OL-OL16697439W', 15, 'Os clássicos'),
  ('OL-OL8523702W', 16, 'Os clássicos'),
  ('OL-OL16233356W', 17, 'Os clássicos'),
  ('OL-OL1393130W', 18, 'Os clássicos'),
  ('OL-OL10726929W', 19, 'Os clássicos'),
  ('OL-OL51934W', 20, 'Os clássicos'),
  ('OL-OL34962581W', 21, 'Os clássicos'),
  ('OL-OL69399W', 22, 'Os clássicos'),
  ('OL-OL14905820W', 23, 'Os clássicos'),
  ('OL-OL1548597W', 24, 'Os clássicos'),
  ('OL-OL67545W', 25, 'Os clássicos'),
  ('OL-OL67087W', 26, 'Os clássicos'),
  ('OL-OL67541W', 27, 'Os clássicos'),
  ('OL-OL687223W', 28, 'Os clássicos'),
  ('OL-OL36051W', 29, 'Os clássicos'),
  ('OL-OL8974631W', 30, 'Os clássicos'),
  ('OL-OL15391945W', 31, 'Os clássicos'),
  ('OL-OL8468508W', 32, 'Os clássicos'),
  ('OL-OL21085044W', 33, 'Mais filosofia'),
  ('OL-OL5877772W', 34, 'Mais filosofia'),
  ('OL-OL15335450W', 35, 'Mais filosofia'),
  ('OL-OL1963435W', 36, 'Mais filosofia'),
  ('OL-OL260847W', 37, 'Mais filosofia'),
  ('OL-OL8690630W', 38, 'Mais filosofia'),
  ('OL-OL69453W', 39, 'Mais filosofia'),
  ('OL-OL99844W', 40, 'Mais filosofia'),
  ('OL-OL60359W', 41, 'Mais filosofia'),
  ('OL-OL266817W', 42, 'Mais filosofia'),
  ('OL-OL1183657W', 43, 'Mais filosofia'),
  ('OL-OL678544W', 44, 'Mais filosofia'),
  ('OL-OL1443037W', 45, 'Mais filosofia'),
  ('OL-OL1445824W', 46, 'Mais filosofia'),
  ('OL-OL303509W', 47, 'Mais filosofia'),
  ('OL-OL15179844W', 48, 'Mais filosofia'),
  ('OL-OL15692719W', 49, 'Mais filosofia'),
  ('OL-OL34074460W', 50, 'Mais filosofia'),
  ('OL-OL1410381W', 51, 'Mais filosofia'),
  ('OL-OL12337W', 52, 'Mais filosofia'),
  ('OL-OL1088563W', 53, 'Mais filosofia'),
  ('OL-OL77609W', 54, 'Mais filosofia'),
  ('OL-OL1141874W', 55, 'Mais filosofia'),
  ('OL-OL1230601W', 56, 'Mais filosofia'),
  ('OL-OL1161325W', 57, 'Mais filosofia'),
  ('OL-OL542175W', 58, 'Mais filosofia'),
  ('OL-OL1230600W', 59, 'Mais filosofia'),
  ('OL-OL930405W', 60, 'Mais filosofia'),
  ('OL-OL10460638W', 61, 'Mais filosofia'),
  ('OL-OL98205W', 62, 'Mais filosofia'),
  ('OL-OL528896W', 63, 'Mais filosofia'),
  ('OL-OL1386584W', 64, 'Mais filosofia'),
  ('OL-OL1883665W', 65, 'Mais filosofia'),
  ('OL-OL2007622W', 66, 'Mais filosofia'),
  ('OL-OL16811161W', 67, 'Mais filosofia'),
  ('OL-OL8063402W', 68, 'Mais filosofia'),
  ('P107-P029', 69, 'Mais filosofia'),
  ('OL-OL15445387W', 70, 'Mais filosofia'),
  ('OL-OL98152W', 71, 'Mais filosofia'),
  ('OL-OL566230W', 72, 'Mais filosofia'),
  ('OL-OL93925W', 73, 'Mais filosofia'),
  ('OL-OL55649W', 74, 'Mais filosofia')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'filosofia') c;

-- Mente e comportamento (59)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('mente-e-comportamento', 'Mente e comportamento', 'Hábitos, emoções, relações e saúde mental.', 'conhecimento', 220, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'mente-e-comportamento');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('P107-P037', 0, 'Entender a cabeça'),
  ('OL-OL24868953W', 1, 'Entender a cabeça'),
  ('OL-OL95157W', 2, 'Entender a cabeça'),
  ('P107-P086', 3, 'Entender a cabeça'),
  ('OL-OL5618547W', 4, 'Entender a cabeça'),
  ('OL-OL2680431W', 5, 'Entender a cabeça'),
  ('OL-OL19791590W', 6, 'Entender a cabeça'),
  ('OL-OL16654793W', 7, 'Entender a cabeça'),
  ('OL-OL15576176W', 8, 'Entender a cabeça'),
  ('OL-OL114248W', 9, 'Entender a cabeça'),
  ('OL-OL45922W', 10, 'Entender a cabeça'),
  ('OL-OL5995979W', 11, 'Entender a cabeça'),
  ('OL-OL26172270W', 12, 'Entender a cabeça'),
  ('OL-OL22484029W', 13, 'Entender a cabeça'),
  ('OL-OL5749847W', 14, 'Entender a cabeça'),
  ('OL-OL34074460W', 15, 'Entender a cabeça'),
  ('OL-OL21085044W', 16, 'Entender a cabeça'),
  ('OL-OL1184991W', 17, 'Entender a cabeça'),
  ('OL-OL1965507W', 18, 'Entender a cabeça'),
  ('OL-OL95107W', 19, 'Entender a cabeça'),
  ('OL-OL9302660W', 20, 'Entender a cabeça'),
  ('OL-OL20159801W', 21, 'Entender a cabeça'),
  ('OL-OL1725491W', 22, 'Entender a cabeça'),
  ('OL-OL17795707W', 23, 'Entender a cabeça'),
  ('P107-P002', 24, 'Hábitos e vida prática'),
  ('OL-OL16015154W', 25, 'Hábitos e vida prática'),
  ('OL-OL17590212W', 26, 'Hábitos e vida prática'),
  ('P107-P030', 27, 'Hábitos e vida prática'),
  ('OL-OL19671174W', 28, 'Hábitos e vida prática'),
  ('OL-OL19541830W', 29, 'Hábitos e vida prática'),
  ('OL-OL19629024W', 30, 'Hábitos e vida prática'),
  ('OL-OL17837119W', 31, 'Hábitos e vida prática'),
  ('OL-OL20033244W', 32, 'Hábitos e vida prática'),
  ('OL-OL19643667W', 33, 'Hábitos e vida prática'),
  ('OL-OL21237606W', 34, 'Hábitos e vida prática'),
  ('OL-OL17710052W', 35, 'Hábitos e vida prática'),
  ('OL-OL17080845W', 36, 'Hábitos e vida prática'),
  ('OL-OL26660798W', 37, 'Hábitos e vida prática'),
  ('OL-OL19764772W', 38, 'Hábitos e vida prática'),
  ('OL-OL26417584W', 39, 'Hábitos e vida prática'),
  ('OL-OL20033319W', 40, 'Hábitos e vida prática'),
  ('OL-OL487444W', 41, 'Hábitos e vida prática'),
  ('OL-OL55806W', 42, 'Hábitos e vida prática'),
  ('OL-OL2989452W', 43, 'Hábitos e vida prática'),
  ('OL-OL2715466W', 44, 'Hábitos e vida prática'),
  ('OL-OL796598W', 45, 'Hábitos e vida prática'),
  ('OL-OL28769140W', 46, 'Hábitos e vida prática'),
  ('OL-OL20246440W', 47, 'Hábitos e vida prática'),
  ('OL-OL16810383W', 48, 'Hábitos e vida prática'),
  ('OL-OL13805586W', 49, 'Hábitos e vida prática'),
  ('OL-OL5727686W', 50, 'Hábitos e vida prática'),
  ('OL-OL27203W', 51, 'Hábitos e vida prática'),
  ('OL-OL19714233W', 52, 'Hábitos e vida prática'),
  ('OL-OL64442W', 53, 'Hábitos e vida prática'),
  ('OL-OL15839737W', 54, 'Hábitos e vida prática'),
  ('OL-OL9123573W', 55, 'Hábitos e vida prática'),
  ('OL-OL15683431W', 56, 'Hábitos e vida prática'),
  ('OL-OL1066848W', 57, 'Hábitos e vida prática'),
  ('OL-OL2140076W', 58, 'Hábitos e vida prática')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'mente-e-comportamento') c;

-- Negócios e dinheiro (34)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('negocios-e-dinheiro', 'Negócios e dinheiro', 'Vendas, liderança, empresas e finanças para a vida real.', 'conhecimento', 221, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'negocios-e-dinheiro');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('P107-P004', 0, 'Dinheiro e investimentos'),
  ('OL-OL21640039W', 1, 'Dinheiro e investimentos'),
  ('P107-P025', 2, 'Dinheiro e investimentos'),
  ('P107-P088', 3, 'Dinheiro e investimentos'),
  ('OL-OL34962238W', 4, 'Dinheiro e investimentos'),
  ('OL-OL527464W', 5, 'Dinheiro e investimentos'),
  ('OL-OL16176999W', 6, 'Dinheiro e investimentos'),
  ('P107-P018', 7, 'Dinheiro e investimentos'),
  ('OL-OL1829824W', 8, 'Dinheiro e investimentos'),
  ('OL-OL1889473W', 9, 'Dinheiro e investimentos'),
  ('OL-OL19892676W', 10, 'Dinheiro e investimentos'),
  ('OL-OL624826W', 11, 'Dinheiro e investimentos'),
  ('OL-OL3816927W', 12, 'Dinheiro e investimentos'),
  ('P107-P020', 13, 'Empresas e liderança'),
  ('OL-OL17078706W', 14, 'Empresas e liderança'),
  ('OL-OL21674578W', 15, 'Empresas e liderança'),
  ('OL-OL20152976W', 16, 'Empresas e liderança'),
  ('OL-OL3423577W', 17, 'Empresas e liderança'),
  ('OL-OL11883048W', 18, 'Empresas e liderança'),
  ('OL-OL4371130W', 19, 'Empresas e liderança'),
  ('P107-P036', 20, 'Empresas e liderança'),
  ('OL-OL27273917W', 21, 'Empresas e liderança'),
  ('OL-OL244537W', 22, 'Empresas e liderança'),
  ('OL-OL37791428W', 23, 'Empresas e liderança'),
  ('OL-OL16085155W', 24, 'Empresas e liderança'),
  ('OL-OL9123573W', 25, 'Empresas e liderança'),
  ('P107-P010', 26, 'Influência e comunicação'),
  ('OL-OL1063254W', 27, 'Influência e comunicação'),
  ('OL-OL1968368W', 28, 'Influência e comunicação'),
  ('OL-OL19761410W', 29, 'Influência e comunicação'),
  ('OL-OL17312332W', 30, 'Influência e comunicação'),
  ('OL-OL15910345W', 31, 'Influência e comunicação'),
  ('P107-P038', 32, 'Influência e comunicação'),
  ('OL-OL2642712W', 33, 'Influência e comunicação')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'negocios-e-dinheiro') c;

-- Fé, mitos e espiritualidade (58)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('fe-e-espiritualidade', 'Fé, mitos e espiritualidade', 'Religiões, mitologias e tradições de vários povos, lado a lado.', 'conhecimento', 222, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'fe-e-espiritualidade');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL77559W', 0, 'Mitologia'),
  ('OL-OL5262120W', 1, 'Mitologia'),
  ('OL-OL17619634W', 2, 'Mitologia'),
  ('OL-OL1754334W', 3, 'Mitologia'),
  ('OL-OL7973699W', 4, 'Mitologia'),
  ('OL-OL20660615W', 5, 'Mitologia'),
  ('OL-OL24347091W', 6, 'Mitologia'),
  ('OL-OL1159648W', 7, 'Mitologia'),
  ('OL-OL1133520W', 8, 'Mitologia'),
  ('OL-OL602616W', 9, 'Mitologia'),
  ('OL-OL1148493W', 10, 'Mitologia'),
  ('OL-OL7982126W', 11, 'Mitologia'),
  ('OL-OL8303207W', 12, 'Mitologia'),
  ('OL-OL751417W', 13, 'Mitologia'),
  ('OL-OL19749360W', 14, 'Mitologia'),
  ('OL-OL71056W', 15, 'Cristianismo'),
  ('OL-OL71126W', 16, 'Cristianismo'),
  ('OL-OL18315W', 17, 'Cristianismo'),
  ('OL-OL16808575W', 18, 'Cristianismo'),
  ('OL-OL12651151W', 19, 'Cristianismo'),
  ('OL-OL15484529W', 20, 'Cristianismo'),
  ('OL-OL68907W', 21, 'Cristianismo'),
  ('OL-OL813733W', 22, 'Cristianismo'),
  ('OL-OL1322922W', 23, 'Cristianismo'),
  ('OL-OL938509W', 24, 'Cristianismo'),
  ('OL-OL19479093W', 25, 'Cristianismo'),
  ('OL-OL1887655W', 26, 'Cristianismo'),
  ('OL-OL71159W', 27, 'Cristianismo'),
  ('OL-OL8468508W', 28, 'Cristianismo'),
  ('OL-OL2690657W', 29, 'Cristianismo'),
  ('OL-OL4238658W', 30, 'Outras tradições'),
  ('OL-OL528094W', 31, 'Outras tradições'),
  ('OL-OL528078W', 32, 'Outras tradições'),
  ('OL-OL32071836W', 33, 'Outras tradições'),
  ('OL-OL26442739W', 34, 'Outras tradições'),
  ('OL-OL1163807W', 35, 'Outras tradições'),
  ('OL-OL403974W', 36, 'Outras tradições'),
  ('OL-OL1101637W', 37, 'Outras tradições'),
  ('OL-OL748585W', 38, 'Outras tradições'),
  ('OL-OL275259W', 39, 'Outras tradições'),
  ('OL-OL450298W', 40, 'Outras tradições'),
  ('OL-OL8051539W', 41, 'Outras tradições'),
  ('OL-OL34781469W', 42, 'Outras tradições'),
  ('OL-OL27203W', 43, 'Outras tradições'),
  ('OL-OL5727686W', 44, 'Outras tradições'),
  ('OL-OL5877772W', 45, 'Outras tradições'),
  ('OL-OL602585W', 46, 'Outras tradições'),
  ('OL-OL260847W', 47, 'Outras tradições'),
  ('OL-OL10726929W', 48, 'Outras tradições'),
  ('OL-OL34828616W', 49, 'Outras tradições'),
  ('OL-OL1088563W', 50, 'Outras tradições'),
  ('OL-OL548626W', 51, 'Outras tradições'),
  ('OL-OL796575W', 52, 'Outras tradições'),
  ('OL-OL12337W', 53, 'Outras tradições'),
  ('OL-OL2533488W', 54, 'Outras tradições'),
  ('OL-OL1963435W', 55, 'Outras tradições'),
  ('OL-OL2215019W', 56, 'Outras tradições'),
  ('OL-OL17795707W', 57, 'Outras tradições')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'fe-e-espiritualidade') c;

-- Artes, escrita e literatura (27)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('artes-e-escrita', 'Artes, escrita e literatura', 'Para escrever melhor, olhar um quadro e entender como as histórias funcionam.', 'conhecimento', 223, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'artes-e-escrita');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL81601W', 0, 'Escrever e contar'),
  ('OL-OL273896W', 1, 'Escrever e contar'),
  ('OL-OL17366150W', 2, 'Escrever e contar'),
  ('OL-OL15845018W', 3, 'Escrever e contar'),
  ('OL-OL14853062W', 4, 'Escrever e contar'),
  ('OL-H-OL276032W', 5, 'Escrever e contar'),
  ('OL-OL20040586W', 6, 'Escrever e contar'),
  ('OL-OL16028853W', 7, 'Escrever e contar'),
  ('OL-OL1920219W', 8, 'Escrever e contar'),
  ('OL-OL1980231W', 9, 'Olhar'),
  ('OL-OL16769265W', 10, 'Olhar'),
  ('OL-OL17314118W', 11, 'Olhar'),
  ('OL-OL17361343W', 12, 'Olhar'),
  ('OL-OL16298233W', 13, 'Olhar'),
  ('OL-OL7095112W', 14, 'Olhar'),
  ('OL-OL90123W', 15, 'Estudar literatura'),
  ('OL-OL2139804W', 16, 'Estudar literatura'),
  ('OL-OL3874305W', 17, 'Estudar literatura'),
  ('OL-OL10301596W', 18, 'Estudar literatura'),
  ('OL-OL3205923W', 19, 'Estudar literatura'),
  ('OL-OL4543974W', 20, 'Estudar literatura'),
  ('OL-OL1757152W', 21, 'Estudar literatura'),
  ('OL-OL10933750W', 22, 'Estudar literatura'),
  ('OL-OL16185328W', 23, 'Estudar literatura'),
  ('OL-OL5767957W', 24, 'Estudar literatura'),
  ('OL-OL26452951W', 25, 'Estudar literatura'),
  ('OL-OL42549W', 26, 'Estudar literatura')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'artes-e-escrita') c;

-- Computação e programação (12)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('programacao', 'Computação e programação', 'Linguagens, sistemas e segurança, para quem está aprendendo ou já trabalha na área.', 'conhecimento', 224, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'programacao');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL4617640W', 0, null),
  ('OL-OL1643770W', 1, null),
  ('OL-OL7943177W', 2, null),
  ('OL-OL1753945W', 3, null),
  ('OL-OL20013553W', 4, null),
  ('OL-OL1970688W', 5, null),
  ('OL-OL1970690W', 6, null),
  ('OL-OL21381347W', 7, null),
  ('OL-OL17319280W', 8, null),
  ('OL-OL17074268W', 9, null),
  ('OL-OL3510570W', 10, null),
  ('OL-OL19663805W', 11, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'programacao') c;

-- Biografias e memórias (95)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('biografias-e-memorias', 'Biografias e memórias', 'Vidas contadas por quem viveu ou por quem investigou a fundo.', 'conhecimento', 225, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'biografias-e-memorias');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL266178W', 0, 'Vidas que inspiram'),
  ('OL-OL19669045W', 1, 'Vidas que inspiram'),
  ('OL-OL17930367W', 2, 'Vidas que inspiram'),
  ('OL-OL17824318W', 3, 'Vidas que inspiram'),
  ('OL-OL18139176W', 4, 'Vidas que inspiram'),
  ('OL-OL17356252W', 5, 'Vidas que inspiram'),
  ('OL-OL3246382W', 6, 'Vidas que inspiram'),
  ('OL-OL17802920W', 7, 'Vidas que inspiram'),
  ('OL-OL860066W', 8, 'Vidas que inspiram'),
  ('OL-OL32642395W', 9, 'Vidas que inspiram'),
  ('OL-OL24336246W', 10, 'Vidas que inspiram'),
  ('OL-OL1783377W', 11, 'Vidas que inspiram'),
  ('OL-OL16085155W', 12, 'Vidas que inspiram'),
  ('OL-OL15474046W', 13, 'Vidas que inspiram'),
  ('OL-OL25988701W', 14, 'Vidas que inspiram'),
  ('OL-OL24288714W', 15, 'Vidas que inspiram'),
  ('OL-OL26663382W', 16, 'Vidas que inspiram'),
  ('OL-OL46760W', 17, 'Vidas que inspiram'),
  ('OL-OL80019W', 18, 'Vidas que inspiram'),
  ('OL-OL19710012W', 19, 'Vidas que inspiram'),
  ('OL-OL892102W', 20, 'Crimes reais'),
  ('OL-OL24560662W', 21, 'Crimes reais'),
  ('OL-OL77015W', 22, 'Crimes reais'),
  ('OL-OL6054396W', 23, 'Crimes reais'),
  ('OL-OL1992198W', 24, 'Crimes reais'),
  ('OL-OL2625484W', 25, 'Crimes reais'),
  ('OL-OL19853191W', 26, 'Crimes reais'),
  ('OL-OL4979625W', 27, 'Crimes reais'),
  ('OL-OL2588975W', 28, 'Crimes reais'),
  ('OL-OL15378577W', 29, 'Crimes reais'),
  ('OL-OL16802212W', 30, 'Crimes reais'),
  ('OL-OL1974546W', 31, 'Viagens'),
  ('OL-OL3583229W', 32, 'Viagens'),
  ('OL-OL81288W', 33, 'Viagens'),
  ('OL-OL3348011W', 34, 'Viagens'),
  ('OL-OL278023W', 35, 'Viagens'),
  ('OL-OL86701W', 36, 'Viagens'),
  ('OL-OL1168030W', 37, 'Viagens'),
  ('OL-OL796533W', 38, 'Viagens'),
  ('OL-OL37643W', 39, 'Viagens'),
  ('OL-OL34953717W', 40, 'Viagens'),
  ('OL-OL660397W', 41, 'Viagens'),
  ('OL-OL26492W', 42, 'Mais vidas'),
  ('OL-OL28623W', 43, 'Mais vidas'),
  ('OL-OL630874W', 44, 'Mais vidas'),
  ('OL-OL2983647W', 45, 'Mais vidas'),
  ('OL-OL528094W', 46, 'Mais vidas'),
  ('OL-OL627083W', 47, 'Mais vidas'),
  ('OL-OL498788W', 48, 'Mais vidas'),
  ('OL-OL498787W', 49, 'Mais vidas'),
  ('OL-OL71159W', 50, 'Mais vidas'),
  ('OL-OL1810404W', 51, 'Mais vidas'),
  ('OL-OL80021W', 52, 'Mais vidas'),
  ('OL-OL1925474W', 53, 'Mais vidas'),
  ('OL-OL979578W', 54, 'Mais vidas'),
  ('OL-OL8368141W', 55, 'Mais vidas'),
  ('OL-OL2191767W', 56, 'Mais vidas'),
  ('OL-OL1002169W', 57, 'Mais vidas'),
  ('OL-OL514629W', 58, 'Mais vidas'),
  ('OL-OL15949216W', 59, 'Mais vidas'),
  ('OL-OL4975846W', 60, 'Mais vidas'),
  ('OL-OL15845961W', 61, 'Mais vidas'),
  ('OL-OL15841513W', 62, 'Mais vidas'),
  ('OL-OL1905373W', 63, 'Mais vidas'),
  ('OL-OL3510672W', 64, 'Mais vidas'),
  ('OL-OL2178242W', 65, 'Mais vidas'),
  ('OL-OL1945953W', 66, 'Mais vidas'),
  ('OL-OL1872814W', 67, 'Mais vidas'),
  ('OL-OL121492W', 68, 'Mais vidas'),
  ('OL-OL796581W', 69, 'Mais vidas'),
  ('OL-OL81601W', 70, 'Mais vidas'),
  ('OL-OL5962663W', 71, 'Mais vidas'),
  ('OL-OL24217656W', 72, 'Mais vidas'),
  ('OL-OL8122695W', 73, 'Mais vidas'),
  ('OL-OL41815W', 74, 'Mais vidas'),
  ('OL-OL102389W', 75, 'Mais vidas'),
  ('OL-OL1905298W', 76, 'Mais vidas'),
  ('OL-OL2693772W', 77, 'Mais vidas'),
  ('OL-OL3763273W', 78, 'Mais vidas'),
  ('OL-OL15831918W', 79, 'Mais vidas'),
  ('OL-OL11883048W', 80, 'Mais vidas'),
  ('OL-OL14951921W', 81, 'Mais vidas'),
  ('OL-OL15636059W', 82, 'Mais vidas'),
  ('OL-OL13805586W', 83, 'Mais vidas'),
  ('OL-OL15484529W', 84, 'Mais vidas'),
  ('OL-OL16488820W', 85, 'Mais vidas'),
  ('OL-OL17363624W', 86, 'Mais vidas'),
  ('OL-OL17196751W', 87, 'Mais vidas'),
  ('OL-OL17630208W', 88, 'Mais vidas'),
  ('OL-OL20666448W', 89, 'Mais vidas'),
  ('OL-OL20080323W', 90, 'Mais vidas'),
  ('OL-OL19791590W', 91, 'Mais vidas'),
  ('OL-OL20084541W', 92, 'Mais vidas'),
  ('OL-OL26911224W', 93, 'Mais vidas'),
  ('OL-OL778949W', 94, 'Mais vidas')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'biografias-e-memorias') c;

-- Histórias LGBTQIA+ (46)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('lgbt', 'Histórias LGBTQIA+', 'Descoberta, amor e família em livros, HQs e mangás.', 'temas', 226, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'lgbt');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL17357353W', 0, 'Livros'),
  ('OL-OL16596099W', 1, 'Livros'),
  ('OL-OL16509148W', 2, 'Livros'),
  ('OL-OL18203673W', 3, 'Livros'),
  ('OL-OL19713513W', 4, 'Livros'),
  ('OL-OL21703286W', 5, 'Livros'),
  ('OL-OL20840329W', 6, 'Livros'),
  ('OL-OL20090688W', 7, 'Livros'),
  ('OL-OL8034526W', 8, 'Livros'),
  ('OL-OL15920488W', 9, 'Livros'),
  ('OL-OL20649783W', 10, 'Livros'),
  ('OL-OL17093099W', 11, 'Livros'),
  ('OL-OL16141836W', 12, 'Livros'),
  ('OL-OL39360W', 13, 'Livros'),
  ('DP-0059', 14, 'Livros'),
  ('OL-OL16488820W', 15, 'Livros'),
  ('OL-OL16298233W', 16, 'Livros'),
  ('OL-OL5767957W', 17, 'Livros'),
  ('OL-OL228702W', 18, 'Livros'),
  ('OL-OL39349W', 19, 'Livros'),
  ('OL-OL88877W', 20, 'Livros'),
  ('OL-OL1993508W', 21, 'Livros'),
  ('OL-OL106828W', 22, 'Livros'),
  ('OL-OL17323554W', 23, 'Livros'),
  ('OL-OL20470196W', 24, 'Livros'),
  ('OL-OL27816355W', 25, 'Livros'),
  ('OL-OL630874W', 26, 'Livros'),
  ('OL-OL1992161W', 27, 'Livros'),
  ('OL-OL15841513W', 28, 'Livros'),
  ('OL-OL21915364W', 29, 'Livros'),
  ('OL-H-OL20354498W', 30, 'HQs'),
  ('OL-H-OL1835957W', 31, 'HQs'),
  ('OL-H-C12293430', 32, 'HQs'),
  ('OL-OL20155012W', 33, 'HQs'),
  ('OL-H-C8765380', 34, 'HQs'),
  ('OL-H-C9254455', 35, 'HQs'),
  ('OL-H-OL17274040W', 36, 'HQs'),
  ('OL-H-C12354379', 37, 'HQs'),
  ('OL-OL21337755W', 38, 'HQs'),
  ('OL-H-C10533287', 39, 'HQs'),
  ('OL-M-C10078866', 40, 'Mangás'),
  ('OL-M-C8666402', 41, 'Mangás'),
  ('OL-M-C9330855', 42, 'Mangás'),
  ('OL-M-C11730757', 43, 'Mangás'),
  ('OL-M-C10894504', 44, 'Mangás'),
  ('OL-M-OL34753253W', 45, 'Mangás')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'lgbt') c;

-- Vencedores do Nobel (97)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('premio-nobel', 'Vencedores do Nobel', 'Livros de quem ganhou o Nobel de Literatura, de Pearl S. Buck a László Krasznahorkai.', 'temas', 227, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'premio-nobel');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL274505W', 0, null),
  ('OL-OL27420W', 1, null),
  ('OL-OL17334243W', 2, null),
  ('OL-OL1230613W', 3, null),
  ('OL-OL63073W', 4, null),
  ('OL-OL50565W', 5, null),
  ('OL-OL20883297W', 6, null),
  ('OL-OL14875886W', 7, null),
  ('OL-OL102389W', 8, null),
  ('OL-OL102400W', 9, null),
  ('OL-OL17351965W', 10, null),
  ('OL-OL21678662W', 11, null),
  ('OL-OL3428975W', 12, null),
  ('OL-OL17764836W', 13, null),
  ('OL-OL20034706W', 14, null),
  ('OL-OL1019598W', 15, null),
  ('OL-OL16064734W', 16, null),
  ('OL-OL857600W', 17, null),
  ('OL-OL857552W', 18, null),
  ('OL-OL274518W', 19, null),
  ('OL-OL27414W', 20, null),
  ('OL-OL455327W', 21, null),
  ('OL-OL23204W', 22, null),
  ('OL-OL82928W', 23, null),
  ('OL-OL62979W', 24, null),
  ('OL-OL15164672W', 25, null),
  ('OL-OL15394878W', 26, null),
  ('OL-OL873092W', 27, null),
  ('OL-OL1140109W', 28, null),
  ('OL-OL979578W', 29, null),
  ('OL-OL1230601W', 30, null),
  ('OL-OL1161325W', 31, null),
  ('OL-OL46797772W', 32, null),
  ('OL-OL46722086W', 33, null),
  ('OL-OL30457295W', 34, null),
  ('OL-OL21009648W', 35, null),
  ('OL-OL872932W', 36, null),
  ('OL-OL63072W', 37, null),
  ('OL-OL63009W', 38, null),
  ('OL-OL23205W', 39, null),
  ('OL-OL23166W', 40, null),
  ('OL-OL82870W', 41, null),
  ('OL-OL50548W', 42, null),
  ('OL-OL2625171W', 43, null),
  ('OL-OL59038W', 44, null),
  ('OL-OL59048W', 45, null),
  ('OL-OL17333499W', 46, null),
  ('OL-OL63069W', 47, null),
  ('OL-OL23200W', 48, null),
  ('OL-OL23196W', 49, null),
  ('OL-OL631009W', 50, null),
  ('OL-OL258301W', 51, null),
  ('OL-OL14867081W', 52, null),
  ('OL-OL14866824W', 53, null),
  ('OL-OL14867072W', 54, null),
  ('OL-OL24305476W', 55, null),
  ('OL-OL573193W', 56, null),
  ('OL-OL500451W', 57, null),
  ('OL-OL82929W', 58, null),
  ('OL-OL873100W', 59, null),
  ('OL-OL14867080W', 60, null),
  ('OL-OL51148W', 61, null),
  ('OL-OL23201W', 62, null),
  ('OL-OL23199W', 63, null),
  ('OL-OL1230575W', 64, null),
  ('OL-OL1230600W', 65, null),
  ('OL-OL35093658W', 66, null),
  ('OL-OL979517W', 67, null),
  ('OL-OL10340970W', 68, null),
  ('OL-OL631007W', 69, null),
  ('OL-OL1142217W', 70, null),
  ('OL-OL573191W', 71, null),
  ('OL-OL8026147W', 72, null),
  ('OL-OL989065W', 73, null),
  ('OL-OL23190W', 74, null),
  ('OL-OL8996285W', 75, null),
  ('OL-OL260530W', 76, null),
  ('OL-OL50563W', 77, null),
  ('OL-OL44259373W', 78, null),
  ('OL-OL14867039W', 79, null),
  ('OL-OL630975W', 80, null),
  ('OL-OL9255537W', 81, null),
  ('OL-OL979573W', 82, null),
  ('OL-OL134333W', 83, null),
  ('OL-OL14866651W', 84, null),
  ('OL-OL62974W', 85, null),
  ('OL-OL51147W', 86, null),
  ('OL-OL51144W', 87, null),
  ('OL-OL1140133W', 88, null),
  ('OL-OL1438050W', 89, null),
  ('OL-OL23198W', 90, null),
  ('OL-OL31248W', 91, null),
  ('OL-OL630874W', 92, null),
  ('OL-OL15843891W', 93, null),
  ('OL-OL10471901W', 94, null),
  ('OL-OL16805771W', 95, null),
  ('OL-OL500450W', 96, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'premio-nobel') c;

-- Virou filme ou série (169)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('virou-filme-ou-serie', 'Virou filme ou série', 'Leia antes de assistir, ou depois, para brigar com a adaptação.', 'temas', 228, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'virou-filme-ou-serie');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL76837W', 0, 'Livros'),
  ('OL-OL5735363W', 1, 'Livros'),
  ('OL-OL16444438W', 2, 'Livros'),
  ('OL-OL5720023W', 3, 'Livros'),
  ('OL-OL82563W', 4, 'Livros'),
  ('OL-OL27482W', 5, 'Livros'),
  ('OL-OL893414W', 6, 'Livros'),
  ('OL-OL81633W', 7, 'Livros'),
  ('OL-OL46881W', 8, 'Livros'),
  ('OL-OL17091839W', 9, 'Livros'),
  ('OL-OL17857318W', 10, 'Livros'),
  ('OL-OL16142094W', 11, 'Livros'),
  ('OL-OL5781992W', 12, 'Livros'),
  ('OL-OL5819456W', 13, 'Livros'),
  ('OL-OL32642395W', 14, 'Livros'),
  ('OL-OL1974546W', 15, 'Livros'),
  ('OL-OL41815W', 16, 'Livros'),
  ('OL-OL54797W', 17, 'Livros'),
  ('OL-OL675783W', 18, 'Livros'),
  ('OL-OL17203233W', 19, 'Livros'),
  ('OL-OL5784622W', 20, 'Livros'),
  ('OL-OL17200W', 21, 'Livros'),
  ('OL-OL8996439W', 22, 'Livros'),
  ('OL-OL1855944W', 23, 'Livros'),
  ('OL-OL1248157W', 24, 'Livros'),
  ('OL-OL16239762W', 25, 'Livros'),
  ('OL-OL17112428W', 26, 'Livros'),
  ('OL-OL23481W', 27, 'Livros'),
  ('OL-OL77826W', 28, 'Livros'),
  ('OL-OL16806877W', 29, 'Livros'),
  ('OL-OL46515196W', 30, 'Livros'),
  ('OL-OL28353073W', 31, 'Livros'),
  ('OL-OL5727029W', 32, 'Livros'),
  ('OL-OL15424701W', 33, 'Livros'),
  ('OL-OL20150260W', 34, 'Livros'),
  ('OL-OL19922194W', 35, 'Livros'),
  ('OL-OL46915677W', 36, 'Livros'),
  ('OL-OL5840870W', 37, 'Livros'),
  ('OL-OL19661009W', 38, 'Livros'),
  ('OL-OL24895764W', 39, 'Livros'),
  ('OL-OL60149W', 40, 'Livros'),
  ('OL-OL486967W', 41, 'Livros'),
  ('OL-OL22485031W', 42, 'Livros'),
  ('OL-OL45846W', 43, 'Livros'),
  ('OL-OL1011741W', 44, 'Livros'),
  ('OL-OL4250550W', 45, 'Livros'),
  ('OL-OL17762217W', 46, 'Livros'),
  ('OL-OL34947113W', 47, 'Livros'),
  ('OL-OL17202418W', 48, 'Livros'),
  ('OL-OL875437W', 49, 'Livros'),
  ('OL-OL9264548W', 50, 'Livros'),
  ('OL-OL20228219W', 51, 'Livros'),
  ('OL-OL5969057W', 52, 'Livros'),
  ('OL-OL4720160W', 53, 'Livros'),
  ('OL-OL2934591W', 54, 'Livros'),
  ('OL-OL11999891W', 55, 'Livros'),
  ('OL-OL5826881W', 56, 'Livros'),
  ('OL-OL3968346W', 57, 'Livros'),
  ('OL-OL16809803W', 58, 'Livros'),
  ('OL-OL86543W', 59, 'Livros'),
  ('OL-OL2718328W', 60, 'Livros'),
  ('OL-OL98491W', 61, 'Livros'),
  ('OL-OL1992198W', 62, 'Livros'),
  ('OL-OL30294W', 63, 'Livros'),
  ('OL-OL1815447W', 64, 'Livros'),
  ('OL-OL52114W', 65, 'Livros'),
  ('OL-OL1001981W', 66, 'Livros'),
  ('OL-OL59447W', 67, 'Livros'),
  ('OL-OL10619574W', 68, 'Livros'),
  ('OL-OL15723131W', 69, 'Livros'),
  ('OL-OL15137662W', 70, 'Livros'),
  ('OL-OL15834448W', 71, 'Livros'),
  ('OL-OL15280980W', 72, 'Livros'),
  ('OL-OL2664705W', 73, 'Livros'),
  ('OL-OL963870W', 74, 'Livros'),
  ('OL-OL50231W', 75, 'Livros'),
  ('OL-OL3743769W', 76, 'Livros'),
  ('OL-OL15723135W', 77, 'Livros'),
  ('OL-OL20743965W', 78, 'Livros'),
  ('OL-OL16341254W', 79, 'Livros'),
  ('OL-OL5813796W', 80, 'Livros'),
  ('OL-OL501911W', 81, 'Livros'),
  ('OL-OL19853191W', 82, 'Livros'),
  ('OL-OL32608624W', 83, 'Livros'),
  ('OL-OL2466636W', 84, 'Livros'),
  ('OL-OL17797130W', 85, 'Livros'),
  ('OL-OL17598637W', 86, 'Livros'),
  ('OL-OL17821431W', 87, 'Livros'),
  ('OL-OL931863W', 88, 'Livros'),
  ('OL-OL115071W', 89, 'Livros'),
  ('OL-OL16114008W', 90, 'Livros'),
  ('OL-OL14950852W', 91, 'Livros'),
  ('OL-OL492872W', 92, 'Livros'),
  ('OL-OL17348294W', 93, 'Livros'),
  ('OL-OL2636648W', 94, 'Livros'),
  ('OL-OL85748W', 95, 'Livros'),
  ('OL-OL449013W', 96, 'Livros'),
  ('OL-OL448924W', 97, 'Livros'),
  ('OL-OL6437366W', 98, 'Livros'),
  ('OL-OL20261658W', 99, 'Livros'),
  ('OL-OL51144W', 100, 'Livros'),
  ('OL-OL84918W', 101, 'Livros'),
  ('OL-OL1963316W', 102, 'Livros'),
  ('OL-OL181821W', 103, 'Livros'),
  ('OL-OL30287W', 104, 'Livros'),
  ('OL-OL468454W', 105, 'Livros'),
  ('OL-OL4979625W', 106, 'Livros'),
  ('OL-OL14372W', 107, 'Livros'),
  ('OL-OL29699W', 108, 'Livros'),
  ('OL-OL7947611W', 109, 'Livros'),
  ('OL-OL8453885W', 110, 'Livros'),
  ('OL-OL59933W', 111, 'Livros'),
  ('OL-OL59432W', 112, 'Livros'),
  ('OL-OL23272W', 113, 'Livros'),
  ('OL-OL1446723W', 114, 'Livros'),
  ('OL-OL19761911W', 115, 'Livros'),
  ('OL-OL29259530W', 116, 'Livros'),
  ('OL-OL20935205W', 117, 'Livros'),
  ('OL-OL15841513W', 118, 'Livros'),
  ('OL-OL8257433W', 119, 'Livros'),
  ('OL-OL3219073W', 120, 'Livros'),
  ('OL-OL483502W', 121, 'Livros'),
  ('OL-OL21180743W', 122, 'Livros'),
  ('OL-OL88002W', 123, 'Livros'),
  ('OL-OL15378577W', 124, 'Livros'),
  ('OL-OL111686W', 125, 'Livros'),
  ('OL-OL34789192W', 126, 'Livros'),
  ('OL-OL18821822W', 127, 'Livros'),
  ('OL-H-OL20354498W', 128, 'HQs'),
  ('OL-H-OL5735175W', 129, 'HQs'),
  ('OL-H-OL5859250W', 130, 'HQs'),
  ('OL-H-OL31241309W', 131, 'HQs'),
  ('OL-H-OL2897798W', 132, 'HQs'),
  ('OL-H-OL2897797W', 133, 'HQs'),
  ('OL-H-OL5749615W', 134, 'HQs'),
  ('OL-H-C11277469', 135, 'HQs'),
  ('OL-H-OL20982033W', 136, 'HQs'),
  ('OL-H-OL20026390W', 137, 'HQs'),
  ('OL-H-OL17274040W', 138, 'HQs'),
  ('OL-H-C7436711', 139, 'HQs'),
  ('OL-M-C1020563', 140, 'Mangás'),
  ('OL-M-OL8756309W', 141, 'Mangás'),
  ('OL-M-OL8860064W', 142, 'Mangás'),
  ('OL-M-OL8463012W', 143, 'Mangás'),
  ('OL-M-C738313', 144, 'Mangás'),
  ('OL-M-OL8215114W', 145, 'Mangás'),
  ('OL-M-OL8756154W', 146, 'Mangás'),
  ('OL-M-OL34753253W', 147, 'Mangás'),
  ('OL-M-OL37874137W', 148, 'Mangás'),
  ('OL-M-OL9213483W', 149, 'Mangás'),
  ('OL-M-OL24564982W', 150, 'Mangás'),
  ('OL-M-OL19664882W', 151, 'Mangás'),
  ('OL-M-OL24355041W', 152, 'Mangás'),
  ('OL-OL1157252W', 153, 'Mangás'),
  ('OL-OL5846465W', 154, 'Mangás'),
  ('OL-OL76984W', 155, 'Mangás'),
  ('OL-OL2446116W', 156, 'Mangás'),
  ('OL-OL1209288W', 157, 'Mangás'),
  ('OL-OL258301W', 158, 'Mangás'),
  ('OL-OL2827199W', 159, 'Mangás'),
  ('OL-OL85753W', 160, 'Mangás'),
  ('OL-OL25649164W', 161, 'Mangás'),
  ('OL-OL36633W', 162, 'Mangás'),
  ('OL-OL14871157W', 163, 'Mangás'),
  ('OL-OL2944469W', 164, 'Mangás'),
  ('OL-OL3261155W', 165, 'Mangás'),
  ('OL-OL554620W', 166, 'Mangás'),
  ('OL-OL6027236W', 167, 'Mangás'),
  ('OL-OL15104144W', 168, 'Mangás')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'virou-filme-ou-serie') c;

-- Literatura russa (39)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('literatura-russa', 'Literatura russa', 'Dostoiévski, Tolstói e os russos que vieram depois: culpa, fé, guerra e muito humor escondido.', 'generos', 229, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'literatura-russa');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL44630947W', 0, 'Século 19'),
  ('OL-OL47267320W', 1, 'Século 19'),
  ('OL-C10445973', 2, 'Século 19'),
  ('OL-OL26415779W', 3, 'Século 19'),
  ('OL-OL45224198W', 4, 'Século 19'),
  ('OL-OL267171W', 5, 'Século 19'),
  ('OL-OL16444720W', 6, 'Século 19'),
  ('OL-OL15724251W', 7, 'Século 19'),
  ('OL-OL166951W', 8, 'Século 19'),
  ('OL-OL11465755W', 9, 'Século 19'),
  ('OL-OL166968W', 10, 'Século 19'),
  ('OL-OL166970W', 11, 'Século 19'),
  ('OL-OL166919W', 12, 'Século 19'),
  ('OL-OL166884W', 13, 'Século 19'),
  ('OL-OL166971W', 14, 'Século 19'),
  ('OL-OL10419085W', 15, 'Século 19'),
  ('OL-OL166885W', 16, 'Século 19'),
  ('OL-OL166882W', 17, 'Século 19'),
  ('OL-OL166961W', 18, 'Século 19'),
  ('OL-OL457419W', 19, 'Século 19'),
  ('OL-OL15698346W', 20, 'Século 19'),
  ('OL-OL267096W', 21, 'Século 19'),
  ('OL-OL457787W', 22, 'Século 19'),
  ('OL-OL267174W', 23, 'Século 19'),
  ('OL-OL457431W', 24, 'Século 19'),
  ('OL-OL699228W', 25, 'Século 19'),
  ('OL-OL43298W', 26, 'Século 19'),
  ('OL-OL1249891W', 27, 'Século 19'),
  ('OL-OL43364W', 28, 'Século 19'),
  ('OL-OL46720152W', 29, 'Século 20'),
  ('OL-OL29243926W', 30, 'Século 20'),
  ('OL-OL7967812W', 31, 'Século 20'),
  ('OL-OL8791626W', 32, 'Século 20'),
  ('OL-OL623236W', 33, 'Século 20'),
  ('OL-OL258301W', 34, 'Século 20'),
  ('OL-OL38690664W', 35, 'Século 20'),
  ('OL-OL24305476W', 36, 'Século 20'),
  ('OL-OL8551795W', 37, 'Século 20'),
  ('OL-OL626985W', 38, 'Século 20')
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'literatura-russa') c;

-- Haruki Murakami (6)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('haruki-murakami', 'Haruki Murakami', 'Gatos que falam, discos antigos e portas para outro mundo no meio de Tóquio.', 'autores', 230, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'haruki-murakami');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL21572510W', 0, null),
  ('OL-C4982600', 1, null),
  ('OL-OL2625415W', 2, null),
  ('OL-OL2625484W', 3, null),
  ('OL-OL46986232W', 4, null),
  ('OL-C7852099', 5, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'haruki-murakami') c;

-- William Shakespeare (6)
insert into public.colecoes (slug, titulo, descricao, categoria, ordem, publica) values ('shakespeare', 'William Shakespeare', 'Tragédias e comédias para começar pelo palco mais famoso do mundo.', 'autores', 231, true)
  on conflict (slug) do update set titulo = excluded.titulo, descricao = excluded.descricao, categoria = excluded.categoria, ordem = excluded.ordem;
delete from public.colecao_livros where colecao_id = (select id from public.colecoes where slug = 'shakespeare');
insert into public.colecao_livros (colecao_id, livro_id, posicao, secao)
select c.id, l.id, v.posicao, v.secao from (values
  ('OL-OL259010W', 0, null),
  ('OL-OL9170454W', 1, null),
  ('OL-OL362699W', 2, null),
  ('OL-OL258850W', 3, null),
  ('OL-OL258902W', 4, null),
  ('OL-OL258963W', 5, null)
) v(codigo, posicao, secao)
join public.livros l on l.codigo_acervo = v.codigo
cross join (select id from public.colecoes where slug = 'shakespeare') c;

commit;
