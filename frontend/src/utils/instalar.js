// =====================================================================
// INSTALAR COMO APLICATIVO
// O navegador avisa uma vez só, logo que a página abre, que dá para
// instalar. Guardamos esse aviso aqui para usar quando a pessoa pedir.
// =====================================================================
import { useEffect, useState } from 'react';

let pedido = null;
const ouvintes = new Set();
const avisarTodos = () => ouvintes.forEach((f) => f(pedido));

window.addEventListener('beforeinstallprompt', (e) => {
  e.preventDefault();
  pedido = e;
  avisarTodos();
});
window.addEventListener('appinstalled', () => {
  pedido = null;
  avisarTodos();
});

/** Já está aberto como aplicativo? */
export const abertoComoApp = () =>
  window.matchMedia('(display-mode: standalone)').matches || window.navigator.standalone === true;

/** Como instalar neste aparelho, quando o navegador não oferece o botão. */
export function passosParaInstalar() {
  const agente = navigator.userAgent;
  const ehIos = /iPhone|iPad|iPod/.test(agente) || (/Macintosh/.test(agente) && navigator.maxTouchPoints > 1);
  if (ehIos) return 'No iPhone ou iPad, abra o site no Safari, toque em Compartilhar e depois em "Adicionar à Tela de Início".';
  if (/Android/.test(agente)) return 'No Android, abra o menu do navegador e toque em "Instalar aplicativo" ou "Adicionar à tela inicial".';
  return 'No computador, use o Chrome ou o Edge: abra o menu do navegador e procure a opção de instalar o Entrelinhas.';
}

/** Devolve a função que abre a janela de instalação, ou null se não houver. */
export function useInstalar() {
  const [atual, setAtual] = useState(pedido);
  useEffect(() => {
    setAtual(pedido);
    ouvintes.add(setAtual);
    return () => ouvintes.delete(setAtual);
  }, []);
  if (!atual) return null;
  return async () => {
    atual.prompt();
    const { outcome } = await atual.userChoice;
    pedido = null; // cada aviso do navegador só serve uma vez
    avisarTodos();
    return outcome === 'accepted';
  };
}
