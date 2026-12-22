// =====================================================================
// COMO FUNCIONA — aparece na primeira visita e no link do rodapé
// Poucas telas curtas: o que é o site, as abas, a leitura e o aplicativo.
// =====================================================================
import { useEffect, useRef, useState } from 'react';
import { useLocation } from 'react-router-dom';
import { abertoComoApp, passosParaInstalar, useInstalar } from '../../utils/instalar.js';

const CHAVE = 'entrelinhas:tutorial';
const ABRIR = 'entrelinhas:abrir-tutorial';
// quem chega para entrar, criar conta ou ler não é interrompido
const SEM_TUTORIAL = /^\/(entrar|cadastrar|esqueci-senha|nova-senha|privacidade|painel|admin)/;

export const abrirTutorial = () => window.dispatchEvent(new Event(ABRIR));

const PASSOS = [
  {
    titulo: 'Bem-vindo ao Entrelinhas',
    corpo: (
      <p>
        Aqui você encontra livros, mangás e HQs, guarda o que já leu, dá nota e escreve resenhas. Em menos de um minuto
        você entende como tudo funciona.
      </p>
    ),
  },
  {
    titulo: 'Três abas, uma para cada leitura',
    corpo: (
      <dl>
        <dt>Livros</dt>
        <dd>Romances, clássicos, não ficção e as listas do vestibular.</dd>
        <dt>Mangás</dt>
        <dd>Cada série é uma página só, com os volumes dentro dela.</dd>
        <dt>HQs</dt>
        <dd>Marvel, DC, Turma da Mônica e quadrinhos do mundo todo.</dd>
      </dl>
    ),
  },
  {
    titulo: 'Não sabe por onde começar?',
    corpo: (
      <p>
        Dentro de cada aba há coleções prontas. As que estão em ordem cronológica, como Marvel, DC e Star Wars, mostram o
        que ler primeiro e o que vem depois.
      </p>
    ),
  },
  {
    titulo: 'Guarde e leia do seu jeito',
    corpo: (
      <dl>
        <dt>Marque</dt>
        <dd>Li, Curti e Quero ler ficam na página de cada obra. Para salvar, é só criar uma conta.</dd>
        <dt>Leia no site</dt>
        <dd>Muitos clássicos em domínio público estão completos aqui.</dd>
        <dt>Traga o seu arquivo</dt>
        <dd>Envie o seu PDF ou EPUB e leia aqui. Só você consegue abrir.</dd>
      </dl>
    ),
  },
  { titulo: 'Use como aplicativo', app: true },
];

export default function Tutorial() {
  const { pathname } = useLocation();
  const dialogo = useRef(null);
  const titulo = useRef(null);
  const [aberto, setAberto] = useState(false);
  const [passo, setPasso] = useState(0);
  const instalar = useInstalar();

  useEffect(() => {
    const abrir = () => {
      setPasso(0);
      setAberto(true);
    };
    window.addEventListener(ABRIR, abrir);
    return () => window.removeEventListener(ABRIR, abrir);
  }, []);

  useEffect(() => {
    if (SEM_TUTORIAL.test(pathname)) return;
    try {
      if (!localStorage.getItem(CHAVE)) setAberto(true);
    } catch {
      // navegador sem armazenamento: não insiste a cada página
    }
  }, [pathname]);

  useEffect(() => {
    const el = dialogo.current;
    if (aberto && !el.open) el.showModal();
    if (!aberto && el.open) el.close();
  }, [aberto]);

  // ao trocar de tela, o leitor de tela lê o título novo
  useEffect(() => {
    if (aberto) titulo.current?.focus();
  }, [aberto, passo]);

  function fechar() {
    try {
      localStorage.setItem(CHAVE, '1');
    } catch {
      // sem armazenamento, só fecha
    }
    setAberto(false);
  }

  const atual = PASSOS[passo];
  const ultimo = passo === PASSOS.length - 1;

  return (
    <dialog
      ref={dialogo}
      className="modal tutorial"
      // o aviso de "fechou" pode chegar atrasado, com a janela já reaberta
      onClose={() => !dialogo.current?.open && fechar()}
      aria-labelledby="tutorial-titulo"
    >
      <p className="tutorial__conta">
        {passo + 1} de {PASSOS.length}
      </p>
      <h2 id="tutorial-titulo" ref={titulo} tabIndex={-1}>
        {atual.titulo}
      </h2>
      <div className="tutorial__corpo">
        {atual.corpo}
        {atual.app &&
          (abertoComoApp() ? (
            <p>Você já está usando o Entrelinhas como aplicativo. Bom proveito.</p>
          ) : (
            <>
              <p>
                O Entrelinhas pode ficar na tela do seu celular ou computador, com ícone próprio, sem passar por loja de
                aplicativos.
              </p>
              {instalar ? (
                <button type="button" className="botao botao--fantasma" onClick={instalar}>
                  Instalar agora
                </button>
              ) : (
                <p>{passosParaInstalar()}</p>
              )}
            </>
          ))}
      </div>
      <div className="tutorial__acoes">
        {passo > 0 ? (
          <button type="button" className="botao botao--fantasma" onClick={() => setPasso(passo - 1)}>
            Voltar
          </button>
        ) : (
          <button type="button" className="botao botao--fantasma" onClick={fechar}>
            Pular
          </button>
        )}
        <button type="button" className="botao botao--primario" onClick={() => (ultimo ? fechar() : setPasso(passo + 1))}>
          {ultimo ? 'Começar a explorar' : 'Avançar'}
        </button>
      </div>
    </dialog>
  );
}
