// =====================================================================
// LEITURA DENTRO DO SITE — /ler/:id (RF38, RF39, RF40)
// ---------------------------------------------------------------------
// * O texto vem do Storage (JSON por capítulos) e é mostrado como um
//   livro: páginas (uma no celular, duas lado a lado na tela grande) e
//   a folha "vira" com animação.
// * Lembra onde a pessoa parou (capítulo + parágrafo): no navegador e,
//   com login, na conta — abre no mesmo ponto em qualquer aparelho.
// * Grifos em 4 cores e notas: selecione um trecho; clique num grifo
//   para trocar a cor, escrever nota ou apagar.
// * Ajustes (Aa): tamanho da letra, tema (papel, sépia, noite), fonte e
//   uma/duas páginas. Teclado: ← → (ou PageUp/PageDown/espaço).
// =====================================================================
import { useCallback, useEffect, useLayoutEffect, useMemo, useRef, useState } from 'react';
import { Link, useLocation, useParams, useSearchParams } from 'react-router-dom';
import { useAuth } from '../contexts/AuthContext.jsx';
import { useToast } from '../contexts/ToastContext.jsx';
import { leitorApi, pessoaisApi } from '../services/api.js';
import PaginasDoLivro from '../components/leitor/PaginasDoLivro.jsx';
import BalaoGrifo, { CORES_GRIFO } from '../components/leitor/BalaoGrifo.jsx';
import LeitorDePaginas from '../components/leitor/LeitorDePaginas.jsx';
import PainelAjustes from '../components/leitor/PainelAjustes.jsx';
import {
  AJUSTES_PADRAO,
  guardarAjustes,
  chaveDoArquivo,
  guardarPreferenciaPaginas,
  guardarProgressoLocal,
  lerAjustes,
  lerPreferenciaPaginas,
  lerProgressoLocal,
  mapaDeTamanhos,
  percentualLido,
  posicaoDoPercentual,
  trechoSelecionado,
} from '../utils/leitor.js';

const GUTTER = 64; // espaço entre as duas páginas (margem interna de cada uma = 32px)
const LARGURA_DUAS_PAGINAS = 1000; // tela mais estreita que isso: sempre uma página só
const movimentoReduzido = () => window.matchMedia?.('(prefers-reduced-motion: reduce)').matches;

/** "O Alienista, Capítulo II— Torrentes" → "Capítulo II — Torrentes" */
function tituloDoCapitulo(titulo, tituloLivro) {
  let t = (titulo || '').trim();
  const prefixo = `${tituloLivro}, `;
  if (tituloLivro && t.toLowerCase().startsWith(prefixo.toLowerCase())) t = t.slice(prefixo.length);
  if (tituloLivro && t.toLowerCase().startsWith(`${tituloLivro.toLowerCase()}/`)) t = t.slice(tituloLivro.length + 1);
  return t.replace(/\s*—\s*/g, ' — ').replace(/_/g, ' ').trim() || tituloLivro;
}

