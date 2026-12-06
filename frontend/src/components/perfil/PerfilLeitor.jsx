// =====================================================================
// PERFIL DE LEITOR (estilo Letterboxd) — RF35, RF37
// Usado em /perfil (o próprio, editável) e /leitores/:id (público).
//   * Cabeçalho: avatar grande + nome + Livros lidos · Este ano · Resenhas
//   * Faixa "Livros favoritos" com 4 capas (vagas vazias com o Avelã)
//   * Abas: Diário · Resenhas · Notas (+ Quero Ler no próprio perfil)
// =====================================================================
import { useEffect, useMemo, useRef, useState } from 'react';
import { Link } from 'react-router-dom';
import { useToast } from '../../contexts/ToastContext.jsx';
import { livrosApi, perfilApi, resenhasApi } from '../../services/api.js';
import { formatarMedia, plural } from '../../utils/formatar.js';
import Avela from '../avela/Avela.jsx';
import EstadoVazio from '../avela/EstadoVazio.jsx';
import CapaLivro from '../livros/CapaLivro.jsx';
import { Estrelas } from '../livros/Estrelas.jsx';
import HistogramaNotas from '../livros/HistogramaNotas.jsx';
import CardResenha from '../resenhas/CardResenha.jsx';
import { useCurtirResenha } from '../resenhas/SecaoResenhas.jsx';
import { Coracao } from '../ui/BotaoCurtir.jsx';
import ModalConfirmar from '../ui/ModalConfirmar.jsx';

const MESES = ['janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho', 'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro'];

// ---------------------------------------------------------------------
// Cabeçalho com os 3 números
// ---------------------------------------------------------------------
function CabecalhoLeitor({ leitor, estatisticas, children }) {
  const numeros = [
    { valor: estatisticas.livrosLidos, rotulo: 'Livros lidos' },
    { valor: estatisticas.lidosNoAno, rotulo: `Em ${estatisticas.ano}` },
    { valor: estatisticas.totalResenhas, rotulo: 'Resenhas' },
  ];
  return (
    <header className="leitor__cabeca cartao">
      <span className="avatar-redondo avatar-redondo--g">
        <Avela tamanho={96} variante={leitor.avatar_avela} somenteRosto decorativo />
      </span>
      <div className="leitor__nome">
        <h1>{leitor.nome}</h1>
        {children}
      </div>
      <dl className="leitor__numeros">
        {numeros.map((n) => (
          <div key={n.rotulo}>
            <dd>{n.valor}</dd>
            <dt>{n.rotulo}</dt>
          </div>
        ))}
      </dl>
    </header>
  );
}

// ---------------------------------------------------------------------
// Escolher um livro para uma vaga do Top 4
// ---------------------------------------------------------------------
function ModalEscolherLivro({ aberto, aoEscolher, aoFechar }) {
  const dialogo = useRef(null);
  const [busca, setBusca] = useState('');
  const [livros, setLivros] = useState([]);

  useEffect(() => {
    const el = dialogo.current;
    if (!el) return;
    if (aberto && !el.open) el.showModal();
    if (!aberto && el.open) el.close();
    if (aberto) setBusca('');
  }, [aberto]);

  useEffect(() => {
    if (!aberto) return undefined;
    const espera = setTimeout(() => {
      livrosApi
        .listar({ busca, porPagina: 8, ordem: busca ? undefined : 'nota' })
        .then((r) => setLivros(r.livros))
        .catch(() => setLivros([]));
    }, 250);
    return () => clearTimeout(espera);
  }, [busca, aberto]);

  return (
    <dialog ref={dialogo} className="modal modal-escolher" onCancel={aoFechar} aria-labelledby="titulo-escolher">
      <h2 id="titulo-escolher">Escolha um favorito</h2>
      <input
        type="search"
        placeholder="Buscar por título ou autor…"
        value={busca}
        onChange={(e) => setBusca(e.target.value)}
        aria-label="Buscar livro"
      />
      <ul className="modal-escolher__lista">
        {livros.map((l) => (
          <li key={l.id}>
            <button type="button" onClick={() => aoEscolher(l)}>
              <span className="modal-escolher__capa">
                <CapaLivro livro={l} />
              </span>
              <span>
                <strong>{l.titulo}</strong>
                {l.autor && <small>{l.autor}</small>}
              </span>
            </button>
          </li>
        ))}
        {!livros.length && <li className="texto-suave">Nenhum livro encontrado.</li>}
      </ul>
      <div className="modal__acoes">
        <button type="button" className="botao botao--fantasma" onClick={aoFechar}>
          Fechar
        </button>
      </div>
    </dialog>
  );
}

