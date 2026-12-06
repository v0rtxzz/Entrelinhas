// =====================================================================
// CONVERTER PDF/EPUB → TEXTO DO LEITOR
// ---------------------------------------------------------------------
// O leitor do site trabalha com { capitulos: [{ titulo, blocos }] },
// onde cada bloco é [tipo, texto] ('p' parágrafo, 'h' subtítulo).
// Aqui o arquivo que a pessoa enviou vira esse formato, no próprio
// navegador — assim páginas, grifos, progresso e ajustes funcionam igual.
// As bibliotecas (pdf.js e JSZip) só são baixadas quando alguém usa.
//
// PDF "difícil": muitos PDFs têm fontes sem a tabela que diz qual letra
// é qual (o texto sai como "!#$ % & )*"), e PDFs escaneados não têm texto
// nenhum. Por isso cada página é conferida: se o texto não parece
// português/inglês de verdade, a página é desenhada como imagem e lida
// por OCR (tesseract.js), também aqui no navegador. Os arquivos do OCR
// ficam em /ocr no próprio site (copiados no build por scripts/copiar-ocr.mjs).
// =====================================================================

const TAMANHO_MAXIMO = 80 * 1024 * 1024; // 80 MB
// OCR é lento (alguns segundos por página): acima disto pedimos outro formato
export const LIMITE_PAGINAS_OCR = 150;
// Tempo medido no teste: ~3,2 s por página com um "leitor"; dois em paralelo ≈ metade
const SEGUNDOS_POR_PAGINA = 3.2;
const SEGUNDOS_PARA_COMECAR = 5; // baixar o motor e o idioma na primeira vez

/** Erro de "a pessoa clicou em Parar". */
export const foiInterrompido = (erro) => erro?.name === 'AbortError';
function checarParada(signal) {
  if (signal?.aborted) throw new DOMException('Leitura do arquivo interrompida.', 'AbortError');
}

/** "menos de 1 minuto", "cerca de 1 minuto", "cerca de 4 minutos" */
export function formatarTempo(segundos) {
  if (segundos < 60) return 'menos de 1 minuto';
  const min = Math.round(segundos / 60);
  return `cerca de ${min} ${min === 1 ? 'minuto' : 'minutos'}`;
}

/** Quantos "leitores" de OCR rodam juntos neste aparelho. */
const leitoresOcr = (paginas) => Math.min(paginas, (navigator.hardwareConcurrency || 2) >= 4 ? 2 : 1);

/** Estimativa (em segundos) para ler N páginas por OCR neste aparelho. */
export function estimarOcr(paginas) {
  return SEGUNDOS_PARA_COMECAR + (paginas * SEGUNDOS_POR_PAGINA) / Math.max(1, leitoresOcr(paginas));
}

const espacos = (t) => t.replace(/­/g, '').replace(/\s+/g, ' ').trim();

/**
 * Quanto do texto parece palavra de verdade (0 a 1). Texto bom fica acima
 * de 0,8; texto com codificação quebrada fica bem abaixo de 0,5.
 */
