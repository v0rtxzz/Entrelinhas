// =====================================================================
// AVALIAÇÕES — estrelas com meia estrela + coração (RF23, RF24, RF31, RF33)
// No banco a nota vai de 1 a 10; a API recebe e devolve de 0,5 a 5.
// A média do livro é recalculada pelo GATILHO do banco automaticamente.
// =====================================================================
import { supabasePublico } from '../config/supabase.js';
import { dadosInvalidos, naoEncontrado, verificar } from '../utils/ErroApi.js';
import { inteiroOuNulo } from '../utils/sanitizar.js';
import { notaEmEstrelas, validarNota } from '../utils/validacoes.js';

export async function garantirLivro(id) {
  const livro = verificar(await supabasePublico.from('livros').select('id').eq('id', id).maybeSingle());
  if (!livro) throw naoEncontrado('Livro não encontrado.');
}

async function mediaAtual(id) {
  return verificar(
    await supabasePublico.from('livros').select('media_estrelas, total_avaliacoes').eq('id', id).single(),
  );
}

/** Cria ou atualiza a nota (1 a 10) do usuário logado — um voto por livro. */
export async function salvarNota(db, livroId, usuarioId, nota) {
  verificar(
    await db
      .from('avaliacoes')
      .upsert({ livro_id: livroId, usuario_id: usuarioId, nota }, { onConflict: 'livro_id,usuario_id' }),
  );
}

/** Liga ou desliga o coração do livro. */
export async function salvarCurtida(db, livroId, usuarioId, curtiu) {
  if (curtiu) {
    verificar(
      await db
        .from('curtidas_livro')
        .upsert({ livro_id: livroId, usuario_id: usuarioId }, { onConflict: 'livro_id,usuario_id', ignoreDuplicates: true }),
    );
  } else {
    verificar(await db.from('curtidas_livro').delete().eq('livro_id', livroId).eq('usuario_id', usuarioId));
  }
}

async function estadoDoUsuario(db, livroId, usuarioId) {
  const [avaliacao, curtida] = await Promise.all([
    db.from('avaliacoes').select('nota').eq('livro_id', livroId).eq('usuario_id', usuarioId).maybeSingle(),
    db.from('curtidas_livro').select('livro_id').eq('livro_id', livroId).eq('usuario_id', usuarioId).maybeSingle(),
  ]);
  return { minhaNota: notaEmEstrelas(verificar(avaliacao)?.nota), curti: Boolean(verificar(curtida)) };
}

// ---------------------------------------------------------------------
// PUT /api/livros/:id/avaliacao   { "nota": 3.5, "curtiu": true }
// Os dois campos são opcionais (dá para só curtir, sem nota).
// ---------------------------------------------------------------------
export async function avaliar(req, res) {
  const livroId = inteiroOuNulo(req.params.id);
  if (!livroId) throw naoEncontrado('Livro não encontrado.');
  await garantirLivro(livroId);

  const { nota, curtiu } = req.body || {};
  if (nota === undefined && curtiu === undefined) {
    throw dadosInvalidos({ nota: 'Envie a nota e/ou o coração.' });
  }
  if (curtiu !== undefined && typeof curtiu !== 'boolean') {
    throw dadosInvalidos({ curtiu: 'Valor inválido.' });
  }

  if (nota !== undefined && nota !== null) {
    await salvarNota(req.db, livroId, req.usuario.id, validarNota(nota));
  }
  if (curtiu !== undefined) await salvarCurtida(req.db, livroId, req.usuario.id, curtiu);

  res.json({
    ...(await estadoDoUsuario(req.db, livroId, req.usuario.id)),
    ...(await mediaAtual(livroId)),
    mensagem: nota !== undefined && nota !== null ? 'Avaliação registrada!' : curtiu ? 'Você curtiu este livro ♥' : 'Curtida removida.',
  });
}

// DELETE /api/livros/:id/avaliacao — tira só a nota (o coração fica)
export async function removerAvaliacao(req, res) {
  const livroId = inteiroOuNulo(req.params.id);
  if (!livroId) throw naoEncontrado('Livro não encontrado.');

  verificar(await req.db.from('avaliacoes').delete().eq('livro_id', livroId).eq('usuario_id', req.usuario.id));

  res.json({
    ...(await estadoDoUsuario(req.db, livroId, req.usuario.id)),
    ...(await mediaAtual(livroId)),
    mensagem: 'Avaliação removida.',
  });
}

// ---------------------------------------------------------------------
// GET /api/livros/:id/estatisticas   (RF36)
// Média, total, histograma de 10 barras (0,5★ a 5★), quantas pessoas
// leram e quantas curtiram.
// ---------------------------------------------------------------------
export async function estatisticas(req, res) {
  const livroId = inteiroOuNulo(req.params.id);
  if (!livroId) throw naoEncontrado('Livro não encontrado.');

  const [livroResp, distResp, leitoresResp, curtidasResp] = await Promise.all([
    supabasePublico.from('livros').select('media_estrelas, total_avaliacoes').eq('id', livroId).maybeSingle(),
    supabasePublico.rpc('distribuicao_notas', { p_livro_id: livroId }),
    supabasePublico.from('leituras').select('usuario_id').eq('livro_id', livroId).limit(5000),
    supabasePublico.from('curtidas_livro').select('livro_id', { count: 'exact', head: true }).eq('livro_id', livroId),
  ]);

  const livro = verificar(livroResp);
  if (!livro) throw naoEncontrado('Livro não encontrado.');

  const histograma = verificar(distResp).map((d) => ({ estrelas: d.nota / 2, total: d.total }));
  const leitores = new Set(verificar(leitoresResp).map((l) => l.usuario_id)).size;
  verificar(curtidasResp);

  res.json({
    media: Number(livro.media_estrelas),
    total: livro.total_avaliacoes,
    histograma,
    leitores,
    curtidas: curtidasResp.count ?? 0,
  });
}
