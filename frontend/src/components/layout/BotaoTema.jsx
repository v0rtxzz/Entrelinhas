// Troca entre tema claro e escuro e lembra a escolha neste aparelho
import { useState } from 'react';

export default function BotaoTema() {
  const [tema, setTema] = useState(() => document.documentElement.dataset.tema || 'claro');
  const escuro = tema === 'escuro';

  function trocar() {
    const novo = escuro ? 'claro' : 'escuro';
    document.documentElement.dataset.tema = novo;
    try {
      localStorage.setItem('entrelinhas-tema', novo);
    } catch {
      // navegador sem armazenamento: vale só até fechar a página
    }
    setTema(novo);
  }

  const rotulo = escuro ? 'Usar tema claro' : 'Usar tema escuro';
  return (
    <button type="button" className="botao-tema" onClick={trocar} aria-label={rotulo} title={rotulo}>
      <svg viewBox="0 0 24 24" width="20" height="20" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
        {escuro ? (
          <>
            <circle cx="12" cy="12" r="4" />
            <path d="M12 3v2M12 19v2M3 12h2M19 12h2M5.6 5.6 7 7M17 17l1.4 1.4M5.6 18.4 7 17M17 7l1.4-1.4" />
          </>
        ) : (
          <path d="M20 14.5A8 8 0 0 1 9.5 4a8 8 0 1 0 10.5 10.5z" />
        )}
      </svg>
    </button>
  );
}
