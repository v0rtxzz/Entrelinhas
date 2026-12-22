// =====================================================================
// VOLUMES DA SÉRIE — quais volumes a pessoa já leu
// A série é um título só no acervo; aqui fica a marcação de cada volume.
// =====================================================================
import { supabasePublico } from '../config/supabase.js';
import { dadosInvalidos, naoEncontrado, verificar } from '../utils/ErroApi.js';
import { inteiroOuNulo } from '../utils/sanitizar.js';

/** Números dos volumes lidos, em ordem. */
export async function volumesLidosDe(db, livroId, usuarioId) {
  const linhas = verificar(
    await db
      .from('volumes_lidos')
      .select('numero')
      .eq('livro_id', livroId)
      .eq('usuario_id', usuarioId)
      .order('numero', { ascending: true }),
  );
  return linhas.map((l) => l.numero);
}

// ---------------------------------------------------------------------
// PUT /api/livros/:id/volumes   { de, ate, lido }
// Marca (ou desmarca) do volume "de" ao "ate". Um só: de = ate.
// ---------------------------------------------------------------------
export async function marcar(req, res) {
  const livroId = inteiroOuNulo(req.params.id);
  if (!livroId) throw naoEncontrado('Livro não encontrado.');

  const livro = verificar(
    await supabasePublico.from('livros').select('id, total_volumes').eq('id', livroId).maybeSingle(),
  );
  if (!livro?.total_volumes) throw naoEncontrado('Esta obra não tem lista de volumes.');

  const { de, ate, lido } = req.body || {};
  const numeroValido = (n) => Number.isInteger(n) && n >= 1 && n <= livro.total_volumes;
  if (!numeroValido(de) || !numeroValido(ate) || de > ate) {
    throw dadosInvalidos({ ate: `Escolha um volume de 1 a ${livro.total_volumes}.` });
  }
  if (typeof lido !== 'boolean') throw dadosInvalidos({ lido: 'Diga se é para marcar ou desmarcar.' });

  const usuarioId = req.usuario.id;
  if (lido) {
    const linhas = Array.from({ length: ate - de + 1 }, (_, i) => ({
      livro_id: livroId,
      usuario_id: usuarioId,
      numero: de + i,
    }));
    verificar(
      await req.db
        .from('volumes_lidos')
        .upsert(linhas, { onConflict: 'usuario_id,livro_id,numero', ignoreDuplicates: true }),
    );
  } else {
    verificar(
      await req.db
        .from('volumes_lidos')
        .delete()
        .eq('livro_id', livroId)
        .eq('usuario_id', usuarioId)
        .gte('numero', de)
        .lte('numero', ate),
    );
  }

  res.json({ volumesLidos: await volumesLidosDe(req.db, livroId, usuarioId) });
}
