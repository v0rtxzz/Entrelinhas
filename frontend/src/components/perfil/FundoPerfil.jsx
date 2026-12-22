// Fundo do perfil: um desenho pronto (canvas) ou a imagem da pessoa.
// "parado" congela o movimento. No GIF, mostra o primeiro quadro no lugar.
import { useEffect, useRef } from 'react';
import { CENAS, pintarFundo } from './fundos.js';

const INICIO = 30; // ponto do desenho em que tudo já apareceu

export const temMovimento = ({ fundo, urlQuadro }) => (fundo === 'imagem' ? Boolean(urlQuadro) : Boolean(CENAS[fundo]?.move));

// Véu por cima do fundo: luz negativa escurece, positiva clareia, 0 não muda nada
const veu = (luz) => (luz ? <span className={`fundo-perfil__veu fundo-perfil__veu--${luz < 0 ? 'escuro' : 'claro'}`} style={{ opacity: Math.abs(luz) / 100 }} /> : null);

export default function FundoPerfil({ fundo, url, urlQuadro, altura = 50, luz = 0, parado = false }) {
  const canvas = useRef(null);
  const tempo = useRef(INICIO);
  const imagem = fundo === 'imagem' && url;

  useEffect(() => {
    if (imagem) return undefined;
    const cv = canvas.current;
    const pintar = () => pintarFundo(cv, fundo, tempo.current);
    pintar();
    const tamanho = new ResizeObserver(pintar);
    tamanho.observe(cv);

    let pedido = 0;
    if (!parado && CENAS[fundo]?.move) {
      let antes = performance.now();
      const quadro = (agora) => {
        pedido = requestAnimationFrame(quadro);
        if (agora - antes < 32) return; // cerca de 30 quadros por segundo
        tempo.current += Math.min(0.1, (agora - antes) / 1000);
        antes = agora;
        const { top, bottom } = cv.getBoundingClientRect();
        if (bottom > 0 && top < window.innerHeight) pintar();
      };
      pedido = requestAnimationFrame(quadro);
    }
    return () => {
      cancelAnimationFrame(pedido);
      tamanho.disconnect();
    };
  }, [fundo, imagem, parado]);

  if (imagem) {
    return (
      <>
        <img className="fundo-perfil" src={parado && urlQuadro ? urlQuadro : url} alt="" style={{ objectPosition: `50% ${altura}%` }} />
        {veu(luz)}
      </>
    );
  }
  return (
    <>
      <canvas ref={canvas} className="fundo-perfil" aria-hidden="true" />
      {veu(luz)}
    </>
  );
}
