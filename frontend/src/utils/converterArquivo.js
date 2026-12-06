// =====================================================================
// CONVERTER PDF/EPUB → TEXTO DO LEITOR
// ---------------------------------------------------------------------
// O leitor do site trabalha com { capitulos: [{ titulo, blocos }] },
// onde cada bloco é [tipo, texto] ('p' parágrafo, 'h' subtítulo).
// Aqui o arquivo que a pessoa enviou vira esse formato, no próprio
// navegador — assim páginas, grifos, progresso e ajustes funcionam igual.
// As bibliotecas (pdf.js e JSZip) só são baixadas quando alguém usa.
// =====================================================================

const TAMANHO_MAXIMO = 80 * 1024 * 1024; // 80 MB

const espacos = (t) => t.replace(/­/g, '').replace(/\s+/g, ' ').trim();

/** Recebe um File e devolve { titulo, capitulos }. aoProgredir(0..1) é opcional. */
export async function converterArquivo(arquivo, aoProgredir = () => {}) {
  if (arquivo.size > TAMANHO_MAXIMO) throw new Error('O arquivo é grande demais (máximo de 80 MB).');
  const nome = arquivo.name.toLowerCase();
  let resultado;
  if (nome.endsWith('.epub') || arquivo.type === 'application/epub+zip') {
    resultado = await converterEpub(arquivo, aoProgredir);
  } else if (nome.endsWith('.pdf') || arquivo.type === 'application/pdf') {
    resultado = await converterPdf(arquivo, aoProgredir);
  } else {
    throw new Error('Envie um arquivo PDF ou EPUB.');
  }
  const capitulos = resultado.capitulos.filter((c) => c.blocos.length);
  const total = capitulos.reduce((s, c) => s + c.blocos.reduce((t, b) => t + b[1].length, 0), 0);
  if (!capitulos.length || total < 500) {
    throw new Error(
      'Não encontramos texto neste arquivo. Se for um PDF escaneado (só imagens), ele não pode ser lido aqui.',
    );
  }
  return { versao: 1, fonte: 'arquivo-pessoal', origem: arquivo.name, titulo: resultado.titulo, capitulos };
}

// ---------------------------------------------------------------------
// EPUB: um .zip com páginas XHTML na ordem do "spine"
// ---------------------------------------------------------------------
const BLOCOS = new Set(['P', 'DIV', 'LI', 'BLOCKQUOTE', 'H1', 'H2', 'H3', 'H4', 'H5', 'H6', 'PRE', 'DD', 'DT', 'FIGCAPTION', 'TD']);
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

