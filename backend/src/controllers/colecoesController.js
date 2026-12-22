// =====================================================================
// COLEÇÕES — RF42, RF43
// * Oficiais (dono_id nulo): ENEM, FUVEST, escolas literárias, trilhas
//   de estudo... mantidas pela equipe.
// * Minhas coleções: cada pessoa cria as suas, privadas ou públicas.
// A RLS decide o que cada um vê; aqui só organizamos a resposta e
// calculamos o progresso ("li 3 de 12") com a marcação "Li".
// =====================================================================
import crypto from 'node:crypto';
import { dadosInvalidos, naoEncontrado, verificar } from '../utils/ErroApi.js';
import { inteiroOuNulo, limparTexto } from '../utils/sanitizar.js';
import { FAIXA_ADULTA, podeMostrar, querAdulto } from '../utils/idade.js';
import { COLUNAS_CARD } from './livrosController.js';

const COLUNAS_COLECAO = 'id, slug, titulo, descricao, categoria, emoji, ordem, dono_id, publica, updated_at';

async function idsLidos(req) {
  if (!req.usuario) return new Set();
  const linhas = verificar(
    await req.db.from('leituras').select('livro_id').eq('usuario_id', req.usuario.id).limit(10000),
  );
  return new Set(linhas.map((l) => l.livro_id));
}

// O banco já manda pronto o total e as 4 primeiras capas de cada coleção.
// Buscar todos os livros aqui não serve: o Supabase corta a resposta em
// 1000 linhas e, com muitas coleções, os totais sairiam errados.
const RESUMO_COLECAO = `${COLUNAS_COLECAO}, contagem:colecao_livros ( count ), capas:colecao_livros ( posicao, livros ( id, titulo, autor, capa_url, genero, classificacao_etaria ) )`;
const CAPAS_NO_CARTAO = 4;

/** Quantas obras 18+ há em cada coleção, para o total bater com o que aparece. */
async function adultasPorColecao(req) {
  const totais = new Map();
  const BLOCO = 1000;
  for (let inicio = 0; ; inicio += BLOCO) {
    const bloco = verificar(
      await req.db
        .from('colecao_livros')
        .select('colecao_id, livro_id, livros!inner ( classificacao_etaria )')
        .eq('livros.classificacao_etaria', FAIXA_ADULTA)
        .order('colecao_id')
        .order('livro_id')
        .range(inicio, inicio + BLOCO - 1),
    );
    for (const i of bloco) totais.set(i.colecao_id, (totais.get(i.colecao_id) || 0) + 1);
    if (bloco.length < BLOCO) return totais;
  }
}

/** Quantos livros a pessoa já leu em cada coleção: Map(colecao_id -> total). */
async function lidosPorColecao(req) {
  const totais = new Map();
  if (!req.usuario) return totais;
  const BLOCO = 1000;
  for (let inicio = 0; ; inicio += BLOCO) {
    const bloco = verificar(
      await req.db
        .from('colecao_livros')
        .select('colecao_id, livro_id, livros!inner ( leituras!inner ( usuario_id ) )')
        .eq('livros.leituras.usuario_id', req.usuario.id)
        .order('colecao_id')
        .order('livro_id')
        .range(inicio, inicio + BLOCO - 1),
    );
    for (const i of bloco) totais.set(i.colecao_id, (totais.get(i.colecao_id) || 0) + 1);
    if (bloco.length < BLOCO) return totais;
  }
}

// ---------------------------------------------------------------------
// GET /api/colecoes        → { colecoes: [...] } oficiais + as minhas
//   ?categoria=vestibular   → só uma categoria
// ---------------------------------------------------------------------
export async function listar(req, res) {
  let consulta = req.db
    .from('colecoes')
    .select(RESUMO_COLECAO)
    .order('ordem')
    .order('titulo')
    .order('posicao', { referencedTable: 'capas' })
    .limit(CAPAS_NO_CARTAO * 4, { referencedTable: 'capas' }); // folga: as 18+ podem sair
  if (req.usuario) consulta = consulta.or(`dono_id.is.null,dono_id.eq.${req.usuario.id}`);
  else consulta = consulta.is('dono_id', null);
  const categoria = limparTexto(req.query.categoria, { maximo: 30 });
  if (categoria) consulta = consulta.eq('categoria', categoria);
  const adulto = querAdulto(req);
  const [resposta, lidos, adultas] = await Promise.all([
    consulta,
    lidosPorColecao(req),
    adulto ? new Map() : adultasPorColecao(req),
  ]);
  const total = (contagem, id) => Math.max(0, (contagem?.[0]?.count || 0) - (adultas.get(id) || 0));
  const colecoes = verificar(resposta).map(({ contagem, capas, ...c }) => ({
    ...c,
    minha: Boolean(req.usuario && c.dono_id === req.usuario.id),
    total: total(contagem, c.id),
    lidos: Math.min(lidos.get(c.id) || 0, total(contagem, c.id)),
    capas: (capas || [])
      .map((i) => i.livros)
      .filter((l) => l && podeMostrar(l, adulto))
      .slice(0, CAPAS_NO_CARTAO),
  }));
  // coleção oficial só com obras escondidas não aparece
  res.json({ colecoes: colecoes.filter((c) => c.total || !adultas.has(c.id) || c.minha) });
}

