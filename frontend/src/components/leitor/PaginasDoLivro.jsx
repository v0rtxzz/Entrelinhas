// =====================================================================
// PÁGINAS DO LIVRO — mostra UM capítulo dividido em páginas (RF38)
// ---------------------------------------------------------------------
// Como funciona a paginação: o capítulo inteiro fica numa caixa com
// colunas do CSS (column-width). Cada coluna é uma página. Para "virar"
// a página, a caixa anda para o lado (translateX). Em telas grandes
// aparecem duas páginas lado a lado, como um livro aberto.
// Cada parágrafo tem data-bloco={índice}: é por ele que sabemos onde a
// pessoa parou e onde começa/termina cada grifo.
// =====================================================================
import { forwardRef, memo } from 'react';
import { pedacosDoBloco } from '../../utils/leitor.js';

const Bloco = memo(function Bloco({ tipo, texto, indice, grifos }) {
  const pedacos = pedacosDoBloco(texto, indice, grifos);
  const conteudo = pedacos.map((p, i) =>
    p.grifo ? (
      <mark
        key={i}
        className={`grifo grifo--${p.grifo.cor} ${p.grifo.nota ? 'grifo--com-nota' : ''}`}
        data-grifo={p.grifo.id}
        title={p.grifo.nota || undefined}
      >
        {p.texto}
      </mark>
    ) : (
      p.texto
    ),
  );

  if (tipo === 'h') {
    return (
      <h3 className="ler-bloco ler-bloco--titulo" data-bloco={indice}>
        {conteudo}
      </h3>
    );
  }
  return (
    <p
      className={`ler-bloco ${tipo === 'v' ? 'ler-bloco--verso' : ''} ${tipo === 'c' ? 'ler-bloco--centro' : ''}`}
      data-bloco={indice}
    >
      {conteudo}
    </p>
  );
});

const PaginasDoLivro = forwardRef(function PaginasDoLivro({ capitulo, titulo, grifos, estilo }, ref) {
  return (
    <div ref={ref} className="ler__texto" style={estilo}>
      {titulo && <h2 className="ler__titulo-capitulo">{titulo}</h2>}
      {capitulo.blocos.map((b, i) => {
        const grifosDoBloco = grifos.filter((g) => i >= g.bloco_inicio && i <= g.bloco_fim);
        return <Bloco key={i} tipo={b[0]} texto={b[1]} indice={i} grifos={grifosDoBloco} />;
      })}
    </div>
  );
});

export default PaginasDoLivro;
