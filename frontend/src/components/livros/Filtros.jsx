// =====================================================================
// FILTROS DO ACERVO — RF14 a RF21
// Todos combináveis. O estado fica na URL (?genero=Romance&ordem=nota),
// então dá para compartilhar o link de uma busca.
// =====================================================================
import { useState } from 'react';
import { Link } from 'react-router-dom';
import { useAdulto } from '../../utils/idade.js';
import { CLASSIFICACOES, ORDENACOES } from '../../utils/constantes.js';

export default function Filtros({ filtros, opcoes, aoMudar, aoLimpar, temFiltroAtivo, soLivros = true }) {
  const { liberado } = useAdulto();
  const [abertoNoCelular, setAbertoNoCelular] = useState(false);
  const classificacoesMarcadas = filtros.classificacao ? filtros.classificacao.split(',') : [];

  function alternarClassificacao(valor) {
    const nova = classificacoesMarcadas.includes(valor)
      ? classificacoesMarcadas.filter((c) => c !== valor)
      : [...classificacoesMarcadas, valor];
    aoMudar('classificacao', nova.join(','));
  }

  return (
    <section className="filtros" aria-label="Busca e filtros do acervo">
      <div className="filtros__linha-principal">
        <label className="filtros__ordem">
          <span>Ordenar</span>
          <select value={filtros.ordem || 'az'} onChange={(e) => aoMudar('ordem', e.target.value)}>
            {ORDENACOES.map((o) => (
              <option key={o.valor} value={o.valor}>
                {o.rotulo}
              </option>
            ))}
          </select>
        </label>

        <button
          type="button"
          className="botao botao--fantasma filtros__alternar"
          aria-expanded={abertoNoCelular}
          onClick={() => setAbertoNoCelular((v) => !v)}
        >
          {abertoNoCelular ? 'Esconder filtros' : 'Mais filtros'}
        </button>
      </div>

      <div className={`filtros__avancados ${abertoNoCelular ? 'aberto' : ''}`}>
        {opcoes.autores.length > 1 && (
        <label>
          <span>Autor</span>
          <select value={filtros.autor || ''} onChange={(e) => aoMudar('autor', e.target.value)}>
            <option value="">Todos</option>
            {opcoes.autores.map((a) => (
              <option key={a}>{a}</option>
            ))}
          </select>
        </label>
        )}

        {opcoes.generos.length > 1 && (
        <label>
          <span>Gênero</span>
          <select value={filtros.genero || ''} onChange={(e) => aoMudar('genero', e.target.value)}>
            <option value="">Todos</option>
            {opcoes.generos.map((g) => (
              <option key={g}>{g}</option>
            ))}
          </select>
        </label>
        )}

        {opcoes.tematicas.length > 1 && (
        <label>
          <span>Temática</span>
          <select value={filtros.tematica || ''} onChange={(e) => aoMudar('tematica', e.target.value)}>
            <option value="">Todas</option>
            {opcoes.tematicas.map((t) => (
              <option key={t}>{t}</option>
            ))}
          </select>
        </label>
        )}

        {opcoes.anos.length > 1 && (
        <label>
          <span>Ano</span>
          <select value={filtros.ano || ''} onChange={(e) => aoMudar('ano', e.target.value)}>
            <option value="">Todos</option>
            {opcoes.anos.map((a) => (
              <option key={a}>{a}</option>
            ))}
          </select>
        </label>
        )}

        {soLivros && (
          <label className="filtros__leitura">
            <input
              type="checkbox"
              checked={filtros.leitura === '1'}
              onChange={(e) => aoMudar('leitura', e.target.checked ? '1' : '')}
            />
            <span>Só livros para ler grátis</span>
          </label>
        )}

        <fieldset className="filtros__idades">
          <legend>Classificação etária</legend>
          <div>
            {CLASSIFICACOES.filter((c) => liberado || c.valor !== '18').map((c) => (
              <button
                key={c.valor}
                type="button"
                className={`chip-idade selo-idade--${c.valor} ${classificacoesMarcadas.includes(c.valor) ? 'ativo' : ''}`}
                aria-pressed={classificacoesMarcadas.includes(c.valor)}
                onClick={() => alternarClassificacao(c.valor)}
                title={c.rotulo}
              >
                {c.curto}
              </button>
            ))}
          </div>
          <Link to="/controle-de-idade" className="filtros__adulto">
            {liberado ? 'Esconder obras 18+' : 'Obras 18+ estão escondidas'}
          </Link>
        </fieldset>

        {temFiltroAtivo && (
          <button type="button" className="botao botao--fantasma filtros__limpar" onClick={aoLimpar}>
            ✕ Limpar filtros
          </button>
        )}
      </div>
    </section>
  );
}
