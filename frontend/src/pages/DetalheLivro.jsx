// =====================================================================
// FICHA COMPLETA DO LIVRO — RF13, RF23, RF29 (+ RF08 atalho da equipe)
// Média grande + histograma, barra de ações
// (Li · Curti · Quero Ler · estrelas · Registrar leitura) — RF31–RF36
// =====================================================================
import { useCallback, useEffect, useRef, useState } from 'react';
import { Link, useLocation, useNavigate, useParams } from 'react-router-dom';
import { useAuth } from '../contexts/AuthContext.jsx';
import { useToast } from '../contexts/ToastContext.jsx';
import { useMarcas } from '../contexts/MarcasContext.jsx';
import { avaliacoesApi, livrosApi } from '../services/api.js';
import { CLASSIFICACOES, rotuloDe } from '../utils/constantes.js';
import { formatarMedia, plural } from '../utils/formatar.js';
import EstadoVazio from '../components/avela/EstadoVazio.jsx';
import TelaCarregamento from '../components/avela/TelaCarregamento.jsx';
import CapaLivro from '../components/livros/CapaLivro.jsx';
import { Estrelas } from '../components/livros/Estrelas.jsx';
import BarraAcoesLivro from '../components/livros/BarraAcoesLivro.jsx';
import HistogramaNotas from '../components/livros/HistogramaNotas.jsx';
import ModalRegistrarLeitura from '../components/diario/ModalRegistrarLeitura.jsx';
import { SeloClassificacao } from '../components/livros/Selos.jsx';
import SecaoResenhas from '../components/resenhas/SecaoResenhas.jsx';
import ArquivoPessoal from '../components/leitor/ArquivoPessoal.jsx';
import ArquivosPorVolume from '../components/leitor/ArquivosPorVolume.jsx';
import OndeComprar from '../components/livros/OndeComprar.jsx';
import VolumesDaSerie from '../components/livros/VolumesDaSerie.jsx';
import AvisoIdade from '../components/idade/AvisoIdade.jsx';
import { useAdulto } from '../utils/idade.js';
import ColecoesDoLivro from '../components/colecoes/ColecoesDoLivro.jsx';

