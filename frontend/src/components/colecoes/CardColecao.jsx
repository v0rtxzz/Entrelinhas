// Card de uma coleção: mosaico com até 4 capas, nome e progresso.
import { Link } from 'react-router-dom';
import CapaLivro from '../livros/CapaLivro.jsx';
import IconeAvela from '../avela/IconeAvela.jsx';

export default function CardColecao({ colecao, compacto = false }) {
  const { slug, titulo, total, lidos, capas = [], publica, minha } = colecao;
  const pct = total ? Math.round((lidos / total) * 100) : 0;
  return (
    <Link to={`/colecoes/${slug}`} className={`card-colecao ${compacto ? 'card-colecao--compacto' : ''}`}>
      <div className={`card-colecao__mosaico card-colecao__mosaico--${Math.min(capas.length, 4) || 1}`} aria-hidden="true">
        {capas.length ? (
          capas.slice(0, 4).map((l) => <CapaLivro key={l.id} livro={l} tamanho="pequena" />)
        ) : (
          <span className="card-colecao__vazio"><IconeAvela categoria={colecao.categoria} tamanho={56} /></span>
        )}
      </div>
      <div className="card-colecao__info">
        <strong className="card-colecao__titulo">
          {titulo}
        </strong>
        <small className="card-colecao__meta">
          {total} {total === 1 ? 'livro' : 'livros'}
          {minha && (publica ? ' · pública' : ' · privada')}
        </small>
        {lidos > 0 && (
          <span className="card-colecao__progresso" title={`Você leu ${lidos} de ${total}`}>
            <span className="card-colecao__barra" aria-hidden="true">
              <span style={{ width: `${pct}%` }} />
            </span>
            <small>
              {lidos}/{total} lidos
            </small>
          </span>
        )}
      </div>
    </Link>
  );
}