async function converterEpub(arquivo, aoProgredir) {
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
    itens[i.getAttribute('id')] = { href: resolver(caminhoOpf, i.getAttribute('href')), tipo: i.getAttribute('media-type') };
  });

  // Títulos do sumário (nav do EPUB 3 ou toc.ncx do EPUB 2)
  const titulos = {};
  const nav = Object.values(itens).find((i) => /nav/.test(i.href) && i.tipo === 'application/xhtml+xml');
  const ncx = Object.values(itens).find((i) => i.tipo === 'application/x-dtbncx+xml');
  try {
    if (ncx) {
      xml((await ler(ncx.href)) || '').querySelectorAll('navPoint').forEach((p) => {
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
async function converterPdf(arquivo, aoProgredir) {
  const pdfjs = await import('pdfjs-dist');
  pdfjs.GlobalWorkerOptions.workerSrc = new URL('pdfjs-dist/build/pdf.worker.min.mjs', import.meta.url).toString();
  let pdf;
  try {
    pdf = await pdfjs.getDocument({ data: new Uint8Array(await arquivo.arrayBuffer()) }).promise;
  } catch (e) {
    if (e?.name === 'PasswordException') throw new Error('Este PDF tem senha e não pode ser aberto aqui.');
    throw new Error('Não foi possível abrir este PDF.');
  }

  // 1) Linhas de cada página (agrupando pedaços pela altura)
  const paginas = [];
  for (let n = 1; n <= pdf.numPages; n++) {
    aoProgredir((n - 1) / pdf.numPages);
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
    paginas.push(
      linhas
        .map((l) => ({ ...l, texto: espacos(l.partes.sort((a, b) => a.x - b.x).map((p) => p.s).join(' ')) }))
        .filter((l) => l.texto),
    );
    pagina.cleanup();
  }

  // 2) Cabeçalhos e rodapés que se repetem (título do livro, nº de página)
  const chave = (t) => t.replace(/\d+/g, '#').toLowerCase();
  const contagem = {};
  paginas.forEach((ls) => {
    const pontas = new Set([ls[0], ls[1], ls[ls.length - 1], ls[ls.length - 2]].filter(Boolean).map((l) => chave(l.texto)));
    pontas.forEach((k) => (contagem[k] = (contagem[k] || 0) + 1));
  });
  const repetidas = new Set(
    Object.entries(contagem)
      .filter(([, c]) => c >= Math.max(3, paginas.length * 0.3))
      .map(([k]) => k),
  );
  const ehLixo = (l, i, ls) =>
    /^[\divxlc\s.\-–—|]+$/i.test(l.texto) || ((i < 2 || i >= ls.length - 2) && repetidas.has(chave(l.texto)));

  // 3) Parágrafos: quebra quando há espaço maior entre linhas ou recuo
  const textoPorPagina = paginas.map((ls) => {
    const limpas = ls.filter((l, i) => !ehLixo(l, i, ls));
    const passos = limpas.slice(1).map((l, i) => limpas[i].y - l.y).filter((d) => d > 0).sort((a, b) => a - b);
    const passoNormal = passos[Math.floor(passos.length / 2)] || 14;
    const xs = limpas.map((l) => l.x).sort((a, b) => a - b);
    const margem = xs[Math.floor(xs.length * 0.2)] ?? 0;
    const pars = [];
    let atual = '';
    limpas.forEach((l, i) => {
      const anterior = limpas[i - 1];
      const novo =
        !anterior ||
        anterior.y - l.y > passoNormal * 1.45 ||
        (l.x - margem > l.altura * 0.8 && /[.!?:»"”…]$/.test(anterior.texto));
      if (novo && atual) {
        pars.push(atual);
        atual = '';
      }
      atual = !atual ? l.texto : /-$/.test(atual) ? atual.slice(0, -1) + l.texto : `${atual} ${l.texto}`;
    });
    if (atual) pars.push(atual);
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
  if (marcos.length < 2) {
    marcos = [];
    for (let p = 0; p < paginas.length; p += 12) {
      marcos.push({ titulo: `Páginas ${p + 1}–${Math.min(p + 12, paginas.length)}`, pagina: p });
    }
  } else if (marcos[0].pagina > 0) {
    marcos.unshift({ titulo: 'Início', pagina: 0 });
  }

  const capitulos = marcos.map((m, i) => {
    const fim = marcos[i + 1]?.pagina ?? paginas.length;
    const pars = [];
    for (let p = m.pagina; p < fim; p++) {
      textoPorPagina[p].forEach((t, j) => {
        // parágrafo que continua na página seguinte (sem ponto final)
        if (j === 0 && pars.length && !/[.!?:»"”…)]$/.test(pars[pars.length - 1]) && /^[a-zà-ú]/.test(t)) {
          pars[pars.length - 1] = pars[pars.length - 1].replace(/-$/, '') + (/-$/.test(pars[pars.length - 1]) ? '' : ' ') + t;
        } else {
          pars.push(t);
        }
      });
    }
    // o título do capítulo costuma aparecer de novo como primeira linha
    const norm = (t) => t.toLowerCase().replace(/[^\p{L}\p{N}]/gu, '');
    if (pars.length && norm(pars[0]) === norm(m.titulo)) pars.shift();
    return { titulo: m.titulo, blocos: pars.map((t) => ['p', t]) };
  });

  aoProgredir(1);
  const info = await pdf.getMetadata().catch(() => null);
  return { titulo: espacos(info?.info?.Title || ''), capitulos };
}