// ---------------------------------------------------------------------
// Faixa dos 4 favoritos
// ---------------------------------------------------------------------
function FaixaFavoritos({ top4, editavel, aoMudar }) {
  const [vaga, setVaga] = useState(null);
  const vazio = top4.every((l) => !l);

  function salvar(lista) {
    aoMudar?.(lista);
  }

  if (!editavel && vazio) return null;

  return (
    <section className="favoritos-perfil" aria-labelledby="titulo-favoritos">
      <h2 id="titulo-favoritos" className="titulo-secao">
        Livros favoritos
      </h2>
      <ul className="favoritos-perfil__vagas">
        {top4.map((livro, i) => (
          <li key={i} className="favoritos-perfil__vaga">
            {livro ? (
              <>
                <Link to={`/livros/${livro.id}`} className="favoritos-perfil__capa" title={livro.titulo}>
                  <CapaLivro livro={livro} />
                </Link>
                {editavel && (
                  <button
                    type="button"
                    className="favoritos-perfil__remover"
                    aria-label={`Tirar ${livro.titulo} dos favoritos`}
                    onClick={() => salvar(top4.map((l, j) => (j === i ? null : l)))}
                  >
                    ×
                  </button>
                )}
              </>
            ) : editavel ? (
              <button type="button" className="favoritos-perfil__vazia" onClick={() => setVaga(i)} aria-label={`Escolher favorito ${i + 1}`}>
                <Avela tamanho={54} expressao="pensativo" variante="leitor" somenteRosto decorativo />
                <span>{vazio && i === 0 ? 'Escolha seus 4 favoritos' : 'Escolher'}</span>
              </button>
            ) : (
              <span className="favoritos-perfil__vazia favoritos-perfil__vazia--fixa" aria-hidden="true">
                <Avela tamanho={44} expressao="dormindo" variante="noturno" somenteRosto decorativo />
              </span>
            )}
          </li>
        ))}
      </ul>
      {editavel && (
        <ModalEscolherLivro
          aberto={vaga !== null}
          aoFechar={() => setVaga(null)}
          aoEscolher={(livro) => {
            const lista = top4.map((l) => (l?.id === livro.id ? null : l));
            lista[vaga] = livro;
            setVaga(null);
            salvar(lista);
          }}
        />
      )}
    </section>
  );
}

// ---------------------------------------------------------------------
// Diário agrupado por mês (como o "diary" do Letterboxd)
// ---------------------------------------------------------------------
function Diario({ leituras, editavel, aoExcluir }) {
  const grupos = useMemo(() => {
    const mapa = new Map();
    leituras.forEach((l) => {
      const chave = l.lido_em ? l.lido_em.slice(0, 7) : 'sem-data';
      if (!mapa.has(chave)) mapa.set(chave, []);
      mapa.get(chave).push(l);
    });
    return [...mapa.entries()];
  }, [leituras]);

  if (!leituras.length) {
    return (
      <EstadoVazio
        titulo={editavel ? 'Você ainda não registrou nenhuma leitura' : 'Nenhuma leitura registrada ainda'}
        mensagem={editavel ? 'Na página de um livro, toque em “Li” ou em “Registrar leitura”.' : undefined}
        expressao="pensativo"
      >
        {editavel && (
          <Link to="/" className="botao botao--primario">
            Explorar o acervo
          </Link>
        )}
      </EstadoVazio>
    );
  }

  return (
    <div className="diario">
      {grupos.map(([chave, itens]) => {
        const [ano, mes] = chave.split('-');
        return (
          <section key={chave} className="diario__mes">
            <h3 className="diario__titulo-mes">
              {chave === 'sem-data' ? (
                'Sem data'
              ) : (
                <>
                  {MESES[Number(mes) - 1]} <span>{ano}</span>
                </>
              )}
            </h3>
            <ul className="diario__lista">
              {itens.map((l) => (
                <li key={l.id} className="diario__item">
                  <span className="diario__dia">{l.lido_em ? Number(l.lido_em.slice(8, 10)) : '—'}</span>
                  <Link to={`/livros/${l.livros?.id}`} className="diario__capa" aria-hidden="true" tabIndex={-1}>
                    {l.livros && <CapaLivro livro={l.livros} />}
                  </Link>
                  <div className="diario__info">
                    <Link to={`/livros/${l.livros?.id}`} className="diario__livro">
                      {l.livros?.titulo}
                    </Link>
                    {l.livros?.autor && <small>{l.livros.autor}</small>}
                  </div>
                  <span className="diario__nota">{l.nota ? <Estrelas valor={l.nota} tamanho={14} /> : null}</span>
                  <span className="diario__icones">
                    {l.releitura && (
                      <span title="Releitura" aria-label="Releitura">
                        ↻
                      </span>
                    )}
                    {l.curtiu && (
                      <span className="diario__coracao" title="Curtiu" aria-label="Curtiu">
                        <Coracao cheio tamanho={14} />
                      </span>
                    )}
                    {l.resenha_id && (
                      <span title="Com resenha" aria-label="Com resenha">
                        ✎
                      </span>
                    )}
                  </span>
                  {editavel && (
                    <button
                      type="button"
                      className="botao-link botao-link--perigo diario__apagar"
                      aria-label={`Apagar a leitura de ${l.livros?.titulo}`}
                      onClick={() => aoExcluir(l)}
                    >
                      Apagar
                    </button>
                  )}
                </li>
              ))}
            </ul>
          </section>
        );
      })}
    </div>
  );
}

