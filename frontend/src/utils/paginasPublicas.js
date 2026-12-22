// =====================================================================
// PÁGINAS PÚBLICAS — HQ em domínio público, uma imagem por página
// ---------------------------------------------------------------------
// As imagens ficam no bucket público "paginas", em <pasta>/001.webp.
// O leitor baixa só a página à mostra e as duas seguintes, então abre
// rápido até no celular. O objeto devolvido imita o do pdf.js (utils/pdf.js):
// o LeitorDePaginas usa os dois do mesmo jeito.
// =====================================================================
const URL_PAGINAS = `${(import.meta.env.VITE_SUPABASE_URL || '').replace(/\/$/, '')}/storage/v1/object/public/paginas`;

function carregar(url) {
  return new Promise((resolver, recusar) => {
    const img = new Image();
    img.onload = () => resolver(img);
    img.onerror = () => recusar(new Error('A imagem da página não abriu.'));
    img.src = url;
  });
}

/** imagens: { pasta: 'nho-quim', medidas: [[largura, altura], ...] } */
export function abrirImagens({ pasta, medidas }) {
  return {
    numPages: medidas.length,
    getPage: async (n) => ({
      getViewport: ({ scale }) => ({ width: medidas[n - 1][0] * scale, height: medidas[n - 1][1] * scale }),
      desenhar: () => carregar(`${URL_PAGINAS}/${encodeURIComponent(pasta)}/${String(n).padStart(3, '0')}.webp`),
    }),
    destroy: async () => {},
  };
}
