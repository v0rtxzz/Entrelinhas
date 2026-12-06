// =====================================================================
// PRATELEIRAS DE COLEÇÕES (página inicial) — RF42
// Uma faixa por categoria (Vestibular, Estudo, Escolas...) para a pessoa
// achar rápido o que procura, sem precisar montar filtros.
// =====================================================================
import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { colecoesApi } from '../../services/api.js';
import { agruparPorCategoria } from '../../utils/colecoes.js';
import CardColecao from './CardColecao.jsx';

const NA_INICIAL = ['vestibular', 'estudo', 'escolas', 'momento'];

export default function PrateleirasColecoes() {
  const [grupos, setGrupos] = useState([]);

  useEffect(() => {
    let vivo = true;
    colecoesApi
      .listar()
      .then(({ colecoes }) => vivo && setGrupos(agruparPorCategoria(colecoes)))
      .catch(() => {});
    return () => {
      vivo = false;
    };
  }, []);

  const mostrar = grupos.filter((g) => NA_INICIAL.includes(g.id) || g.id === 'pessoal');
  if (!mostrar.length) return null;

  return (
    <section className="prateleiras" aria-labelledby="titulo-colecoes">
      <div className="prateleiras__topo">
        <h2 id="titulo-colecoes" className="titulo-secao">
          📚 Coleções
        </h2>
        <Link to="/colecoes" className="prateleiras__ver-todas">
          Ver todas →
        </Link>
      </div>
      {mostrar.map((g) => (
        <div key={g.id} className="prateleira">
          <div className="prateleira__cabeca">
            <h3>
              <span aria-hidden="true">{g.icone}</span> {g.nome}
            </h3>
            <Link to={`/colecoes?categoria=${g.id}`}>ver {g.colecoes.length}</Link>
          </div>
          <div className="prateleira__trilho">
            {g.colecoes.map((c) => (
              <CardColecao key={c.id} colecao={c} compacto />
            ))}
          </div>
        </div>
      ))}
    </section>
  );
}
