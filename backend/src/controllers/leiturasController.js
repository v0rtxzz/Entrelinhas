// =====================================================================
// DIÁRIO DE LEITURA — cada leitura registrada (RF32, RF33)
// Cada registro é uma vez que a pessoa leu o livro. Ao registrar com
// nota, coração ou texto, a avaliação, a curtida e a resenha do livro
// são atualizadas juntas.
// =====================================================================
import { supabasePublico } from '../config/supabase.js';
import { naoEncontrado, verificar } from '../utils/ErroApi.js';
import { podeMostrar, querAdulto } from '../utils/idade.js';
import { inteiroOuNulo } from '../utils/sanitizar.js';
import { notaEmEstrelas, validarLeitura } from '../utils/validacoes.js';
import { garantirLivro, salvarCurtida, salvarNota } from './avaliacoesController.js';

const COLUNAS =
  'id, livro_id, usuario_id, lido_em, releitura, nota, curtiu, resenha_id, created_at, ' +
  'livros ( id, titulo, autor, genero, capa_url, media_estrelas, classificacao_etaria )';

const UUID = /^[0-9a-f-]{36}$/i;

const formatar = (l) => ({ ...l, nota: notaEmEstrelas(l.nota) });

/** Lista o diário de alguém (público). ?ano=2026 filtra pelo ano lido. */
export async function diarioDe(usuarioId, anoTexto) {
  let consulta = supabasePublico
    .from('leituras')
    .select(COLUNAS)
    .eq('usuario_id', usuarioId)
    .order('lido_em', { ascending: false, nullsFirst: false })
    .order('created_at', { ascending: false })
    .limit(1000);

  const ano = inteiroOuNulo(anoTexto);
  if (ano && ano >= 1900 && ano <= 3000) {
    consulta = consulta.gte('lido_em', `${ano}-01-01`).lte('lido_em', `${ano}-12-31`);
  }
  // livros particulares (dono_id) vêm sem dados aqui: ficam fora do diário público
  return verificar(await consulta).filter((l) => l.livros).map(formatar);
}

// ---------------------------------------------------------------------
// POST /api/livros/:id/leituras
// { lido_em?, releitura?, nota?: 0.5–5, curtiu?, texto?, contem_spoiler? }
// Sem nada no corpo = só marcar "Li".
// ---------------------------------------------------------------------
export async function registrar(req, res) {
  const livroId = inteiroOuNulo(req.params.id);
  if (!livroId) throw naoEncontrado('Livro não encontrado.');
  await garantirLivro(livroId);

  const { leitura, resenha } = validarLeitura(req.body || {});
  const usuarioId = req.usuario.id;

  if (leitura.nota) await salvarNota(req.db, livroId, usuarioId, leitura.nota);
  if (leitura.curtiu) await salvarCurtida(req.db, livroId, usuarioId, true);

  let resenhaId = null;
  if (resenha) {
    const nova = verificar(
      await req.db
        .from('resenhas')
        .insert({ livro_id: livroId, usuario_id: usuarioId, ...resenha })
        .select('id')
        .single(),
    );
    resenhaId = nova.id;
  }

  const registro = verificar(
    await req.db
      .from('leituras')
      .insert({ ...leitura, livro_id: livroId, usuario_id: usuarioId, resenha_id: resenhaId })
      .select(COLUNAS)
      .single(),
  );

  res.status(201).json({
    leitura: formatar(registro),
    mensagem: resenha ? 'Leitura e resenha registradas!' : 'Leitura registrada no seu diário!',
  });
}

// GET /api/leituras/minhas?ano=2026
export async function minhas(req, res) {
  res.json({ leituras: await diarioDe(req.usuario.id, req.query.ano) });
}

// GET /api/usuarios/:id/leituras?ano=2026   (diário público)
export async function doUsuario(req, res) {
  if (!UUID.test(req.params.id)) throw naoEncontrado('Leitor não encontrado.');
  const leituras = await diarioDe(req.params.id, req.query.ano);
  res.json({ leituras: leituras.filter((l) => podeMostrar(l.livros, querAdulto(req))) });
}

// ---------------------------------------------------------------------
// PUT /api/leituras/:id   { lido_em?, releitura?, nota?, curtiu? }
// ---------------------------------------------------------------------
export async function editar(req, res) {
  if (!UUID.test(req.params.id)) throw naoEncontrado('Leitura não encontrada.');
  const { leitura } = validarLeitura(req.body || {}, { parcial: true });

  const registro = verificar(
    await req.db
      .from('leituras')
      .update(leitura)
      .eq('id', req.params.id)
      .eq('usuario_id', req.usuario.id)
      .select(COLUNAS)
      .maybeSingle(),
  );
  if (!registro) throw naoEncontrado('Leitura não encontrada ou não é sua.');

  if (leitura.nota) await salvarNota(req.db, registro.livro_id, req.usuario.id, leitura.nota);
  if (leitura.curtiu) await salvarCurtida(req.db, registro.livro_id, req.usuario.id, true);

  res.json({ leitura: formatar(registro), mensagem: 'Leitura atualizada!' });
}

// DELETE /api/leituras/:id
export async function excluir(req, res) {
  if (!UUID.test(req.params.id)) throw naoEncontrado('Leitura não encontrada.');
  const apagadas = verificar(await req.db.from('leituras').delete().eq('id', req.params.id).select('id'));
  if (!apagadas.length) throw naoEncontrado('Leitura não encontrada ou sem permissão.');
  res.json({ mensagem: 'Leitura removida do diário.' });
}

// DELETE /api/livros/:id/leituras — desmarca "Li" (apaga todas as leituras do livro)
export async function desmarcar(req, res) {
  const livroId = inteiroOuNulo(req.params.id);
  if (!livroId) throw naoEncontrado('Livro não encontrado.');
  verificar(await req.db.from('leituras').delete().eq('livro_id', livroId).eq('usuario_id', req.usuario.id));
  res.json({ li: false, mensagem: 'Livro desmarcado como lido.' });
}
