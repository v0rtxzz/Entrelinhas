// =====================================================================
// LEITOR — funções puras (sem React)
// * Grifos: transforma o texto de um bloco em pedaços com/sem marcação
// * Seleção: descobre (bloco, posição) de um ponto selecionado na tela
// * Progresso: calcula o percentual lido a partir de (capítulo, bloco)
// * Ajustes e progresso local: guardados no navegador (localStorage)
// =====================================================================

/**
 * Divide o texto de um bloco em pedaços para desenhar os grifos.
 * Devolve [{ texto, grifo|null }]. Se dois grifos se sobrepõem, vale o
 * mais recente (o último da lista).
 */
export function pedacosDoBloco(texto, indiceBloco, grifosDoCapitulo) {
  const faixas = [];
  for (const g of grifosDoCapitulo) {
    if (indiceBloco < g.bloco_inicio || indiceBloco > g.bloco_fim) continue;
    const inicio = indiceBloco === g.bloco_inicio ? g.offset_inicio : 0;
    const fim = indiceBloco === g.bloco_fim ? g.offset_fim : texto.length;
    if (fim > inicio) faixas.push({ inicio: Math.max(0, inicio), fim: Math.min(texto.length, fim), grifo: g });
  }
  if (!faixas.length) return [{ texto, grifo: null }];

  const cortes = new Set([0, texto.length]);
  faixas.forEach((f) => {
    cortes.add(f.inicio);
    cortes.add(f.fim);
  });
  const pontos = [...cortes].sort((a, b) => a - b);
  const pedacos = [];
  for (let i = 0; i < pontos.length - 1; i += 1) {
    const [a, b] = [pontos[i], pontos[i + 1]];
    if (b <= a) continue;
    let grifo = null;
    for (const f of faixas) if (f.inicio <= a && f.fim >= b) grifo = f.grifo;
    const anterior = pedacos[pedacos.length - 1];
    if (anterior && anterior.grifo === grifo) anterior.texto += texto.slice(a, b);
    else pedacos.push({ texto: texto.slice(a, b), grifo });
  }
  return pedacos;
}

/** Posição (em caracteres) de um ponto (nó, offset) dentro do elemento do bloco. */
function posicaoNoBloco(elBloco, no, offset) {
  const faixa = document.createRange();
  faixa.selectNodeContents(elBloco);
  faixa.setEnd(no, offset);
  return faixa.toString().length;
}

/**
 * Converte a seleção atual do navegador em um trecho do capítulo:
 * { bloco_inicio, offset_inicio, bloco_fim, offset_fim, texto, retangulo }
 * ou null se a seleção não estiver dentro do texto do livro.
 */
export function trechoSelecionado(raiz) {
  const sel = window.getSelection();
  if (!sel || sel.isCollapsed || !sel.rangeCount) return null;
  const faixa = sel.getRangeAt(0);
  if (!raiz.contains(faixa.commonAncestorContainer)) return null;

  const blocoDe = (no) => (no.nodeType === 1 ? no : no.parentElement)?.closest('[data-bloco]');
  let elInicio = blocoDe(faixa.startContainer);
  let elFim = blocoDe(faixa.endContainer);
  let pInicio;
  let pFim;

  // Seleção começando/terminando fora de um bloco (ex.: no espaço entre parágrafos)
  if (!elInicio) {
    elInicio = [...raiz.querySelectorAll('[data-bloco]')].find((el) => faixa.intersectsNode(el));
    pInicio = 0;
  } else pInicio = posicaoNoBloco(elInicio, faixa.startContainer, faixa.startOffset);
  if (!elFim) {
    elFim = [...raiz.querySelectorAll('[data-bloco]')].reverse().find((el) => faixa.intersectsNode(el));
    pFim = elFim ? elFim.textContent.length : 0;
  } else pFim = posicaoNoBloco(elFim, faixa.endContainer, faixa.endOffset);
  if (!elInicio || !elFim) return null;

  const blocoInicio = Number(elInicio.dataset.bloco);
  const blocoFim = Number(elFim.dataset.bloco);
  if (blocoFim < blocoInicio || (blocoFim === blocoInicio && pFim <= pInicio)) return null;

  const texto = faixa.toString().replace(/\s+/g, ' ').trim();
  if (!texto) return null;

  // Em colunas, o 1º retângulo pode estar na página escondida ao lado:
  // usa o primeiro que aparece dentro da área visível do livro
  const area = (raiz.parentElement || raiz).getBoundingClientRect();
  const visiveis = [...faixa.getClientRects()].filter(
    (r) => r.width > 1 && r.right > area.left + 1 && r.left < area.right - 1,
  );
  const retangulo = visiveis[0] || faixa.getBoundingClientRect();

  return {
    bloco_inicio: blocoInicio,
    offset_inicio: pInicio,
    bloco_fim: blocoFim,
    offset_fim: pFim,
    texto: texto.slice(0, 3000),
    retangulo: { top: retangulo.top, left: retangulo.left, width: retangulo.width, bottom: retangulo.bottom },
  };
}