// ---------------------------------------------------------------------
// GET /api/colecoes/:slug  → { colecao, livros: [{...card, secao, lido}], proximo }
// ---------------------------------------------------------------------
export async function buscar(req, res) {
  const slug = limparTexto(req.params.slug, { maximo: 80 });
  const colecao = verificar(await req.db.from('colecoes').select(COLUNAS_COLECAO).eq('slug', slug).maybeSingle());
  if (!colecao) throw naoEncontrado('Coleção não encontrada.');

  const [itens, lidos] = await Promise.all([
    req.db
      .from('colecao_livros')
      .select(`livro_id, posicao, secao, livros ( ${COLUNAS_CARD} )`)
      .eq('colecao_id', colecao.id)
      .order('posicao')
      .limit(2000),
    idsLidos(req),
  ]);
  const livros = verificar(itens)
    .filter((i) => i.livros && podeMostrar(i.livros, querAdulto(req)))
    .map((i) => ({ ...i.livros, secao: i.secao, posicao: i.posicao, lido: lidos.has(i.livro_id) }));
  const proximo = req.usuario ? livros.find((l) => !l.lido) || null : null;

  let dono = null;
  if (colecao.dono_id) {
    const { data } = await req.db.rpc('perfis_publicos', { ids: [colecao.dono_id] });
    dono = data?.[0] || null;
  }

  res.json({
    colecao: { ...colecao, minha: Boolean(req.usuario && colecao.dono_id === req.usuario.id), dono },
    livros,
    lidos: livros.filter((l) => l.lido).length,
    proximo: proximo && { id: proximo.id, titulo: proximo.titulo, autor: proximo.autor },
  });
}

// ---------------------------------------------------------------------
// GET /api/livros/:id/colecoes → { colecoes: [{slug, titulo, emoji, categoria, contem}] }
// Oficiais e públicas que têm o livro + (se logado) todas as minhas,
// marcando em quais o livro já está (para o botão "Adicionar à coleção").
// ---------------------------------------------------------------------
export async function doLivro(req, res) {
  const livroId = inteiroOuNulo(req.params.id);
  if (!livroId) throw naoEncontrado('Livro não encontrado.');

  const com = verificar(
    await req.db
      .from('colecao_livros')
      .select('colecao_id, colecoes ( id, slug, titulo, emoji, categoria, dono_id, publica, ordem )')
      .eq('livro_id', livroId)
      .limit(500),
  ).filter((i) => i.colecoes);
  const ids = new Set(com.map((i) => i.colecao_id));

  const visiveis = com
    .map((i) => i.colecoes)
    .filter((c) => c.dono_id === null || (req.usuario && c.dono_id === req.usuario.id))
    .sort((a, b) => a.ordem - b.ordem)
    .map((c) => ({ ...c, contem: true, minha: Boolean(req.usuario && c.dono_id === req.usuario.id) }));

  let minhas = [];
  if (req.usuario) {
    minhas = verificar(
      await req.db
        .from('colecoes')
        .select('id, slug, titulo, emoji, categoria, publica')
        .eq('dono_id', req.usuario.id)
        .order('updated_at', { ascending: false })
        .limit(200),
    ).map((c) => ({ ...c, contem: ids.has(c.id), minha: true }));
  }
  res.json({ colecoes: visiveis.filter((c) => !c.minha), minhas });
}