// ---------------------------------------------------------------------
// Componente principal
// props: dados (resposta de /usuarios/:id/perfil-publico), leituras,
//        editavel, abasExtras [{id, rotulo, contador, conteudo}],
//        aoExcluirLeitura, aoAtualizar (recarrega)
// ---------------------------------------------------------------------
export default function PerfilLeitor({ dados, leituras, editavel = false, abasExtras = [], aoExcluirLeitura, acoesCabecalho, usuarioAtualId }) {
  const { avisar } = useToast();
  const [aba, setAba] = useState('diario');
  const [top4, setTop4] = useState(dados.top4);
  const [resenhas, setResenhas] = useState(dados.resenhas);
  const [leituraParaApagar, setLeituraParaApagar] = useState(null);
  const curtir = useCurtirResenha(setResenhas);

  useEffect(() => {
    setTop4(dados.top4);
    setResenhas(dados.resenhas);
  }, [dados]);

  async function salvarTop4(lista) {
    const anterior = top4;
    setTop4(lista);
    try {
      const r = await perfilApi.salvarTop4(lista.map((l) => l?.id ?? null));
      setTop4(r.top4);
      avisar(r.mensagem);
    } catch (e) {
      setTop4(anterior);
      avisar(e.message, 'erro');
    }
  }

  async function excluirResenha(resenha) {
    try {
      const r = await resenhasApi.excluir(resenha.id);
      setResenhas((lista) => lista.filter((x) => x.id !== resenha.id));
      avisar(r.mensagem);
    } catch (e) {
      avisar(e.message, 'erro');
    }
  }

  const est = dados.estatisticas;
  const abas = [
    { id: 'diario', rotulo: 'Diário', contador: leituras?.length },
    { id: 'resenhas', rotulo: 'Resenhas', contador: est.totalResenhas },
    { id: 'notas', rotulo: 'Notas', contador: est.totalNotas },
    ...abasExtras,
  ];
  const extra = abasExtras.find((a) => a.id === aba);

  return (
    <div className="container leitor">
      <CabecalhoLeitor leitor={dados.leitor} estatisticas={est}>
        {acoesCabecalho}
      </CabecalhoLeitor>

      <FaixaFavoritos top4={top4} editavel={editavel} aoMudar={salvarTop4} />

      <div className="abas" role="tablist" aria-label="Seções do perfil">
        {abas.map((a) => (
          <button
            key={a.id}
            type="button"
            role="tab"
            aria-selected={aba === a.id}
            className={`aba ${aba === a.id ? 'ativa' : ''}`}
            onClick={() => setAba(a.id)}
          >
            {a.rotulo}
            {a.contador !== undefined && a.contador !== null && <span className="aba__contador">{a.contador}</span>}
          </button>
        ))}
      </div>

      {aba === 'diario' &&
        (leituras === null ? (
          <p className="texto-suave">Carregando…</p>
        ) : (
          <Diario leituras={leituras} editavel={editavel} aoExcluir={setLeituraParaApagar} />
        ))}

      {aba === 'resenhas' &&
        (resenhas.length === 0 ? (
          <EstadoVazio
            titulo={editavel ? 'Você ainda não escreveu resenhas' : 'Nenhuma resenha ainda'}
            mensagem={editavel ? 'Que tal contar o que achou do último livro que leu?' : undefined}
            variante="cachecol"
            expressao="feliz"
          />
        ) : (
          <ul className="lista-resenhas">
            {resenhas.map((r) => (
              <CardResenha
                key={r.id}
                resenha={r}
                mostrarLivro
                ehMinha={usuarioAtualId === r.usuario_id}
                aoCurtir={curtir}
                aoExcluir={editavel ? excluirResenha : undefined}
              />
            ))}
          </ul>
        ))}

      {aba === 'notas' && (
        <section className="cartao notas-leitor">
          {est.totalNotas === 0 ? (
            <EstadoVazio titulo="Nenhuma nota ainda" mensagem={editavel ? 'Dê estrelas aos livros que você leu.' : undefined} />
          ) : (
            <>
              <div className="notas-leitor__resumo">
                <span className="detalhe__media">{formatarMedia(est.media)}</span>
                <div>
                  <Estrelas valor={est.media} tamanho={20} />
                  <small>Média de {plural(est.totalNotas, 'nota', 'notas')}</small>
                </div>
              </div>
              <HistogramaNotas histograma={est.histograma} rotulo="Distribuição das notas deste leitor" />
            </>
          )}
        </section>
      )}

      {extra?.conteudo}

      <ModalConfirmar
        aberto={Boolean(leituraParaApagar)}
        titulo="Apagar esta leitura do diário?"
        mensagem="A nota e a resenha do livro continuam salvas."
        textoConfirmar="Apagar"
        perigo
        aoConfirmar={async () => {
          await aoExcluirLeitura?.(leituraParaApagar);
          setLeituraParaApagar(null);
        }}
        aoCancelar={() => setLeituraParaApagar(null)}
      />
    </div>
  );
}
