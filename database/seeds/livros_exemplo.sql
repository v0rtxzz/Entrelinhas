-- =====================================================================
-- ENTRELINHAS · DADOS DE EXEMPLO (opcional)
-- ---------------------------------------------------------------------
-- 12 livros para testar a vitrine e os filtros logo de cara.
-- Pode apagar depois pelo Painel da Biblioteca.
-- Sem capa_url: o site gera uma capa ilustrada automática.
-- =====================================================================

insert into public.livros
  (codigo_acervo, titulo, autor, descricao, sinopse, ano_publicacao, genero, tematica, classificacao_etaria, status_disponibilidade)
values
  ('ENT-0001', 'Dom Casmurro', 'Machado de Assis',
   'Clássico do realismo brasileiro narrado por Bentinho.',
   'Já mais velho, Bento Santiago revisita a própria juventude, o amor por Capitu e a amizade com Escobar, tentando provar uma desconfiança que nunca consegue confirmar.',
   1899, 'Romance', 'Cotidiano', '12', 'disponivel'),

  ('ENT-0002', 'O Cortiço', 'Aluísio Azevedo',
   'Retrato coletivo de um cortiço no Rio do século XIX.',
   'A ambição de João Romão e a vida agitada dos moradores de um cortiço mostram como o ambiente molda as pessoas, num dos marcos do naturalismo no Brasil.',
   1890, 'Romance', 'História', '14', 'emprestado'),

  ('ENT-0003', 'O Alienista', 'Machado de Assis',
   'Novela satírica sobre ciência, poder e loucura.',
   'O médico Simão Bacamarte funda um hospício em Itaguaí e começa a internar cada vez mais moradores, até que a cidade inteira passa a questionar quem é, afinal, o louco.',
   1882, 'Ficção', 'Saúde', '12', 'disponivel'),

  ('ENT-0004', 'Iracema', 'José de Alencar',
   'Romance indianista ambientado no Ceará colonial.',
   'O encontro entre a jovem tabajara Iracema e o português Martim é contado em prosa poética, como uma lenda sobre a origem do Ceará.',
   1865, 'Romance', 'História', '10', 'disponivel'),

  ('ENT-0005', 'A Máquina do Tempo', 'H. G. Wells',
   'Um dos fundadores da ficção científica moderna.',
   'Um inventor viaja milhares de anos no futuro e encontra uma humanidade dividida em dois povos muito diferentes, o que o faz repensar o progresso.',
   1895, 'Ficção Científica', 'Tecnologia', '12', 'disponivel'),

  ('ENT-0006', 'O Cão dos Baskervilles', 'Arthur Conan Doyle',
   'Sherlock Holmes investiga uma lenda assustadora.',
   'Uma família inglesa vive à sombra de uma maldição envolvendo um cão monstruoso. Holmes e Watson partem para os pântanos para separar o mito do crime.',
   1902, 'Suspense', 'Mistério', '12', 'consulta_local'),

  ('ENT-0007', 'Alice no País das Maravilhas', 'Lewis Carroll',
   'Fantasia cheia de jogos de lógica e personagens absurdos.',
   'Ao seguir um coelho apressado, Alice cai em um mundo onde tamanhos mudam, gatos sorriem e uma rainha manda cortar cabeças por qualquer motivo.',
   1865, 'Fantasia', 'Cotidiano', 'L', 'disponivel'),

  ('ENT-0008', 'Vinte Mil Léguas Submarinas', 'Júlio Verne',
   'Aventura a bordo do submarino Nautilus.',
   'O professor Aronnax é capturado pelo misterioso Capitão Nemo e percorre os oceanos do mundo, descobrindo maravilhas e segredos do fundo do mar.',
   1870, 'Ficção Científica', 'Meio Ambiente', '10', 'disponivel'),

  ('ENT-0009', 'Memórias Póstumas de Brás Cubas', 'Machado de Assis',
   'Um defunto-autor conta a própria vida com ironia.',
   'Depois de morto, Brás Cubas decide escrever suas memórias, comentando sem filtro as vaidades, amores e fracassos de uma vida inteira.',
   1881, 'Romance', 'Cotidiano', '14', 'emprestado'),

  ('ENT-0010', 'O Triste Fim de Policarpo Quaresma', 'Lima Barreto',
   'Um patriota sonhador contra a realidade do país.',
   'O major Quaresma dedica a vida a projetos para engrandecer o Brasil, mas cada tentativa esbarra na burocracia, na política e na indiferença.',
   1915, 'Romance', 'História', '14', 'disponivel'),

  ('ENT-0011', 'Fundamentos de Lógica de Programação', 'Equipe Entrelinhas',
   'Apostila introdutória para cursos técnicos.',
   'Algoritmos, variáveis, estruturas de decisão e repetição explicados passo a passo, com exercícios práticos para iniciantes em programação.',
   2023, 'Técnico', 'Tecnologia', 'L', 'consulta_local'),

  ('ENT-0012', 'A Volta ao Mundo em 80 Dias', 'Júlio Verne',
   'Uma aposta ousada e uma corrida contra o relógio.',
   'Phileas Fogg aposta que consegue dar a volta ao planeta em oitenta dias e parte com seu criado Passepartout numa viagem cheia de imprevistos.',
   1872, 'Aventura', 'Cotidiano', '10', 'disponivel')
