// =====================================================================
// AJUSTES DE LEITURA ("Aa") — RF38
// Cada pessoa deixa o livro do seu jeito: tamanho da letra, fundo claro
// ou escuro, fonte, espaço entre linhas, largura do texto, alinhamento,
// uma/duas páginas e tela cheia. Fica guardado neste navegador.
// =====================================================================
import { AJUSTES_PADRAO, LIMITES_TAMANHO } from '../../utils/leitor.js';

const TEMAS = [
  ['papel', 'Claro'],
  ['sepia', 'Sépia'],
  ['cinza', 'Cinza'],
  ['noite', 'Escuro'],
  ['preto', 'Preto'],
];

const FONTES = [
  ['serifada', 'Literata'],
  ['classica', 'Georgia'],
  ['sem-serifa', 'Nunito'],
];

function Opcoes({ rotulo, valor, opcoes, aoMudar, classe = '' }) {
  return (
    <div className="ler__ajuste">
      <span id={`ajuste-${rotulo}`}>{rotulo}</span>
      <div className={`ler__grupo ${classe}`} role="group" aria-labelledby={`ajuste-${rotulo}`}>
        {opcoes.map(([v, texto, extra]) => (
          <button
            key={String(v)}
            type="button"
            className={`${extra || ''} ${valor === v ? 'ativo' : ''}`}
            aria-pressed={valor === v}
            onClick={() => aoMudar(v)}
          >
            {texto}
          </button>
        ))}
      </div>
    </div>
  );
}

export default function PainelAjustes({ ajustes, aoMudar, aoRestaurar, cabemDuas, telaCheia, aoAlternarTelaCheia }) {
  const { min, max } = LIMITES_TAMANHO;
  const mudarTamanho = (n) => aoMudar('tamanho', Math.min(max, Math.max(min, n)));
  const ehPadrao = Object.keys(AJUSTES_PADRAO).every((k) => ajustes[k] === AJUSTES_PADRAO[k]);

  return (
    <div className="ler__painel ler__painel--ajustes" role="dialog" aria-label="Ajustes de leitura">
      <div className="ler__ajuste">
        <span>Tamanho da letra</span>
        <div className="ler__tamanho">
          <button type="button" onClick={() => mudarTamanho(ajustes.tamanho - 1)} aria-label="Diminuir letra" disabled={ajustes.tamanho <= min}>
            <small>A</small>
          </button>
          <input
            type="range"
            min={min}
            max={max}
            step={1}
            value={ajustes.tamanho}
            onChange={(e) => mudarTamanho(Number(e.target.value))}
            aria-label="Tamanho da letra"
            aria-valuetext={`${ajustes.tamanho} pixels`}
            style={{ '--preenchido': `${((ajustes.tamanho - min) / (max - min)) * 100}%` }}
          />
          <button type="button" onClick={() => mudarTamanho(ajustes.tamanho + 1)} aria-label="Aumentar letra" disabled={ajustes.tamanho >= max}>
            <big>A</big>
          </button>
        </div>
      </div>

      <Opcoes
        rotulo="Fundo"
        classe="ler__grupo--temas"
        valor={ajustes.tema}
        opcoes={TEMAS.map(([v, t]) => [v, t, `ler__tema ler__tema--${v}`])}
        aoMudar={(v) => aoMudar('tema', v)}
      />

      <Opcoes
        rotulo="Fonte"
        valor={ajustes.fonte}
        opcoes={FONTES.map(([v, t]) => [v, t, `ler__amostra-fonte ler__amostra-fonte--${v}`])}
        aoMudar={(v) => aoMudar('fonte', v)}
      />

      <Opcoes
        rotulo="Espaço entre linhas"
        valor={ajustes.espacamento}
        opcoes={[
          ['compacto', <span key="c" className="ler__icone-linhas ler__icone-linhas--compacto" aria-label="Compacto" />],
          ['normal', <span key="n" className="ler__icone-linhas ler__icone-linhas--normal" aria-label="Normal" />],
          ['amplo', <span key="a" className="ler__icone-linhas ler__icone-linhas--amplo" aria-label="Amplo" />],
        ]}
        aoMudar={(v) => aoMudar('espacamento', v)}
      />

      <Opcoes
        rotulo="Largura do texto"
        valor={ajustes.largura}
        opcoes={[
          ['estreita', 'Estreita'],
          ['media', 'Média'],
          ['larga', 'Larga'],
        ]}
        aoMudar={(v) => aoMudar('largura', v)}
      />

      <Opcoes
        rotulo="Alinhamento"
        valor={ajustes.alinhamento}
        opcoes={[
          ['justificado', 'Justificado'],
          ['esquerda', 'À esquerda'],
        ]}
        aoMudar={(v) => aoMudar('alinhamento', v)}
      />

      {cabemDuas && (
        <Opcoes
          rotulo="Páginas"
          valor={ajustes.duasPaginas}
          opcoes={[
            [false, 'Uma'],
            [true, 'Duas'],
          ]}
          aoMudar={(v) => aoMudar('duasPaginas', v)}
        />
      )}

      <div className="ler__ajuste ler__ajuste--rodape">
        {aoAlternarTelaCheia && (
          <button type="button" className="ler__botao-texto" onClick={aoAlternarTelaCheia} aria-pressed={telaCheia}>
            {telaCheia ? '⤡ Sair da tela cheia' : '⤢ Tela cheia'}
          </button>
        )}
        <button type="button" className="ler__botao-texto" onClick={aoRestaurar} disabled={ehPadrao}>
          ↺ Restaurar padrão
        </button>
      </div>
    </div>
  );
}
