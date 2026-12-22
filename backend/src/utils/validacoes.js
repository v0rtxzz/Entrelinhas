// Validações dos dados que chegam do front-end (RNF09).
// Cada função devolve os dados JÁ LIMPOS ou lança um erro 400 com a
// lista de campos com problema (o front mostra embaixo de cada campo).
import { dadosInvalidos } from './ErroApi.js';
import { limparTexto } from './sanitizar.js';
import { AVATARES, CARGOS, CLASSIFICACOES, STATUS_DISPONIBILIDADE } from './constantes.js';

const ANO_ATUAL = new Date().getFullYear();

// ---------------------------------------------------------------------
// LIVRO (RF07, RF10)
// parcial = true -> aceita só alguns campos (edição)
// ---------------------------------------------------------------------
export function validarLivro(corpo = {}, { parcial = false } = {}) {
  const erros = {};
  const dados = {};

  const texto = (campo, { obrigatorio = false, maximo, multilinha = false, rotulo }) => {
    if (parcial && corpo[campo] === undefined) return;
    const valor = limparTexto(corpo[campo], { maximo, multilinha });
    if (obrigatorio && !valor) erros[campo] = `${rotulo} é obrigatório.`;
    dados[campo] = valor || null;
  };

  texto('codigo_acervo', { obrigatorio: true, maximo: 30, rotulo: 'Código do acervo' });
  texto('titulo', { obrigatorio: true, maximo: 200, rotulo: 'Título' });
  texto('autor', { obrigatorio: true, maximo: 150, rotulo: 'Autor' });
  texto('genero', { obrigatorio: true, maximo: 60, rotulo: 'Gênero' });
  texto('tematica', { maximo: 60, rotulo: 'Temática' });
  texto('descricao', { maximo: 500, multilinha: true, rotulo: 'Descrição' });
  texto('sinopse', { maximo: 5000, multilinha: true, rotulo: 'Sinopse' });

  if (!parcial || corpo.ano_publicacao !== undefined) {
    if (corpo.ano_publicacao === '' || corpo.ano_publicacao === null || corpo.ano_publicacao === undefined) {
      dados.ano_publicacao = null;
    } else {
      const ano = Number(corpo.ano_publicacao);
      if (!Number.isInteger(ano) || ano < 1000 || ano > ANO_ATUAL + 1) {
        erros.ano_publicacao = `Ano deve ser um número entre 1000 e ${ANO_ATUAL + 1}.`;
      } else {
        dados.ano_publicacao = ano;
      }
    }
  }

  if (!parcial || corpo.classificacao_etaria !== undefined) {
    if (!CLASSIFICACOES.includes(corpo.classificacao_etaria)) {
      erros.classificacao_etaria = 'Escolha uma classificação etária válida.';
    } else {
      dados.classificacao_etaria = corpo.classificacao_etaria;
    }
  }

  if (!parcial || corpo.status_disponibilidade !== undefined) {
    const status = corpo.status_disponibilidade ?? 'disponivel';
    if (!STATUS_DISPONIBILIDADE.includes(status)) {
      erros.status_disponibilidade = 'Status inválido.';
    } else {
      dados.status_disponibilidade = status;
    }
  }

  if (!parcial || corpo.capa_url !== undefined) {
    const url = limparTexto(corpo.capa_url, { maximo: 1000 });
    if (url && !/^https:\/\/\S+$/i.test(url)) {
      erros.capa_url = 'A capa precisa ser um link começando com https://';
    }
    dados.capa_url = url || null;
  }

  // Série com volumes (mangás e HQs). Só entra no cadastro quando vier preenchido
  if (corpo.total_volumes !== undefined) {
    const vazio = corpo.total_volumes === '' || corpo.total_volumes === null;
    const total = vazio ? null : Number(corpo.total_volumes);
    if (!vazio && (!Number.isInteger(total) || total < 2 || total > 999)) {
      erros.total_volumes = 'O total de volumes vai de 2 a 999. Deixe vazio se for obra única.';
    } else {
      dados.total_volumes = total;
    }
  }
  if (corpo.serie_em_andamento !== undefined) dados.serie_em_andamento = corpo.serie_em_andamento === true;

  // Link de leitura gratuita (obras em domínio público)
  if (!parcial || corpo.link_leitura !== undefined) {
    const url = limparTexto(corpo.link_leitura, { maximo: 1000 });
    if (url && !/^https:\/\/\S+$/i.test(url)) {
      erros.link_leitura = 'O link de leitura precisa começar com https://';
    }
    dados.link_leitura = url || null;
  }

  if (Object.keys(erros).length) throw dadosInvalidos(erros);
  return dados;
}

