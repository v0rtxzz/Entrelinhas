// =====================================================================
// BOTÃO CURTIR (coração do Letterboxd) — RF33, RF34
// <BotaoCurtir ativo={curti} aoClicar={...} total={12} rotulo="Curtir resenha" />
// Fica vermelho quando ativo e dá um "pulinho" ao curtir.
// =====================================================================
import { useState } from 'react';

export function Coracao({ cheio = false, tamanho = 20 }) {
  return (
    <svg width={tamanho} height={tamanho} viewBox="0 0 24 24" aria-hidden="true" className="coracao">
      <path
        d="M12 20.5s-7.5-4.6-9.6-9.2C.9 7.9 3 4 6.7 4c2.1 0 3.6 1.2 4.3 2.6h2C13.7 5.2 15.2 4 17.3 4 21 4 23.1 7.9 21.6 11.3 19.5 15.9 12 20.5 12 20.5z"
        fill={cheio ? 'currentColor' : 'none'}
        stroke="currentColor"
        strokeWidth="1.8"
        strokeLinejoin="round"
      />
    </svg>
  );
}

export default function BotaoCurtir({
  ativo = false,
  aoClicar,
  total,
  rotulo = 'Curtir',
  tamanho = 20,
  desabilitado = false,
  className = '',
}) {
  const [pulando, setPulando] = useState(false);

  function clicar(evento) {
    evento.preventDefault();
    evento.stopPropagation();
    if (!ativo) setPulando(true);
    aoClicar?.();
  }

  return (
    <button
      type="button"
      className={`botao-curtir ${ativo ? 'botao-curtir--ativo' : ''} ${pulando ? 'botao-curtir--pulo' : ''} ${className}`}
      aria-pressed={ativo}
      aria-label={total !== undefined ? `${rotulo} (${total} ${total === 1 ? 'curtida' : 'curtidas'})` : rotulo}
      title={rotulo}
      onClick={clicar}
      onAnimationEnd={() => setPulando(false)}
      disabled={desabilitado}
    >
      <Coracao cheio={ativo} tamanho={tamanho} />
      {total !== undefined && <span className="botao-curtir__total">{total}</span>}
    </button>
  );
}
