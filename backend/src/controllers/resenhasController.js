// =====================================================================
// RESENHAS — RF25, RF26, RF27, RF28, RF34
// Cada resenha traz: autor (só nome e avatar), nota em estrelas,
// se o autor curtiu o livro, se foi releitura, aviso de spoiler,
// total de curtidas e se quem está vendo já curtiu (eu_curti).
// =====================================================================
import { supabasePublico } from '../config/supabase.js';
import { naoEncontrado, verificar } from '../utils/ErroApi.js';
import { inteiroOuNulo } from '../utils/sanitizar.js';
import { notaEmEstrelas, validarNota, validarResenha } from '../utils/validacoes.js';
import { garantirLivro, salvarNota } from './avaliacoesController.js';

const COLUNAS = 'id, livro_id, usuario_id, texto, contem_spoiler, total_curtidas, created_at, updated_at';

// Busca nome/avatar públicos dos autores (função SQL perfis_publicos)
export async function anexarAutores(resenhas) {
  const ids = [...new Set(resenhas.map((r) => r.usuario_id))];
  if (!ids.length) return resenhas;

  const perfis = verificar(await supabasePublico.rpc('perfis_publicos', { ids }));
  const porId = Object.fromEntries(
    perfis.map((p) => [p.id, { nome: p.nome, avatar_avela: p.avatar_avela, foto: p.foto, cargo: p.cargo }]),
  );

  return resenhas.map((r) => ({
    ...r,
    autor: porId[r.usuario_id] || { nome: 'Leitor(a)', avatar_avela: 'classico' },
  }));
}

/** Marca eu_curti em cada resenha para quem está logado. */
export async function anexarEuCurti(resenhas, usuario) {
  if (!usuario || !resenhas.length) return resenhas.map((r) => ({ ...r, eu_curti: false }));
  const curtidas = verificar(
    await supabasePublico
      .from('curtidas_resenha')
      .select('resenha_id')
      .eq('usuario_id', usuario.id)
      .in('resenha_id', resenhas.map((r) => r.id)),
  );
  const minhas = new Set(curtidas.map((c) => c.resenha_id));
  return resenhas.map((r) => ({ ...r, eu_curti: minhas.has(r.id) }));
}

/** Releitura (vem do diário) para cada resenha. */
async function anexarReleitura(resenhas) {
  if (!resenhas.length) return resenhas;
  const leituras = verificar(
    await supabasePublico
      .from('leituras')
      .select('resenha_id, releitura')
      .in('resenha_id', resenhas.map((r) => r.id)),
  );
  const releitura = new Set(leituras.filter((l) => l.releitura).map((l) => l.resenha_id));
  return resenhas.map((r) => ({ ...r, releitura: releitura.has(r.id) }));
}

// ---------------------------------------------------------------------
// GET /api/livros/:id/resenhas?ordem=recentes|notas|populares  (RF27)
// ---------------------------------------------------------------------
export async function listarDoLivro(req, res) {
  const livroId = inteiroOuNulo(req.params.id);
  if (!livroId) throw naoEncontrado('Livro não encontrado.');

  const [resenhasResp, notasResp, curtidasResp] = await Promise.all([
    supabasePublico
      .from('resenhas')
      .select(COLUNAS)
      .eq('livro_id', livroId)
      .order('created_at', { ascending: false })
      .limit(200),
    supabasePublico.from('avaliacoes').select('usuario_id, nota').eq('livro_id', livroId),
    supabasePublico.from('curtidas_livro').select('usuario_id').eq('livro_id', livroId),
  ]);

  const notaPorUsuario = Object.fromEntries(verificar(notasResp).map((a) => [a.usuario_id, a.nota]));
  const curtiram = new Set(verificar(curtidasResp).map((c) => c.usuario_id));

  let resenhas = verificar(resenhasResp).map((r) => ({
    ...r,
    nota: notaEmEstrelas(notaPorUsuario[r.usuario_id]),
    curtiu: curtiram.has(r.usuario_id),
  }));

  const recente = (a, b) => new Date(b.created_at) - new Date(a.created_at);
  if (req.query.ordem === 'notas') {
    resenhas.sort((a, b) => (b.nota ?? 0) - (a.nota ?? 0) || recente(a, b));
  } else if (req.query.ordem === 'populares') {
    resenhas.sort((a, b) => b.total_curtidas - a.total_curtidas || recente(a, b));
  }

  resenhas = await anexarReleitura(resenhas);
  resenhas = await anexarEuCurti(resenhas, req.usuario);
  resenhas = await anexarAutores(resenhas);
  res.json({ resenhas });
}

