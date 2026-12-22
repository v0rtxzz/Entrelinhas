// Tela de carregamento (RNF03): o símbolo do site com o marcador em movimento.
//   pronto / aoTerminar -> quando os dados chegam, avisa e a tela some
//   telaCheia           -> true na abertura do site; false dentro das páginas
import { useEffect } from 'react';

export default function TelaCarregamento({ pronto = false, aoTerminar, telaCheia = true, mensagem = 'Carregando' }) {
  useEffect(() => {
    if (pronto) aoTerminar?.();
  }, [pronto, aoTerminar]);

  return (
    <div className={`carregamento ${telaCheia ? 'carregamento--cheia' : ''}`} role="status">
      <svg viewBox="0 0 48 48" className="carregamento__simbolo" aria-hidden="true">
        <path d="M4 4h32v9H14v22h22v9H4z" fill="currentColor" />
        <path d="M17 18.5h29L41 24l5 5.5H17z" className="carregamento__marcador" />
      </svg>
      <p className="carregamento__texto">{mensagem}</p>
    </div>
  );
}
