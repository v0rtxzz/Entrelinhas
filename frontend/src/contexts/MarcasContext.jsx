// =====================================================================
// MARCAS DO LEITOR (o que a pessoa já fez em cada livro)
// ---------------------------------------------------------------------
//   const { marcas, alternarCurtida, alternarQueroLer, alternarLi,
//           definirNota } = useMarcas();
//   marcas.notas[livroId]   -> 3.5 | undefined
//   marcas.curtidos.has(id) / marcas.lidos.has(id) / marcas.queroLer.has(id)
// Usado pelos cards da vitrine (ações rápidas + selinho da nota) e pela
// barra de ações da página do livro. Sem login, as ações levam para /entrar.
// =====================================================================
import { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react';
import { useLocation, useNavigate } from 'react-router-dom';
import { useAuth } from './AuthContext.jsx';
import { useToast } from './ToastContext.jsx';
import { avaliacoesApi, favoritosApi, leiturasApi, perfilApi } from '../services/api.js';

const VAZIO = { notas: {}, curtidos: new Set(), lidos: new Set(), queroLer: new Set() };

const MarcasContext = createContext(null);

function comItem(conjunto, id, ligado) {
  const novo = new Set(conjunto);
  if (ligado) novo.add(id);
  else novo.delete(id);
  return novo;
}

export function MarcasProvider({ children }) {
  const { logado, perfil } = useAuth();
  const { avisar } = useToast();
  const navigate = useNavigate();
  const local = useLocation();
  const [marcas, setMarcas] = useState(VAZIO);

  const recarregar = useCallback(async () => {
    if (!logado) {
      setMarcas(VAZIO);
      return;
    }
    try {
      const m = await perfilApi.marcas();
      setMarcas({
        notas: m.notas,
        curtidos: new Set(m.curtidos),
        lidos: new Set(m.lidos),
        queroLer: new Set(m.queroLer),
      });
    } catch {
      // Sem marcas: os cards só não mostram os selinhos.
    }
  }, [logado]);

  useEffect(() => {
    recarregar();
  }, [recarregar, perfil?.id]);

  const exigirLogin = useCallback(() => {
    if (logado) return true;
    navigate('/entrar', { state: { voltarPara: local.pathname } });
    return false;
  }, [logado, navigate, local.pathname]);

  const executar = useCallback(
    async (acao, aoDarCerto) => {
      if (!exigirLogin()) return null;
      try {
        const r = await acao();
        aoDarCerto(r);
        return r;
      } catch (erro) {
        avisar(erro.message, 'erro');
        return null;
      }
    },
    [exigirLogin, avisar],
  );

  const alternarCurtida = useCallback(
    (livroId) => {
      const ligar = !marcas.curtidos.has(livroId);
      return executar(
        () => avaliacoesApi.curtir(livroId, ligar),
        (r) => setMarcas((m) => ({ ...m, curtidos: comItem(m.curtidos, livroId, r.curti) })),
      );
    },
    [marcas.curtidos, executar],
  );

  const alternarQueroLer = useCallback(
    (livroId) => {
      const ligar = !marcas.queroLer.has(livroId);
      return executar(
        () => (ligar ? favoritosApi.adicionar(livroId) : favoritosApi.remover(livroId)),
        (r) => {
          setMarcas((m) => ({ ...m, queroLer: comItem(m.queroLer, livroId, r.favorito) }));
          avisar(r.mensagem);
        },
      );
    },
    [marcas.queroLer, executar, avisar],
  );

  const alternarLi = useCallback(
    (livroId) => {
      const ligar = !marcas.lidos.has(livroId);
      return executar(
        () => (ligar ? leiturasApi.registrar(livroId, {}) : leiturasApi.desmarcar(livroId)),
        (r) => {
          setMarcas((m) => ({ ...m, lidos: comItem(m.lidos, livroId, ligar) }));
          avisar(ligar ? 'Marcado como lido 📖' : r.mensagem);
        },
      );
    },
    [marcas.lidos, executar, avisar],
  );

  /** estrelas = 0.5 a 5, ou null para tirar a nota */
  const definirNota = useCallback(
    (livroId, estrelas) =>
      executar(
        () => (estrelas ? avaliacoesApi.avaliar(livroId, estrelas) : avaliacoesApi.remover(livroId)),
        (r) =>
          setMarcas((m) => {
            const notas = { ...m.notas };
            if (r.minhaNota) notas[livroId] = r.minhaNota;
            else delete notas[livroId];
            return { ...m, notas, curtidos: comItem(m.curtidos, livroId, r.curti) };
          }),
      ),
    [executar],
  );

  /** Atualiza as marcas depois de um registro feito no modal do diário. */
  const aplicarRegistro = useCallback((livroId, { nota, curtiu }) => {
    setMarcas((m) => ({
      ...m,
      notas: nota ? { ...m.notas, [livroId]: nota } : m.notas,
      curtidos: curtiu ? comItem(m.curtidos, livroId, true) : m.curtidos,
      lidos: comItem(m.lidos, livroId, true),
    }));
  }, []);

  const valor = useMemo(
    () => ({ marcas, recarregar, alternarCurtida, alternarQueroLer, alternarLi, definirNota, aplicarRegistro, exigirLogin }),
    [marcas, recarregar, alternarCurtida, alternarQueroLer, alternarLi, definirNota, aplicarRegistro, exigirLogin],
  );

  return <MarcasContext.Provider value={valor}>{children}</MarcasContext.Provider>;
}

export function useMarcas() {
  const contexto = useContext(MarcasContext);
  if (!contexto) throw new Error('useMarcas precisa estar dentro de <MarcasProvider>');
  return contexto;
}
