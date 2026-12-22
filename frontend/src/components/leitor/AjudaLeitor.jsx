// =====================================================================
// AJUDA DA LEITURA — explica o que cada botão do leitor faz
// Abre sozinha na primeira leitura de cada tipo ("texto" ou "paginas")
// e volta quando a pessoa toca em "Ajuda", na barra de cima.
// =====================================================================
import { useEffect, useRef, useState } from 'react';

const ABRIR = 'entrelinhas:abrir-ajuda-leitor';
const chave = (tipo) => `entrelinhas:ajuda-leitor-${tipo}`;

const SAIR = ['←', 'Sair', 'Fecha o livro. Você volta depois na mesma página.'];
const VIRAR = {
  titulo: 'Virar as páginas',
  itens: [
    [null, 'No celular', 'Toque nas bordas da tela ou deslize o dedo para o lado.'],
    [null, 'No computador', 'Clique nas setas ao lado da página ou use as setas ← → do teclado.'],
    [null, 'Barra de baixo', 'Arraste para pular direto para outra parte do livro.'],
    [null, 'Tela limpa', 'Toque no meio da página para esconder os botões. Toque de novo e eles voltam.'],
  ],
};

function passos(tipo, { temPaginas, temTexto }) {
  if (tipo === 'paginas') {
    return [
      VIRAR,
      {
        titulo: 'Os botões de cima',
        itens: [
          SAIR,
          ['− +', 'Menor e Maior', 'Mudam o tamanho da página, para ler letras pequenas.'],
          temTexto && ['¶', 'Texto', 'Mostra só o texto, com letra ajustável e grifos.'],
          ['☰', 'Ajustes', 'Abre as opções da próxima tela.'],
        ],
      },
      {
        titulo: 'Os ajustes',
        itens: [
          [null, 'Sentido da leitura', 'Mangá se lê da direita para a esquerda. HQ e livro, da esquerda para a direita.'],
          [null, 'Páginas na tela', 'Uma página por vez ou duas lado a lado, quando a tela é larga.'],
          [null, 'Fundo', 'Troca a cor em volta da página. O escuro cansa menos à noite.'],
        ],
      },
    ];
  }
  return [
    VIRAR,
    {
      titulo: 'Os botões de cima',
      itens: [
        SAIR,
        temPaginas && ['▤', 'Páginas', 'Mostra as páginas originais do arquivo, com as imagens.'],
        ['☰', 'Capítulos', 'Abre a lista de capítulos, para ir direto a um deles.'],
        ['✎', 'Grifos', 'Reúne tudo o que você marcou e anotou neste livro.'],
        ['Aa', 'Letra', 'Muda o tamanho e o tipo da letra, o espaço entre as linhas e a cor do fundo.'],
      ],
    },
    {
      titulo: 'Grifar e anotar',
      itens: [
        [null, 'Para marcar', 'Entre na sua conta, selecione um trecho do texto e escolha uma das cores.'],
        [null, 'Para anotar', 'Toque em um trecho já marcado para escrever uma nota, trocar a cor ou apagar.'],
      ],
    },
  ];
}

export function BotaoAjuda() {
  return (
    <button type="button" className="ler__icone" onClick={() => window.dispatchEvent(new Event(ABRIR))} aria-label="Ajuda: o que cada botão faz">
      ?<small className="ler__rotulo">Ajuda</small>
    </button>
  );
}

export default function AjudaLeitor({ tipo, temPaginas = false, temTexto = false }) {
  const dialogo = useRef(null);
  const titulo = useRef(null);
  const [aberto, setAberto] = useState(() => {
    try {
      return !localStorage.getItem(chave(tipo));
    } catch {
      return false; // sem armazenamento: não insiste a cada livro
    }
  });
  const [passo, setPasso] = useState(0);

  useEffect(() => {
    const abrir = () => {
      setPasso(0);
      setAberto(true);
    };
    window.addEventListener(ABRIR, abrir);
    return () => window.removeEventListener(ABRIR, abrir);
  }, []);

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
      localStorage.setItem(chave(tipo), '1');
    } catch {
      // sem armazenamento, só fecha
    }
    setAberto(false);
  }

  const lista = passos(tipo, { temPaginas, temTexto });
  const ultimo = passo === lista.length - 1;

  return (
    <dialog
      ref={dialogo}
      className="modal tutorial ajuda-leitor"
      onClose={() => !dialogo.current?.open && fechar()}
      onKeyDown={(e) => e.stopPropagation()} // as setas não viram a página por trás
      aria-labelledby="ajuda-leitor-titulo"
    >
      <p className="tutorial__conta">
        Como ler aqui, {passo + 1} de {lista.length}
      </p>
      <h2 id="ajuda-leitor-titulo" ref={titulo} tabIndex={-1}>
        {lista[passo].titulo}
      </h2>
      <div className="tutorial__corpo">
        <dl>
          {lista[passo].itens.filter(Boolean).map(([sinal, nome, texto]) => (
            <div key={nome} className={sinal ? 'ajuda-leitor__item' : undefined}>
              {sinal && (
                <span className="ajuda-leitor__sinal" aria-hidden="true">
                  {sinal}
                </span>
              )}
              <dt>{nome}</dt>
              <dd>{texto}</dd>
            </div>
          ))}
        </dl>
      </div>
      <div className="tutorial__acoes">
        <button type="button" className="botao botao--fantasma" onClick={() => (passo ? setPasso(passo - 1) : fechar())}>
          {passo ? 'Voltar' : 'Pular'}
        </button>
        <button type="button" className="botao botao--primario" onClick={() => (ultimo ? fechar() : setPasso(passo + 1))}>
          {ultimo ? 'Começar a ler' : 'Avançar'}
        </button>
      </div>
    </dialog>
  );
}
