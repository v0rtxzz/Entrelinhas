// =====================================================================
// BARRA DE AÇÕES DO LIVRO — painel lateral estilo Letterboxd
// (RF23, RF29, RF31, RF32, RF33)
// Três botões grandes: Li · Curti · Quero Ler, as estrelas (com meia
// estrela) e o botão "Registrar leitura / resenha".
// No celular vira uma faixa fixa no rodapé da tela.
// =====================================================================
import BotaoCurtir from '../ui/BotaoCurtir.jsx';
import { SeletorEstrelas } from './Estrelas.jsx';

function IconeLivroAberto({ cheio }) {
  return (
    <svg width="26" height="26" viewBox="0 0 24 24" aria-hidden="true">
      <path
        d="M12 6.5C10.3 5 7.6 4.5 3 4.8v13.4c4.6-.3 7.3.2 9 1.7 1.7-1.5 4.4-2 9-1.7V4.8c-4.6-.3-7.3.2-9 1.7z"
        fill={cheio ? 'currentColor' : 'none'}
        stroke="currentColor"
        strokeWidth="1.8"
        strokeLinejoin="round"
      />
      <path d="M12 6.5v13.4" stroke={cheio ? 'var(--superficie)' : 'currentColor'} strokeWidth="1.6" />
    </svg>
  );
}

function IconeMarcador({ cheio }) {
  return (
    <svg width="26" height="26" viewBox="0 0 24 24" aria-hidden="true">
      <path
        d="M6 3.5h12v17l-6-4.2-6 4.2z"
        fill={cheio ? 'currentColor' : 'none'}
        stroke="currentColor"
        strokeWidth="1.8"
        strokeLinejoin="round"
      />
    </svg>
  );
}

export default function BarraAcoesLivro({
  li,
  curti,
  queroLer,
  minhaNota,
  salvandoNota,
  aoLi,
  aoCurtir,
  aoQueroLer,
  aoAvaliar,
  aoRegistrar,
}) {
  return (
    <aside className="barra-acoes" aria-label="Suas ações neste livro">
      <div className="barra-acoes__botoes">
        <button
          type="button"
          className={`barra-acoes__botao ${li ? 'barra-acoes__botao--li' : ''}`}
          aria-pressed={li}
          aria-label={li ? 'Desmarcar como lido' : 'Marcar como lido'}
          onClick={aoLi}
        >
          <IconeLivroAberto cheio={li} />
          <span>{li ? 'Lido' : 'Li'}</span>
        </button>

        <div className={`barra-acoes__botao barra-acoes__botao--curtir ${curti ? 'barra-acoes__botao--curti' : ''}`}>
          <BotaoCurtir
            ativo={curti}
            tamanho={26}
            rotulo={curti ? 'Tirar o coração' : 'Curtir o livro'}
            aoClicar={aoCurtir}
          />
          <span aria-hidden="true">{curti ? 'Curtido' : 'Curti'}</span>
        </div>

        <button
          type="button"
          className={`barra-acoes__botao ${queroLer ? 'barra-acoes__botao--quero' : ''}`}
          aria-pressed={queroLer}
          aria-label={queroLer ? 'Tirar da lista Quero Ler' : 'Adicionar à lista Quero Ler'}
          onClick={aoQueroLer}
        >
          <IconeMarcador cheio={queroLer} />
          <span>Quero Ler</span>
        </button>
      </div>

      <div className="barra-acoes__nota">
        <span className="barra-acoes__rotulo">{minhaNota ? 'Sua nota' : 'Avalie'}</span>
        <SeletorEstrelas valor={minhaNota} aoMudar={aoAvaliar} desabilitado={salvandoNota} tamanho={28} />
      </div>

      <button type="button" className="botao botao--primario botao--bloco barra-acoes__registrar" onClick={aoRegistrar}>
        Registrar leitura / resenha
      </button>
    </aside>
  );
}
