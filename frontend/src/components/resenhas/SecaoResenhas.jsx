// =====================================================================
// MURAL DE RESENHAS DO LIVRO — RF25, RF26, RF27, RF28, RF34
// ---------------------------------------------------------------------
// * Qualquer pessoa lê; logado escreve (pelo modal "Registrar leitura")
// * Autor edita/apaga a própria; equipe pode moderar qualquer uma
// * Ordenação: mais recentes, maiores notas ou mais curtidas
// * Curtir resenhas; spoiler escondido até a pessoa pedir
// =====================================================================
import { useCallback, useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { useAuth } from '../../contexts/AuthContext.jsx';
import { useMarcas } from '../../contexts/MarcasContext.jsx';
import { useToast } from '../../contexts/ToastContext.jsx';
import { resenhasApi } from '../../services/api.js';
import Avela from '../avela/Avela.jsx';
import EstadoVazio from '../avela/EstadoVazio.jsx';
import ModalConfirmar from '../ui/ModalConfirmar.jsx';
import CardResenha from './CardResenha.jsx';

/** Curtir/descurtir uma resenha e atualizar a lista (usado também no perfil). */
export function useCurtirResenha(setResenhas) {
  const { exigirLogin } = useMarcas();
  const { avisar } = useToast();
  return useCallback(
    async (resenha) => {
      if (!exigirLogin()) return;
      try {
        const r = resenha.eu_curti ? await resenhasApi.descurtir(resenha.id) : await resenhasApi.curtir(resenha.id);
        setResenhas((lista) => lista.map((x) => (x.id === resenha.id ? { ...x, ...r } : x)));
      } catch (erro) {
        avisar(erro.message, 'erro');
      }
    },
    [exigirLogin, avisar, setResenhas],
  );
}

export default function SecaoResenhas({ livroId, minhaNota, aoEscrever }) {
  const { logado, perfil, ehEquipe } = useAuth();
  const { avisar } = useToast();

  const [resenhas, setResenhas] = useState([]);
  const [ordem, setOrdem] = useState('recentes');
  const [carregando, setCarregando] = useState(true);
  const [paraExcluir, setParaExcluir] = useState(null);
  const [excluindo, setExcluindo] = useState(false);
  const curtir = useCurtirResenha(setResenhas);

  const carregar = useCallback(async () => {
    setCarregando(true);
    try {
      const { resenhas: lista } = await resenhasApi.doLivro(livroId, ordem);
      setResenhas(lista);
    } catch (erro) {
      avisar(erro.message, 'erro');
    } finally {
      setCarregando(false);
    }
  }, [livroId, ordem, avisar]);

  useEffect(() => {
    carregar();
  }, [carregar, perfil?.id]);

  // Quando a nota muda lá em cima, atualiza as resenhas do próprio usuário
  useEffect(() => {
    if (!perfil) return;
    setResenhas((lista) => lista.map((r) => (r.usuario_id === perfil.id ? { ...r, nota: minhaNota } : r)));
  }, [minhaNota, perfil]);

  async function editar(id, dados) {
    try {
      const { resenha, mensagem } = await resenhasApi.editar(id, dados);
      setResenhas((lista) => lista.map((r) => (r.id === id ? { ...r, ...resenha } : r)));
      avisar(mensagem);
      return true;
    } catch (erro) {
      avisar(erro.detalhes?.texto || erro.message, 'erro');
      return false;
    }
  }

  async function confirmarExclusao() {
    setExcluindo(true);
    try {
      const { mensagem } = await resenhasApi.excluir(paraExcluir.id);
      setResenhas((lista) => lista.filter((r) => r.id !== paraExcluir.id));
      avisar(mensagem);
      setParaExcluir(null);
    } catch (erro) {
      avisar(erro.message, 'erro');
    } finally {
      setExcluindo(false);
    }
  }

  return (
    <section className="secao-resenhas" aria-labelledby="titulo-resenhas">
      <div className="secao-resenhas__topo">
        <h2 id="titulo-resenhas">Resenhas da comunidade</h2>
        <label className="campo-inline">
          <span>Ordenar por</span>
          <select value={ordem} onChange={(e) => setOrdem(e.target.value)}>
            <option value="recentes">Mais recentes</option>
            <option value="populares">Mais curtidas</option>
            <option value="notas">Maiores notas</option>
          </select>
        </label>
      </div>

      {logado ? (
        <div className="cartao convite-resenha">
          <Avela tamanho={56} variante={perfil?.avatar_avela} somenteRosto decorativo />
          <p>O que você achou deste livro? Registre sua leitura e conte para a turma.</p>
          <button type="button" className="botao botao--primario" onClick={aoEscrever}>
            Escrever resenha
          </button>
        </div>
      ) : (
        <p className="cartao cartao--convite">
          <Link to="/entrar">Entre</Link> ou <Link to="/cadastrar">crie sua conta</Link> para avaliar e escrever
          resenhas.
        </p>
      )}

      {carregando ? (
        <p className="texto-suave">Carregando resenhas…</p>
      ) : resenhas.length === 0 ? (
        <EstadoVazio
          titulo="Ainda não há resenhas"
          mensagem="Seja a primeira pessoa a contar o que achou deste livro!"
          expressao="feliz"
          variante="cachecol"
        />
      ) : (
        <ul className="lista-resenhas">
          {resenhas.map((r) => (
            <CardResenha
              key={r.id}
              resenha={r}
              ehMinha={perfil?.id === r.usuario_id}
              podeModerar={ehEquipe}
              aoCurtir={curtir}
              aoEditar={editar}
              aoExcluir={setParaExcluir}
            />
          ))}
        </ul>
      )}

      <ModalConfirmar
        aberto={Boolean(paraExcluir)}
        titulo="Excluir esta resenha?"
        mensagem={
          paraExcluir && perfil?.id !== paraExcluir.usuario_id
            ? `Você está moderando a resenha de ${paraExcluir.autor?.nome}. Essa ação não pode ser desfeita.`
            : 'Essa ação não pode ser desfeita.'
        }
        textoConfirmar="Excluir"
        perigo
        processando={excluindo}
        aoConfirmar={confirmarExclusao}
        aoCancelar={() => setParaExcluir(null)}
      />
    </section>
  );
}
