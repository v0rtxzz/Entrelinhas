// =====================================================================
// COMUNICAÇÃO COM O BACK-END
// ---------------------------------------------------------------------
// Toda chamada à API passa por aqui. A função "requisicao":
//   * monta a URL (VITE_API_URL + /api + caminho)
//   * coloca o token de login automaticamente
//   * transforma respostas de erro em ErroRequisicao (com mensagem
//     amigável e, se houver, os erros por campo do formulário)
// Embaixo ficam as funções de cada recurso, agrupadas por assunto.
// =====================================================================
import { supabase } from '../config/supabase.js';

const BASE = `${(import.meta.env.VITE_API_URL || '').replace(/\/$/, '')}/api`;

export class ErroRequisicao extends Error {
  constructor(mensagem, status, detalhes) {
    super(mensagem);
    this.status = status;
    this.detalhes = detalhes || {};
  }
}

async function requisicao(caminho, { metodo = 'GET', corpo, parametros } = {}) {
  const { data } = await supabase.auth.getSession();
  const token = data.session?.access_token;

  let url = `${BASE}${caminho}`;
  if (parametros) {
    const limpos = Object.entries(parametros).filter(([, v]) => v !== undefined && v !== null && v !== '');
    if (limpos.length) url += `?${new URLSearchParams(limpos)}`;
  }

  let resposta;
  try {
    resposta = await fetch(url, {
      method: metodo,
      headers: {
        ...(corpo !== undefined && { 'Content-Type': 'application/json' }),
        ...(token && { Authorization: `Bearer ${token}` }),
      },
      body: corpo !== undefined ? JSON.stringify(corpo) : undefined,
    });
  } catch {
    throw new ErroRequisicao('Não foi possível falar com o servidor. Verifique sua internet.', 0);
  }

  const json = await resposta.json().catch(() => ({}));
  if (!resposta.ok) {
    throw new ErroRequisicao(json.erro || 'Algo deu errado. Tente novamente.', resposta.status, json.detalhes);
  }
  return json;
}

// ---------------------------------------------------------------------
// LIVROS
// ---------------------------------------------------------------------
export const livrosApi = {
  listar: (filtros) => requisicao('/livros', { parametros: filtros }),
  opcoesFiltro: () => requisicao('/livros/opcoes-filtro'),
  destaques: (limite = 6) => requisicao('/livros/destaques', { parametros: { limite } }),
  buscar: (id) => requisicao(`/livros/${id}`),
  criar: (livro) => requisicao('/livros', { metodo: 'POST', corpo: livro }),
  atualizar: (id, livro) => requisicao(`/livros/${id}`, { metodo: 'PUT', corpo: livro }),
  alterarStatus: (id, status) =>
    requisicao(`/livros/${id}/status`, { metodo: 'PATCH', corpo: { status_disponibilidade: status } }),
  excluir: (id) => requisicao(`/livros/${id}`, { metodo: 'DELETE' }),
};

// ---------------------------------------------------------------------
// AVALIAÇÕES E RESENHAS
// ---------------------------------------------------------------------
// nota em estrelas: 0.5 a 5 (de meia em meia)
export const avaliacoesApi = {
  avaliar: (livroId, nota) => requisicao(`/livros/${livroId}/avaliacao`, { metodo: 'PUT', corpo: { nota } }),
  curtir: (livroId, curtiu) => requisicao(`/livros/${livroId}/avaliacao`, { metodo: 'PUT', corpo: { curtiu } }),
  remover: (livroId) => requisicao(`/livros/${livroId}/avaliacao`, { metodo: 'DELETE' }),
  estatisticas: (livroId) => requisicao(`/livros/${livroId}/estatisticas`),
};

