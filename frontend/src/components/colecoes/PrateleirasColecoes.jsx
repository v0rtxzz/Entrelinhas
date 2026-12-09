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
import IconeAvela from '../avela/IconeAvela.jsx';

// Na página inicial só as mais procuradas; o resto fica em /colecoes
const NA_INICIAL = ['vestibular', 'estudo', 'momento'];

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
          <IconeAvela variante="leitor" /> Coleções prontas
        </h2>
        <Link to="/colecoes" className="prateleiras__ver-todas">
          Ver todas as coleções →
        </Link>
      </div>
      <p className="prateleiras__dica">Listas de livros já separadas para você: é só escolher uma e começar.</p>
      {mostrar.map((g) => (
        <div key={g.id} className="prateleira">
          <div className="prateleira__cabeca">
            <h3>
              <IconeAvela variante={g.variante} tamanho={22} /> {g.nome}
            </h3>
            <Link to={`/colecoes?categoria=${g.id}`}>Ver as {g.colecoes.length} →</Link>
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