// ---------------------------------------------------------------------
// STATUS DO EXEMPLAR (RF08)
// ---------------------------------------------------------------------
export function validarStatus(corpo = {}) {
  if (!STATUS_DISPONIBILIDADE.includes(corpo.status_disponibilidade)) {
    throw dadosInvalidos({ status_disponibilidade: 'Status inválido.' });
  }
  return { status_disponibilidade: corpo.status_disponibilidade };
}

// ---------------------------------------------------------------------
// NOTA (RF23 / RF31 / RNF09): de 0,5 a 5 estrelas, de meia em meia.
// No banco a nota vai de 1 a 10 (cada unidade = meia estrela).
// ---------------------------------------------------------------------
export function validarNota(valor) {
  const estrelas = Number(typeof valor === 'string' ? valor.replace(',', '.') : valor);
  const nota = estrelas * 2;
  if (!Number.isFinite(estrelas) || !Number.isInteger(nota) || nota < 1 || nota > 10) {
    throw dadosInvalidos({ nota: 'A nota deve ir de 0,5 a 5 estrelas, de meia em meia.' });
  }
  return nota;
}

/** Converte a nota do banco (1 a 10) para estrelas (0,5 a 5). */
export function notaEmEstrelas(nota) {
  return nota === null || nota === undefined ? null : nota / 2;
}

function booleanoOpcional(valor, campo, erros) {
  if (valor === undefined) return undefined;
  if (typeof valor !== 'boolean') {
    erros[campo] = 'Valor inválido.';
    return undefined;
  }
  return valor;
}

// ---------------------------------------------------------------------
// RESENHA (RF25 / RF34) — texto + aviso de spoiler
// ---------------------------------------------------------------------
export function validarResenha(corpo = {}) {
  const texto = limparTexto(corpo.texto, { maximo: 2000, multilinha: true });
  const erros = {};
  if (texto.length < 3) erros.texto = 'Escreva pelo menos 3 caracteres.';
  const contemSpoiler = booleanoOpcional(corpo.contem_spoiler, 'contem_spoiler', erros);
  if (Object.keys(erros).length) throw dadosInvalidos(erros);

  const dados = { texto };
  if (contemSpoiler !== undefined) dados.contem_spoiler = contemSpoiler;
  return dados;
}

// ---------------------------------------------------------------------
// LEITURA DO DIÁRIO (RF32)
// { lido_em?: "2026-12-03" | null, releitura?, nota?: 0.5–5 | null,
//   curtiu?, texto?, contem_spoiler? }
// parcial = true -> edição (só os campos enviados)
// ---------------------------------------------------------------------
export function validarLeitura(corpo = {}, { parcial = false } = {}) {
  const erros = {};
  const dados = {};

  if (corpo.lido_em !== undefined || !parcial) {
    const valor = corpo.lido_em;
    if (valor === undefined || valor === null || valor === '') {
      dados.lido_em = null;
    } else if (!/^\d{4}-\d{2}-\d{2}$/.test(String(valor)) || Number.isNaN(Date.parse(`${valor}T00:00:00Z`))) {
      erros.lido_em = 'Data inválida.';
    } else {
      const amanha = new Date(Date.now() + 36 * 3600 * 1000).toISOString().slice(0, 10);
      if (String(valor) > amanha) erros.lido_em = 'A data não pode estar no futuro.';
      else if (String(valor) < '1900-01-01') erros.lido_em = 'Data muito antiga.';
      else dados.lido_em = String(valor);
    }
  }

  const releitura = booleanoOpcional(corpo.releitura, 'releitura', erros);
  if (releitura !== undefined) dados.releitura = releitura;
  else if (!parcial) dados.releitura = false;

  const curtiu = booleanoOpcional(corpo.curtiu, 'curtiu', erros);
  if (curtiu !== undefined) dados.curtiu = curtiu;
  else if (!parcial) dados.curtiu = false;

  if (corpo.nota !== undefined) {
    if (corpo.nota === null || corpo.nota === '' || Number(corpo.nota) === 0) dados.nota = null;
    else {
      try {
        dados.nota = validarNota(corpo.nota);
      } catch (e) {
        Object.assign(erros, e.detalhes || { nota: e.message });
      }
    }
  } else if (!parcial) dados.nota = null;

  // Resenha opcional junto com o registro
  let resenha = null;
  const texto = limparTexto(corpo.texto, { maximo: 2000, multilinha: true });
  if (texto) {
    if (texto.length < 3) erros.texto = 'Escreva pelo menos 3 caracteres.';
    resenha = { texto, contem_spoiler: corpo.contem_spoiler === true };
  }

  if (Object.keys(erros).length) throw dadosInvalidos(erros);
  return { leitura: dados, resenha };
}

