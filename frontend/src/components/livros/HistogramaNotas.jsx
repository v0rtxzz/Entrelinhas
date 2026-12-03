// =====================================================================
// HISTOGRAMA DE NOTAS (RF36) — 10 barrinhas, de 0,5★ a 5★
// <HistogramaNotas histograma={[{ estrelas: 0.5, total: 2 }, ...]}
//                  minhaNota={3.5} />
// A barra da nota da própria pessoa fica em marrom escuro.
// Feito só com HTML/CSS (sem biblioteca de gráfico).
// =====================================================================
import { Estrela, formatarEstrelas } from './Estrelas.jsx';

export default function HistogramaNotas({ histograma = [], minhaNota, rotulo = 'Distribuição das notas' }) {
  const maior = Math.max(1, ...histograma.map((h) => h.total));
  const soma = histograma.reduce((s, h) => s + h.total, 0);

  return (
    <figure className="histograma" aria-label={rotulo}>
      <span className="histograma__ponta" aria-hidden="true">
        <Estrela preenchimento={1} tamanho={12} />
      </span>
      <ul className="histograma__barras">
        {histograma.map((h) => {
          const texto = `${h.total} ${h.total === 1 ? 'pessoa deu' : 'pessoas deram'} ${formatarEstrelas(h.estrelas)}★`;
          return (
            <li key={h.estrelas} className="histograma__item" title={texto}>
              <span
                className={`histograma__barra ${minhaNota === h.estrelas ? 'histograma__barra--minha' : ''}`}
                style={{ height: `${Math.max(h.total ? 8 : 3, (h.total / maior) * 100)}%` }}
              />
              <span className="histograma__dica" role="tooltip">
                {texto}
              </span>
              <span className="sr-only">{texto}</span>
            </li>
          );
        })}
      </ul>
      <span className="histograma__ponta" aria-hidden="true">
        {[1, 2, 3, 4, 5].map((n) => (
          <Estrela key={n} preenchimento={1} tamanho={9} />
        ))}
      </span>
      {soma === 0 && <figcaption className="histograma__vazio">Ainda sem notas</figcaption>}
    </figure>
  );
}
