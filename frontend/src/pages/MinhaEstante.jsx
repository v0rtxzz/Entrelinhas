// =====================================================================
// MINHA ESTANTE — RF44
// * Livros que a pessoa cadastrou (não estão no acervo) — só ela vê.
// * Livros do acervo para os quais ela enviou o próprio PDF/EPUB.
// * Atalho para as coleções dela.
// =====================================================================
import { useCallback, useEffect, useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { useToast } from '../contexts/ToastContext.jsx';
import { colecoesApi, livrosApi, meusLivrosApi, pessoaisApi } from '../services/api.js';
import CapaLivro from '../components/livros/CapaLivro.jsx';
import CardColecao from '../components/colecoes/CardColecao.jsx';
import FormMeuLivro from '../components/estante/FormMeuLivro.jsx';
import TelaCarregamento from '../components/avela/TelaCarregamento.jsx';

export default function MinhaEstante() {
  const navegar = useNavigate();
  const { avisar } = useToast();
  const [meus, setMeus] = useState(null);
  const [doAcervo, setDoAcervo] = useState([]);
  const [comArquivo, setComArquivo] = useState(new Set());
  const [colecoes, setColecoes] = useState([]);
  const [adicionando, setAdicionando] = useState(false);
  const [editando, setEditando] = useState(null);

  const carregar = useCallback(async () => {
    try {
      const [{ livros }, arquivos, { colecoes: todas }] = await Promise.all([
        meusLivrosApi.listar(),
        pessoaisApi.listar(),
        colecoesApi.listar('pessoal'),
      ]);
      setMeus(livros);
      setComArquivo(arquivos);
      setColecoes(todas.filter((c) => c.minha));
      const meusIds = new Set(livros.map((l) => l.id));
      const outros = [...arquivos].filter((id) => !meusIds.has(id)).slice(0, 60);
      const fichas = await Promise.all(
        outros.map((id) =>
          livrosApi
            .buscar(id)
            .then((r) => r.livro)
            .catch(() => null),
        ),
      );
      setDoAcervo(fichas.filter(Boolean));
    } catch (e) {
      setMeus([]);
      avisar(e.message, 'erro');
    }
  }, [avisar]);

  useEffect(() => {
    carregar();
  }, [carregar]);

  async function criar(dados, arquivo, { etapa, detalhe, podeParar, signal }) {
    let texto = null;
    if (arquivo) {
      // converte ANTES de criar o livro: se o arquivo não servir (ou a pessoa
      // clicar em "Parar"), nada é criado
      etapa('Preparando o arquivo…');
      podeParar(true);
      try {
        const { converterArquivo } = await import('../utils/converterArquivo.js');
        texto = await converterArquivo(
          arquivo,
          (p, m) => {
            const fase = m?.startsWith('Reconhecendo') ? 'Reconhecendo o texto…' : 'Preparando o arquivo…';
            etapa(`${fase} ${Math.round(p * 100)}%`);
            if (m) detalhe(m);
          },
          { signal },
        );
      } finally {
        podeParar(false);
        detalhe('');
      }
    }
    if (signal?.aborted) throw new DOMException('Parado', 'AbortError');
    etapa('Salvando…');
    const { livro } = await meusLivrosApi.criar(dados);
    if (texto) {
      etapa('Guardando o arquivo…');
      try {
        await pessoaisApi.enviar(livro.id, { ...texto, livro_id: livro.id });
      } catch (falha) {
        // não deixa um livro "pela metade" (criado sem o arquivo que a pessoa escolheu)
        await meusLivrosApi.excluir(livro.id).catch(() => {});
        throw new Error(`O livro não foi criado. ${falha.message || 'Não foi possível guardar o arquivo. Tente de novo.'}`);
      }
    }
    avisar(texto ? 'Livro na estante e pronto para ler!' : 'Livro na estante! Envie o arquivo quando quiser.');
    navegar(texto ? `/ler/${livro.id}` : `/livros/${livro.id}`);
  }

  async function salvarEdicao(dados) {
    const { livro } = await meusLivrosApi.atualizar(editando.id, dados);
    setMeus((lista) => lista.map((l) => (l.id === livro.id ? livro : l)));
    setEditando(null);
    avisar('Livro atualizado.');
  }

  async function apagar(livro) {
    if (
      !window.confirm(
        `Tirar "${livro.titulo}" da sua estante? O arquivo, o progresso e os grifos dele também serão apagados.`,
      )
    )
      return;
    try {
      if (comArquivo.has(livro.id)) await pessoaisApi.remover(livro.id).catch(() => {});
      await meusLivrosApi.excluir(livro.id);
      setMeus((lista) => lista.filter((l) => l.id !== livro.id));
      avisar('Livro removido da estante.');
    } catch (e) {
      avisar(e.message, 'erro');
    }
  }

  if (!meus) return <TelaCarregamento mensagem="Arrumando a sua estante..." />;

  return (
    <div className="container estante">
      <header className="colecoes__topo">
        <div>
          <h1>Minha estante</h1>
          <p className="colecoes__subtitulo">
            Seus livros particulares e os arquivos que você enviou. Tudo aqui é só seu — não aparece no acervo nem
            para outras pessoas.
          </p>
        </div>
        {!adicionando && (
          <button type="button" className="botao botao--primario" onClick={() => setAdicionando(true)}>
            + Adicionar um livro meu
          </button>
        )}
      </header>

      {adicionando && (
        <>
          <p className="estante__dica">
            O livro já está no acervo? Então não precisa cadastrar: abra a página dele e use{' '}
            <strong>“Enviar meu PDF ou EPUB”</strong>.
          </p>
          <FormMeuLivro comArquivo aoSalvar={criar} aoCancelar={() => setAdicionando(false)} />
        </>
      )}

      <section aria-labelledby="titulo-meus">
        <h2 id="titulo-meus" className="titulo-secao">
          Meus livros <small className="estante__conta">{meus.length}</small>
        </h2>
        {!meus.length && !adicionando && (
          <p className="estante__vazio">
            Nenhum livro ainda. Use <strong>“Adicionar um livro meu”</strong> para cadastrar um livro que não está no
            acervo e ler o seu PDF ou EPUB aqui.
          </p>
        )}
        <ul className="estante__lista">
          {meus.map((l) =>
            editando?.id === l.id ? (
              <li key={l.id} className="estante__editar">
                <FormMeuLivro
                  inicial={l}
                  textoBotao="Salvar"
                  aoSalvar={salvarEdicao}
                  aoCancelar={() => setEditando(null)}
                />
              </li>
            ) : (
              <li key={l.id} className="estante__item">
                <Link to={`/livros/${l.id}`} className="estante__capa">
                  <CapaLivro livro={l} tamanho="pequena" />
                </Link>
                <div className="estante__info">
                  <Link to={`/livros/${l.id}`}>
                    <strong>{l.titulo}</strong>
                  </Link>
                  {(l.autor || l.ano_publicacao) && (
                    <small>{[l.autor, l.ano_publicacao].filter(Boolean).join(' · ')}</small>
                  )}
                  <div className="estante__acoes">
                    {comArquivo.has(l.id) ? (
                      <Link to={`/ler/${l.id}`} className="botao botao--primario botao--p">
                        Ler
                      </Link>
                    ) : (
                      <Link to={`/livros/${l.id}`} className="botao botao--caramelo botao--p">
                        Enviar arquivo
                      </Link>
                    )}
                    <button type="button" className="link-botao" onClick={() => setEditando(l)}>
                      editar
                    </button>
                    <button type="button" className="link-botao" onClick={() => apagar(l)}>
                      apagar
                    </button>
                  </div>
                </div>
              </li>
            ),
          )}
        </ul>
      </section>

      {doAcervo.length > 0 && (
        <section aria-labelledby="titulo-arquivos">
          <h2 id="titulo-arquivos" className="titulo-secao">
            Livros do acervo com o meu arquivo <small className="estante__conta">{doAcervo.length}</small>
          </h2>
          <ul className="estante__lista">
            {doAcervo.map((l) => (
              <li key={l.id} className="estante__item">
                <Link to={`/livros/${l.id}`} className="estante__capa">
                  <CapaLivro livro={l} tamanho="pequena" />
                </Link>
                <div className="estante__info">
                  <Link to={`/livros/${l.id}`}>
                    <strong>{l.titulo}</strong>
                  </Link>
                  {l.autor && <small>{l.autor}</small>}
                  <div className="estante__acoes">
                    <Link
                      to={l.total_volumes > 1 ? `/livros/${l.id}` : `/ler/${l.id}`}
                      className="botao botao--primario botao--p"
                    >
                      {l.total_volumes > 1 ? 'Ver meus volumes' : 'Ler'}
                    </Link>
                  </div>
                </div>
              </li>
            ))}
          </ul>
        </section>
      )}

      <section aria-labelledby="titulo-minhas-colecoes">
        <div className="prateleiras__topo">
          <h2 id="titulo-minhas-colecoes" className="titulo-secao">
            Minhas coleções
          </h2>
          <Link to="/colecoes?categoria=pessoal" className="prateleiras__ver-todas">
            {colecoes.length ? 'Ver todas →' : 'Criar a primeira →'}
          </Link>
        </div>
        {colecoes.length > 0 ? (
          <div className="grade-colecoes">
            {colecoes.map((c) => (
              <CardColecao key={c.id} colecao={c} />
            ))}
          </div>
        ) : (
          <p className="estante__vazio">
            Junte livros do acervo e da sua estante em listas — “Férias”, “Estudo para a prova”… Use “Adicionar à
            coleção” na página de qualquer livro.
          </p>
        )}
      </section>
    </div>
  );
}