// ---------------------------------------------------------------------
// MINHAS COLEÇÕES (RF43)
// POST   /api/colecoes                 { titulo, descricao?, publica? }
// PUT    /api/colecoes/:id             { titulo?, descricao?, publica? }
// DELETE /api/colecoes/:id
// POST   /api/colecoes/:id/livros      { livroId }
// DELETE /api/colecoes/:id/livros/:livroId
// ---------------------------------------------------------------------
function validarColecao(corpo = {}, { parcial = false } = {}) {
  const dados = {};
  if (!parcial || corpo.titulo !== undefined) {
    const titulo = limparTexto(corpo.titulo, { maximo: 120 });
    if (!titulo) throw dadosInvalidos({ titulo: 'Dê um nome para a coleção.' });
    dados.titulo = titulo;
  }
  if (!parcial || corpo.descricao !== undefined) {
    dados.descricao = limparTexto(corpo.descricao, { maximo: 1000, multilinha: true }) || null;
  }
  if (!parcial || corpo.publica !== undefined) dados.publica = corpo.publica === true;
  return dados;
}

function criarSlug(titulo) {
  const base = titulo
    .normalize('NFD')
    .replace(/[̀-ͯ]/g, '')
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '')
    .slice(0, 60)
    .replace(/-+$/, '');
  return `${base || 'colecao'}-${crypto.randomBytes(3).toString('hex')}`;
}

export async function criar(req, res) {
  const dados = validarColecao(req.body);
  const colecao = verificar(
    await req.db
      .from('colecoes')
      .insert({ ...dados, slug: criarSlug(dados.titulo), categoria: 'pessoal', dono_id: req.usuario.id })
      .select(COLUNAS_COLECAO)
      .single(),
  );
  const livroId = inteiroOuNulo(req.body?.livroId);
  if (livroId) {
    verificar(await req.db.from('colecao_livros').insert({ colecao_id: colecao.id, livro_id: livroId, posicao: 0 }));
  }
  res.status(201).json({ colecao: { ...colecao, minha: true }, mensagem: 'Coleção criada!' });
}

async function minhaColecao(req) {
  const id = inteiroOuNulo(req.params.id);
  if (!id) throw naoEncontrado('Coleção não encontrada.');
  const colecao = verificar(
    await req.db.from('colecoes').select(COLUNAS_COLECAO).eq('id', id).eq('dono_id', req.usuario.id).maybeSingle(),
  );
  if (!colecao) throw naoEncontrado('Coleção não encontrada.');
  return colecao;
}

export async function atualizar(req, res) {
  const colecao = await minhaColecao(req);
  const dados = validarColecao(req.body, { parcial: true });
  const nova = verificar(
    await req.db.from('colecoes').update(dados).eq('id', colecao.id).select(COLUNAS_COLECAO).single(),
  );
  res.json({ colecao: { ...nova, minha: true }, mensagem: 'Coleção atualizada.' });
}

export async function excluir(req, res) {
  const colecao = await minhaColecao(req);
  verificar(await req.db.from('colecoes').delete().eq('id', colecao.id));
  res.json({ mensagem: 'Coleção apagada.' });
}

export async function adicionarLivro(req, res) {
  const colecao = await minhaColecao(req);
  const livroId = inteiroOuNulo(req.body?.livroId);
  if (!livroId) throw dadosInvalidos({ livroId: 'Livro inválido.' });
  const livro = verificar(await req.db.from('livros').select('id').eq('id', livroId).maybeSingle());
  if (!livro) throw naoEncontrado('Livro não encontrado.');
  const ultimo = verificar(
    await req.db
      .from('colecao_livros')
      .select('posicao')
      .eq('colecao_id', colecao.id)
      .order('posicao', { ascending: false })
      .limit(1),
  );
  const { error } = await req.db
    .from('colecao_livros')
    .insert({ colecao_id: colecao.id, livro_id: livroId, posicao: (ultimo[0]?.posicao ?? -1) + 1 });
  if (error && error.code !== '23505') verificar({ error }); // 23505 = já estava na coleção
  await req.db.from('colecoes').update({ titulo: colecao.titulo }).eq('id', colecao.id); // mexe no updated_at
  res.status(201).json({ mensagem: `Adicionado a "${colecao.titulo}".` });
}

export async function removerLivro(req, res) {
  const colecao = await minhaColecao(req);
  const livroId = inteiroOuNulo(req.params.livroId);
  if (!livroId) throw naoEncontrado('Livro não encontrado.');
  verificar(await req.db.from('colecao_livros').delete().eq('colecao_id', colecao.id).eq('livro_id', livroId));
  res.json({ mensagem: `Removido de "${colecao.titulo}".` });
}