export function legibilidade(texto) {
  const semEspaco = texto.replace(/\s/g, '').length;
  if (!semEspaco) return 0;
  let bom = 0;
  for (const pedaco of texto.split(/\s+/)) {
    const palavra = pedaco.replace(/^[^\p{L}\p{N}]+|[^\p{L}\p{N}]+$/gu, '');
    if (/^\d+([.,]\d+)*$/.test(palavra)) bom += pedaco.length;
    else if (
      palavra.length >= 2 &&
      /^[\p{L}'’-]+$/u.test(palavra) &&
      /[aeiouyáéíóúâêôãõàü]/i.test(palavra) &&
      !/[^aeiouyáéíóúâêôãõàü'’-]{6}/i.test(palavra) // 6 consoantes seguidas não é palavra
    )
      bom += pedaco.length;
    else if (/^\p{L}[.,;:!?»"”)]*$/u.test(pedaco) && /^[aeoéàyAEOÉÀY]/.test(pedaco)) bom += pedaco.length; // "a", "e", "o"…
  }
  return bom / semEspaco;
}

/**
 * Recebe um File e devolve { titulo, capitulos }.
 * aoProgredir(0..1, mensagem?) é opcional.
 * opcoes.signal (AbortSignal): ao abortar, para tudo (inclusive o OCR) e
 * rejeita com um erro de nome "AbortError" — veja foiInterrompido().
 */
export async function converterArquivo(arquivo, aoProgredir = () => {}, { signal } = {}) {
  checarParada(signal);
  if (arquivo.size > TAMANHO_MAXIMO) throw new Error('O arquivo é grande demais (máximo de 80 MB).');
  const nome = arquivo.name.toLowerCase();
  let resultado;
  if (nome.endsWith('.epub') || arquivo.type === 'application/epub+zip') {
    resultado = await converterEpub(arquivo, aoProgredir, signal);
  } else if (nome.endsWith('.pdf') || arquivo.type === 'application/pdf') {
    resultado = await converterPdf(arquivo, aoProgredir, signal);
  } else {
    throw new Error('Envie um arquivo PDF ou EPUB.');
  }
  checarParada(signal);
  const capitulos = resultado.capitulos.filter((c) => c.blocos.length);
  const total = capitulos.reduce((s, c) => s + c.blocos.reduce((t, b) => t + b[1].length, 0), 0);
  if (!capitulos.length || total < 500) {
    throw new Error(
      'Não conseguimos tirar texto deste arquivo. Confira se o PDF abre normalmente no seu computador e tente de novo.',
    );
  }
  return { versao: 1, fonte: 'arquivo-pessoal', origem: arquivo.name, titulo: resultado.titulo, capitulos };
}

// ---------------------------------------------------------------------
// EPUB: um .zip com páginas XHTML na ordem do "spine"
// ---------------------------------------------------------------------
const BLOCOS = new Set([
  'P',
  'DIV',
  'LI',
  'BLOCKQUOTE',
  'H1',
  'H2',
  'H3',
  'H4',
  'H5',
  'H6',
  'PRE',
  'DD',
  'DT',
  'FIGCAPTION',
  'TD',
]);
const IGNORAR = new Set(['SCRIPT', 'STYLE', 'NAV', 'svg', 'SVG', 'HEAD', 'TITLE']);

function blocosDoHtml(raiz) {
  const blocos = [];
  const visitar = (no) => {
    for (const filho of no.children) {
      const tag = filho.tagName.toUpperCase();
      if (IGNORAR.has(tag)) continue;
      const temBlocoDentro = [...filho.children].some((c) => BLOCOS.has(c.tagName.toUpperCase()));
      if (BLOCOS.has(tag) && !temBlocoDentro) {
        const texto = espacos(filho.textContent || '');
        if (texto) blocos.push([/^H[1-6]$/.test(tag) ? 'h' : 'p', texto]);
      } else {
        visitar(filho);
      }
    }
  };
  visitar(raiz);
  return blocos;
}

function resolver(base, relativo) {
  const partes = (base.includes('/') ? base.slice(0, base.lastIndexOf('/') + 1) : '') + relativo;
  const saida = [];
  for (const p of decodeURIComponent(partes.split('#')[0]).split('/')) {
    if (p === '..') saida.pop();
    else if (p && p !== '.') saida.push(p);
  }
  return saida.join('/');
}

async function converterEpub(arquivo, aoProgredir, signal) {
  const { default: JSZip } = await import('jszip');
  const zip = await JSZip.loadAsync(arquivo).catch(() => {
    throw new Error('Não foi possível abrir este EPUB.');
  });
  const xml = (texto) => new DOMParser().parseFromString(texto, 'application/xml');
  const ler = async (caminho) => {
    const f = zip.file(caminho);
    if (!f) return null;
    return f.async('string');
  };

  const container = await ler('META-INF/container.xml');
  if (!container) throw new Error('Este EPUB está incompleto.');
  const caminhoOpf = xml(container).querySelector('rootfile')?.getAttribute('full-path');
  const opf = xml((await ler(caminhoOpf)) || '');
  if (opf.querySelector('encryption') || zip.file('META-INF/encryption.xml')) {
    const enc = await ler('META-INF/encryption.xml');
    if (enc && /EncryptedData/.test(enc) && !/fonts?\//i.test(enc)) {
      throw new Error('Este EPUB tem proteção (DRM) e não pode ser aberto fora do aplicativo da loja.');
    }
  }
  const titulo = espacos(opf.querySelector('metadata > title, title')?.textContent || '');
  const itens = {};
  opf.querySelectorAll('manifest > item').forEach((i) => {
    itens[i.getAttribute('id')] = {
      href: resolver(caminhoOpf, i.getAttribute('href')),
      tipo: i.getAttribute('media-type'),
    };
  });

  // Títulos do sumário (nav do EPUB 3 ou toc.ncx do EPUB 2)
  const titulos = {};
  const nav = Object.values(itens).find((i) => /nav/.test(i.href) && i.tipo === 'application/xhtml+xml');
  const ncx = Object.values(itens).find((i) => i.tipo === 'application/x-dtbncx+xml');
  try {
    if (ncx) {
      xml((await ler(ncx.href)) || '')
        .querySelectorAll('navPoint')
        .forEach((p) => {
          const src = p.querySelector('content')?.getAttribute('src');
          const t = espacos(p.querySelector('navLabel')?.textContent || '');
          const alvo = src && resolver(ncx.href, src);
          if (alvo && t && !titulos[alvo]) titulos[alvo] = t;
        });
    } else if (nav) {
      const doc = new DOMParser().parseFromString((await ler(nav.href)) || '', 'text/html');
      doc.querySelectorAll('nav a[href]').forEach((a) => {
        const alvo = resolver(nav.href, a.getAttribute('href'));
        const t = espacos(a.textContent || '');
        if (t && !titulos[alvo]) titulos[alvo] = t;
      });
    }
  } catch {
    /* sem sumário: usamos o primeiro título de cada parte */
  }

  const spine = [...opf.querySelectorAll('spine > itemref')].map((r) => itens[r.getAttribute('idref')]).filter(Boolean);
  const capitulos = [];
  for (let n = 0; n < spine.length; n++) {
    checarParada(signal);
    aoProgredir(n / spine.length);
    const html = await ler(spine[n].href);
    if (!html) continue;
    const doc = new DOMParser().parseFromString(html, 'text/html');
    const blocos = blocosDoHtml(doc.body || doc.documentElement);
    if (!blocos.length) continue;
    let tituloCap = titulos[spine[n].href];
    if (!tituloCap && blocos[0][0] === 'h') tituloCap = blocos[0][1];
    if (blocos[0][0] === 'h' && blocos[0][1] === tituloCap) blocos.shift();
    // Partes muito curtas sem título (ex.: dedicatória) se juntam à anterior
    if (!tituloCap && capitulos.length && blocos.length < 4) {
      capitulos[capitulos.length - 1].blocos.push(...blocos);
      continue;
    }
    capitulos.push({ titulo: tituloCap || `Parte ${capitulos.length + 1}`, blocos });
  }
  aoProgredir(1);
  return { titulo, capitulos };
}

// ---------------------------------------------------------------------
// PDF: extrai o texto de cada página e remonta os parágrafos
// ---------------------------------------------------------------------
async function converterPdf(arquivo, aoProgredir, signal) {
  const pdfjs = await import('pdfjs-dist');
  pdfjs.GlobalWorkerOptions.workerSrc = new URL('pdfjs-dist/build/pdf.worker.min.mjs', import.meta.url).toString();
  let pdf;
  try {
    pdf = await pdfjs.getDocument({ data: new Uint8Array(await arquivo.arrayBuffer()) }).promise;
  } catch (e) {
    if (e?.name === 'PasswordException') throw new Error('Este PDF tem senha e não pode ser aberto aqui.');
    throw new Error('Não foi possível abrir este PDF.');
  }
  try {
    return await extrairDoPdf(pdf, aoProgredir, signal);
  } finally {
    pdf.destroy().catch(() => {}); // libera a memória mesmo se a pessoa parar
  }
}

async function extrairDoPdf(pdf, aoProgredir, signal) {
  // 1) Linhas de cada página (agrupando pedaços pela altura)
  const paginas = [];
  const precisaOcr = [];
  for (let n = 1; n <= pdf.numPages; n++) {
    checarParada(signal);
    aoProgredir(((n - 1) / pdf.numPages) * 0.15, 'Lendo o PDF…');
    const pagina = await pdf.getPage(n);
    const conteudo = await pagina.getTextContent();
    const linhas = [];
    for (const item of conteudo.items) {
      if (!item.str) continue;
      const y = item.transform[5];
      const x = item.transform[4];
      const altura = Math.abs(item.transform[3]) || item.height || 10;
      let linha = linhas.find((l) => Math.abs(l.y - y) < altura * 0.5);
      if (!linha) {
        linha = { y, x, altura, partes: [] };
        linhas.push(linha);
      }
      linha.x = Math.min(linha.x, x);
      linha.partes.push({ x, s: item.str });
    }
    linhas.sort((a, b) => b.y - a.y);
    const prontas = linhas
      .map((l) => ({
        ...l,
        texto: espacos(
          l.partes
            .sort((a, b) => a.x - b.x)
            .map((p) => p.s)
            .join(' '),
        ),
      }))
      .filter((l) => l.texto);
    paginas.push(prontas);
    // texto embaralhado (fonte sem mapa de letras) ou página só com imagem
    const texto = prontas.map((l) => l.texto).join(' ');
    if (texto.replace(/\s/g, '').length < 40 || legibilidade(texto) < 0.6) precisaOcr.push(n - 1);
    pagina.cleanup();
  }

  // 1b) OCR nas páginas que precisam (desenha a página e reconhece as letras)
  if (precisaOcr.length) {
    const total = precisaOcr.length;
    if (total > LIMITE_PAGINAS_OCR) {
      throw new Error(
        `Este PDF tem ${total} páginas sem texto pronto (escaneadas ou com as letras embaralhadas). ` +
          `O site lê no máximo ${LIMITE_PAGINAS_OCR} páginas desse tipo por arquivo. ` +
          'Envie o livro em EPUB ou um PDF com texto (em que dá para selecionar e copiar as palavras).',
      );
    }
    // antes de começar: quantas páginas e quanto tempo deve levar
    aoProgredir(
      0.15,
      `Reconhecendo o texto: ${total} ${total === 1 ? 'página' : 'páginas'} para ler como imagem · ${formatarTempo(estimarOcr(total))}`,
    );
    const inicio = Date.now();
    await lerComOcr(pdf, precisaOcr, paginas, signal, (feitas) => {
      // com as primeiras páginas prontas, a estimativa passa a usar a velocidade real
      const restante = feitas > 0 ? ((Date.now() - inicio) / 1000 / feitas) * (total - feitas) : estimarOcr(total);
      aoProgredir(
        0.15 + (feitas / total) * 0.83,
        feitas < total
          ? `Reconhecendo o texto: página ${feitas + 1} de ${total} · falta ${formatarTempo(restante)}`
          : 'Montando os capítulos…',
      );
    });
  }

  // 2) Cabeçalhos e rodapés que se repetem (título do livro, nº de página)
  const chave = (t) => t.replace(/\d+/g, '#').toLowerCase();
  const contagem = {};
  paginas.forEach((ls) => {
    const pontas = new Set(
      [ls[0], ls[1], ls[ls.length - 1], ls[ls.length - 2]].filter(Boolean).map((l) => chave(l.texto)),
    );
    pontas.forEach((k) => (contagem[k] = (contagem[k] || 0) + 1));
  });
  const repetidas = new Set(
    Object.entries(contagem)
      .filter(([, c]) => c >= Math.max(3, paginas.length * 0.3))
      .map(([k]) => k),
  );
  const ehLixo = (l, i, ls) =>
    /^[\divxlc\s.\-–—|]+$/i.test(l.texto) ||
    ((i < 2 || i >= ls.length - 2) && repetidas.has(chave(l.texto))) ||
    (l.texto.length > 3 && legibilidade(l.texto) < 0.3); // restos ilegíveis

  // 3) Parágrafos: quebra quando há espaço maior entre linhas ou recuo
  const textoPorPagina = paginas.map((ls) => {
    const limpas = ls.filter((l, i) => !ehLixo(l, i, ls));
    const passos = limpas
      .slice(1)
      .map((l, i) => limpas[i].y - l.y)
      .filter((d) => d > 0)
      .sort((a, b) => a - b);
    const passoNormal = passos[Math.floor(passos.length / 2)] || 14;
    const xs = limpas.map((l) => l.x).sort((a, b) => a - b);
    const margem = xs[Math.floor(xs.length * 0.2)] ?? 0;
    const pars = [];
    let atual = '';
    let nLinhas = 0;
    const fechar = (proxima) => {
      if (!atual) return;
      // uma linha sozinha com cara de título vira divisão de capítulo
      pars.push({ t: atual, titulo: nLinhas === 1 && pareceTitulo(atual) && (!proxima || !/^[a-zà-ú]/.test(proxima)) });
      atual = '';
      nLinhas = 0;
    };
    limpas.forEach((l, i) => {
      const anterior = limpas[i - 1];
      const novo =
        !anterior ||
        anterior.y - l.y > passoNormal * 1.45 ||
        (l.x - margem > l.altura * 0.8 && /[.!?:»"”…]$/.test(anterior.texto)) ||
        (nLinhas === 1 && pareceTitulo(atual)) ||
        pareceTitulo(l.texto, true);
      if (novo) fechar(l.texto);
      atual = !atual ? l.texto : /-$/.test(atual) ? atual.slice(0, -1) + l.texto : `${atual} ${l.texto}`;
      nLinhas++;
    });
    fechar();
    return pars;
  });

  // 4) Capítulos pelo sumário do PDF; sem sumário, de 12 em 12 páginas
  let marcos = [];
  try {
    const sumario = (await pdf.getOutline()) || [];
    for (const item of sumario) {
      let destino = item.dest;
      if (typeof destino === 'string') destino = await pdf.getDestination(destino);
      if (!Array.isArray(destino)) continue;
      const indice = await pdf.getPageIndex(destino[0]);
      marcos.push({ titulo: espacos(item.title || ''), pagina: indice });
    }
  } catch {
    marcos = [];
  }
  marcos = marcos.filter((m, i, arr) => m.titulo && (i === 0 || m.pagina > arr[i - 1].pagina));

  // Junta os parágrafos de um trecho de páginas, emendando os que continuam na página seguinte
  const juntar = (de, ate) => {
    const pars = [];
    for (let p = de; p < ate; p++) {
      textoPorPagina[p].forEach((par, j) => {
        const ultimo = pars[pars.length - 1];
        if (
          j === 0 &&
          ultimo &&
          !ultimo.titulo &&
          !par.titulo &&
          !/[.!?:»"”…)]$/.test(ultimo.t) &&
          /^[a-zà-ú]/.test(par.t)
        ) {
          ultimo.t = /-$/.test(ultimo.t) ? ultimo.t.slice(0, -1) + par.t : `${ultimo.t} ${par.t}`;
        } else {
          pars.push({ ...par });
        }
      });
    }
    return pars;
  };
  const norm = (t) => t.toLowerCase().replace(/[^\p{L}\p{N}]/gu, '');

  let capitulos;
  if (marcos.length >= 2) {
    // a) o PDF tem sumário: usa ele
    if (marcos[0].pagina > 0) marcos.unshift({ titulo: 'Início', pagina: 0 });
    capitulos = marcos.map((m, i) => {
      const pars = juntar(m.pagina, marcos[i + 1]?.pagina ?? paginas.length);
      if (pars.length && norm(pars[0].t) === norm(m.titulo)) pars.shift();
      return { titulo: m.titulo, blocos: pars.map((x) => [x.titulo ? 'h' : 'p', x.t]) };
    });
  } else {
    // b) sem sumário: divide nos títulos encontrados no texto
    const todos = juntar(0, paginas.length);
    const partes = [];
    let atual = { titulo: 'Início', blocos: [] };
    todos.forEach((x, i) => {
      if (x.titulo) {
        if (todos[i - 1]?.titulo && !atual.blocos.length) {
          // título repetido ("Capítulo I" + "Capitulo I.") ou em duas linhas
          const palavra = (t) => semAcento(t.split(/\s+/)[0] || '');
          if (palavra(atual.titulo) === palavra(x.t)) {
            // as duas linhas dizem "Capítulo …": fica a mais limpa
            const limpo = /^\p{L}+\s+([IVXLC]+|\d+)\.?$/u;
            atual.titulo = [atual.titulo, x.t].find((t) => limpo.test(t)) || x.t;
          } else if (semAcento(atual.titulo) !== semAcento(x.t)) atual.titulo = `${atual.titulo} · ${x.t}`;
          return;
        }
        if (atual.blocos.length || atual.titulo !== 'Início') partes.push(atual);
        atual = { titulo: x.t, blocos: [] };
      } else {
        atual.blocos.push(['p', x.t]);
      }
    });
    partes.push(atual);
    // capítulos muito curtos (folha de rosto, epígrafe) entram no próximo
    const letras = (c) => c.blocos.reduce((t, b) => t + b[1].length, 0);
    const finais = [];
    partes.forEach((c) => {
      const anterior = finais[finais.length - 1];
      if (anterior && letras(anterior) < 400) {
        anterior.blocos.push(['h', c.titulo], ...c.blocos);
        if (anterior.titulo === 'Início') anterior.titulo = c.titulo;
      } else finais.push(c);
    });
    const bons = finais.filter((c) => c.blocos.length);
    if (bons.length >= 2 && bons.length <= Math.max(3, paginas.length)) {
      capitulos = bons.map((c) => ({ ...c, titulo: capitalizar(c.titulo).replace(/\.$/, '') }));
    } else {
      // c) nada parecido com capítulo: de 12 em 12 páginas
      capitulos = [];
      for (let p = 0; p < paginas.length; p += 12) {
        const fim = Math.min(p + 12, paginas.length);
        capitulos.push({ titulo: `Páginas ${p + 1}–${fim}`, blocos: juntar(p, fim).map((x) => ['p', x.t]) });
      }
    }
  }

  aoProgredir(1);
  const info = await pdf.getMetadata().catch(() => null);
  return { titulo: espacos(info?.info?.Title || ''), capitulos };
}

// Linha que parece título de capítulo
const PALAVRAS_TITULO =
  /^(cap[íi]tulo|parte|livro|pref[áa]cio|introdu[çc][ãa]o|pr[óo]logo|ep[íi]logo|conclus[ãa]o|ap[êe]ndice|nota|notas|posf[áa]cio|sum[áa]rio|chapter|part|preface|introduction|prologue|epilogue)\b/i;
function pareceTitulo(texto, forte = false) {
  const t = texto.trim();
  if (t.length < 3 || t.length > 80 || /[,;]$/.test(t) || legibilidade(t) < 0.7) return false;
  if (PALAVRAS_TITULO.test(t) && t.split(/\s+/).length <= 10) return true;
  if (/^[IVXLC]+\s*[.—–-]\s*\S/.test(t) || /^[IVXLC]+$/.test(t)) return true;
  if (forte) return false;
  const letras = t.replace(/[^\p{L}]/gu, '');
  const maiusculas = t.replace(/[^\p{Lu}]/gu, '');
  return letras.length >= 4 && maiusculas.length / letras.length > 0.85 && t.split(/\s+/).length <= 9;
}
const capitalizar = (t) =>
  t
    .replace(/\p{Lu}{2,}/gu, (p) => (/^[IVXLC]+$/.test(p) ? p : p.charAt(0) + p.slice(1).toLowerCase()))
    .replace(/^\p{Ll}/u, (c) => c.toUpperCase());
const semAcento = (t) =>
  t
    .normalize('NFD')
    .replace(/[^\p{L}\p{N}]/gu, '')
    .toLowerCase();

// ---------------------------------------------------------------------
// OCR: desenha cada página num canvas e reconhece o texto (português).
// Devolve as linhas no mesmo formato do pdf.js ({ y, x, altura, texto }),
// com y negativo porque na imagem o y cresce para baixo.
// ---------------------------------------------------------------------
async function lerComOcr(pdf, indices, paginas, signal, aoAvancar) {
  const { createWorker } = await import('tesseract.js');
  checarParada(signal);
  const base = `${window.location.origin}/ocr`;
  const workers = [];
  // "Parar": encerra os leitores na hora (a página em andamento é descartada)
  let pararAgora;
  const parado = new Promise((_, rejeitar) => {
    pararAgora = () => rejeitar(new DOMException('Leitura do arquivo interrompida.', 'AbortError'));
  });
  parado.catch(() => {}); // evita aviso de promessa sem tratamento
  const aoParar = () => {
    workers.forEach((w) => w.terminate().catch(() => {}));
    pararAgora();
  };
  signal?.addEventListener('abort', aoParar, { once: true });
  const ouParar = (promessa) => Promise.race([promessa, parado]);

  try {
    // dois "leitores" em paralelo quando o aparelho aguenta
    for (let i = 0; i < leitoresOcr(indices.length); i++) {
      try {
        const w = await ouParar(
          createWorker('por', 1, { workerPath: `${base}/worker.min.js`, corePath: base, langPath: base, gzip: true }),
        );
        workers.push(w);
        if (signal?.aborted) w.terminate().catch(() => {});
      } catch (e) {
        if (foiInterrompido(e)) throw e;
        throw new Error('Não foi possível carregar o leitor de imagens (OCR). Confira a internet e tente de novo.');
      }
      checarParada(signal);
    }
    let feitas = 0;
    aoAvancar(0);
    const fila = [...indices];
    await ouParar(
      Promise.all(
        workers.map(async (worker) => {
          while (fila.length && !signal?.aborted) {
            const i = fila.shift();
            const linhas = await ocrDaPagina(pdf, i, worker);
            checarParada(signal);
            paginas[i] = linhas;
            aoAvancar(++feitas);
          }
        }),
      ),
    );
    checarParada(signal);
  } finally {
    signal?.removeEventListener('abort', aoParar);
    await Promise.all(workers.map((w) => w.terminate().catch(() => {})));
  }
}

async function ocrDaPagina(pdf, i, worker) {
  const pagina = await pdf.getPage(i + 1);
  const base1 = pagina.getViewport({ scale: 1 });
  const escala = Math.min(3, Math.max(1.5, 1700 / base1.width));
  const viewport = pagina.getViewport({ scale: escala });
  const canvas = document.createElement('canvas');
  canvas.width = Math.ceil(viewport.width);
  canvas.height = Math.ceil(viewport.height);
  const ctx = canvas.getContext('2d');
  ctx.fillStyle = '#fff';
  ctx.fillRect(0, 0, canvas.width, canvas.height);
  await pagina.render({ canvasContext: ctx, viewport }).promise;
  const { data } = await worker.recognize(canvas, {}, { blocks: true, text: false });
  canvas.width = canvas.height = 0; // libera a memória
  pagina.cleanup();

  const brutas = [];
  for (const bloco of data.blocks || []) {
    for (const paragrafo of bloco.paragraphs || []) {
      for (const linha of paragrafo.lines || []) {
        const texto = corrigirOcr(espacos(linha.text || ''));
        if (!texto || linha.confidence < 35) continue;
        const { x0, x1, y0, y1 } = linha.bbox;
        brutas.push({ y0: y0 / escala, x: x0 / escala, x1: x1 / escala, altura: (y1 - y0) / escala, texto });
      }
    }
  }
  brutas.sort((a, b) => a.y0 - b.y0 || a.x - b.x);
  // pedaços na mesma altura são uma linha só (o OCR às vezes parte títulos grandes)
  const linhas = [];
  for (const l of brutas) {
    const igual = linhas.find((o) => Math.abs(o.y0 - l.y0) < Math.min(o.altura, l.altura) * 0.5);
    if (!igual) {
      linhas.push({ ...l });
      continue;
    }
    const [esq, dir] = igual.x <= l.x ? [igual, l] : [l, igual];
    let texto = `${esq.texto} ${dir.texto}`;
    if (dir.x < esq.x1) {
      // sobrepostos: "Capítulo" + "pítulo I" -> "Capítulo I"
      for (let k = Math.min(esq.texto.length, dir.texto.length); k >= 3; k--) {
        if (esq.texto.endsWith(dir.texto.slice(0, k))) {
          texto = esq.texto + dir.texto.slice(k);
          break;
        }
      }
    }
    Object.assign(igual, { texto, x: esq.x, x1: Math.max(esq.x1, dir.x1), altura: Math.max(esq.altura, dir.altura) });
  }
  return linhas.map((l) => ({ y: -l.y0, x: l.x, altura: l.altura, texto: l.texto })).sort((a, b) => b.y - a.y);
}

// Trocas comuns do OCR em títulos: "Capítulo [." / "Capítulo l" -> "Capítulo I."
const corrigirOcr = (t) =>
  t
    .replace(/^((?:cap[íi]tulo|parte|livro|chapter|part)\s+)[[|l1](?=[\s.:—–-]|$)/i, '$1I')
    .replace(/^((?:cap[íi]tulo|parte|livro)\s+[IVXLC]*)[[|]/i, '$1I');
