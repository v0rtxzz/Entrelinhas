// =====================================================================
// UMA COLEÇÃO — RF42, RF43
// Livros em ordem e por seção, com progresso ("você leu 3 de 12") e
// "próximo livro". Nas coleções da pessoa: editar, apagar e tirar livros.
// =====================================================================
import { useCallback, useEffect, useMemo, useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import { useAuth } from '../contexts/AuthContext.jsx';
import { useToast } from '../contexts/ToastContext.jsx';
import { useMarcas } from '../contexts/MarcasContext.jsx';
import { colecoesApi } from '../services/api.js';
import { agruparPorSecao, contarObras, nomeCategoria, temOrdem } from '../utils/colecoes.js';
import CardLivro from '../components/livros/CardLivro.jsx';
import FormColecao from '../components/colecoes/FormColecao.jsx';
import TelaCarregamento from '../components/avela/TelaCarregamento.jsx';
import EstadoVazio from '../components/avela/EstadoVazio.jsx';

const normalizar = (t = '') =>
  t
    .normalize('NFD')
    .replace(/[̀-ͯ]/g, '')
    .toLowerCase();

const idDaSecao = (nome) => `parte-${normalizar(nome).replace(/[^a-z0-9]+/g, '-')}`;

/** Leva a tela e o foco do teclado até o título da parte escolhida. */
function irPara(nome) {
  const titulo = document.getElementById(idDaSecao(nome));
  if (!titulo) return;
  const calmo = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  titulo.scrollIntoView({ behavior: calmo ? 'auto' : 'smooth', block: 'start' });
  titulo.focus({ preventScroll: true });
}

export default function Colecao() {
  const { slug } = useParams();
  const navegar = useNavigate();
  const { logado } = useAuth();
  const { avisar } = useToast();
  const { marcas } = useMarcas();
  const [dados, setDados] = useState(null);
  const [estado, setEstado] = useState('carregando');
  const [busca, setBusca] = useState('');
  const [soNaoLidos, setSoNaoLidos] = useState(false);
  const [editando, setEditando] = useState(false);

  const carregar = useCallback(async () => {
    try {
      setDados(await colecoesApi.buscar(slug));
      setEstado('pronto');
    } catch (e) {
      setEstado(e.status === 404 ? 'nao-encontrada' : 'erro');
    }
  }, [slug]);

  useEffect(() => {
    setEstado('carregando');
    carregar();
  }, [carregar, logado]);

  // "Li" marcado nos cards atualiza o progresso na hora
  const livros = useMemo(
    () => (dados?.livros || []).map((l, i) => ({ ...l, numero: i + 1, lido: logado ? marcas.lidos.has(l.id) : false })),
    [dados, marcas.lidos, logado],
  );
  const lidos = livros.filter((l) => l.lido).length;
  const proximo = logado ? livros.find((l) => !l.lido) : null;

  const visiveis = useMemo(() => {
    const termo = normalizar(busca.trim());
    return livros.filter(
      (l) =>
        (!soNaoLidos || !l.lido) &&
        (!termo || normalizar(`${l.titulo} ${l.autor || ''} ${l.secao || ''}`).includes(termo)),
    );
  }, [livros, busca, soNaoLidos]);
  const grupos = useMemo(() => agruparPorSecao(visiveis), [visiveis]);
  const secoes = grupos.filter((g) => g.nome);

  if (estado === 'carregando') return <TelaCarregamento mensagem="Abrindo a coleção..." />;
  if (estado !== 'pronto') {
    return (
      <div className="container">
        <EstadoVazio
          titulo={estado === 'nao-encontrada' ? 'Coleção não encontrada' : 'Não foi possível abrir a coleção'}
          mensagem="Ela pode ter sido apagada ou ser particular."
        >
          <Link to="/colecoes" className="botao botao--primario">
            Ver coleções
          </Link>
        </EstadoVazio>
      </div>
    );
  }

  const { colecao } = dados;
  const total = livros.length;
  const pct = total ? Math.round((lidos / total) * 100) : 0;

  async function salvarEdicao(novos) {
    await colecoesApi.atualizar(colecao.id, novos);
    setEditando(false);
    avisar('Coleção atualizada.');
    carregar();
  }

  async function apagar() {
    if (!window.confirm(`Apagar a coleção "${colecao.titulo}"? Os livros continuam no acervo.`)) return;
    try {
      await colecoesApi.excluir(colecao.id);
      avisar('Coleção apagada.');
      navegar('/colecoes?categoria=pessoal');
    } catch (e) {
      avisar(e.message, 'erro');
    }
  }

  async function tirar(livro) {
    try {
      await colecoesApi.removerLivro(colecao.id, livro.id);
      setDados((d) => ({ ...d, livros: d.livros.filter((l) => l.id !== livro.id) }));
      avisar(`"${livro.titulo}" saiu da coleção.`);
    } catch (e) {
      avisar(e.message, 'erro');
    }
  }

  async function copiarLink() {
    try {
      await navigator.clipboard.writeText(window.location.href);
      avisar('Link copiado!');
    } catch {
      avisar('Não foi possível copiar o link.', 'erro');
    }
  }

  return (
    <div className="container colecao">
      <Link to={colecao.minha ? '/colecoes?categoria=pessoal' : `/colecoes?categoria=${colecao.categoria}`} className="voltar">
        ← {colecao.minha ? 'Minhas coleções' : nomeCategoria(colecao.categoria)}
      </Link>

      <header className="colecao__topo">
        <div className="colecao__texto">
          <p className="colecao__categoria">
            {colecao.minha ? (colecao.publica ? 'Minha coleção · pública' : 'Minha coleção · particular') : nomeCategoria(colecao.categoria)}
            {colecao.dono && !colecao.minha && ` · por ${colecao.dono.nome}`}
          </p>
          <h1>{colecao.titulo}</h1>
          {colecao.descricao && <p className="colecao__descricao">{colecao.descricao}</p>}

          <div className="colecao__resumo">
            <span>
              <strong>{contarObras(total, colecao.categoria)}</strong>
            </span>
            {logado && total > 0 && (
              <span className="colecao__progresso">
                <span className="colecao__barra" aria-hidden="true">
                  <span style={{ width: `${pct}%` }} />
                </span>
                Você leu <strong>{lidos}</strong> de {total} ({pct}%)
              </span>
            )}
          </div>

          <div className="colecao__acoes">
            {proximo && (
              <Link to={proximo.arquivo_texto ? `/ler/${proximo.id}` : `/livros/${proximo.id}`} className="botao botao--primario">
                {lidos ? 'Próximo' : 'Começar'}: {proximo.titulo}
              </Link>
            )}
            {!logado && (
              <Link to="/entrar" className="botao botao--fantasma">
                Entre para acompanhar seu progresso
              </Link>
            )}
            {(colecao.publica || !colecao.minha) && (
              <button type="button" className="botao botao--fantasma" onClick={copiarLink}>
                Copiar link
              </button>
            )}
            {colecao.minha && (
              <>
                <button type="button" className="botao botao--fantasma" onClick={() => setEditando((v) => !v)}>
                  ✎ Editar
                </button>
                <button type="button" className="botao botao--perigo-suave" onClick={apagar}>
                  Apagar
                </button>
              </>
            )}
          </div>
        </div>
      </header>

      {editando && (
        <FormColecao
          inicial={colecao}
          textoBotao="Salvar"
          aoSalvar={salvarEdicao}
          aoCancelar={() => setEditando(false)}
        />
      )}

      {total > 6 && (
        <div className="colecao__filtros">
          <input
            type="search"
            placeholder="Buscar nesta coleção…"
            value={busca}
            onChange={(e) => setBusca(e.target.value)}
            aria-label="Buscar nesta coleção"
          />
          {logado && (
            <label>
              <input type="checkbox" checked={soNaoLidos} onChange={(e) => setSoNaoLidos(e.target.checked)} /> Só os
              que ainda não li
            </label>
          )}
        </div>
      )}

      {!total && (
        <EstadoVazio
          titulo="Coleção vazia"
          mensagem="Abra a página de qualquer livro e use “Adicionar à coleção”."
        >
          <Link to="/" className="botao botao--primario">
            Ir ao acervo
          </Link>
        </EstadoVazio>
      )}
      {total > 0 && !visiveis.length && <p className="colecao__nada">Nada com esse filtro.</p>}

      {secoes.length > 2 && (
        <nav className="colecao__indice" aria-label="Partes desta coleção">
          {secoes.map((g) => (
            <button key={g.nome} type="button" onClick={() => irPara(g.nome)}>
              {g.nome} <small>{g.livros.length}</small>
            </button>
          ))}
        </nav>
      )}

      {grupos.map((g) => {
        const lidosNaSecao = g.livros.filter((l) => l.lido).length;
        return (
          <section key={g.nome || 'livros'} className="colecao__secao">
            {g.nome && (
              <h2 className="colecao__secao-titulo" id={idDaSecao(g.nome)} tabIndex={-1}>
                {g.nome}
                {logado && (
                  <small>
                    {lidosNaSecao}/{g.livros.length}
                  </small>
                )}
              </h2>
            )}
            <div className="grade-livros">
              {g.livros.map((l) => (
                <div key={l.id} className="colecao__item">
                  {temOrdem(colecao.categoria) && (
                    <p className="colecao__numero">
                      <span className="sr-only">Número </span>
                      {l.numero}
                    </p>
                  )}
                  <CardLivro livro={l} />
                  {colecao.minha && (
                    <button type="button" className="link-botao colecao__tirar" onClick={() => tirar(l)}>
                      tirar da coleção
                    </button>
                  )}
                </div>
              ))}
            </div>
          </section>
        );
      })}
    </div>
  );
}
