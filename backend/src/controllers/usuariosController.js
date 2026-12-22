// =====================================================================
// PERFIL PÚBLICO DE LEITOR — /leitores/:id no site (RF35, RF37)
// Só dados públicos: nome, foto, fundo, top 4, números e resenhas.
// Nunca e-mail ou cargo.
// =====================================================================
import { supabasePublico } from '../config/supabase.js';
import { naoEncontrado, verificar } from '../utils/ErroApi.js';
import { podeMostrar, querAdulto } from '../utils/idade.js';
import { notaEmEstrelas } from '../utils/validacoes.js';
import { anexarEuCurti } from './resenhasController.js';

const UUID = /^[0-9a-f-]{36}$/i;
const COLUNAS_LIVRO = 'id, titulo, autor, genero, capa_url, media_estrelas, classificacao_etaria';

/** Monta o perfil público de um usuário (usado também no /perfil). */
export async function montarPerfilPublico(usuarioId, visitante = null) {
  const perfis = verificar(await supabasePublico.rpc('perfis_publicos', { ids: [usuarioId] }));
  const perfil = perfis[0];
  if (!perfil) throw naoEncontrado('Leitor não encontrado.');

  const [topResp, leiturasResp, notasResp, resenhasResp] = await Promise.all([
    supabasePublico
      .from('perfil_favoritos')
      .select(`posicao, livros ( ${COLUNAS_LIVRO} )`)
      .eq('usuario_id', usuarioId)
      .order('posicao'),
    supabasePublico.from('leituras').select('livro_id, lido_em, created_at').eq('usuario_id', usuarioId).limit(5000),
    supabasePublico.from('avaliacoes').select('livro_id, nota').eq('usuario_id', usuarioId).limit(5000),
    supabasePublico
      .from('resenhas')
      .select(`id, livro_id, texto, contem_spoiler, total_curtidas, created_at, livros ( ${COLUNAS_LIVRO} )`, {
        count: 'exact',
      })
      .eq('usuario_id', usuarioId)
      .order('created_at', { ascending: false })
      .limit(30),
  ]);

  // Top 4 em 4 vagas fixas (null = vaga vazia)
  const top4 = [null, null, null, null];
  verificar(topResp).forEach((f) => {
    if (f.livros) top4[f.posicao - 1] = f.livros;
  });

  // Livros lidos: total e no ano atual (sem data conta pelo dia do registro)
  const anoAtual = String(new Date().getFullYear());
  const leituras = verificar(leiturasResp);
  const lidos = new Set(leituras.map((l) => l.livro_id));
  const lidosNoAno = new Set(
    leituras.filter((l) => String(l.lido_em || l.created_at).startsWith(anoAtual)).map((l) => l.livro_id),
  );

  // Notas: média e histograma pessoal (10 barras)
  const notas = verificar(notasResp);
  const notaPorLivro = Object.fromEntries(notas.map((n) => [n.livro_id, notaEmEstrelas(n.nota)]));
  const histograma = Array.from({ length: 10 }, (_, i) => ({
    estrelas: (i + 1) / 2,
    total: notas.filter((n) => n.nota === i + 1).length,
  }));
  const media = notas.length ? Math.round((notas.reduce((s, n) => s + n.nota, 0) / notas.length / 2) * 10) / 10 : 0;

  const { data: resenhasCru, count: totalResenhas } = verificar(resenhasResp);
  const resenhas = await anexarEuCurti(
    resenhasCru.map((r) => ({
      ...r,
      usuario_id: usuarioId,
      nota: notaPorLivro[r.livro_id] ?? null,
      autor: { nome: perfil.nome, avatar_avela: perfil.avatar_avela, foto: perfil.foto },
    })),
    visitante,
  );

  return {
    leitor: {
      id: perfil.id,
      nome: perfil.nome,
      avatar_avela: perfil.avatar_avela,
      foto: perfil.foto,
      fundo: perfil.fundo,
      fundo_imagem: perfil.fundo_imagem,
      fundo_quadro: perfil.fundo_quadro,
      fundo_altura: perfil.fundo_altura,
      fundo_luz: perfil.fundo_luz,
      desde: perfil.desde,
    },
    top4,
    estatisticas: {
      livrosLidos: lidos.size,
      lidosNoAno: lidosNoAno.size,
      ano: Number(anoAtual),
      totalResenhas: totalResenhas ?? resenhasCru.length,
      totalNotas: notas.length,
      media,
      histograma,
    },
    resenhas,
  };
}

// GET /api/usuarios/:id/perfil-publico
export async function perfilPublico(req, res) {
  if (!UUID.test(req.params.id)) throw naoEncontrado('Leitor não encontrado.');
  const perfil = await montarPerfilPublico(req.params.id, req.usuario);
  const adulto = querAdulto(req);
  res.json({
    ...perfil,
    top4: perfil.top4.map((l) => (l && podeMostrar(l, adulto) ? l : null)),
    resenhas: perfil.resenhas.filter((r) => podeMostrar(r.livros, adulto)),
  });
}
