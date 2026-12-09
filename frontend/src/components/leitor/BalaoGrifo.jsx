// =====================================================================
// BALÃO DE GRIFO (RF40)
// Aparece em cima do trecho selecionado (para criar um grifo) ou de um
// grifo já existente (para trocar a cor, escrever/editar a nota ou
// apagar). Sem login, convida a entrar.
// =====================================================================
import { useEffect, useRef, useState } from 'react';
import { Link } from 'react-router-dom';

export const CORES_GRIFO = [
  { valor: 'amarelo', rotulo: 'Amarelo' },
  { valor: 'verde', rotulo: 'Verde' },
  { valor: 'rosa', rotulo: 'Rosa' },
  { valor: 'azul', rotulo: 'Azul' },
];

export default function BalaoGrifo({ posicao, grifo, logado, voltarPara, aoEscolherCor, aoSalvarNota, aoApagar, aoFechar }) {
  const [escrevendo, setEscrevendo] = useState(Boolean(grifo?.nota));
  const [nota, setNota] = useState(grifo?.nota || '');
  const caixa = useRef(null);

  useEffect(() => {
    setEscrevendo(Boolean(grifo?.nota));
    setNota(grifo?.nota || '');
  }, [grifo]);

  // Esc fecha
  useEffect(() => {
    const tecla = (e) => e.key === 'Escape' && aoFechar();
    window.addEventListener('keydown', tecla);
    return () => window.removeEventListener('keydown', tecla);
  }, [aoFechar]);

  // Mantém o balão dentro da tela
  const largura = escrevendo ? 300 : 260;
  const left = Math.min(Math.max(8, posicao.left + posicao.width / 2 - largura / 2), window.innerWidth - largura - 8);
  const acima = posicao.top > 150;
  const estilo = acima
    ? { left, bottom: window.innerHeight - posicao.top + 10, width: largura }
    : { left, top: posicao.bottom + 10, width: largura };

  if (!logado) {
    return (
      <div className="balao-grifo" style={estilo} role="dialog" aria-label="Grifar trecho" onMouseDown={(e) => e.stopPropagation()}>
        <p className="balao-grifo__aviso">
          <Link to="/entrar" state={{ voltarPara }}>
            Entre
          </Link>{' '}
          para grifar trechos e escrever notas. Elas ficam salvas na sua conta.
        </p>
      </div>
    );
  }

  return (
    <div
      ref={caixa}
      className="balao-grifo"
      style={estilo}
      role="dialog"
      aria-label={grifo ? 'Editar grifo' : 'Grifar trecho'}
      onMouseDown={(e) => {
        // não deixa o clique no balão apagar a seleção do texto
        if (e.target.tagName !== 'TEXTAREA') e.preventDefault();
        e.stopPropagation();
      }}
    >
      <div className="balao-grifo__linha">
        {CORES_GRIFO.map((c) => (
          <button
            key={c.valor}
            type="button"
            className={`balao-grifo__cor balao-grifo__cor--${c.valor} ${grifo?.cor === c.valor ? 'ativa' : ''}`}
            aria-label={`Grifar de ${c.rotulo.toLowerCase()}`}
            aria-pressed={grifo?.cor === c.valor}
            onClick={() => aoEscolherCor(c.valor)}
          />
        ))}
        <button type="button" className="balao-grifo__botao" onClick={() => setEscrevendo((v) => !v)} aria-expanded={escrevendo}>
          ✎ Nota
        </button>
        {grifo && (
          <button type="button" className="balao-grifo__botao balao-grifo__botao--perigo" onClick={aoApagar} aria-label="Apagar grifo">
            Apagar
          </button>
        )}
      </div>
      {escrevendo && (
        <div className="balao-grifo__nota">
          <textarea
            autoFocus
            rows={3}
            maxLength={1000}
            placeholder="Escreva sua nota sobre este trecho…"
            value={nota}
            onChange={(e) => setNota(e.target.value)}
            aria-label="Nota sobre o trecho"
          />
          <button type="button" className="botao botao--primario botao--p" onClick={() => aoSalvarNota(nota)}>
            Salvar nota
          </button>
        </div>
      )}
    </div>
  );
}
