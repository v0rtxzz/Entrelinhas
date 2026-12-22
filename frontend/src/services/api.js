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
import { adultoLiberado } from '../utils/idade.js';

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
  const limpos = Object.entries(parametros || {}).filter(([, v]) => v !== undefined && v !== null && v !== '');
  // sem isso a API não devolve obras 18+ (ver "Controle de idade")
  if (metodo === 'GET' && adultoLiberado() && !parametros?.adulto) limpos.push(['adulto', '1']);
  if (limpos.length) url += `?${new URLSearchParams(limpos)}`;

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
  opcoesFiltro: (tipo) => requisicao('/livros/opcoes-filtro', { parametros: { tipo } }),
  destaques: (limite = 6) => requisicao('/livros/destaques', { parametros: { limite } }),
  buscar: (id, parametros) => requisicao(`/livros/${id}`, { parametros }),
  criar: (livro) => requisicao('/livros', { metodo: 'POST', corpo: livro }),
  atualizar: (id, livro) => requisicao(`/livros/${id}`, { metodo: 'PUT', corpo: livro }),
  excluir: (id) => requisicao(`/livros/${id}`, { metodo: 'DELETE' }),
  // marca ou desmarca do volume "de" ao "ate"
  marcarVolumes: (id, { de, ate, lido }) =>
    requisicao(`/livros/${id}/volumes`, { metodo: 'PUT', corpo: { de, ate, lido } }),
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
  abrir: (livroId, volume) => requisicao(`/livros/${livroId}/leitura`, { parametros: { volume: volume || undefined } }),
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

// ---------------------------------------------------------------------
// ARQUIVO PESSOAL (PDF/EPUB que a própria pessoa enviou)
// Fica no bucket PRIVADO "pessoais", em <usuario>/<livro>.json.
// Nas séries é um arquivo por volume: <usuario>/<livro>-v<numero>.json.
// "chave" é o nome sem a extensão (veja chaveDoArquivo em utils/leitor.js).
// Só a dona ou o dono da conta consegue ler, trocar ou apagar.
// ---------------------------------------------------------------------
async function caminhoPessoal(chave) {
  const { data } = await supabase.auth.getSession();
  const uid = data.session?.user?.id;
  if (!uid) throw new ErroRequisicao('Entre na sua conta para usar seus arquivos.', 401);
  if (!/^\d+(-v\d{1,3})?$/.test(String(chave))) throw new ErroRequisicao('Livro não encontrado.', 404);
  return `${uid}/${chave}.json`;
}

