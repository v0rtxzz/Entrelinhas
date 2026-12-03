// =====================================================================
// ESTRELAS (RF23, RF31)
// <Estrelas valor={4.3} />  -> só mostra (aceita fração e meia estrela)
// <SeletorEstrelas valor={3.5} aoMudar={(nota|null) => ...} />
//   * metade esquerda de cada estrela = x,5; metade direita = x
//   * clicar na nota atual limpa (aoMudar(null))
//   * teclado: ← → mudam 0,5 · Home/End · Delete limpa
// =====================================================================
import { useRef, useState } from 'react';

const CAMINHO_ESTRELA =
  'M12 2.5l2.9 6.1 6.6.8-4.9 4.6 1.3 6.6L12 17.3 6.1 20.6l1.3-6.6L2.5 9.4l6.6-.8z';

const TEXTOS = ['', 'Não gostei', 'Mais ou menos', 'Bom', 'Muito bom', 'Amei!'];

/** "3,5" */
export function formatarEstrelas(valor) {
  return Number(valor).toLocaleString('pt-BR', { maximumFractionDigits: 1 });
}

export function textoDaNota(valor) {
  return valor ? TEXTOS[Math.ceil(valor)] : '';
}

export function Estrela({ preenchimento = 0, tamanho = 18 }) {
  // preenchimento de 0 a 1 (permite meia estrela, ex.: 0.5)
  const id = `grad-${Math.round(preenchimento * 100)}`;
  return (
    <svg width={tamanho} height={tamanho} viewBox="0 0 24 24" aria-hidden="true" className="estrela">
      <defs>
        <linearGradient id={id}>
          <stop offset={`${preenchimento * 100}%`} stopColor="var(--cor-estrela)" />
          <stop offset={`${preenchimento * 100}%`} stopColor="var(--cor-estrela-vazia)" />
        </linearGradient>
      </defs>
      <path d={CAMINHO_ESTRELA} fill={`url(#${id})`} stroke="var(--cor-estrela-borda)" strokeWidth="1" />
    </svg>
  );
}

export function Estrelas({ valor = 0, tamanho = 18, mostrarNumero = false, total }) {
  const nota = Number(valor) || 0;
  return (
    <span className="estrelas" title={`${nota.toFixed(1)} de 5`}>
      <span className="sr-only">Nota {formatarEstrelas(nota)} de 5</span>
      {[1, 2, 3, 4, 5].map((n) => (
        <Estrela key={n} tamanho={tamanho} preenchimento={Math.max(0, Math.min(1, nota - (n - 1)))} />
      ))}
      {mostrarNumero && (
        <span className="estrelas__numero">
          {nota.toLocaleString('pt-BR', { minimumFractionDigits: 1, maximumFractionDigits: 1 })}
          {total !== undefined && <span className="estrelas__total"> ({total})</span>}
        </span>
      )}
    </span>
  );
}

export function SeletorEstrelas({ valor, aoMudar, desabilitado = false, tamanho = 30, rotulo = 'Sua nota' }) {
  const [destaque, setDestaque] = useState(0);
  const caixa = useRef(null);
  const atual = valor || 0;
  const exibido = destaque || atual;

  // Descobre se o ponteiro está na metade esquerda (x,5) ou direita (x)
  function notaNoPonteiro(evento, n) {
    const r = evento.currentTarget.getBoundingClientRect();
    return evento.clientX - r.left < r.width / 2 ? n - 0.5 : n;
  }

  function escolher(nota) {
    if (desabilitado) return;
    aoMudar(nota === atual ? null : nota);
  }

  function teclado(evento) {
    if (desabilitado) return;
    const passos = {
      ArrowRight: atual + 0.5,
      ArrowUp: atual + 0.5,
      ArrowLeft: atual - 0.5,
      ArrowDown: atual - 0.5,
      Home: 0.5,
      End: 5,
    };
    if (evento.key in passos) {
      evento.preventDefault();
      const nova = Math.min(5, Math.max(0.5, passos[evento.key]));
      if (nova !== atual) aoMudar(nova);
    } else if (evento.key === 'Delete' || evento.key === 'Backspace') {
      evento.preventDefault();
      if (atual) aoMudar(null);
    }
  }

  const textoAcessivel = atual
    ? `${formatarEstrelas(atual)} ${atual === 1 ? 'estrela' : 'estrelas'} — ${textoDaNota(atual)}`
    : 'Sem nota';

  return (
    <div className={`seletor-estrelas ${desabilitado ? 'seletor-estrelas--desabilitado' : ''}`}>
      <div
        ref={caixa}
        className="seletor-estrelas__faixa"
        role="slider"
        tabIndex={desabilitado ? -1 : 0}
        aria-label={rotulo}
        aria-valuemin={0.5}
        aria-valuemax={5}
        aria-valuenow={atual || undefined}
        aria-valuetext={textoAcessivel}
        aria-disabled={desabilitado || undefined}
        onKeyDown={teclado}
        onMouseLeave={() => setDestaque(0)}
      >
        {[1, 2, 3, 4, 5].map((n) => (
          <span
            key={n}
            className="seletor-estrelas__estrela"
            onMouseMove={(e) => !desabilitado && setDestaque(notaNoPonteiro(e, n))}
            onClick={(e) => escolher(notaNoPonteiro(e, n))}
          >
            <Estrela preenchimento={Math.max(0, Math.min(1, exibido - (n - 1)))} tamanho={tamanho} />
          </span>
        ))}
      </div>
      <span className="seletor-estrelas__texto" aria-hidden="true">
        {exibido ? (
          <>
            <strong>{formatarEstrelas(exibido)}</strong> {textoDaNota(exibido)}
          </>
        ) : null}
      </span>
    </div>
  );
}