export default function DetalheLivro() {
  const { id } = useParams();
  const local = useLocation();
  const navegar = useNavigate();
  const { logado, ehEquipe, carregando: carregandoAuth } = useAuth();
  const { avisar } = useToast();
  const { definirNota, alternarCurtida, alternarQueroLer, alternarLi, aplicarRegistro, exigirLogin } = useMarcas();

  const { liberado } = useAdulto();
  const [livro, setLivro] = useState(null);
  const [minhaNota, setMinhaNota] = useState(null);
  const [favorito, setFavorito] = useState(false);
  const [curti, setCurti] = useState(false);
  const [li, setLi] = useState(false);
  const [volumesLidos, setVolumesLidos] = useState([]);
  const [stats, setStats] = useState(null);
  const [estado, setEstado] = useState('carregando'); // carregando | pronto | nao-encontrado
  const [salvandoNota, setSalvandoNota] = useState(false);
  const [registrando, setRegistrando] = useState(false);
  const [versaoResenhas, setVersaoResenhas] = useState(0);

  // livro particular (Minha estante) não tem notas públicas
  const ehParticular = useRef(false);
  const carregarStats = useCallback(() => {
    if (ehParticular.current) return;
    avaliacoesApi
      .estatisticas(id)
      .then(setStats)
      .catch(() => setStats(null));
  }, [id]);

  const carregar = useCallback(async () => {
    try {
      const dados = await livrosApi.buscar(id);
      if (dados.restrito) {
        setLivro(dados.livro);
        setEstado('restrito');
        return;
      }
      ehParticular.current = Boolean(dados.livro.dono_id);
      setLivro(dados.livro);
      setMinhaNota(dados.minhaNota);
      setFavorito(dados.favorito);
      setCurti(Boolean(dados.curti));
      setLi(Boolean(dados.li));
      setVolumesLidos(dados.volumesLidos ?? []);
      setEstado('pronto');
      carregarStats();
    } catch (erro) {
      setEstado(erro.status === 404 ? 'nao-encontrado' : 'pronto');
      if (erro.status !== 404) avisar(erro.message, 'erro');
    }
  }, [id, avisar, carregarStats]);

  // Espera saber se está logado (para trazer a nota e as marcas do usuário)
  useEffect(() => {
    if (!carregandoAuth) carregar();
  }, [carregar, carregandoAuth, logado, liberado]);

  // RF23 + RF24 + RF31 — meia estrela; o servidor devolve a média já recalculada
  async function avaliar(nota) {
    setSalvandoNota(true);
    const r = await definirNota(livro.id, nota);
    setSalvandoNota(false);
    if (!r) return;
    setMinhaNota(r.minhaNota);
    setCurti(r.curti);
    setLivro((l) => ({
      ...l,
      media_estrelas: r.media_estrelas,
      total_avaliacoes: r.total_avaliacoes,
    }));
    avisar(r.mensagem);
    carregarStats();
  }

  async function curtir() {
    const r = await alternarCurtida(livro.id);
    if (r) {
      setCurti(r.curti);
      carregarStats();
    }
  }

  // RF29 — lista "Quero Ler"
  async function alternarFavorito() {
    const r = await alternarQueroLer(livro.id);
    if (r) setFavorito(r.favorito);
  }

  async function marcarLi() {
    const r = await alternarLi(livro.id);
    if (r) {
      setLi(!li);
      carregarStats();
    }
  }

  function abrirRegistro() {
    if (exigirLogin()) setRegistrando(true);
  }

  // Voltando do leitor depois de terminar o livro: abre o "Registrar leitura"
  const pediuRegistro = Boolean(local.state?.registrar);
  useEffect(() => {
    if (!pediuRegistro || estado !== 'pronto' || carregandoAuth) return;
    navegar('.', { replace: true, state: null });
    if (logado) setRegistrando(true);
  }, [pediuRegistro, estado, carregandoAuth, logado, navegar]);

  function aoRegistrar(r, { nota, curtiu, comResenha }) {
    setRegistrando(false);
    aplicarRegistro(livro.id, { nota, curtiu });
    setLi(true);
    if (curtiu) setCurti(true);
    avisar(r.mensagem);
    if (nota || comResenha) carregar();
    else carregarStats();
    if (comResenha) setVersaoResenhas((v) => v + 1);
  }

  if (estado === 'carregando') return <TelaCarregamento telaCheia={false} />;

  if (estado === 'restrito') {
    return (
      <div className="container">
        <AvisoIdade titulo={livro.titulo} />
      </div>
    );
  }

  if (estado === 'nao-encontrado' || !livro) {
    return (
      <div className="container">
        <EstadoVazio titulo="Livro não encontrado" mensagem="Talvez ele tenha saído do acervo." expressao="preocupado">
          <Link to="/" className="botao botao--primario">
            Voltar ao acervo
          </Link>
        </EstadoVazio>
      </div>
    );
  }

  const particular = Boolean(livro.dono_id);
  const podeLer = Boolean(livro.arquivo_texto || livro.link_leitura);
  const semNotas = !Number(livro.total_avaliacoes);

  return (
    <div className="container detalhe">
      <Link to={{ Mangá: '/mangas', HQ: '/hqs' }[livro.genero] || '/'} className="voltar">
        ← {{ Mangá: 'Mangás', HQ: 'HQs' }[livro.genero] || 'Livros'}
      </Link>

      <article className="detalhe__ficha">
        <div className="detalhe__capa">
          <CapaLivro livro={livro} tamanho="grande" />
        </div>

        <div className="detalhe__info">
          <div className="detalhe__selos">
            {!particular && <SeloClassificacao valor={livro.classificacao_etaria} grande />}
            {livro.genero !== 'Meus livros' && <span className="etiqueta">{livro.genero}</span>}
            {livro.tematica && <span className="etiqueta etiqueta--verde">{livro.tematica}</span>}
          </div>

          <h1 className="detalhe__titulo">{livro.titulo}</h1>
          {livro.autor && <p className="detalhe__autor">{livro.autor}{livro.ano_publicacao ? `, ${livro.ano_publicacao}` : ''}</p>}
          {particular && (
            <p className="detalhe__particular">
              Livro da sua estante · só você vê · <Link to="/estante">editar na Minha estante</Link>
            </p>
          )}

          <ColecoesDoLivro livroId={livro.id} />

          {semNotas ? (
            !particular && (
              <p className="detalhe__sem-nota">
                Ninguém deu nota ainda. Já leu? Toque nas estrelas para avaliar
                {stats?.leitores ? ` · ${plural(stats.leitores, 'leitor', 'leitores')}` : ''}
              </p>
            )
          ) : (
            <div className="detalhe__nota">
              <div className="detalhe__nota-media">
                <span className="detalhe__media">{formatarMedia(livro.media_estrelas)}</span>
                <div>
                  <Estrelas valor={livro.media_estrelas} tamanho={22} />
                  <small>{plural(livro.total_avaliacoes, 'avaliação', 'avaliações')}</small>
                </div>
              </div>
              {stats && (
                <div className="detalhe__nota-grafico">
                  <HistogramaNotas histograma={stats.histograma} minhaNota={minhaNota} />
                  <p className="detalhe__contagens">
                    <span title="Pessoas que registraram leitura">
                      {plural(stats.leitores, 'leitor', 'leitores')}
                    </span>
                    <span title="Pessoas que curtiram">♥ {plural(stats.curtidas, 'curtida', 'curtidas')}</span>
                  </p>
                </div>
              )}
            </div>
          )}

          {livro.descricao && !particular && <p className="detalhe__descricao">{livro.descricao}</p>}

          {livro.sinopse && (
            <section className="sinopse-livro">
              <h2 className="titulo-pequeno">Sinopse</h2>
              <p className="detalhe__sinopse">{livro.sinopse}</p>
            </section>
          )}

          {livro.total_volumes > 1 && (
            <VolumesDaSerie key={`${livro.id}-${volumesLidos.join()}`} livro={livro} lidosIniciais={volumesLidos} />
          )}

          {!podeLer && <OndeComprar livro={livro} />}

          <section className="leitura-livro" aria-label="Ler este livro">
            {livro.arquivo_texto ? (
              <>
                <h2>{livro.genero === 'HQ' ? 'Leia a HQ aqui no site' : 'Texto completo no site'}</h2>
                <p>Obra em domínio público. O leitor lembra a página em que você parou.</p>
                <Link to={`/ler/${livro.id}`} className="botao botao--primario">
                  Ler agora
                </Link>
              </>
            ) : livro.link_leitura ? (
              <>
                <h2>Texto completo e gratuito</h2>
                <p>
                  Obra em domínio público{livro.link_leitura.includes('wikisource.org') ? ', na Wikisource' : ''}. Abre em
                  outra aba.
                </p>
                <a href={livro.link_leitura} target="_blank" rel="noopener noreferrer" className="botao botao--primario">
                  Ler grátis
                </a>
              </>
            ) : (
              <>
                <h2>Tem o seu exemplar em PDF ou EPUB?</h2>
                {livro.total_volumes > 1 ? (
                  <>
                    <p>O texto não vem no site. Envie um volume por vez: cada um lembra a página em que você parou.</p>
                    <ArquivosPorVolume key={livro.id} livroId={livro.id} total={livro.total_volumes} />
                  </>
                ) : (
                  <>
                    <p>O texto não vem no site. Envie o seu arquivo para ler aqui.</p>
                    <ArquivoPessoal livroId={livro.id} />
                  </>
                )}
              </>
            )}
          </section>

          {particular ? (
            (livro.ano_publicacao || livro.genero !== 'Meus livros') && (
              <dl className="detalhe__dados">
                {livro.ano_publicacao && (
                  <div>
                    <dt>Ano de publicação</dt>
                    <dd>{livro.ano_publicacao}</dd>
                  </div>
                )}
                {livro.genero !== 'Meus livros' && (
                  <div>
                    <dt>Gênero</dt>
                    <dd>{livro.genero}</dd>
                  </div>
                )}
              </dl>
            )
          ) : (
            <dl className="detalhe__dados">
              <div>
                <dt>Código no acervo</dt>
                <dd>{livro.codigo_acervo}</dd>
              </div>
              <div>
                <dt>Ano de publicação</dt>
                <dd>{livro.ano_publicacao || '—'}</dd>
              </div>
              <div>
                <dt>Gênero</dt>
                <dd>{livro.genero}</dd>
              </div>
              {livro.tematica && (
                <div>
                  <dt>Temática</dt>
                  <dd>{livro.tematica}</dd>
                </div>
              )}
              <div>
                <dt>Classificação</dt>
                <dd>{rotuloDe(CLASSIFICACOES, livro.classificacao_etaria)}</dd>
              </div>
            </dl>
          )}

          {ehEquipe && !particular && (
            <div className="cartao cartao--equipe">
              <strong>Área da equipe</strong>
              <Link to={`/painel/livros/${livro.id}/editar`} className="botao botao--fantasma botao--p">
                Editar livro
              </Link>
            </div>
          )}
        </div>

        <BarraAcoesLivro
          li={li}
          curti={curti}
          queroLer={favorito}
          minhaNota={minhaNota}
          salvandoNota={salvandoNota}
          aoLi={marcarLi}
          aoCurtir={curtir}
          aoQueroLer={alternarFavorito}
          aoAvaliar={avaliar}
          aoRegistrar={abrirRegistro}
        />
      </article>

      {!particular && (
        <SecaoResenhas key={versaoResenhas} livroId={livro.id} minhaNota={minhaNota} aoEscrever={abrirRegistro} />
      )}

      <ModalRegistrarLeitura
        aberto={registrando}
        livro={livro}
        notaAtual={minhaNota}
        curtiuAtual={curti}
        jaLeu={li}
        aoFechar={() => setRegistrando(false)}
        aoRegistrar={aoRegistrar}
      />
    </div>
  );
}
