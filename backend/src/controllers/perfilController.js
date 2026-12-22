// =====================================================================
// PERFIL DO USUÁRIO LOGADO — RF04, RF35
// =====================================================================
import { supabasePublico } from '../config/supabase.js';
import { naoEncontrado, verificar } from '../utils/ErroApi.js';
import { notaEmEstrelas, validarPerfil, validarTop4 } from '../utils/validacoes.js';
import { montarPerfilPublico } from './usuariosController.js';

// GET /api/perfil — dados do perfil + resenhas que o usuário escreveu
export async function meuPerfil(req, res) {
  const resenhas = verificar(
    await req.db
      .from('resenhas')
      .select('id, texto, created_at, updated_at, livros ( id, titulo, autor )')
      .eq('usuario_id', req.usuario.id)
      .order('created_at', { ascending: false }),
  );

  res.json({ perfil: req.usuario, resenhas });
}

// Apaga da pasta da pessoa as imagens que o perfil não usa mais.
// Se falhar, o perfil já está salvo: só sobra um arquivo sem uso.
async function limparImagens(db, perfil) {
  const pasta = db.storage.from('perfis');
  const { data } = await pasta.list(perfil.id);
  const emUso = new Set([perfil.foto, perfil.fundo_imagem, perfil.fundo_quadro]);
  const sobras = (data || []).map((a) => `${perfil.id}/${a.name}`).filter((caminho) => !emUso.has(caminho));
  if (sobras.length) await pasta.remove(sobras);
}

// PATCH /api/perfil   { nome?, avatar_avela?, foto?, fundo?, fundo_imagem?, fundo_quadro?, fundo_altura?, fundo_luz? }
export async function atualizar(req, res) {
  const dados = validarPerfil(req.body, req.usuario.id);

  const perfil = verificar(
    await req.db
      .from('perfis')
      .update(dados)
      .eq('id', req.usuario.id)
      .select('id, nome, email, cargo, avatar_avela, foto, fundo, fundo_imagem, fundo_quadro, fundo_altura, fundo_luz, ativo, created_at')
      .single(),
  );

  if ('foto' in dados || 'fundo' in dados) await limparImagens(req.db, perfil).catch(() => {});

  res.json({ perfil, mensagem: 'Perfil atualizado!' });
}

// ---------------------------------------------------------------------
// PUT /api/perfil/favoritos   { livros: [id|null, id|null, id|null, id|null] }
// Os 4 livros favoritos que aparecem no topo do perfil (RF35).
// ---------------------------------------------------------------------
export async function salvarTop4(req, res) {
  const itens = validarTop4(req.body);

  if (itens.length) {
    const ids = itens.map((i) => i.livro_id);
    const existentes = verificar(await supabasePublico.from('livros').select('id').in('id', ids));
    if (existentes.length !== ids.length) throw naoEncontrado('Algum livro da lista não existe.');
  }

  verificar(await req.db.from('perfil_favoritos').delete().eq('usuario_id', req.usuario.id));
  if (itens.length) {
    verificar(await req.db.from('perfil_favoritos').insert(itens.map((i) => ({ ...i, usuario_id: req.usuario.id }))));
  }

  const { top4 } = await montarPerfilPublico(req.usuario.id);
  res.json({ top4, mensagem: 'Favoritos atualizados!' });
}

// ---------------------------------------------------------------------
// GET /api/perfil/marcas — o que o usuário já fez em cada livro
// (para os selinhos e ações rápidas dos cards da vitrine)
// ---------------------------------------------------------------------
export async function marcas(req, res) {
  const id = req.usuario.id;
  const [notas, curtidas, leituras, queroLer] = await Promise.all([
    req.db.from('avaliacoes').select('livro_id, nota').eq('usuario_id', id).limit(5000),
    req.db.from('curtidas_livro').select('livro_id').eq('usuario_id', id).limit(5000),
    req.db.from('leituras').select('livro_id').eq('usuario_id', id).limit(5000),
    req.db.from('favoritos').select('livro_id').eq('usuario_id', id).limit(5000),
  ]);

  res.json({
    notas: Object.fromEntries(verificar(notas).map((n) => [n.livro_id, notaEmEstrelas(n.nota)])),
    curtidos: verificar(curtidas).map((c) => c.livro_id),
    lidos: [...new Set(verificar(leituras).map((l) => l.livro_id))],
    queroLer: verificar(queroLer).map((f) => f.livro_id),
  });
}