/** Prepara contas para o percentual: caracteres acumulados por capítulo/bloco. */
export function mapaDeTamanhos(capitulos) {
  let total = 0;
  const antesDoCapitulo = [];
  const acumuladoPorBloco = capitulos.map((c) => {
    antesDoCapitulo.push(total);
    let soma = 0;
    const lista = c.blocos.map((b) => {
      const antes = soma;
      soma += b[1].length;
      return antes;
    });
    total += soma;
    return lista;
  });
  return { total: Math.max(1, total), antesDoCapitulo, acumuladoPorBloco };
}

export function percentualLido(mapa, capitulo, bloco) {
  const antes = (mapa.antesDoCapitulo[capitulo] || 0) + (mapa.acumuladoPorBloco[capitulo]?.[bloco] || 0);
  return Math.min(100, Math.max(0, (antes / mapa.total) * 100));
}

/** O contrário de percentualLido: capítulo e bloco mais próximos de um percentual. */
export function posicaoDoPercentual(mapa, percentual) {
  const alvo = (percentual / 100) * mapa.total + 0.5;
  let capitulo = 0;
  while (capitulo + 1 < mapa.antesDoCapitulo.length && mapa.antesDoCapitulo[capitulo + 1] <= alvo) capitulo++;
  const blocos = mapa.acumuladoPorBloco[capitulo] || [];
  let bloco = 0;
  while (bloco + 1 < blocos.length && mapa.antesDoCapitulo[capitulo] + blocos[bloco + 1] <= alvo) bloco++;
  return { capitulo, bloco };
}

// ---------------------------------------------------------------------
// Navegador (localStorage) — sempre dentro de try/catch
// ---------------------------------------------------------------------
const CHAVE_AJUSTES = 'entrelinhas:leitor:ajustes';
export const AJUSTES_PADRAO = {
  tamanho: 19,
  tema: 'papel',
  fonte: 'serifada',
  espacamento: 'normal',
  largura: 'media',
  alinhamento: 'justificado',
  duasPaginas: true,
};
export const LIMITES_TAMANHO = { min: 14, max: 32 };
const VALIDOS = {
  tema: ['papel', 'sepia', 'cinza', 'noite', 'preto'],
  fonte: ['serifada', 'classica', 'sem-serifa'],
  espacamento: ['compacto', 'normal', 'amplo'],
  largura: ['estreita', 'media', 'larga'],
  alinhamento: ['justificado', 'esquerda'],
};

export function lerAjustes() {
  try {
    const salvos = JSON.parse(localStorage.getItem(CHAVE_AJUSTES) || '{}');
    const a = { ...AJUSTES_PADRAO };
    for (const [k, lista] of Object.entries(VALIDOS)) if (lista.includes(salvos[k])) a[k] = salvos[k];
    const n = Number(salvos.tamanho);
    if (Number.isFinite(n)) a.tamanho = Math.min(LIMITES_TAMANHO.max, Math.max(LIMITES_TAMANHO.min, Math.round(n)));
    if (typeof salvos.duasPaginas === 'boolean') a.duasPaginas = salvos.duasPaginas;
    return a;
  } catch {
    return { ...AJUSTES_PADRAO };
  }
}

export function guardarAjustes(ajustes) {
  try {
    localStorage.setItem(CHAVE_AJUSTES, JSON.stringify(ajustes));
  } catch {
    // sem armazenamento: os ajustes valem só nesta visita
  }
}

/** Leitor de páginas originais: { modo: 'texto'|'paginas', invertido } por livro. */
/** Nome do arquivo e das lembranças no navegador: "12" ou, numa série, "12-v3". */
export function chaveDoArquivo(livroId, volume) {
  return volume ? `${livroId}-v${volume}` : String(livroId);
}

export function lerPreferenciaPaginas(livroId) {
  try {
    return JSON.parse(localStorage.getItem(`entrelinhas:paginas:${livroId}`) || '{}') || {};
  } catch {
    return {};
  }
}

export function guardarPreferenciaPaginas(livroId, dados) {
  try {
    localStorage.setItem(`entrelinhas:paginas:${livroId}`, JSON.stringify({ ...lerPreferenciaPaginas(livroId), ...dados }));
  } catch {
    // sem armazenamento local
  }
}

export function lerProgressoLocal(livroId) {
  try {
    return JSON.parse(localStorage.getItem(`entrelinhas:progresso:${livroId}`) || 'null');
  } catch {
    return null;
  }
}

export function guardarProgressoLocal(livroId, posicao) {
  try {
    localStorage.setItem(`entrelinhas:progresso:${livroId}`, JSON.stringify({ ...posicao, updated_at: new Date().toISOString() }));
  } catch {
    // sem armazenamento local
  }
}
