// =====================================================================
// FICHA COMPLETA DO LIVRO — RF13, RF23, RF29 (+ RF08 atalho da equipe)
// Estilo Letterboxd: média grande + histograma, barra de ações
// (Li · Curti · Quero Ler · estrelas · Registrar leitura) — RF31–RF36
// =====================================================================
import { useCallback, useEffect, useRef, useState } from 'react';
import { Link, useLocation, useNavigate, useParams } from 'react-router-dom';
import { useAuth } from '../contexts/AuthContext.jsx';
import { useToast } from '../contexts/ToastContext.jsx';
import { useMarcas } from '../contexts/MarcasContext.jsx';
import { avaliacoesApi, livrosApi } from '../services/api.js';
import { CLASSIFICACOES, STATUS, rotuloDe } from '../utils/constantes.js';
import { formatarMedia, plural } from '../utils/formatar.js';
import EstadoVazio from '../components/avela/EstadoVazio.jsx';
import TelaCarregamento from '../components/avela/TelaCarregamento.jsx';
import CapaLivro from '../components/livros/CapaLivro.jsx';
import { Estrelas } from '../components/livros/Estrelas.jsx';
import BarraAcoesLivro from '../components/livros/BarraAcoesLivro.jsx';
import HistogramaNotas from '../components/livros/HistogramaNotas.jsx';
import ModalRegistrarLeitura from '../components/diario/ModalRegistrarLeitura.jsx';
import { SeloClassificacao, SeloStatus } from '../components/livros/Selos.jsx';
import SecaoResenhas from '../components/resenhas/SecaoResenhas.jsx';
import ArquivoPessoal from '../components/leitor/ArquivoPessoal.jsx';
import OndeComprar from '../components/livros/OndeComprar.jsx';
import ColecoesDoLivro from '../components/colecoes/ColecoesDoLivro.jsx';

export default function DetalheLivro() {
  const { id } = useParams();
  const local = useLocation();
  const navegar = useNavigate();
  const { logado, ehEquipe, carregando: carregandoAuth } = useAuth();
  const { avisar } = useToast();
  const { definirNota, alternarCurtida, alternarQueroLer, alternarLi, aplicarRegistro, exigirLogin } = useMarcas();

  const [livro, setLivro] = useState(null);
  const [minhaNota, setMinhaNota] = useState(null);
  const [favorito, setFavorito] = useState(false);
  const [curti, setCurti] = useState(false);
  const [li, setLi] = useState(false);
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
      ehParticular.current = Boolean(dados.livro.dono_id);
      setLivro(dados.livro);
      setMinhaNota(dados.minhaNota);
      setFavorito(dados.favorito);
      setCurti(Boolean(dados.curti));
      setLi(Boolean(dados.li));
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
  }, [carregar, carregandoAuth, logado]);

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

  // RF08 — atalho da equipe para mudar a disponibilidade
  async function mudarStatus(status) {
    try {
      const r = await livrosApi.alterarStatus(id, status);
      setLivro((l) => ({
        ...l,
        status_disponibilidade: r.livro.status_disponibilidade,
      }));
      avisar(r.mensagem);
    } catch (erro) {
      avisar(erro.message, 'erro');
    }
  }

  if (estado === 'carregando') return <TelaCarregamento telaCheia={false} />;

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
      <Link to="/" className="voltar">
        ← Voltar ao acervo
      </Link>

      <article className="detalhe__ficha">
        <div className="detalhe__capa">
          <CapaLivro livro={livro} tamanho="grande" />
          {livro.arquivo_texto ? (
            <>
              <Link to={`/ler/${livro.id}`} className="botao botao--primario botao--bloco">
                📖 Ler agora
              </Link>
              <p className="detalhe__fonte-leitura">Obra em domínio público · leia aqui mesmo, no site</p>
            </>
          ) : !livro.link_leitura ? (
            <>
              <ArquivoPessoal livroId={livro.id} />
              <OndeComprar livro={livro} />
            </>
          ) : (
            livro.link_leitura && (
              <>
                <a
                  href={livro.link_leitura}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="botao botao--primario botao--bloco"
                >
                  📖 Ler grátis
                </a>
                <p className="detalhe__fonte-leitura">
                  Obra em domínio público · texto completo
                  {livro.link_leitura.includes('wikisource.org') ? ' na Wikisource' : ''}
                </p>
              </>
            )
          )}
        </div>

        <div className="detalhe__info">
          <div className="detalhe__selos">
            {!particular && <SeloClassificacao valor={livro.classificacao_etaria} grande />}
            {livro.status_disponibilidade !== 'disponivel' && <SeloStatus valor={livro.status_disponibilidade} />}
            {livro.genero !== 'Meus livros' && <span className="etiqueta">{livro.genero}</span>}
            {livro.tematica && <span className="etiqueta etiqueta--verde">{livro.tematica}</span>}
          </div>

          <h1 className="detalhe__titulo">{livro.titulo}</h1>
          {livro.autor && <p className="detalhe__autor">por {livro.autor}</p>}
          {!particular && (
            <p className={`detalhe__acesso ${podeLer ? 'detalhe__acesso--sim' : ''}`}>
              {livro.arquivo_texto
                ? '📖 Você pode ler este livro aqui, de graça.'
                : livro.link_leitura
                  ? '📖 Grátis: o texto completo abre em outra aba.'
                  : '📕 O texto deste livro não está no site (ele ainda tem direitos autorais). Leia com o seu próprio PDF/EPUB ou veja onde comprar.'}
            </p>
          )}
          {particular && (
            <p className="detalhe__particular">
              🔒 Livro da sua estante · só você vê · <Link to="/estante">editar na Minha estante</Link>
            </p>
          )}

          <ColecoesDoLivro livroId={livro.id} />

          {semNotas ? (
            !particular && (
              <p className="detalhe__sem-nota">
                ⭐ Ninguém deu nota ainda. Já leu? Toque nas estrelas para avaliar
                {stats?.leitores ? ` · 📖 ${plural(stats.leitores, 'leitor', 'leitores')}` : ''}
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
                      📖 {plural(stats.leitores, 'leitor', 'leitores')}
                    </span>
                    <span title="Pessoas que curtiram">♥ {plural(stats.curtidas, 'curtida', 'curtidas')}</span>
                  </p>
                </div>
              )}
            </div>
          )}

          {livro.descricao && !particular && <p className="detalhe__descricao">{livro.descricao}</p>}

          {livro.sinopse && (
            <section>
              <h2 className="titulo-pequeno">Sinopse</h2>
              <p className="detalhe__sinopse">{livro.sinopse}</p>
            </section>
          )}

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
              <div>
                <dt>Temática</dt>
                <dd>{livro.tematica || '—'}</dd>
              </div>
              <div>
                <dt>Classificação</dt>
                <dd>{rotuloDe(CLASSIFICACOES, livro.classificacao_etaria)}</dd>
              </div>
              <div>
                <dt>Situação</dt>
                <dd>{rotuloDe(STATUS, livro.status_disponibilidade)}</dd>
              </div>
            </dl>
          )}

          {ehEquipe && !particular && (
            <div className="cartao cartao--equipe">
              <strong>Área da equipe</strong>
              <label className="campo-inline">
                <span>Situação do exemplar</span>
                <select value={livro.status_disponibilidade} onChange={(e) => mudarStatus(e.target.value)}>
                  {STATUS.map((s) => (
                    <option key={s.valor} value={s.valor}>
                      {s.rotulo}
                    </option>
                  ))}
                </select>
              </label>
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
