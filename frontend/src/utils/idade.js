// =====================================================================
// CONTROLE DE IDADE — obras 18+
// ---------------------------------------------------------------------
// Começa sempre escondido. A escolha e a trava dos responsáveis ficam
// só neste navegador. Da senha guardamos apenas o resumo (hash com sal).
// =====================================================================
import { useSyncExternalStore } from 'react';

const CHAVE_LIBERADO = 'entrelinhas:adulto';
const CHAVE_TRAVA = 'entrelinhas:trava-idade';
const AVISO = 'entrelinhas:idade-mudou';

// Navegação privada pode bloquear o localStorage: sem ele, vale o padrão seguro
function ler(chave) {
  try {
    return localStorage.getItem(chave);
  } catch {
    return null;
  }
}
function gravar(chave, valor) {
  try {
    if (valor === null) localStorage.removeItem(chave);
    else localStorage.setItem(chave, valor);
    return true;
  } catch {
    return false;
  } finally {
    window.dispatchEvent(new Event(AVISO));
  }
}

export const adultoLiberado = () => ler(CHAVE_LIBERADO) === '1';
export const temTrava = () => Boolean(ler(CHAVE_TRAVA));
export const senhaValida = (senha) => /^\d{4,8}$/.test(senha);

async function resumo(senha, sal) {
  const bytes = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(`${sal}:${senha}`));
  return Array.from(new Uint8Array(bytes), (b) => b.toString(16).padStart(2, '0')).join('');
}

async function senhaCerta(senha) {
  const [sal, guardado] = (ler(CHAVE_TRAVA) || '').split(':');
  return Boolean(guardado) && (await resumo(senha, sal)) === guardado;
}

/** Mostra as obras 18+. Com trava, só com a senha certa. Devolve se deu certo. */
export async function liberarAdulto(senha = '') {
  if (temTrava() && !(await senhaCerta(senha))) return false;
  return gravar(CHAVE_LIBERADO, '1');
}

export const esconderAdulto = () => gravar(CHAVE_LIBERADO, null);

/** Liga a trava e já esconde as obras 18+. */
export async function ligarTrava(senha) {
  const sal = crypto.randomUUID();
  const ok = gravar(CHAVE_TRAVA, `${sal}:${await resumo(senha, sal)}`);
  esconderAdulto();
  return ok;
}

export async function desligarTrava(senha) {
  if (!(await senhaCerta(senha))) return false;
  return gravar(CHAVE_TRAVA, null);
}

function assinar(aoMudar) {
  window.addEventListener(AVISO, aoMudar);
  window.addEventListener('storage', aoMudar); // outra aba
  return () => {
    window.removeEventListener(AVISO, aoMudar);
    window.removeEventListener('storage', aoMudar);
  };
}

export function useAdulto() {
  return {
    liberado: useSyncExternalStore(assinar, adultoLiberado),
    travado: useSyncExternalStore(assinar, temTrava),
  };
}
