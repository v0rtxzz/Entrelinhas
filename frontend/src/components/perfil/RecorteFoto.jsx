// Círculo para posicionar a foto: arrastar, setas do teclado e zoom.
import { useRef } from 'react';

export const LADO = 168;

/** Escala da foto e posição corrigida para nunca sobrar espaço vazio. */
export function ajustarCorte(imagem, { zoom, x, y }) {
  const escala = (LADO / Math.min(imagem.naturalWidth, imagem.naturalHeight)) * zoom;
  return {
    zoom,
    escala,
    x: Math.min(0, Math.max(LADO - imagem.naturalWidth * escala, x)),
    y: Math.min(0, Math.max(LADO - imagem.naturalHeight * escala, y)),
  };
}

export function corteCentral(imagem) {
  const { escala } = ajustarCorte(imagem, { zoom: 1, x: 0, y: 0 });
  return ajustarCorte(imagem, {
    zoom: 1,
    x: (LADO - imagem.naturalWidth * escala) / 2,
    y: (LADO - imagem.naturalHeight * escala) / 2,
  });
}

/** Aproxima mantendo o centro do círculo no mesmo ponto da foto. */
export function aproximar(imagem, corte, zoom) {
  const meio = LADO / 2;
  const razao = zoom / corte.zoom;
  return ajustarCorte(imagem, { zoom, x: meio - (meio - corte.x) * razao, y: meio - (meio - corte.y) * razao });
}

const SETAS = { ArrowLeft: [-6, 0], ArrowRight: [6, 0], ArrowUp: [0, -6], ArrowDown: [0, 6] };

export default function RecorteFoto({ imagem, url, corte, aoMudar }) {
  const inicio = useRef(null);
  const mover = (x, y) => aoMudar(ajustarCorte(imagem, { zoom: corte.zoom, x, y }));
  const soltar = () => {
    inicio.current = null;
  };

  return (
    <div
      className="recorte-foto recorte-foto--ativo"
      role="group"
      tabIndex={0}
      aria-label="Posição da foto. Use as setas para mover."
      onPointerDown={(e) => {
        e.currentTarget.setPointerCapture(e.pointerId);
        inicio.current = [e.clientX - corte.x, e.clientY - corte.y];
      }}
      onPointerMove={(e) => inicio.current && mover(e.clientX - inicio.current[0], e.clientY - inicio.current[1])}
      onPointerUp={soltar}
      onPointerCancel={soltar}
      onKeyDown={(e) => {
        const passo = SETAS[e.key];
        if (!passo) return;
        e.preventDefault();
        mover(corte.x + passo[0], corte.y + passo[1]);
      }}
    >
      <img src={url} alt="" draggable={false} style={{ transform: `translate(${corte.x}px, ${corte.y}px) scale(${corte.escala})` }} />
    </div>
  );
}