export const resenhasApi = {
  doLivro: (livroId, ordem) => requisicao(`/livros/${livroId}/resenhas`, { parametros: { ordem } }),
  criar: (livroId, { texto, nota, contem_spoiler }) =>
    requisicao(`/livros/${livroId}/resenhas`, { metodo: 'POST', corpo: { texto, nota, contem_spoiler } }),
  editar: (id, { texto, contem_spoiler }) =>
    requisicao(`/resenhas/${id}`, { metodo: 'PUT', corpo: { texto, contem_spoiler } }),
  excluir: (id) => requisicao(`/resenhas/${id}`, { metodo: 'DELETE' }),
  curtir: (id) => requisicao(`/resenhas/${id}/curtida`, { metodo: 'POST' }),
  descurtir: (id) => requisicao(`/resenhas/${id}/curtida`, { metodo: 'DELETE' }),
  moderacao: (pagina) => requisicao('/resenhas', { parametros: { pagina } }),
};

// ---------------------------------------------------------------------
// DIÁRIO DE LEITURA
// ---------------------------------------------------------------------
export const leiturasApi = {
  registrar: (livroId, dados = {}) => requisicao(`/livros/${livroId}/leituras`, { metodo: 'POST', corpo: dados }),
  desmarcar: (livroId) => requisicao(`/livros/${livroId}/leituras`, { metodo: 'DELETE' }),
  minhas: (ano) => requisicao('/leituras/minhas', { parametros: { ano } }),
  doUsuario: (usuarioId, ano) => requisicao(`/usuarios/${usuarioId}/leituras`, { parametros: { ano } }),
  editar: (id, dados) => requisicao(`/leituras/${id}`, { metodo: 'PUT', corpo: dados }),
  excluir: (id) => requisicao(`/leituras/${id}`, { metodo: 'DELETE' }),
};

// ---------------------------------------------------------------------
// LEITOR DENTRO DO SITE (texto completo, progresso e grifos)
// ---------------------------------------------------------------------
const URL_TEXTOS = `${(import.meta.env.VITE_SUPABASE_URL || '').replace(/\/$/, '')}/storage/v1/object/public/textos`;

export const leitorApi = {
  abrir: (livroId) => requisicao(`/livros/${livroId}/leitura`),
  /** Baixa o JSON com o texto completo (fica no Storage do Supabase). */
  texto: async (arquivo) => {
    const r = await fetch(`${URL_TEXTOS}/${encodeURIComponent(arquivo)}`);
    if (!r.ok) throw new ErroRequisicao('Não foi possível abrir o texto deste livro.', r.status);
    return r.json();
  },
  salvarProgresso: (livroId, posicao) => requisicao(`/livros/${livroId}/progresso`, { metodo: 'PUT', corpo: posicao }),
  emAndamento: () => requisicao('/leituras/em-andamento'),
  criarGrifo: (livroId, grifo) => requisicao(`/livros/${livroId}/grifos`, { metodo: 'POST', corpo: grifo }),
  editarGrifo: (id, dados) => requisicao(`/grifos/${id}`, { metodo: 'PUT', corpo: dados }),
  excluirGrifo: (id) => requisicao(`/grifos/${id}`, { metodo: 'DELETE' }),
};

export const usuariosApi = {
  perfilPublico: (id) => requisicao(`/usuarios/${id}/perfil-publico`),
};

// ---------------------------------------------------------------------
// FAVORITOS ("Quero Ler")
// ---------------------------------------------------------------------
export const favoritosApi = {
  listar: () => requisicao('/favoritos'),
  adicionar: (livroId) => requisicao(`/favoritos/${livroId}`, { metodo: 'POST' }),
  remover: (livroId) => requisicao(`/favoritos/${livroId}`, { metodo: 'DELETE' }),
};

// ---------------------------------------------------------------------
// PERFIL E ADMIN
// ---------------------------------------------------------------------
export const perfilApi = {
  meu: () => requisicao('/perfil'),
  atualizar: (dados) => requisicao('/perfil', { metodo: 'PATCH', corpo: dados }),
  salvarTop4: (livros) => requisicao('/perfil/favoritos', { metodo: 'PUT', corpo: { livros } }),
  marcas: () => requisicao('/perfil/marcas'),
};

export const adminApi = {
  usuarios: (busca) => requisicao('/admin/usuarios', { parametros: { busca } }),
  alterarUsuario: (id, dados) => requisicao(`/admin/usuarios/${id}`, { metodo: 'PATCH', corpo: dados }),
};
