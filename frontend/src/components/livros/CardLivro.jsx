// =====================================================================
// CARD DA VITRINE (RF12): capa, título, autor, selo etário, status e
// estrelas. Estilo Letterboxd: ao passar o mouse (ou focar) na capa
// aparecem ações rápidas (♥ · Quero Ler · Li) e, se a pessoa já deu
// nota, um selinho com a nota dela.
// =====================================================================
import { Link } from 'react-router-dom';
import { useMarcas } from '../../contexts/MarcasContext.jsx';
import { Coracao } from '../ui/BotaoCurtir.jsx';
import CapaLivro from './CapaLivro.jsx';
import { Estrelas, formatarEstrelas } from './Estrelas.jsx';
import { SeloClassificacao, SeloStatus } from './Selos.jsx';

function AcaoRapida({ ativo, rotulo, rotuloAtivo, aoClicar, children, variante }) {
  return (
    <button
      type="button"
      className={`acao-rapida acao-rapida--${variante} ${ativo ? 'acao-rapida--ativa' : ''}`}
      aria-pressed={ativo}
      aria-label={ativo ? rotuloAtivo : rotulo}
      title={ativo ? rotuloAtivo : rotulo}
      onClick={(e) => {
        e.preventDefault();
        e.stopPropagation();
        aoClicar();
      }}
    >
      {children}
    </button>
  );
}

export default function CardLivro({ livro, posicao }) {
  const { marcas, alternarCurtida, alternarQueroLer, alternarLi } = useMarcas();
  const minhaNota = marcas.notas[livro.id];
  const curti = marcas.curtidos.has(livro.id);
  const queroLer = marcas.queroLer.has(livro.id);
  const li = marcas.lidos.has(livro.id);

  return (
    <article className="card-livro">
      <Link to={`/livros/${livro.id}`} className="card-livro__link">
        <div className="card-livro__capa">
          <CapaLivro livro={livro} />
          <SeloClassificacao valor={livro.classificacao_etaria} />
          {posicao && <span className="card-livro__posicao">#{posicao}</span>}
          {(livro.arquivo_texto || livro.link_leitura) && <span className="card-livro__gratis">📖 Ler grátis</span>}
          {minhaNota && (
            <span className="card-livro__minha-nota" title={`Sua nota: ${formatarEstrelas(minhaNota)}`}>
              <span className="sr-only">Sua nota: </span>★ {formatarEstrelas(minhaNota)}
            </span>
          )}
        </div>
        <div className="card-livro__info">
          <h3 className="card-livro__titulo">{livro.titulo}</h3>
          {livro.autor && <p className="card-livro__autor">{livro.autor}</p>}
          <div className="card-livro__rodape">
            {Number(livro.total_avaliacoes) > 0 ? (
              <Estrelas valor={livro.media_estrelas} tamanho={15} mostrarNumero total={livro.total_avaliacoes} />
            ) : (
              <span className="card-livro__sem-nota">Sem notas ainda</span>
            )}
            {/* "Disponível" é o normal: só mostra quando foge disso (emprestado, consulta local) */}
            {livro.status_disponibilidade !== 'disponivel' && <SeloStatus valor={livro.status_disponibilidade} />}
          </div>
        </div>
      </Link>

      {/* Fora do <Link>: botões não podem ficar dentro de um link */}
      <div className="card-livro__acoes" role="group" aria-label={`Ações rápidas: ${livro.titulo}`}>
        <AcaoRapida
          variante="curtir"
          ativo={curti}
          rotulo="Curtir"
          rotuloAtivo="Tirar o coração"
          aoClicar={() => alternarCurtida(livro.id)}
        >
          <Coracao cheio={curti} tamanho={17} />
        </AcaoRapida>
        <AcaoRapida
          variante="quero"
          ativo={queroLer}
          rotulo="Quero Ler"
          rotuloAtivo="Tirar do Quero Ler"
          aoClicar={() => alternarQueroLer(livro.id)}
        >
          <svg width="16" height="16" viewBox="0 0 24 24" aria-hidden="true">
            <path d="M6 3.5h12v17l-6-4.2-6 4.2z" fill={queroLer ? 'currentColor' : 'none'} stroke="currentColor" strokeWidth="2" strokeLinejoin="round" />
          </svg>
        </AcaoRapida>
        <AcaoRapida variante="li" ativo={li} rotulo="Marcar como lido" rotuloAtivo="Desmarcar como lido" aoClicar={() => alternarLi(livro.id)}>
          <svg width="18" height="18" viewBox="0 0 24 24" aria-hidden="true">
            <path
              d="M12 6.5C10.3 5 7.6 4.5 3 4.8v13.4c4.6-.3 7.3.2 9 1.7 1.7-1.5 4.4-2 9-1.7V4.8c-4.6-.3-7.3.2-9 1.7z"
              fill={li ? 'currentColor' : 'none'}
              stroke="currentColor"
              strokeWidth="1.9"
              strokeLinejoin="round"
            />
          </svg>
        </AcaoRapida>
      </div>
    </article>
  );
}