// ---------------------------------------------------------------------
// POST /api/livros/:id/resenhas   { texto, nota?: 0.5–5, contem_spoiler? }
// A nota é opcional; se vier, já registra/atualiza a avaliação junto.
// ---------------------------------------------------------------------
export async function criar(req, res) {
  const livroId = inteiroOuNulo(req.params.id);
  if (!livroId) throw naoEncontrado('Livro não encontrado.');
  await garantirLivro(livroId);

  const dados = validarResenha(req.body);
  const nota = req.body?.nota !== undefined && req.body?.nota !== null ? validarNota(req.body.nota) : null;

  if (nota) await salvarNota(req.db, livroId, req.usuario.id, nota);

  const resenha = verificar(
    await req.db
      .from('resenhas')
      .insert({ livro_id: livroId, usuario_id: req.usuario.id, ...dados })
      .select(COLUNAS)
      .single(),
  );

  res.status(201).json({
    resenha: {
      ...resenha,
      nota: notaEmEstrelas(nota),
      eu_curti: false,
      autor: { nome: req.usuario.nome, avatar_avela: req.usuario.avatar_avela, foto: req.usuario.foto },
    },
    mensagem: 'Resenha publicada! Obrigado por ajudar outros leitores.',
  });
}

// ---------------------------------------------------------------------
// PUT /api/resenhas/:id   { texto, contem_spoiler? }   (RF26 — só a própria)
// ---------------------------------------------------------------------
export async function editar(req, res) {
  const dados = validarResenha(req.body);

  const resenha = verificar(
    await req.db
      .from('resenhas')
      .update(dados)
      .eq('id', req.params.id)
      .eq('usuario_id', req.usuario.id)
      .select(COLUNAS)
      .maybeSingle(),
  );
  if (!resenha) throw naoEncontrado('Resenha não encontrada ou não é sua.');

  res.json({ resenha, mensagem: 'Resenha atualizada!' });
}

// ---------------------------------------------------------------------
// DELETE /api/resenhas/:id
// Usuário apaga a própria (RF26); equipe pode apagar qualquer uma (RF28).
// Quem decide é a RLS do banco.
// ---------------------------------------------------------------------
export async function excluir(req, res) {
  const apagadas = verificar(await req.db.from('resenhas').delete().eq('id', req.params.id).select('id'));
  if (!apagadas.length) throw naoEncontrado('Resenha não encontrada ou sem permissão para excluir.');

  res.json({ mensagem: 'Resenha excluída.' });
}

// ---------------------------------------------------------------------
// POST | DELETE /api/resenhas/:id/curtida   (RF34)
// O contador total_curtidas é mantido pelo gatilho do banco.
// ---------------------------------------------------------------------
async function totalCurtidas(id) {
  const resenha = verificar(
    await supabasePublico.from('resenhas').select('total_curtidas').eq('id', id).maybeSingle(),
  );
  if (!resenha) throw naoEncontrado('Resenha não encontrada.');
  return resenha.total_curtidas;
}

const UUID = /^[0-9a-f-]{36}$/i;

export async function curtir(req, res) {
  if (!UUID.test(req.params.id)) throw naoEncontrado('Resenha não encontrada.');
  await totalCurtidas(req.params.id);
  verificar(
    await req.db
      .from('curtidas_resenha')
      .upsert({ resenha_id: req.params.id, usuario_id: req.usuario.id }, { onConflict: 'resenha_id,usuario_id', ignoreDuplicates: true }),
  );
  res.json({ eu_curti: true, total_curtidas: await totalCurtidas(req.params.id) });
}

export async function descurtir(req, res) {
  if (!UUID.test(req.params.id)) throw naoEncontrado('Resenha não encontrada.');
  verificar(
    await req.db.from('curtidas_resenha').delete().eq('resenha_id', req.params.id).eq('usuario_id', req.usuario.id),
  );
  res.json({ eu_curti: false, total_curtidas: await totalCurtidas(req.params.id) });
}

// ---------------------------------------------------------------------
// GET /api/resenhas?pagina=1   — lista geral para MODERAÇÃO (equipe)
// ---------------------------------------------------------------------
export async function listarParaModeracao(req, res) {
  const pagina = inteiroOuNulo(req.query.pagina) || 1;
  const porPagina = 20;
  const inicio = (pagina - 1) * porPagina;

  const { data, count } = verificar(
    await req.db
      .from('resenhas')
      .select('id, livro_id, usuario_id, texto, contem_spoiler, total_curtidas, created_at, livros ( id, titulo )', {
        count: 'exact',
      })
      .order('created_at', { ascending: false })
      .range(inicio, inicio + porPagina - 1),
  );

  res.json({
    resenhas: await anexarAutores(data),
    total: count,
    pagina,
    totalPaginas: Math.max(1, Math.ceil(count / porPagina)),
  });
}