on conflict (codigo_acervo) do nothing;


-- =====================================================================
-- LEITURAS, NOTAS E RESENHAS DE EXEMPLO (estilo Letterboxd)
-- ---------------------------------------------------------------------
-- Precisa da migration 07. Usa as 2 primeiras contas que já existem
-- (crie pelo menos uma conta no site antes). Se não houver nenhuma,
-- este bloco não faz nada. Pode rodar de novo: não duplica.
-- Notas de 1 a 10 (cada unidade = meia estrela: 9 = 4,5★).
-- =====================================================================
do $$
declare
  v_ana  uuid;
  v_beto uuid;
  v_dom  bigint := (select id from public.livros where codigo_acervo = 'ENT-0001');
  v_ali  bigint := (select id from public.livros where codigo_acervo = 'ENT-0003');
  v_maq  bigint := (select id from public.livros where codigo_acervo = 'ENT-0005');
  v_res  uuid;
begin
  select id into v_ana  from public.perfis order by created_at limit 1;
  select id into v_beto from public.perfis order by created_at offset 1 limit 1;
  if v_ana is null or v_dom is null then
    raise notice 'Sem contas ou livros de exemplo: nada a fazer.';
    return;
  end if;

  -- Já rodou antes? Então não repete.
  if exists (select 1 from public.leituras where usuario_id = v_ana and livro_id = v_dom) then
    raise notice 'Exemplos já existem.';
    return;
  end if;

  -- 1ª conta: Dom Casmurro 4,5★ ♥ com resenha COM SPOILER
  insert into public.avaliacoes (livro_id, usuario_id, nota) values (v_dom, v_ana, 9)
    on conflict (livro_id, usuario_id) do update set nota = excluded.nota;
  insert into public.curtidas_livro (livro_id, usuario_id) values (v_dom, v_ana) on conflict do nothing;
  insert into public.resenhas (livro_id, usuario_id, texto, contem_spoiler)
    values (v_dom, v_ana, 'O livro nunca responde se Capitu traiu Bentinho — e é justamente por isso que é genial. Quem conta a história é o próprio ciumento!', true)
    returning id into v_res;
  insert into public.leituras (livro_id, usuario_id, lido_em, releitura, nota, curtiu, resenha_id)
    values (v_dom, v_ana, current_date - 40, false, 9, true, v_res),
           (v_dom, v_ana, current_date - 3,  true,  9, true, null);

  -- 1ª conta: O Alienista 3,5★ sem resenha
  if v_ali is not null then
    insert into public.avaliacoes (livro_id, usuario_id, nota) values (v_ali, v_ana, 7)
      on conflict (livro_id, usuario_id) do update set nota = excluded.nota;
    insert into public.leituras (livro_id, usuario_id, lido_em, nota) values (v_ali, v_ana, current_date - 12, 7);
  end if;

  -- Top 4 da 1ª conta
  insert into public.perfil_favoritos (usuario_id, livro_id, posicao) values (v_ana, v_dom, 1)
    on conflict do nothing;

  -- 2ª conta (se existir): A Máquina do Tempo 4★ com resenha sem spoiler,
  -- e uma curtida na resenha da 1ª conta.
  if v_beto is not null and v_maq is not null then
    insert into public.avaliacoes (livro_id, usuario_id, nota) values (v_maq, v_beto, 8)
      on conflict (livro_id, usuario_id) do update set nota = excluded.nota;
    insert into public.resenhas (livro_id, usuario_id, texto)
      values (v_maq, v_beto, 'Curto, rápido e faz pensar sobre o futuro. Ótimo para começar na ficção científica.')
      returning id into v_res;
    insert into public.leituras (livro_id, usuario_id, lido_em, nota, resenha_id)
      values (v_maq, v_beto, current_date - 20, 8, v_res);
    insert into public.curtidas_resenha (resenha_id, usuario_id)
      select r.id, v_beto from public.resenhas r
       where r.livro_id = v_dom and r.usuario_id = v_ana
      on conflict do nothing;
  end if;
end;
$$;
