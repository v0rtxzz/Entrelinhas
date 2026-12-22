// =====================================================================
// PRATELEIRAS DE COLEÇÕES (página inicial) — RF42
// Uma faixa por categoria (Vestibular, Estudo, Escolas...) para a pessoa
// achar rápido o que procura, sem precisar montar filtros.
// =====================================================================
import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { colecoesApi } from '../../services/api.js';
import { agruparPorCategoria, tipoDaCategoria } from '../../utils/colecoes.js';
import { TIPOS } from '../../utils/constantes.js';
import CardColecao from './CardColecao.jsx';

// Na aba de livros só as mais procuradas; o resto fica em "Ver todas"
const NA_INICIAL = ['ordem-livros', 'sagas', 'generos', 'vestibular'];

/** `categorias` troca as faixas: as abas de HQs e de mangás mostram só as delas. */
export default function PrateleirasColecoes({ categorias = NA_INICIAL }) {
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

  const mostrar = grupos.filter((g) => categorias.includes(g.id) || (categorias === NA_INICIAL && g.id === 'pessoal'));
  if (!mostrar.length) return null;
  const tipo = tipoDaCategoria(categorias[0]);

  return (
    <section className="prateleiras" aria-labelledby="titulo-colecoes">
      <div className="prateleiras__topo">
        <h2 id="titulo-colecoes" className="titulo-secao">
          {categorias === NA_INICIAL ? 'Coleções prontas' : 'Escolha por coleção'}
        </h2>
        <Link to={`/colecoes?tipo=${tipo}`} className="prateleiras__ver-todas">
          Ver todas as coleções de {TIPOS[tipo].rotulo} →
        </Link>
      </div>
      {categorias === NA_INICIAL && (
        <p className="prateleiras__dica">Listas de livros já separadas para você: é só escolher uma e começar.</p>
      )}
      {mostrar.map((g) => (
        <div key={g.id} className="prateleira">
          <div className="prateleira__cabeca">
            <h3>
              {g.nome}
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
