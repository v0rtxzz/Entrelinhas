// =====================================================================
// COLEÇÕES — RF42, RF43
// As coleções de um tipo por vez (Livros, Mangás ou HQs), separadas por
// categoria, ou as da própria pessoa.
// =====================================================================
import { useEffect, useMemo, useState } from 'react';
import { Link, useNavigate, useSearchParams } from 'react-router-dom';
import { useAuth } from '../contexts/AuthContext.jsx';
import { useToast } from '../contexts/ToastContext.jsx';
import { colecoesApi } from '../services/api.js';
import { CATEGORIAS, agruparPorCategoria, tipoDaCategoria } from '../utils/colecoes.js';
import { TIPOS } from '../utils/constantes.js';
import CardColecao from '../components/colecoes/CardColecao.jsx';
import FormColecao from '../components/colecoes/FormColecao.jsx';
import TelaCarregamento from '../components/avela/TelaCarregamento.jsx';
import EstadoVazio from '../components/avela/EstadoVazio.jsx';

const NA_VITRINE = 8;

export default function Colecoes() {
  const [parametros, setParametros] = useSearchParams();
  const categoria = parametros.get('categoria') || '';
  const pessoal = categoria === 'pessoal';
  const pedido = categoria ? tipoDaCategoria(categoria) : parametros.get('tipo');
  const tipo = pessoal ? '' : TIPOS[pedido] ? pedido : 'livro';
  const { logado } = useAuth();
  const { avisar } = useToast();
  const navegar = useNavigate();
  const [colecoes, setColecoes] = useState(null);
  const [busca, setBusca] = useState('');
  const [criando, setCriando] = useState(false);

  useEffect(() => {
    let vivo = true;
    colecoesApi
      .listar()
      .then(({ colecoes: lista }) => vivo && setColecoes(lista))
      .catch((e) => {
        if (!vivo) return;
        setColecoes([]);
        avisar(e.message, 'erro');
      });
    return () => {
      vivo = false;
    };
  }, [avisar, logado]);

  const grupos = useMemo(() => {
    const termo = busca
      .normalize('NFD')
      .replace(/[̀-ͯ]/g, '')
      .toLowerCase()
      .trim();
    const filtradas = (colecoes || []).filter((c) => {
      if (categoria ? c.categoria !== categoria : tipoDaCategoria(c.categoria) !== tipo) return false;
      if (!termo) return true;
      const alvo = `${c.titulo} ${c.descricao || ''} ${c.capas.map((l) => `${l.titulo} ${l.autor || ''}`).join(' ')}`
        .normalize('NFD')
        .replace(/[̀-ͯ]/g, '')
        .toLowerCase();
      return alvo.includes(termo);
    });
    return agruparPorCategoria(filtradas);
  }, [colecoes, categoria, tipo, busca]);

  if (!colecoes) return <TelaCarregamento mensagem="Arrumando as prateleiras..." />;

  const abas = CATEGORIAS.filter((c) => tipoDaCategoria(c.id) === tipo && colecoes.some((x) => x.categoria === c.id));

  const varias = abas.length > 1; // mangás têm uma categoria só: sem abas nem título repetido

  async function criar(dados) {
    const { colecao } = await colecoesApi.criar(dados);
    avisar('Coleção criada! Agora é só adicionar livros pela página de cada livro.');
    navegar(`/colecoes/${colecao.slug}`);
  }

  return (
    <div className="container colecoes">
      <Link to={pessoal ? '/estante' : TIPOS[tipo].rota} className="voltar">
        ← {pessoal ? 'Minha estante' : TIPOS[tipo].rotulo}
      </Link>
      <header className="colecoes__topo">
        <div>
          <h1>{pessoal ? 'Minhas coleções' : `Coleções de ${TIPOS[tipo].rotulo}`}</h1>
          <p className="colecoes__subtitulo">
            {
              {
                hq: 'Marvel com Marvel, DC com DC, e o resto por país, assunto e autor.',
                manga: 'Por revista, por assunto e por autor.',
                livro: 'Sagas na ordem, gêneros, autores e listas de estudo.',
                '': 'As listas que você montou.',
              }[tipo]
            }
          </p>
        </div>
        {logado && pessoal && (
          <button type="button" className="botao botao--primario" onClick={() => setCriando(true)}>
            + Nova coleção
          </button>
        )}
      </header>

      {criando && <FormColecao aoSalvar={criar} aoCancelar={() => setCriando(false)} />}

      <div className="colecoes__barra">
        {varias && !pessoal && (
        <nav className="abas abas--rolagem" aria-label="Categorias">
          <button
            type="button"
            className={`aba ${!categoria ? 'ativa' : ''}`}
            onClick={() => setParametros({ tipo }, { replace: true })}
          >
            Todas
          </button>
          {abas.map((c) => (
            <button
              key={c.id}
              type="button"
              className={`aba ${categoria === c.id ? 'ativa' : ''}`}
              onClick={() => setParametros({ categoria: c.id }, { replace: true })}
            >
              {c.nome}
            </button>
          ))}
        </nav>
        )}
        <label className="colecoes__busca">
          <input
          type="search"
          placeholder={{ hq: 'Buscar coleção: Batman, terror…', manga: 'Buscar coleção: esporte, romance…' }[tipo] || 'Buscar coleção: terror, ENEM…'}
          value={busca}
          onChange={(e) => setBusca(e.target.value)}
          aria-label="Buscar coleção"
        />
        </label>
      </div>

      {!grupos.length && (
        <EstadoVazio
          titulo={categoria === 'pessoal' ? 'Você ainda não tem coleções' : 'Nenhuma coleção encontrada'}
          mensagem={
            categoria === 'pessoal'
              ? 'Crie uma coleção e adicione livros pela página de cada livro.'
              : 'Tente outra palavra ou outra categoria.'
          }
        />
      )}

      {grupos.map((g) => {
        // Em "Todas" cada categoria mostra só o começo; a aba ou a busca abre tudo
        const resumida = varias && !categoria && !busca.trim() && g.colecoes.length > NA_VITRINE;
        return (
        <section key={g.id} className="colecoes__grupo" aria-labelledby={`cat-${g.id}`}>
          <h2 id={`cat-${g.id}`} className={varias ? 'titulo-secao' : 'sr-only'}>
            {g.nome}
          </h2>
          {varias && <p className="colecoes__resumo">{g.resumo}</p>}
          <div className="grade-colecoes">
            {(resumida ? g.colecoes.slice(0, NA_VITRINE) : g.colecoes).map((c) => (
              <CardColecao key={c.id} colecao={c} />
            ))}
          </div>
          {resumida && (
            <p className="colecoes__mais">
              <Link to={`/colecoes?categoria=${g.id}`}>
                Ver as {g.colecoes.length} coleções de {g.nome} →
              </Link>
            </p>
          )}
        </section>
        );
      })}
    </div>
  );
}
