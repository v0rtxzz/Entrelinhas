// =====================================================================
// CONTINUAR LENDO (RF39) — livros que a pessoa começou a ler aqui no
// site, com a barrinha de quanto já leu. Some se não houver nenhum.
// =====================================================================
import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { leitorApi } from '../../services/api.js';
import CapaLivro from '../livros/CapaLivro.jsx';

export default function ContinuarLendo() {
  const [lista, setLista] = useState([]);

  useEffect(() => {
    let vivo = true;
    leitorApi
      .emAndamento()
      .then(({ livros }) => vivo && setLista(livros))
      .catch(() => {});
    return () => {
      vivo = false;
    };
  }, []);

  if (!lista.length) return null;

  return (
    <section className="continuar" aria-labelledby="titulo-continuar">
      <h2 id="titulo-continuar" className="titulo-secao">
        Continuar lendo
      </h2>
      <div className="continuar__trilho">
        {lista.map((p) => (
          <Link key={`${p.livros.id}-${p.volume || 0}`} to={`/ler/${p.livros.id}${p.volume ? `?volume=${p.volume}` : ''}`} className="continuar__item">
            <CapaLivro livro={p.livros} />
            <span className="continuar__info">
              <strong>{p.livros.titulo}</strong>
              {p.volume > 0 && <small>Volume {p.volume}</small>}
              {p.livros.autor && <small>{p.livros.autor}</small>}
              <span className="continuar__barra" aria-hidden="true">
                <span style={{ width: `${Math.max(2, Number(p.percentual))}%` }} />
              </span>
              <small>{Math.round(Number(p.percentual))}% lido</small>
            </span>
          </Link>
        ))}
      </div>
    </section>
  );
}
