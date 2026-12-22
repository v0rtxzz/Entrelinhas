// =====================================================================
// DENÚNCIAS DE FOTO E FUNDO DE PERFIL — RF48
// Quem está logado denuncia; a equipe vê a lista, remove a imagem ou
// encerra a denúncia. O banco (RLS) confere de novo cada permissão.
// =====================================================================
import { supabasePublico } from '../config/supabase.js';
import { dadosInvalidos, naoEncontrado, verificar } from '../utils/ErroApi.js';
import { limparTexto } from '../utils/sanitizar.js';

const UUID = /^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/i;
const ALVOS = ['foto', 'fundo'];

function lerAlvo(id, alvo) {
  if (!UUID.test(id)) throw naoEncontrado('Leitor não encontrado.');
  if (!ALVOS.includes(alvo)) throw dadosInvalidos({ alvo: 'Escolha foto ou fundo.' });
}

// POST /api/usuarios/:id/denuncias   { alvo: 'foto' | 'fundo', motivo? }
export async function denunciar(req, res) {
  const { id } = req.params;
  const { alvo, motivo } = req.body || {};
  lerAlvo(id, alvo);
  if (id === req.usuario.id) throw dadosInvalidos({ alvo: 'Esta imagem é sua. Você pode trocá-la no seu perfil.' });

  const [perfil] = verificar(await supabasePublico.rpc('perfis_publicos', { ids: [id] }));
  if (!perfil) throw naoEncontrado('Leitor não encontrado.');
  if (alvo === 'foto' ? !perfil.foto : perfil.fundo !== 'imagem') throw naoEncontrado('Esta imagem já não está no perfil.');

  const { error } = await req.db
    .from('denuncias_perfil')
    .insert({ denunciado_id: id, autor_id: req.usuario.id, alvo, motivo: limparTexto(motivo || '', { maximo: 300 }) });
  // 23505 = a pessoa já denunciou esta imagem: para ela, está feito
  if (error && error.code !== '23505') verificar({ data: null, error });

  res.status(201).json({ mensagem: 'Denúncia enviada. A equipe vai analisar.' });
}

// GET /api/denuncias — uma linha por imagem denunciada (equipe)
export async function listar(req, res) {
  const linhas = verificar(
    await req.db.from('denuncias_perfil').select('denunciado_id, alvo, motivo, created_at').order('created_at').limit(500),
  );
  const grupos = new Map();
  linhas.forEach((d) => {
    const chave = `${d.denunciado_id}:${d.alvo}`;
    const g = grupos.get(chave) || { usuario_id: d.denunciado_id, alvo: d.alvo, desde: d.created_at, total: 0, motivos: [] };
    g.total += 1;
    if (d.motivo) g.motivos.push(d.motivo);
    grupos.set(chave, g);
  });

  const ids = [...new Set(linhas.map((d) => d.denunciado_id))];
  const perfis = ids.length ? verificar(await supabasePublico.rpc('perfis_publicos', { ids })) : [];
  const porId = Object.fromEntries(perfis.map((p) => [p.id, p]));
  res.json({ denuncias: [...grupos.values()].map((g) => ({ ...g, perfil: porId[g.usuario_id] || null })) });
}

// DELETE /api/usuarios/:id/imagens/:alvo — tira a imagem do perfil (equipe)
export async function removerImagem(req, res) {
  const { id, alvo } = req.params;
  lerAlvo(id, alvo);
  const arquivos = verificar(await req.db.rpc('remover_imagem_perfil', { p_usuario: id, p_alvo: alvo }));
  if (arquivos?.length) {
    const { error } = await req.db.storage.from('perfis').remove(arquivos);
    if (error) console.error('[denuncias] imagem saiu do perfil, mas o arquivo não foi apagado:', error.message);
  }
  res.json({ mensagem: alvo === 'foto' ? 'Foto removida do perfil.' : 'Fundo removido do perfil.' });
}

// DELETE /api/usuarios/:id/denuncias/:alvo — a imagem está certa (equipe)
export async function encerrar(req, res) {
  const { id, alvo } = req.params;
  lerAlvo(id, alvo);
  verificar(await req.db.from('denuncias_perfil').delete().eq('denunciado_id', id).eq('alvo', alvo));
  res.json({ mensagem: 'Denúncia encerrada. A imagem continua no perfil.' });
}