export const pessoaisApi = {
  /** true/false: a pessoa já enviou um arquivo para este livro? */
  existe: async (chave) => {
    const caminho = await caminhoPessoal(chave);
    const [pasta, nome] = caminho.split('/');
    const { data, error } = await supabase.storage.from('pessoais').list(pasta, { search: nome, limit: 5 });
    if (error) return false;
    return (data || []).some((f) => f.name === nome);
  },
  /** Envia (ou troca) o arquivo convertido. Devolve quantas páginas originais ficaram guardadas. */
  enviar: async (chave, { arquivoPaginas, ...texto }) => {
    const caminho = await caminhoPessoal(chave);
    const caminhoPdf = caminho.replace(/\.json$/, '.pdf');
    if (arquivoPaginas) {
      // o PDF vai primeiro: o texto só diz que há páginas se elas chegaram
      const { error: falha } = await supabase.storage
        .from('pessoais')
        .upload(caminhoPdf, arquivoPaginas, { upsert: true, contentType: 'application/pdf', cacheControl: '0' });
      if (falha) {
        // quadrinho sem as páginas não serve; livro ainda dá para ler pelo texto
        if (!texto.capitulos.length) {
          throw new ErroRequisicao(
            /row-level security/i.test(falha.message)
              ? 'Sua conta chegou ao limite de espaço. Apague um arquivo que não usa mais e envie de novo.'
              : 'Não foi possível guardar as páginas deste arquivo. Tente novamente.',
            403,
          );
        }
        texto = { ...texto, paginas: 0 };
      }
    }
    const corpo = new Blob([JSON.stringify(texto)], { type: 'application/json' });
    const { error } = await supabase.storage.from('pessoais').upload(caminho, corpo, {
      upsert: true,
      contentType: 'application/json',
      cacheControl: '0',
    });
    if (error) {
      // o banco recusa quando a conta passa do limite (migrations 13 e 14)
      if (/row-level security/i.test(error.message)) {
        throw new ErroRequisicao(
          'Sua conta chegou ao limite de espaço. Apague um arquivo que não usa mais e envie de novo.',
          403,
        );
      }
      throw new ErroRequisicao('Não foi possível guardar o seu arquivo. Tente novamente.', 500);
    }
    // trocou por um arquivo sem páginas (EPUB): o PDF antigo não serve mais
    if (!texto.paginas) await supabase.storage.from('pessoais').remove([caminhoPdf]);
    return texto.paginas || 0;
  },
  /** Baixa o PDF com as páginas originais (ArrayBuffer). */
  baixarPaginas: async (chave) => {
    const caminho = (await caminhoPessoal(chave)).replace(/\.json$/, '.pdf');
    const { data, error } = await supabase.storage.from('pessoais').download(caminho);
    if (error || !data) {
      throw new ErroRequisicao('Não foi possível baixar as páginas. Confira a internet e tente de novo.', 404);
    }
    return data.arrayBuffer();
  },
  /** Baixa o texto convertido para abrir no leitor. */
  baixar: async (chave) => {
    const caminho = await caminhoPessoal(chave);
    const { data, error } = await supabase.storage.from('pessoais').download(caminho);
    if (error || !data) {
      throw new ErroRequisicao('Você ainda não enviou um arquivo deste livro. Envie o seu PDF ou EPUB na página do livro.', 404);
    }
    return JSON.parse(await data.text());
  },
  /** Ids de todos os livros para os quais a pessoa já enviou arquivo. */
  listar: async () => {
    const { data: sessao } = await supabase.auth.getSession();
    const uid = sessao.session?.user?.id;
    if (!uid) return new Set();
    const { data, error } = await supabase.storage.from('pessoais').list(uid, { limit: 1000 });
    if (error) return new Set();
    return new Set((data || []).map((f) => Number.parseInt(f.name, 10)).filter(Boolean));
  },
  /** Volumes de uma série que já têm arquivo, em ordem. 0 = arquivo sem volume. */
  volumes: async (livroId) => {
    const { data: sessao } = await supabase.auth.getSession();
    const uid = sessao.session?.user?.id;
    if (!uid) return [];
    const { data, error } = await supabase.storage.from('pessoais').list(uid, { limit: 1000 });
    if (error) return [];
    const nome = new RegExp(`^${Number(livroId)}(?:-v(\\d+))?\\.json$`);
    return (data || [])
      .map((f) => f.name.match(nome))
      .filter(Boolean)
      .map((m) => Number(m[1] || 0))
      .sort((a, b) => a - b);
  },
  remover: async (chave) => {
    const caminho = await caminhoPessoal(chave);
    const { error } = await supabase.storage.from('pessoais').remove([caminho, caminho.replace(/\.json$/, '.pdf')]);
    if (error) throw new ErroRequisicao('Não foi possível apagar o arquivo.', 500);
  },
};

// ---------------------------------------------------------------------
// COLEÇÕES (oficiais + minhas) e MEUS LIVROS (só o dono vê)
// ---------------------------------------------------------------------
export const colecoesApi = {
  listar: (categoria) => requisicao('/colecoes', { parametros: { categoria } }),
  buscar: (slug) => requisicao(`/colecoes/${encodeURIComponent(slug)}`),
  doLivro: (livroId) => requisicao(`/livros/${livroId}/colecoes`),
  criar: (dados) => requisicao('/colecoes', { metodo: 'POST', corpo: dados }),
  atualizar: (id, dados) => requisicao(`/colecoes/${id}`, { metodo: 'PUT', corpo: dados }),
  excluir: (id) => requisicao(`/colecoes/${id}`, { metodo: 'DELETE' }),
  adicionarLivro: (id, livroId) => requisicao(`/colecoes/${id}/livros`, { metodo: 'POST', corpo: { livroId } }),
  removerLivro: (id, livroId) => requisicao(`/colecoes/${id}/livros/${livroId}`, { metodo: 'DELETE' }),
};

export const meusLivrosApi = {
  listar: () => requisicao('/meus-livros'),
  criar: (dados) => requisicao('/meus-livros', { metodo: 'POST', corpo: dados }),
  atualizar: (id, dados) => requisicao(`/meus-livros/${id}`, { metodo: 'PUT', corpo: dados }),
  excluir: (id) => requisicao(`/meus-livros/${id}`, { metodo: 'DELETE' }),
};

export const usuariosApi = {
  perfilPublico: (id) => requisicao(`/usuarios/${id}/perfil-publico`),
};

// ---------------------------------------------------------------------
// FAVORITOS ("Quero Ler")
// ---------------------------------------------------------------------
export const denunciasApi = {
  enviar: (usuarioId, dados) => requisicao(`/usuarios/${usuarioId}/denuncias`, { metodo: 'POST', corpo: dados }),
  listar: () => requisicao('/denuncias'),
  removerImagem: (usuarioId, alvo) => requisicao(`/usuarios/${usuarioId}/imagens/${alvo}`, { metodo: 'DELETE' }),
  encerrar: (usuarioId, alvo) => requisicao(`/usuarios/${usuarioId}/denuncias/${alvo}`, { metodo: 'DELETE' }),
};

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
