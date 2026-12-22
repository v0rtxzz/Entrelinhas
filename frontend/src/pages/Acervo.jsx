// =====================================================================
// PÁGINA INICIAL — Vitrine do acervo
// RF12 (cards), RF14–RF22 (busca, filtros, estado vazio), RF30 (destaques)
// =====================================================================
import { useEffect, useRef, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import { useAuth } from '../contexts/AuthContext.jsx';
import ContinuarLendo from '../components/leitor/ContinuarLendo.jsx';
import PrateleirasColecoes from '../components/colecoes/PrateleirasColecoes.jsx';
import { useToast } from '../contexts/ToastContext.jsx';
import { livrosApi } from '../services/api.js';
import { TIPOS } from '../utils/constantes.js';
import { plural } from '../utils/formatar.js';
import EstadoVazio from '../components/avela/EstadoVazio.jsx';
import TelaCarregamento from '../components/avela/TelaCarregamento.jsx';
import CapaLivro from '../components/livros/CapaLivro.jsx';
import CardLivro from '../components/livros/CardLivro.jsx';
import Filtros from '../components/livros/Filtros.jsx';
import Paginacao from '../components/ui/Paginacao.jsx';

// Filtros que ficam guardados na URL
const CAMPOS_FILTRO = ['busca', 'autor', 'genero', 'tematica', 'classificacao', 'ano', 'leitura', 'ordem', 'pagina'];

// Nas abas de mangás e de HQs, as coleções daquele tipo vêm antes da lista completa
const COLECOES_DA_ABA = { manga: ['mangas'], hq: ['ordem-hqs', 'herois', 'quadrinhos'] };

export default function Acervo({ tipo = 'livro' }) {
  const aba = TIPOS[tipo];
  const ehLivro = tipo === 'livro';
  const { perfil } = useAuth();
  const { avisar } = useToast();
  const [params, setParams] = useSearchParams();

  const [resultado, setResultado] = useState({ livros: [], total: 0, pagina: 1, totalPaginas: 1 });
  const [carregando, setCarregando] = useState(true);
  const [primeiraCarga, setPrimeiraCarga] = useState(true);
  const [opcoes, setOpcoes] = useState({ autores: [], generos: [], tematicas: [], anos: [] });
  const [destaques, setDestaques] = useState([]);

  const filtros = Object.fromEntries(CAMPOS_FILTRO.map((c) => [c, params.get(c) || '']));
  const temFiltroAtivo = CAMPOS_FILTRO.some((c) => c !== 'ordem' && c !== 'pagina' && filtros[c]);
  const chaveFiltros = params.toString();

  function atualizarParametro(campo, valor) {
    setParams(
      (atual) => {
        const novo = new URLSearchParams(atual);
        if (valor) novo.set(campo, valor);
        else novo.delete(campo);
        if (campo !== 'pagina') novo.delete('pagina'); // mudou filtro -> volta à página 1
        return novo;
      },
      { replace: campo !== 'pagina' },
    );
  }

  function aoMudarFiltro(campo, valor) {
    atualizarParametro(campo, valor);
  }

  function limparFiltros() {
    setParams(filtros.ordem ? { ordem: filtros.ordem } : {});
  }

  // Carrega opções dos filtros e destaques uma vez
  useEffect(() => {
    livrosApi.opcoesFiltro(tipo).then(setOpcoes).catch(() => {});
    livrosApi
      .destaques(6)
      .then((r) => setDestaques(r.livros))
      .catch(() => {});
  }, [tipo]);

  // Sempre que os filtros da URL mudam, busca os livros
  const ultimaRequisicao = useRef(0);
  useEffect(() => {
    const id = ++ultimaRequisicao.current;
    setCarregando(true);
    const parametros = Object.fromEntries(new URLSearchParams(chaveFiltros));

    livrosApi
      .listar({ ...parametros, tipo })
      .then((r) => id === ultimaRequisicao.current && setResultado(r))
      .catch((erro) => id === ultimaRequisicao.current && avisar(erro.message, 'erro'))
      .finally(() => {
        if (id === ultimaRequisicao.current) {
          setCarregando(false);
          setPrimeiraCarga(false);
        }
      });
  }, [chaveFiltros, avisar, tipo]);

  // Faixas da página inicial: clássicos para ler agora e novidades com capa
  const [classicos, setClassicos] = useState([]);
  const [novos, setNovos] = useState([]);
  useEffect(() => {
    if (!ehLivro) return;
    const comCapa = (r) => r.livros.filter((l) => l.capa_url);
    livrosApi
      .listar({ tipo, leitura: '1', ordem: 'nota', porPagina: 24 })
      .then((r) => setClassicos(comCapa(r).slice(0, 6)))
      .catch(() => {});
    livrosApi
      .listar({ tipo, ordem: 'recentes', porPagina: 24 })
      .then((r) => setNovos(comCapa(r).slice(0, 10)))
      .catch(() => {});
  }, [ehLivro, tipo]);

  const naVitrine = ehLivro && !temFiltroAtivo && !filtros.pagina;
  const mostrarDestaques = naVitrine && destaques.length > 0;

  return (
    <>
      {/* --------- Abertura --------- */}
      {naVitrine && !perfil && (
        <section className="abertura container">
          <div>
            <h1>Tudo o que você já leu, e o que ainda vai ler.</h1>
            <p>
              Dê nota, escreva o que achou e guarde sua lista. Clássicos em domínio público você lê aqui, completos. Nos
              outros, envie o seu PDF ou EPUB e leia só na sua conta.
            </p>
            <div className="abertura__botoes">
              <Link to="/cadastrar" className="botao botao--primario">
                Criar conta grátis
              </Link>
              <Link to="/?leitura=1" className="botao botao--fantasma">
                Ver clássicos
              </Link>
            </div>
          </div>
          <div className="abertura__capas">
            {novos.slice(0, 4).map((livro) => (
              <Link key={livro.id} to={`/livros/${livro.id}`} aria-label={livro.titulo}>
                <CapaLivro livro={livro} />
              </Link>
            ))}
          </div>
        </section>
      )}

      <div className="container">
        {/* --------- RF39: livros começados no leitor --------- */}
        {ehLivro && perfil && !temFiltroAtivo && !filtros.pagina && <ContinuarLendo />}

        {naVitrine && <Faixa titulo="Para ler agora, de graça" livros={classicos} link="/?leitura=1" />}
        {naVitrine && <Faixa titulo="Novos no catálogo" livros={novos.slice(perfil ? 0 : 4, perfil ? 6 : 10)} link="/?ordem=recentes" />}

        {/* --------- RF30: Ranking de destaques --------- */}
        {mostrarDestaques && (
          <section className="destaques" aria-labelledby="titulo-destaques">
            <h2 id="titulo-destaques" className="titulo-secao">
              Mais bem avaliados
            </h2>
            <div className="trilho-livros">
              {destaques.map((livro, i) => (
                <CardLivro key={livro.id} livro={livro} posicao={i + 1} />
              ))}
            </div>
          </section>
        )}

        {/* --------- RF42: coleções prontas (ENEM, FUVEST, trilhas...) --------- */}
        {naVitrine && <PrateleirasColecoes />}
        {!ehLivro && (
          <h1 id="titulo-acervo" className="titulo-secao">
            {aba.titulo}
          </h1>
        )}
        {!ehLivro && !temFiltroAtivo && !filtros.pagina && <PrateleirasColecoes categorias={COLECOES_DA_ABA[tipo]} />}

        {/* --------- Acervo com filtros --------- */}
        <section aria-labelledby="titulo-acervo">
          {ehLivro ? (
            <h2 id="titulo-acervo" className="titulo-secao">
              {aba.titulo}
            </h2>
          ) : (
            !temFiltroAtivo && !filtros.pagina && <h2 className="titulo-secao">Todos os títulos</h2>
          )}

          <Filtros
            filtros={{ ...filtros }}
            opcoes={opcoes}
            aoMudar={aoMudarFiltro}
            aoLimpar={limparFiltros}
            temFiltroAtivo={temFiltroAtivo}
            soLivros={ehLivro}
          />

          {primeiraCarga ? (
            <TelaCarregamento telaCheia={false} />
          ) : resultado.livros.length === 0 ? (
            // RF22 — estado vazio personalizado
            <EstadoVazio
              titulo="Não encontramos nada aqui"
              mensagem="Tente outra palavra, tire alguns filtros ou procure nas outras abas: Livros, Mangás e HQs."
            >
              {filtros.busca &&
                Object.entries(TIPOS)
                  .filter(([chave]) => chave !== tipo)
                  .map(([chave, t]) => (
                    <Link
                      key={chave}
                      className="botao botao--fantasma"
                      to={{ pathname: t.rota, search: `?busca=${encodeURIComponent(filtros.busca)}` }}
                    >
                      Procurar em {t.rotulo}
                    </Link>
                  ))}
              {temFiltroAtivo && (
                <button type="button" className="botao botao--primario" onClick={limparFiltros}>
                  Limpar filtros
                </button>
              )}
            </EstadoVazio>
          ) : (
            <>
              <p className="texto-suave resultado-contagem" aria-live="polite">
                {plural(resultado.total, aba.um, aba.varios)}
              </p>
              <div className={`grade-livros ${carregando ? 'grade-livros--atualizando' : ''}`}>
                {resultado.livros.map((livro) => (
                  <CardLivro key={livro.id} livro={livro} />
                ))}
              </div>
              <Paginacao
                pagina={resultado.pagina}
                totalPaginas={resultado.totalPaginas}
                aoMudar={(p) => {
                  atualizarParametro('pagina', p > 1 ? String(p) : '');
                  window.scrollTo({ top: 0, behavior: 'smooth' });
                }}
              />
            </>
          )}
        </section>
      </div>
    </>
  );
}

/** Uma linha de seis capas com o link para a lista completa. */
function Faixa({ titulo, livros, link }) {
  if (!livros.length) return null;
  return (
    <section className="faixa">
      <div className="faixa__cabeca">
        <h2>{titulo}</h2>
        <Link to={link}>Ver todos</Link>
      </div>
      <div className="grade-livros grade-livros--faixa">
        {livros.map((livro) => (
          <CardLivro key={livro.id} livro={livro} />
        ))}
      </div>
    </section>
  );
}
