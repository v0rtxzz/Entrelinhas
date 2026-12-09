// =====================================================================
// "ESTE LIVRO ESTÁ EM..." + ADICIONAR À COLEÇÃO — RF42, RF43
// Mostra as coleções oficiais que têm o livro (para navegar entre elas)
// e deixa a pessoa colocar/tirar o livro das coleções dela.
// =====================================================================
import { useCallback, useEffect, useRef, useState } from 'react';
import { Link } from 'react-router-dom';
import { useAuth } from '../../contexts/AuthContext.jsx';
import { useToast } from '../../contexts/ToastContext.jsx';
import { useMarcas } from '../../contexts/MarcasContext.jsx';
import { colecoesApi } from '../../services/api.js';
import IconeAvela from '../avela/IconeAvela.jsx';

export default function ColecoesDoLivro({ livroId }) {
  const { logado } = useAuth();
  const { exigirLogin } = useMarcas();
  const { avisar } = useToast();
  const [oficiais, setOficiais] = useState([]);
  const [minhas, setMinhas] = useState([]);
  const [aberto, setAberto] = useState(false);
  const [nova, setNova] = useState('');
  const [ocupado, setOcupado] = useState(null);
  const caixa = useRef(null);

  const carregar = useCallback(() => {
    colecoesApi
      .doLivro(livroId)
      .then(({ colecoes, minhas: m }) => {
        setOficiais(colecoes);
        setMinhas(m);
      })
      .catch(() => {});
  }, [livroId]);

  useEffect(() => {
    carregar();
  }, [carregar, logado]);

  // fecha ao clicar fora ou apertar Esc
  useEffect(() => {
    if (!aberto) return undefined;
    const fora = (e) => caixa.current && !caixa.current.contains(e.target) && setAberto(false);
    const esc = (e) => e.key === 'Escape' && setAberto(false);
    document.addEventListener('mousedown', fora);
    document.addEventListener('keydown', esc);
    return () => {
      document.removeEventListener('mousedown', fora);
      document.removeEventListener('keydown', esc);
    };
  }, [aberto]);

  async function alternar(c) {
    setOcupado(c.id);
    try {
      const r = c.contem ? await colecoesApi.removerLivro(c.id, livroId) : await colecoesApi.adicionarLivro(c.id, livroId);
      setMinhas((lista) => lista.map((x) => (x.id === c.id ? { ...x, contem: !x.contem } : x)));
      avisar(r.mensagem);
    } catch (e) {
      avisar(e.message, 'erro');
    } finally {
      setOcupado(null);
    }
  }

  async function criar(e) {
    e.preventDefault();
    const titulo = nova.trim();
    if (!titulo) return;
    setOcupado('nova');
    try {
      const { colecao } = await colecoesApi.criar({ titulo, livroId: Number(livroId) });
      setMinhas((lista) => [{ ...colecao, contem: true }, ...lista]);
      setNova('');
      avisar(`Coleção "${colecao.titulo}" criada com este livro.`);
    } catch (falha) {
      avisar(falha.message, 'erro');
    } finally {
      setOcupado(null);
    }
  }

  function abrir() {
    if (!logado) {
      exigirLogin?.();
      return;
    }
    setAberto((v) => !v);
  }

  const nas = minhas.filter((c) => c.contem);

  return (
    <section className="colecoes-livro" aria-label="Coleções deste livro">
      {(oficiais.length > 0 || nas.length > 0) && (
        <div className="colecoes-livro__lista">
          <span className="colecoes-livro__rotulo">Está em:</span>
          {[...oficiais, ...nas].map((c) => (
            <Link key={c.id} to={`/colecoes/${c.slug}`} className={`chip-colecao ${c.minha ? 'chip-colecao--minha' : ''}`}>
              <IconeAvela categoria={c.categoria} tamanho={20} /> {c.titulo}
            </Link>
          ))}
        </div>
      )}

      <div className="colecoes-livro__adicionar" ref={caixa}>
        <button type="button" className="botao botao--fantasma botao--p" onClick={abrir} aria-expanded={aberto}>
          ＋ Adicionar à coleção
        </button>
        {aberto && (
          <div className="menu-colecoes" role="dialog" aria-label="Minhas coleções">
            {minhas.length > 0 ? (
              <ul>
                {minhas.map((c) => (
                  <li key={c.id}>
                    <label>
                      <input
                        type="checkbox"
                        checked={c.contem}
                        disabled={ocupado === c.id}
                        onChange={() => alternar(c)}
                      />
                      <span>{c.titulo}</span>
                      {!c.publica && <small>particular</small>}
                    </label>
                  </li>
                ))}
              </ul>
            ) : (
              <p className="menu-colecoes__vazio">Você ainda não tem coleções. Crie a primeira:</p>
            )}
            <form onSubmit={criar} className="menu-colecoes__nova">
              <input
                value={nova}
                onChange={(e) => setNova(e.target.value)}
                placeholder="Nova coleção…"
                maxLength={120}
                aria-label="Nome da nova coleção"
              />
              <button type="submit" className="botao botao--primario botao--p" disabled={!nova.trim() || ocupado === 'nova'}>
                Criar
              </button>
            </form>
          </div>
        )}
      </div>
    </section>
  );
}