// ---------------------------------------------------------------------
// TOP 4 DO PERFIL (RF35) — { livros: [id, id, null, id] }
// ---------------------------------------------------------------------
export function validarTop4(corpo = {}) {
  const lista = corpo.livros;
  if (!Array.isArray(lista) || lista.length > 4) {
    throw dadosInvalidos({ livros: 'Envie uma lista com até 4 livros.' });
  }
  const ids = lista.map((v) => (v === null || v === '' ? null : Number.parseInt(v, 10)));
  if (ids.some((v) => v !== null && (!Number.isInteger(v) || v <= 0))) {
    throw dadosInvalidos({ livros: 'Livro inválido na lista.' });
  }
  const preenchidos = ids.filter(Boolean);
  if (new Set(preenchidos).size !== preenchidos.length) {
    throw dadosInvalidos({ livros: 'O mesmo livro não pode aparecer duas vezes.' });
  }
  return ids
    .map((livro_id, i) => (livro_id ? { livro_id, posicao: i + 1 } : null))
    .filter(Boolean);
}

// ---------------------------------------------------------------------
// PERFIL (RF04, RF47) — o próprio usuário muda nome, foto e fundo
// ---------------------------------------------------------------------
const FUNDOS = ['estante', 'reticula', 'marcador', 'cidade', 'quadros', 'caderno', 'simbolo', 'tinta', 'imagem'];

// A imagem precisa estar na pasta da própria conta: <id>/<tipo>-<código>.<extensão>
function caminhoDeImagem(valor, usuarioId, tipo, extensoes) {
  if (valor === null || valor === '') return null;
  const [pasta, arquivo, ...resto] = String(valor).split('/');
  const formato = new RegExp(`^${tipo}-[a-z0-9]{1,30}\\.(${extensoes})$`);
  return pasta === usuarioId && !resto.length && formato.test(arquivo) ? `${pasta}/${arquivo}` : undefined;
}

export function validarPerfil(corpo = {}, usuarioId = '') {
  const erros = {};
  const dados = {};

  if (corpo.nome !== undefined) {
    const nome = limparTexto(corpo.nome, { maximo: 120 });
    if (nome.length < 2) erros.nome = 'Informe seu nome.';
    dados.nome = nome;
  }
  if (corpo.avatar_avela !== undefined) {
    if (!AVATARES.includes(corpo.avatar_avela)) erros.avatar_avela = 'Avatar inválido.';
    dados.avatar_avela = corpo.avatar_avela;
  }
  if (corpo.foto !== undefined) {
    dados.foto = caminhoDeImagem(corpo.foto, usuarioId, 'foto', 'jpg');
    if (dados.foto === undefined) erros.foto = 'Foto inválida. Envie de novo.';
  }
  if (corpo.fundo !== undefined) {
    if (!FUNDOS.includes(corpo.fundo)) erros.fundo = 'Fundo inválido.';
    const comImagem = corpo.fundo === 'imagem';
    dados.fundo = corpo.fundo;
    dados.fundo_imagem = comImagem ? caminhoDeImagem(corpo.fundo_imagem ?? null, usuarioId, 'fundo', 'jpg|gif') : null;
    dados.fundo_quadro = comImagem ? caminhoDeImagem(corpo.fundo_quadro ?? null, usuarioId, 'quadro', 'jpg') : null;
    if ((comImagem && !dados.fundo_imagem) || dados.fundo_quadro === undefined) erros.fundo = 'Imagem de fundo inválida. Envie de novo.';
    const altura = Number(corpo.fundo_altura ?? 50);
    dados.fundo_altura = Number.isFinite(altura) ? Math.min(100, Math.max(0, Math.round(altura))) : 50;
  }
  if (corpo.fundo_luz !== undefined) {
    const luz = Number(corpo.fundo_luz);
    dados.fundo_luz = Number.isFinite(luz) ? Math.min(80, Math.max(-80, Math.round(luz))) : 0;
  }

  if (Object.keys(erros).length) throw dadosInvalidos(erros);
  if (!Object.keys(dados).length) throw dadosInvalidos({ geral: 'Nada para atualizar.' });
  return dados;
}

// ---------------------------------------------------------------------
// GESTÃO DE USUÁRIOS PELO ADMIN (RF06)
// ---------------------------------------------------------------------
export function validarAlteracaoUsuario(corpo = {}) {
  const erros = {};
  const dados = {};

  if (corpo.cargo !== undefined) {
    if (!CARGOS.includes(corpo.cargo)) erros.cargo = 'Cargo inválido.';
    dados.cargo = corpo.cargo;
  }
  if (corpo.ativo !== undefined) {
    if (typeof corpo.ativo !== 'boolean') erros.ativo = 'Valor inválido.';
    dados.ativo = corpo.ativo;
  }

  if (Object.keys(erros).length) throw dadosInvalidos(erros);
  if (!Object.keys(dados).length) throw dadosInvalidos({ geral: 'Nada para atualizar.' });
  return dados;
}
