// =====================================================================
// ONDE COMPRAR — atalhos de busca em lojas conhecidas e seguras
// ---------------------------------------------------------------------
// Não guardamos preços (mudam o tempo todo): cada botão abre a busca do
// livro na loja. O comparador mostra a oferta mais barata do momento.
// Nenhum link tem afiliado ou rastreamento.
// =====================================================================

const LOJAS = [
  {
    nome: 'Comparar preços',
    dica: 'Zoom · mostra a oferta mais barata agora',
    url: (q) => `https://www.zoom.com.br/search?q=${q}`,
  },
  {
    nome: 'Estante Virtual',
    dica: 'novos e usados de sebos · costuma ser o mais barato',
    url: (q) => `https://www.estantevirtual.com.br/busca?q=${q}`,
  },
  {
    nome: 'Amazon',
    dica: 'livro físico e Kindle',
    url: (q) => `https://www.amazon.com.br/s?k=${q}&i=stripbooks`,
  },
  {
    nome: 'Google Play Livros',
    dica: 'e-book',
    url: (q) => `https://play.google.com/store/search?q=${q}&c=books`,
  },
];

export default function OndeComprar({ livro }) {
  const autor = (livro.autor || '').split(/,| e |;/)[0].trim();
  const q = encodeURIComponent(`${livro.titulo} ${autor}`.trim());
  return (
    <section className="onde-comprar" aria-labelledby="onde-comprar-titulo">
      <h2 id="onde-comprar-titulo" className="onde-comprar__titulo">
        Onde comprar
      </h2>
      <ul className="onde-comprar__lista">
        {LOJAS.map((l) => (
          <li key={l.nome}>
            <a href={l.url(q)} target="_blank" rel="noopener noreferrer nofollow" className="onde-comprar__loja">
              <strong>{l.nome} ↗</strong>
              <span>{l.dica}</span>
            </a>
          </li>
        ))}
      </ul>
      <p className="onde-comprar__nota">Confira o frete e o vendedor antes de fechar a compra.</p>
    </section>
  );
}
