// =====================================================================
// COLEÇÕES — RF42, RF43
// Todas as coleções separadas por categoria (abas), mais as da pessoa.
// =====================================================================
import { useEffect, useMemo, useState } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { useAuth } from '../contexts/AuthContext.jsx';
import { useToast } from '../contexts/ToastContext.jsx';
import { colecoesApi } from '../services/api.js';
import { CATEGORIAS, agruparPorCategoria } from '../utils/colecoes.js';
import CardColecao from '../components/colecoes/CardColecao.jsx';
import FormColecao from '../components/colecoes/FormColecao.jsx';
import TelaCarregamento from '../components/avela/TelaCarregamento.jsx';
import EstadoVazio from '../components/avela/EstadoVazio.jsx';
import IconeAvela, { AvelaSentado } from '../components/avela/IconeAvela.jsx';

export default function Colecoes() {
  const [parametros, setParametros] = useSearchParams();
  const categoria = parametros.get('categoria') || '';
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
      if (categoria && c.categoria !== categoria) return false;
      if (!termo) return true;
      const alvo = `${c.titulo} ${c.descricao || ''} ${c.capas.map((l) => `${l.titulo} ${l.autor || ''}`).join(' ')}`
        .normalize('NFD')
        .replace(/[̀-ͯ]/g, '')
        .toLowerCase();
      return alvo.includes(termo);
    });
    return agruparPorCategoria(filtradas);
  }, [colecoes, categoria, busca]);

  if (!colecoes) return <TelaCarregamento mensagem="Arrumando as prateleiras..." />;

  const abas = CATEGORIAS.filter((c) => c.id !== 'pessoal' || logado);

  async function criar(dados) {
    const { colecao } = await colecoesApi.criar(dados);
    avisar('Coleção criada! Agora é só adicionar livros pela página de cada livro.');
    navegar(`/colecoes/${colecao.slug}`);
  }

  return (
    <div className="container colecoes">
      <header className="colecoes__topo">
        <div>
          <h1>Coleções</h1>
          <p className="colecoes__subtitulo">
            Listas prontas para você ir direto ao ponto: vestibular, trilhas de estudo, escolas literárias, temas e
            leituras para o seu momento.
          </p>
        </div>
        {logado && (
          <button type="button" className="botao botao--primario" onClick={() => setCriando(true)}>
            + Nova coleção
          </button>
        )}
      </header>

      {criando && <FormColecao aoSalvar={criar} aoCancelar={() => setCriando(false)} />}

      <div className="colecoes__barra">
        <nav className="abas abas--rolagem" aria-label="Categorias">
          <button
            type="button"
            className={`aba ${!categoria ? 'ativa' : ''}`}
            onClick={() => setParametros({}, { replace: true })}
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
              <IconeAvela variante={c.variante} tamanho={20} /> {c.nome}
            </button>
          ))}
        </nav>
        <label className="colecoes__busca tem-avela">
          <AvelaSentado tamanho={46} />
          <input
          type="search"
          placeholder="Buscar coleção, livro ou autor…"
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

      {grupos.map((g) => (
        <section key={g.id} className="colecoes__grupo" aria-labelledby={`cat-${g.id}`}>
          <h2 id={`cat-${g.id}`} className="titulo-secao">
            <IconeAvela variante={g.variante} /> {g.nome}
          </h2>
          <p className="colecoes__resumo">{g.resumo}</p>
          <div className="grade-colecoes">
            {g.colecoes.map((c) => (
              <CardColecao key={c.id} colecao={c} />
            ))}
          </div>
        </section>
      ))}
    </div>
  );
}