export default function LeituraLivro() {
  const { id } = useParams();
  const [busca] = useSearchParams();
  const pedido = Number(busca.get('volume'));
  const volume = Number.isInteger(pedido) && pedido > 0 && pedido < 1000 ? pedido : 0; // 0 = obra única
  const chave = chaveDoArquivo(id, volume);
  const local = useLocation();
  const { logado } = useAuth();
  const { avisar } = useToast();

  // ---------- dados ----------
  const [estado, setEstado] = useState('carregando'); // carregando | pronto (texto) | paginas (PDF original) | erro
  const [erro, setErro] = useState('');
  const [livro, setLivro] = useState(null);
  const [capitulos, setCapitulos] = useState([]);
  const [grifos, setGrifos] = useState([]);
  const [temPaginas, setTemPaginas] = useState(false); // o PDF original está guardado
  const posicaoPaginas = useRef(0); // percentual, ao trocar entre texto e páginas

  // ---------- posição ----------
  const [cap, setCap] = useState(0);
  const [pagina, setPagina] = useState(0);
  const [totalPaginas, setTotalPaginas] = useState(1);
  const [blocoAtual, setBlocoAtual] = useState(0);
  // Para onde ir depois de medir o capítulo: { bloco } | { fim: true } | null
  const destino = useRef(null);

  // ---------- tela ----------
  const [ajustes, setAjustes] = useState(lerAjustes);
  const [painel, setPainel] = useState(null); // 'ajustes' | 'sumario' | 'grifos' | null
  // Dica de uso: aparece só na primeira vez que a pessoa abre o leitor
  const [mostrarDica, setMostrarDica] = useState(() => {
    try {
      return !localStorage.getItem('entrelinhas:dica-leitor');
    } catch {
      return false;
    }
  });
  function fecharDica() {
    setMostrarDica(false);
    try {
      localStorage.setItem('entrelinhas:dica-leitor', '1');
    } catch {
      /* sem armazenamento: só fecha */
    }
  }
  const [balao, setBalao] = useState(null); // { tipo: 'novo'|'existente', trecho?, grifo?, posicao }
  const [barrasVisiveis, setBarrasVisiveis] = useState(true);
  const [medida, setMedida] = useState({ largura: 0, altura: 0 });
  const [larguraTela, setLarguraTela] = useState(() => window.innerWidth);

  const janelaRef = useRef(null);
  const textoRef = useRef(null);
  const folhaRef = useRef(null);
  const animando = useRef(false);
  const terminarFolha = useRef(null);

  const cabemDuas = larguraTela >= LARGURA_DUAS_PAGINAS;
  const duasPaginas = ajustes.duasPaginas && cabemDuas;
  const passo = medida.largura + GUTTER; // quanto anda para mostrar a próxima "vista"
  const larguraColuna = duasPaginas ? (medida.largura - GUTTER) / 2 : medida.largura;

  const mapa = useMemo(() => mapaDeTamanhos(capitulos), [capitulos]);
  const capitulo = capitulos[cap];
  const grifosDoCapitulo = useMemo(() => grifos.filter((g) => g.capitulo === cap), [grifos, cap]);

  // =================================================================
  // 1) Carregar livro, texto, progresso e grifos
  // =================================================================
  useEffect(() => {
    let vivo = true;
    (async () => {
      setEstado('carregando');
      try {
        const dados = await leitorApi.abrir(id, volume);
        const texto = dados.pessoal ? await pessoaisApi.baixar(chave) : await leitorApi.texto(dados.livro.arquivo_texto);
        if (!vivo) return;
        const caps = (texto.capitulos || []).filter((c) => c.blocos?.length);
        const comPaginas = Boolean(dados.pessoal && texto.paginas > 0);
        if (!caps.length && !comPaginas) throw new Error('O texto deste livro está vazio.');

        // Onde parou: o mais recente entre a conta e este navegador
        const daConta = dados.progresso;
        const doNavegador = lerProgressoLocal(chave);
        let inicio = daConta || doNavegador;
        if (daConta && doNavegador && new Date(doNavegador.updated_at) > new Date(daConta.updated_at)) inicio = doNavegador;
        const capInicial = Math.min(Math.max(0, inicio?.capitulo || 0), Math.max(0, caps.length - 1));
        const blocoInicial = Math.min(Math.max(0, inicio?.bloco || 0), Math.max(0, (caps[capInicial]?.blocos.length || 0) - 1));

        setLivro(volume ? { ...dados.livro, titulo: `${dados.livro.titulo}, volume ${volume}` } : dados.livro);
        setCapitulos(caps);
        setGrifos(dados.grifos || []);
        setCap(capInicial);
        setBlocoAtual(blocoInicial);
        destino.current = { bloco: blocoInicial };
        setTemPaginas(comPaginas);
        posicaoPaginas.current = Number(inicio?.percentual) || 0;
        // Quadrinho só tem páginas; texto lido de imagem (OCR) pode ter erros, então começa nelas
        const modo = caps.length ? lerPreferenciaPaginas(chave).modo || (texto.ocr ? 'paginas' : 'texto') : 'paginas';
        if (comPaginas && modo === 'paginas') {
          setEstado('paginas');
          if (posicaoPaginas.current > 0) avisar('Continuando de onde você parou.');
          return;
        }
        setEstado('pronto');
        if (inicio && (capInicial > 0 || blocoInicial > 0)) avisar('Continuando de onde você parou.');
      } catch (e) {
        if (!vivo) return;
        setErro(e.message || 'Não foi possível abrir este livro.');
        setEstado('erro');
      }
    })();
    return () => {
      vivo = false;
    };
  }, [id, volume, chave, avisar]);

  useEffect(() => {
    if (livro) document.title = `${livro.titulo} · Entrelinhas`;
    return () => {
      document.title = 'Entrelinhas';
    };
  }, [livro]);

  // =================================================================
  // 2) Medir a janela (muda ao girar o celular / redimensionar)
  // =================================================================
  useLayoutEffect(() => {
    const el = janelaRef.current;
    if (!el) return undefined;
    const medir = () => {
      setLarguraTela(window.innerWidth);
      const r = el.getBoundingClientRect();
      setMedida((m) =>
        Math.abs(m.largura - r.width) < 1 && Math.abs(m.altura - r.height) < 1 ? m : { largura: r.width, altura: r.height },
      );
    };
    medir();
    const obs = new ResizeObserver(medir);
    obs.observe(el);
    window.addEventListener('resize', medir);
    return () => {
      obs.disconnect();
      window.removeEventListener('resize', medir);
    };
  }, [estado]);

  // =================================================================
  // 3) Paginar: conta as páginas do capítulo e vai para o destino
  // =================================================================
  const blocoNaPagina = useCallback(
    (p) => {
      const texto = textoRef.current;
      if (!texto || !passo) return 0;
      const base = texto.getBoundingClientRect().left;
      const inicio = p * passo - 2;
      const fim = p * passo + medida.largura;
      const blocos = texto.querySelectorAll('[data-bloco]');
      for (const el of blocos) {
        for (const r of el.getClientRects()) {
          const x = r.left - base;
          if (x >= inicio && x < fim && r.width > 0) return Number(el.dataset.bloco);
        }
      }
      return 0;
    },
    [passo, medida.largura],
  );

  const paginaDoBloco = useCallback(
    (bloco) => {
      const texto = textoRef.current;
      const el = texto?.querySelector(`[data-bloco="${bloco}"]`);
      if (!el || !passo) return 0;
      const r = el.getClientRects()[0] || el.getBoundingClientRect();
      return Math.max(0, Math.floor((r.left - texto.getBoundingClientRect().left + 2) / passo));
    },
    [passo],
  );

  useLayoutEffect(() => {
    const texto = textoRef.current;
    if (estado !== 'pronto' || !texto || !medida.largura) return;
    // fontes da web mudam a medida: espera estarem prontas
    let cancelado = false;
    const paginar = () => {
      if (cancelado) return;
      const base = texto.getBoundingClientRect().left;
      const ultimo = texto.lastElementChild;
      let direita = 0;
      if (ultimo) for (const r of ultimo.getClientRects()) direita = Math.max(direita, r.right - base);
      const total = Math.max(1, Math.ceil((direita - 1) / passo));
      setTotalPaginas(total);

      const alvo = destino.current;
      destino.current = null;
      if (alvo?.fim) setPagina(total - 1);
      else if (alvo && 'bloco' in alvo) setPagina(Math.min(total - 1, paginaDoBloco(alvo.bloco)));
      else setPagina((p) => Math.min(p, total - 1));
    };
    paginar();
    document.fonts?.ready.then(paginar);
    return () => {
      cancelado = true;
    };
  }, [estado, cap, medida, ajustes.tamanho, ajustes.fonte, ajustes.espacamento, ajustes.alinhamento, duasPaginas, passo, paginaDoBloco]);

  // Ao mudar letra/tamanho da tela, mantém o mesmo parágrafo na tela
  const ultimoLayout = useRef('');
  useLayoutEffect(() => {
    const chave = `${ajustes.tamanho}|${ajustes.fonte}|${ajustes.espacamento}|${ajustes.alinhamento}|${duasPaginas}|${Math.round(medida.largura)}|${Math.round(medida.altura)}`;
    if (ultimoLayout.current && ultimoLayout.current !== chave && !destino.current) destino.current = { bloco: blocoAtual };
    ultimoLayout.current = chave;
    // blocoAtual de propósito fora das dependências: só reage ao layout
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [ajustes.tamanho, ajustes.fonte, ajustes.espacamento, ajustes.alinhamento, duasPaginas, medida.largura, medida.altura]);

  // Descobre qual parágrafo está no topo da página atual
  useEffect(() => {
    if (estado !== 'pronto') return;
    const id = requestAnimationFrame(() => setBlocoAtual(blocoNaPagina(pagina)));
    return () => cancelAnimationFrame(id);
  }, [estado, pagina, cap, blocoNaPagina, totalPaginas]);

  // =================================================================
  // 4) Salvar onde parou (navegador já; conta com 1,5 s de folga)
  // =================================================================
  const percentual = capitulos.length ? percentualLido(mapa, cap, blocoAtual) : 0;
  const naUltimaPagina = cap === capitulos.length - 1 && pagina >= totalPaginas - 1;
  const percentualMostrado = naUltimaPagina ? 100 : percentual;
  const pendente = useRef(null);

  const enviarProgresso = useCallback(() => {
    const p = pendente.current;
    if (!p) return;
    pendente.current = null;
    leitorApi.salvarProgresso(id, { ...p, volume }).catch(() => {
      // sem internet: fica salvo no navegador e vai na próxima vez
    });
  }, [id, volume]);

  useEffect(() => {
    if (estado !== 'pronto') return undefined;
    const posicao = { capitulo: cap, bloco: blocoAtual, percentual: Math.round(percentualMostrado * 100) / 100 };
    guardarProgressoLocal(chave, posicao);
    if (!logado) return undefined;
    pendente.current = posicao;
    const t = setTimeout(enviarProgresso, 1500);
    return () => clearTimeout(t);
  }, [estado, chave, cap, blocoAtual, percentualMostrado, logado, enviarProgresso]);

  // Nas páginas originais a posição é o percentual; capítulo e parágrafo
  // vão junto (aproximados) para o texto abrir perto do mesmo ponto.
  const tempoPaginas = useRef(null);
  const aoMudarPosicao = useCallback(
    (p) => {
      posicaoPaginas.current = p;
      const posicao = { ...posicaoDoPercentual(mapa, p), percentual: Math.round(p * 100) / 100 };
      guardarProgressoLocal(chave, posicao);
      if (!logado) return;
      pendente.current = posicao;
      clearTimeout(tempoPaginas.current);
      tempoPaginas.current = setTimeout(enviarProgresso, 1500);
    },
    [chave, mapa, logado, enviarProgresso],
  );
  useEffect(() => () => clearTimeout(tempoPaginas.current), []);

  const verPaginas = () => {
    posicaoPaginas.current = percentualMostrado;
    guardarPreferenciaPaginas(chave, { modo: 'paginas' });
    setPainel(null);
    setBalao(null);
    setEstado('paginas');
  };
  const verTexto = () => {
    const { capitulo: c, bloco } = posicaoDoPercentual(mapa, posicaoPaginas.current);
    guardarPreferenciaPaginas(chave, { modo: 'texto' });
    destino.current = { bloco };
    setCap(c);
    setBlocoAtual(bloco);
    setEstado('pronto');
  };

  // Ao sair da página ou esconder a aba, envia na hora
  useEffect(() => {
    const aoEsconder = () => document.visibilityState === 'hidden' && enviarProgresso();
    document.addEventListener('visibilitychange', aoEsconder);
    return () => {
      document.removeEventListener('visibilitychange', aoEsconder);
      enviarProgresso();
    };
  }, [enviarProgresso]);

  // =================================================================
  // 5) Virar a página (com a folha animada)
  // =================================================================
  const animarFolha = useCallback(
    (direcao) => {
      const folha = folhaRef.current;
      const texto = textoRef.current;
      if (!folha || !texto || movimentoReduzido()) return;
      if (animando.current) terminarFolha.current?.();
      // A folha é uma cópia da(s) página(s) atual(is) que gira por cima
      const copia = texto.cloneNode(true);
      copia.removeAttribute('id');
      copia.setAttribute('aria-hidden', 'true');
      folha.replaceChildren(copia);
      const metade = duasPaginas;
      // Duas páginas: só a página da direita (avançar) ou da esquerda (voltar) gira
      const larguraFolha = metade ? larguraColuna + GUTTER / 2 : medida.largura + GUTTER / 2;
      const deslocamento = metade && direcao > 0 ? larguraColuna + GUTTER / 2 : 0;
      folha.style.width = `${larguraFolha}px`;
      folha.style.left = `${deslocamento}px`;
      copia.style.transform = `translateX(${-(pagina * passo) - deslocamento}px)`;
      folha.dataset.direcao = direcao > 0 ? 'frente' : 'tras';
      folha.classList.remove('virando');
      // força o navegador a reiniciar a animação
      void folha.offsetWidth;
      folha.classList.add('virando');
      animando.current = true;
      const fim = () => {
        folha.removeEventListener('animationend', fim);
        if (terminarFolha.current === fim) terminarFolha.current = null;
        folha.classList.remove('virando');
        folha.replaceChildren();
        animando.current = false;
      };
      terminarFolha.current = fim;
      folha.addEventListener('animationend', fim);
    },
    [duasPaginas, larguraColuna, medida.largura, pagina, passo],
  );

  const irPara = useCallback(
    (novoCap, alvo) => {
      setBalao(null);
      window.getSelection()?.removeAllRanges();
      if (novoCap === cap) {
        if (alvo?.bloco !== undefined) setPagina(Math.min(totalPaginas - 1, paginaDoBloco(alvo.bloco)));
        return;
      }
      destino.current = alvo || { bloco: 0 };
      setCap(novoCap);
    },
    [cap, totalPaginas, paginaDoBloco],
  );

  const avancar = useCallback(() => {
    if (pagina < totalPaginas - 1) {
      animarFolha(1);
      setPagina((p) => p + 1);
    } else if (cap < capitulos.length - 1) {
      animarFolha(1);
      irPara(cap + 1, { bloco: 0 });
    }
    setBalao(null);
  }, [pagina, totalPaginas, cap, capitulos.length, animarFolha, irPara]);

  const voltar = useCallback(() => {
    if (pagina > 0) {
      animarFolha(-1);
      setPagina((p) => p - 1);
    } else if (cap > 0) {
      animarFolha(-1);
      irPara(cap - 1, { fim: true });
    }
    setBalao(null);
  }, [pagina, cap, animarFolha, irPara]);

  // Teclado
  useEffect(() => {
    if (estado !== 'pronto') return undefined; // as páginas originais têm o próprio teclado
    const tecla = (e) => {
      if (e.target.closest?.('input, textarea, select, [role="dialog"]')) return;
      if (['ArrowRight', 'PageDown', ' '].includes(e.key)) {
        e.preventDefault();
        avancar();
      } else if (['ArrowLeft', 'PageUp'].includes(e.key)) {
        e.preventDefault();
        voltar();
      } else if (e.key === 'Escape') {
        setPainel(null);
      }
    };
    window.addEventListener('keydown', tecla);
    return () => window.removeEventListener('keydown', tecla);
  }, [estado, avancar, voltar]);

  // Toque: deslizar para os lados; tocar nas bordas vira; no meio mostra/esconde as barras
  const toque = useRef(null);
  const aoTocar = (e) => {
    if (e.pointerType === 'mouse') return;
    toque.current = { x: e.clientX, y: e.clientY, t: Date.now() };
  };
  const aoSoltarToque = (e) => {
    const ini = toque.current;
    toque.current = null;
    if (!ini || e.pointerType === 'mouse') return;
    if (!window.getSelection()?.isCollapsed) return;
    const dx = e.clientX - ini.x;
    const dy = e.clientY - ini.y;
    if (Math.abs(dx) > 50 && Math.abs(dx) > Math.abs(dy) * 1.5 && Date.now() - ini.t < 800) {
      if (dx < 0) avancar();
      else voltar();
    }
  };

  const aoClicarNoLivro = (e) => {
    if (e.target.closest?.('button, a, input')) return;
    const marca = e.target.closest?.('mark[data-grifo]');
    if (marca) {
      const grifo = grifos.find((g) => g.id === marca.dataset.grifo);
      if (grifo) {
        const r = marca.getBoundingClientRect();
        setBalao({ tipo: 'existente', grifo, posicao: { top: r.top, left: r.left, width: r.width, bottom: r.bottom } });
      }
      return;
    }
    if (!window.getSelection()?.isCollapsed) return;
    if (balao) {
      setBalao(null);
      return;
    }
    const largura = window.innerWidth;
    if (e.clientX < largura * 0.22) voltar();
    else if (e.clientX > largura * 0.78) avancar();
    else setBarrasVisiveis((v) => !v);
  };

  // =================================================================
  // 6) Grifos
  // =================================================================
  const verificarSelecao = useCallback(() => {
    if (!textoRef.current) return;
    const trecho = trechoSelecionado(textoRef.current);
    if (trecho) setBalao({ tipo: 'novo', trecho, posicao: trecho.retangulo });
  }, []);

  // No celular a seleção termina sem "mouseup": acompanha a mudança
  useEffect(() => {
    let t;
    const mudou = () => {
      clearTimeout(t);
      t = setTimeout(() => {
        const sel = window.getSelection();
        if (sel && !sel.isCollapsed && textoRef.current?.contains(sel.anchorNode)) verificarSelecao();
      }, 450);
    };
    document.addEventListener('selectionchange', mudou);
    return () => {
      clearTimeout(t);
      document.removeEventListener('selectionchange', mudou);
    };
  }, [verificarSelecao]);

  const criarGrifo = async (cor, nota) => {
    const { trecho } = balao;
    const corpo = {
      capitulo: cap,
      bloco_inicio: trecho.bloco_inicio,
      offset_inicio: trecho.offset_inicio,
      bloco_fim: trecho.bloco_fim,
      offset_fim: trecho.offset_fim,
      texto: trecho.texto,
      cor,
      ...(nota !== undefined ? { nota } : {}),
    };
    setBalao(null);
    window.getSelection()?.removeAllRanges();
    try {
      const { grifo, mensagem } = await leitorApi.criarGrifo(id, { ...corpo, volume });
      setGrifos((lista) => [...lista, grifo]);
      avisar(mensagem);
    } catch (e) {
      avisar(e.message || 'Não foi possível grifar.', 'erro');
    }
  };

  const editarGrifo = async (grifo, dados) => {
    const anterior = grifos;
    setGrifos((lista) => lista.map((g) => (g.id === grifo.id ? { ...g, ...dados } : g)));
    setBalao(null);
    try {
      const { grifo: salvo } = await leitorApi.editarGrifo(grifo.id, dados);
      setGrifos((lista) => lista.map((g) => (g.id === salvo.id ? salvo : g)));
      if (dados.nota !== undefined) avisar(dados.nota ? 'Nota salva.' : 'Nota removida.');
    } catch (e) {
      setGrifos(anterior);
      avisar(e.message || 'Não foi possível salvar.', 'erro');
    }
  };

  const apagarGrifo = async (grifo) => {
    const anterior = grifos;
    setGrifos((lista) => lista.filter((g) => g.id !== grifo.id));
    setBalao(null);
    try {
      await leitorApi.excluirGrifo(grifo.id);
      avisar('Grifo removido.');
    } catch (e) {
      setGrifos(anterior);
      avisar(e.message || 'Não foi possível remover.', 'erro');
    }
  };

  // =================================================================
  // 7) Ajustes
  // =================================================================
  const mudarAjuste = (chave, valor) => {
    setAjustes((a) => {
      const novo = { ...a, [chave]: valor };
      guardarAjustes(novo);
      return novo;
    });
  };
  const restaurarAjustes = () => {
    setAjustes({ ...AJUSTES_PADRAO });
    guardarAjustes({ ...AJUSTES_PADRAO });
  };

  // Tela cheia (esconde as barras do navegador)
  const [telaCheia, setTelaCheia] = useState(Boolean(document.fullscreenElement));
  useEffect(() => {
    const mudou = () => setTelaCheia(Boolean(document.fullscreenElement));
    document.addEventListener('fullscreenchange', mudou);
    return () => document.removeEventListener('fullscreenchange', mudou);
  }, []);
  const alternarTelaCheia = () => {
    if (document.fullscreenElement) document.exitFullscreen?.().catch(() => {});
    else document.documentElement.requestFullscreen?.().catch(() => {});
  };

  // ============================== TELA ==============================
  if (estado === 'carregando') {
    return (
      <div className="ler ler--status" data-tema-leitor={ajustes.tema}>
        <div className="ler__aviso">
          <div className="ler__girando" aria-hidden="true" />
          <p>Abrindo o livro…</p>
        </div>
      </div>
    );
  }

  if (estado === 'erro') {
    return (
      <div className="ler ler--status" data-tema-leitor={ajustes.tema}>
        <div className="ler__aviso">
          <p className="ler__aviso-titulo">Não conseguimos abrir este livro</p>
          <p>{erro}</p>
          <Link to={`/livros/${id}`} className="botao botao--primario">
            Voltar para o livro
          </Link>
        </div>
      </div>
    );
  }

  if (estado === 'paginas') {
    return (
      <LeitorDePaginas
        key={chave}
        id={id}
        chave={chave}
        volume={volume}
        livro={livro}
        percentualInicial={posicaoPaginas.current}
        ajustes={ajustes}
        aoMudarAjuste={mudarAjuste}
        aoMudarPosicao={aoMudarPosicao}
        aoVerTexto={capitulos.length ? verTexto : null}
        voltarPara={local.state?.voltarPara || `/livros/${id}`}
        telaCheia={telaCheia}
        aoAlternarTelaCheia={document.fullscreenEnabled ? alternarTelaCheia : null}
      />
    );
  }

  const tituloCap = tituloDoCapitulo(capitulo?.titulo, livro?.titulo);
  const estiloTexto = {
    columnWidth: `${larguraColuna}px`,
    columnGap: `${GUTTER}px`,
    columnFill: 'auto',
    height: `${medida.altura}px`,
    transform: `translateX(${-(pagina * passo)}px)`,
    '--tamanho-leitura': `${ajustes.tamanho}px`,
  };
  const paginaNoLivro = `${pagina + 1} de ${totalPaginas}`;

  return (
    <div
      className={`ler ${barrasVisiveis ? '' : 'ler--imersivo'} ${duasPaginas ? 'ler--duas' : 'ler--uma'} ler--fonte-${ajustes.fonte} ler--linhas-${ajustes.espacamento} ler--largura-${ajustes.largura} ler--alinhar-${ajustes.alinhamento}`}
      data-tema-leitor={ajustes.tema}
    >
      {/* ---------- barra de cima ---------- */}
      <header className="ler__topo">
        <Link to={local.state?.voltarPara || `/livros/${id}`} className="ler__icone" aria-label="Fechar o livro">
          ←<small className="ler__rotulo">Sair</small>
        </Link>
        <div className="ler__titulos">
          <strong>{livro.titulo}</strong>
          <span>{tituloCap}</span>
        </div>
        <div className="ler__acoes">
          {temPaginas && (
            <button
              type="button"
              className="ler__icone"
              onClick={verPaginas}
              aria-label="Ver as páginas originais do arquivo"
              title="Páginas originais do arquivo"
            >
              ▤<small className="ler__rotulo">Páginas</small>
            </button>
          )}
          <button
            type="button"
            className={`ler__icone ${painel === 'sumario' ? 'ativo' : ''}`}
            onClick={() => setPainel((p) => (p === 'sumario' ? null : 'sumario'))}
            aria-label="Sumário"
            aria-expanded={painel === 'sumario'}
            title="Sumário"
          >
            ☰<small className="ler__rotulo">Capítulos</small>
          </button>
          <button
            type="button"
            className={`ler__icone ${painel === 'grifos' ? 'ativo' : ''}`}
            onClick={() => setPainel((p) => (p === 'grifos' ? null : 'grifos'))}
            aria-label={`Meus grifos e notas (${grifos.length})`}
            aria-expanded={painel === 'grifos'}
            title="Grifos e notas"
          >
            ✎{grifos.length > 0 && <span className="ler__contador">{grifos.length}</span>}
            <small className="ler__rotulo">Grifos</small>
          </button>
          <button
            type="button"
            className={`ler__icone ler__icone--aa ${painel === 'ajustes' ? 'ativo' : ''}`}
            onClick={() => setPainel((p) => (p === 'ajustes' ? null : 'ajustes'))}
            aria-label="Ajustes de leitura"
            aria-expanded={painel === 'ajustes'}
            title="Ajustes de leitura"
          >
            Aa<small className="ler__rotulo">Letra</small>
          </button>
        </div>
      </header>

      {/* ---------- dica da primeira vez ---------- */}
      {mostrarDica && (
        <div className="ler__dica" role="status">
          <p>
            <strong>Como usar:</strong> toque nas bordas da página ou deslize para virar
            {duasPaginas ? ' (ou use as setas ← → do teclado)' : ''}. Toque no meio para esconder os botões. Selecione um
            trecho para grifar.
          </p>
          <button type="button" className="botao botao--primario botao--p" onClick={fecharDica}>
            Entendi
          </button>
        </div>
      )}

      {/* ---------- o livro ---------- */}
      <main className="ler__mesa" onPointerDown={aoTocar} onPointerUp={aoSoltarToque} onClick={aoClicarNoLivro}>
        <button type="button" className="ler__seta ler__seta--esq" onClick={voltar} aria-label="Página anterior" disabled={cap === 0 && pagina === 0}>
          ‹
        </button>

        <div className="ler__livro">
          <div className="ler__papel" aria-hidden="true">
            <span className="ler__lombada" />
          </div>
          <div
            ref={janelaRef}
            className="ler__janela"
            onMouseUp={verificarSelecao}
            onScroll={(e) => {
              // navegadores sem "overflow: clip" podem rolar a janela ao selecionar
              e.currentTarget.scrollLeft = 0;
              e.currentTarget.scrollTop = 0;
            }}
            aria-live="polite"
          >
            <PaginasDoLivro
              key={cap}
              ref={textoRef}
              capitulo={capitulo}
              titulo={tituloCap}
              grifos={grifosDoCapitulo}
              estilo={estiloTexto}
            />
            <div ref={folhaRef} className="ler__folha" aria-hidden="true" />
          </div>
        </div>

        <button
          type="button"
          className="ler__seta ler__seta--dir"
          onClick={avancar}
          aria-label="Próxima página"
          disabled={naUltimaPagina}
        >
          ›
        </button>
      </main>

      {/* ---------- barra de baixo ---------- */}
      <footer className="ler__rodape">
        {naUltimaPagina ? (
          <div className="ler__fim">
            <span>Fim · você terminou {livro.titulo}</span>
            <Link to={`/livros/${id}`} state={{ registrar: !volume }} className="botao botao--primario botao--p">
              {volume ? 'Voltar para a série' : 'Avaliar e registrar no diário'}
            </Link>
          </div>
        ) : (
          <div className="ler__progresso-texto">
            <span>Página {paginaNoLivro} do capítulo</span>
            <span>{Math.round(percentualMostrado)}% do livro</span>
          </div>
        )}
        <input
          type="range"
          className="ler__barra"
          min={0}
          max={capitulos.length - 1}
          step={1}
          value={cap}
          onChange={(e) => irPara(Number(e.target.value), { bloco: 0 })}
          aria-label="Capítulo"
          aria-valuetext={tituloCap}
          style={{ '--preenchido': `${percentualMostrado}%` }}
        />
      </footer>

      {/* ---------- painéis ---------- */}
      {painel && <div className="ler__fundo-painel" onClick={() => setPainel(null)} aria-hidden="true" />}

      {painel === 'ajustes' && (
        <PainelAjustes
          ajustes={ajustes}
          aoMudar={mudarAjuste}
          aoRestaurar={restaurarAjustes}
          cabemDuas={cabemDuas}
          telaCheia={telaCheia}
          aoAlternarTelaCheia={document.fullscreenEnabled ? alternarTelaCheia : null}
        />
      )}

      {painel === 'sumario' && (
        <aside className="ler__painel ler__painel--lateral" role="dialog" aria-label="Sumário">
          <h2>Sumário</h2>
          <ol className="ler__sumario">
            {capitulos.map((c, i) => (
              <li key={i}>
                <button
                  type="button"
                  className={i === cap ? 'ativo' : ''}
                  aria-current={i === cap ? 'true' : undefined}
                  onClick={() => {
                    irPara(i, { bloco: 0 });
                    setPainel(null);
                  }}
                >
                  <span>{tituloDoCapitulo(c.titulo, livro.titulo)}</span>
                  <small>{Math.floor(percentualLido(mapa, i, 0))}%</small>
                </button>
              </li>
            ))}
          </ol>
        </aside>
      )}

      {painel === 'grifos' && (
        <aside className="ler__painel ler__painel--lateral" role="dialog" aria-label="Grifos e notas">
          <h2>Grifos e notas</h2>
          {!logado ? (
            <p className="ler__vazio">
              <Link to="/entrar" state={{ voltarPara: `/ler/${id}${volume ? `?volume=${volume}` : ''}` }}>
                Entre
              </Link>{' '}
              para grifar trechos e escrever notas. Elas ficam salvas na sua conta.
            </p>
          ) : grifos.length === 0 ? (
            <p className="ler__vazio">Selecione um trecho do livro para grifar com uma cor ou escrever uma nota.</p>
          ) : (
            <ul className="ler__lista-grifos">
              {[...grifos]
                .sort((a, b) => a.capitulo - b.capitulo || a.bloco_inicio - b.bloco_inicio || a.offset_inicio - b.offset_inicio)
                .map((g) => (
                  <li key={g.id}>
                    <button
                      type="button"
                      onClick={() => {
                        irPara(g.capitulo, { bloco: g.bloco_inicio });
                        setPainel(null);
                      }}
                    >
                      <small>{tituloDoCapitulo(capitulos[g.capitulo]?.titulo, livro.titulo)}</small>
                      <q className={`ler__trecho grifo--${g.cor}`}>{g.texto}</q>
                      {g.nota && <span className="ler__nota">✎ {g.nota}</span>}
                    </button>
                  </li>
                ))}
            </ul>
          )}
        </aside>
      )}

      {balao && (
        <BalaoGrifo
          posicao={balao.posicao}
          grifo={balao.tipo === 'existente' ? balao.grifo : null}
          logado={logado}
          voltarPara={`/ler/${id}${volume ? `?volume=${volume}` : ''}`}
          aoFechar={() => setBalao(null)}
          aoEscolherCor={(cor) => (balao.tipo === 'novo' ? criarGrifo(cor) : editarGrifo(balao.grifo, { cor }))}
          aoSalvarNota={(nota) =>
            balao.tipo === 'novo' ? criarGrifo(CORES_GRIFO[0].valor, nota) : editarGrifo(balao.grifo, { nota })
          }
          aoApagar={() => apagarGrifo(balao.grifo)}
        />
      )}
    </div>
  );
}
