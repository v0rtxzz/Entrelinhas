// =====================================================================
// PDF — abrir, desenhar páginas e diminuir arquivos grandes
// ---------------------------------------------------------------------
// Usado pelo envio (converterArquivo.js) e pelo leitor de páginas
// originais. O pdf.js só é baixado quando alguém abre um PDF. As fontes
// padrão e as tabelas de letras ficam em /pdfjs (copiadas no build por
// scripts/copiar-ocr.mjs): sem elas, alguns PDFs mostram letras trocadas.
// =====================================================================

/** Maior PDF que o site guarda. O armazenamento recusa acima de 50 MB. */
const LIMITE_GUARDADO = 48 * 1024 * 1024;
/** Até aqui o PDF é guardado exatamente como a pessoa enviou. */
const GUARDAR_IGUAL = 25 * 1024 * 1024;

/** Abre um PDF a partir dos bytes. Quem abre precisa chamar pdf.destroy(). */
export async function abrirPdf(bytes) {
  const pdfjs = await import('pdfjs-dist');
  pdfjs.GlobalWorkerOptions.workerSrc = new URL('pdfjs-dist/build/pdf.worker.min.mjs', import.meta.url).toString();
  const base = `${window.location.origin}/pdfjs`;
  return pdfjs.getDocument({
    data: new Uint8Array(bytes),
    cMapUrl: `${base}/cmaps/`,
    cMapPacked: true,
    standardFontDataUrl: `${base}/standard_fonts/`,
  }).promise;
}

/**
 * Desenha uma página num canvas novo, com fundo branco.
 * O modo "print" continua mesmo com a aba escondida; o normal só anda com a
 * aba à vista, e o envio ficava parado se a pessoa trocasse de aba.
 */
export async function desenharPagina(pagina, escala) {
  const viewport = pagina.getViewport({ scale: escala });
  const canvas = document.createElement('canvas');
  canvas.width = Math.ceil(viewport.width);
  canvas.height = Math.ceil(viewport.height);
  const ctx = canvas.getContext('2d');
  ctx.fillStyle = '#fff';
  ctx.fillRect(0, 0, canvas.width, canvas.height);
  await pagina.render({ canvasContext: ctx, viewport, intent: 'print' }).promise;
  return canvas;
}

/** Página como JPEG, com perto de `area` pontos no total. */
async function paginaEmJpeg(pdf, numero, { area, qualidade }) {
  const pagina = await pdf.getPage(numero);
  const { width, height } = pagina.getViewport({ scale: 1 });
  // tiras compridas (webtoon) são medidas pela largura, senão a letra some
  const escala = height > width * 2.5 ? Math.min(800 / width, 16000 / height) : Math.sqrt(area / (width * height));
  const canvas = await desenharPagina(pagina, escala);
  const medidas = { largura: canvas.width, altura: canvas.height, pontos: [width, height] };
  const blob = await new Promise((pronto) => canvas.toBlob(pronto, 'image/jpeg', qualidade));
  canvas.width = canvas.height = 0; // libera a memória
  pagina.cleanup();
  if (!blob) throw new Error('Este aparelho não conseguiu preparar as páginas. Tente em um computador.');
  return { ...medidas, blob };
}

/** Monta um PDF com uma imagem JPEG por página. */
function pdfDeImagens(imagens, nome) {
  const texto = new TextEncoder();
  const partes = [];
  const posicoes = [];
  let tamanho = 0;
  const por = (parte) => {
    const p = typeof parte === 'string' ? texto.encode(parte) : parte;
    partes.push(p);
    tamanho += p.size ?? p.length;
  };
  const objeto = (n, ...conteudo) => {
    posicoes[n] = tamanho;
    por(`${n} 0 obj\n`);
    conteudo.forEach(por);
    por('\nendobj\n');
  };
  por('%PDF-1.4\n');
  objeto(1, '<</Type/Catalog/Pages 2 0 R>>');
  objeto(2, `<</Type/Pages/Count ${imagens.length}/Kids[${imagens.map((_, i) => `${3 + i * 3} 0 R`).join(' ')}]>>`);
  imagens.forEach(({ largura, altura, pontos, blob }, i) => {
    const n = 3 + i * 3;
    const [l, a] = pontos.map((v) => v.toFixed(2));
    const comando = `q ${l} 0 0 ${a} 0 0 cm /I Do Q`;
    objeto(
      n,
      `<</Type/Page/Parent 2 0 R/MediaBox[0 0 ${l} ${a}]/Contents ${n + 1} 0 R/Resources<</XObject<</I ${n + 2} 0 R>>>>>>`,
    );
    objeto(n + 1, `<</Length ${comando.length}>>stream\n${comando}\nendstream`);
    objeto(
      n + 2,
      `<</Type/XObject/Subtype/Image/Width ${largura}/Height ${altura}/ColorSpace/DeviceRGB/BitsPerComponent 8/Filter/DCTDecode/Length ${blob.size}>>stream\n`,
      blob,
      '\nendstream',
    );
  });
  const total = 3 + imagens.length * 3;
  const tabela = tamanho;
  por(`xref\n0 ${total}\n0000000000 65535 f \n`);
  for (let n = 1; n < total; n++) por(`${String(posicoes[n]).padStart(10, '0')} 00000 n \n`);
  por(`trailer<</Size ${total}/Root 1 0 R>>\nstartxref\n${tabela}\n%%EOF`);
  return new File(partes, nome, { type: 'application/pdf' });
}

/**
 * Devolve o arquivo que vai ser guardado para o leitor mostrar as páginas.
 * Até 25 MB é o original, sem mexer. Acima disso as páginas são regravadas
 * menores, com a melhor qualidade que cabe no limite.
 */
export async function prepararPaginas(pdf, arquivo, aoAvancar = () => {}, conferir = () => {}) {
  if (arquivo.size <= GUARDAR_IGUAL) return arquivo;
  const total = pdf.numPages;
  const niveis = [
    { area: 2_600_000, qualidade: 0.82 },
    { area: 1_900_000, qualidade: 0.76 },
    { area: 1_400_000, qualidade: 0.68 },
    { area: 1_000_000, qualidade: 0.6 },
  ];
  // mede algumas páginas espalhadas para escolher a qualidade
  const amostra = [...new Set([0.1, 0.3, 0.5, 0.7, 0.9].map((f) => Math.min(total, 1 + Math.floor(total * f))))];
  let nivel = null;
  for (const tentativa of niveis) {
    let soma = 0;
    for (const n of amostra) {
      conferir();
      soma += (await paginaEmJpeg(pdf, n, tentativa)).blob.size;
    }
    if ((soma / amostra.length) * total < LIMITE_GUARDADO * 0.85) {
      nivel = tentativa;
      break;
    }
  }
  if (nivel) {
    const imagens = [];
    for (let n = 1; n <= total; n++) {
      conferir();
      aoAvancar(n, total);
      imagens.push(await paginaEmJpeg(pdf, n, nivel));
    }
    const menor = pdfDeImagens(imagens, arquivo.name);
    if (menor.size < arquivo.size && menor.size <= LIMITE_GUARDADO) return menor;
  }
  if (arquivo.size <= LIMITE_GUARDADO) return arquivo;
  throw new Error('Este PDF é grande demais para guardar inteiro. Divida em dois arquivos, por exemplo um por volume.');
}
