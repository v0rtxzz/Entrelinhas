// =====================================================================
// CARD DE RESENHA (RF27, RF34)
// Avatar do Avelã, nome (link para o perfil público), estrelas,
// ↻ releitura, ♥ curtiu o livro, data e texto.
// * Spoiler: texto borrado + Avelã preocupado + botão "Mostrar spoiler"
// * Texto longo: "Ler mais"
// * Curtir a resenha (coração com contador)
// * Autor edita/apaga; equipe pode moderar
// =====================================================================
import { useState } from 'react';
import { Link } from 'react-router-dom';
import { formatarData } from '../../utils/formatar.js';
import Avela from '../avela/Avela.jsx';
import CapaLivro from '../livros/CapaLivro.jsx';
import { Estrelas } from '../livros/Estrelas.jsx';
import BotaoCurtir, { Coracao } from '../ui/BotaoCurtir.jsx';

const LIMITE_TEXTO = 2000;
const LIMITE_RESUMO = 420;

export default function CardResenha({
  resenha,
  ehMinha = false,
  podeModerar = false,
  mostrarLivro = false,
  aoCurtir,
  aoEditar,
  aoExcluir,
}) {
  const [editando, setEditando] = useState(false);
  const [texto, setTexto] = useState(resenha.texto);
  const [spoiler, setSpoiler] = useState(resenha.contem_spoiler);
  const [salvando, setSalvando] = useState(false);
  const [revelado, setRevelado] = useState(false);
  const [expandido, setExpandido] = useState(false);

  const foiEditada = resenha.updated_at && resenha.updated_at !== resenha.created_at;
  const escondido = resenha.contem_spoiler && !revelado && !ehMinha;
  const longo = resenha.texto.length > LIMITE_RESUMO;
  const textoVisivel = longo && !expandido ? `${resenha.texto.slice(0, LIMITE_RESUMO).trimEnd()}…` : resenha.texto;
  const livro = resenha.livros;

  async function salvar() {
    setSalvando(true);
    const ok = await aoEditar(resenha.id, { texto, contem_spoiler: spoiler });
    setSalvando(false);
    if (ok) setEditando(false);
  }

  return (
    <li className={`card-resenha ${ehMinha ? 'card-resenha--minha' : ''}`}>
      {mostrarLivro && livro && (
        <Link to={`/livros/${livro.id}`} className="card-resenha__capa" aria-label={livro.titulo}>
          <CapaLivro livro={livro} />
        </Link>
      )}

      <div className="card-resenha__corpo">
        <div className="card-resenha__cabeca">
          {!mostrarLivro && (
            <Link to={`/leitores/${resenha.usuario_id}`} className="avatar-redondo" aria-label={`Perfil de ${resenha.autor?.nome}`}>
              <Avela tamanho={40} variante={resenha.autor?.avatar_avela} somenteRosto decorativo />
            </Link>
          )}
          <div className="card-resenha__quem">
            {mostrarLivro && livro ? (
              <Link to={`/livros/${livro.id}`} className="card-resenha__nome">
                {livro.titulo}
              </Link>
            ) : (
              <Link to={`/leitores/${resenha.usuario_id}`} className="card-resenha__nome">
                {resenha.autor?.nome}
              </Link>
            )}
            {resenha.autor?.cargo === 'bibliotecaria' && !mostrarLivro && <span className="etiqueta">Bibliotecária</span>}
            {ehMinha && !mostrarLivro && <span className="etiqueta etiqueta--verde">Você</span>}
            <div className="card-resenha__meta">
              {resenha.nota ? <Estrelas valor={resenha.nota} tamanho={14} /> : <span>Sem nota</span>}
              {resenha.releitura && (
                <span className="card-resenha__icone" title="Releitura" aria-label="Releitura">
                  ↻
                </span>
              )}
              {resenha.curtiu && (
                <span className="card-resenha__icone card-resenha__icone--coracao" title="Curtiu o livro" aria-label="Curtiu o livro">
                  <Coracao cheio tamanho={13} />
                </span>
              )}
              <span>
                {formatarData(resenha.created_at)}
                {foiEditada && ' (editada)'}
              </span>
            </div>
          </div>
        </div>

        {editando ? (
          <div className="card-resenha__edicao">
            <textarea
              value={texto}
              onChange={(e) => setTexto(e.target.value)}
              maxLength={LIMITE_TEXTO}
              rows={4}
              aria-label="Editar resenha"
            />
            <label className="caixa-marcar">
              <input type="checkbox" checked={spoiler} onChange={(e) => setSpoiler(e.target.checked)} />
              Contém spoiler
            </label>
            <div className="card-resenha__acoes">
              <button type="button" className="botao botao--fantasma botao--p" onClick={() => setEditando(false)}>
                Cancelar
              </button>
              <button type="button" className="botao botao--primario botao--p" onClick={salvar} disabled={salvando}>
                {salvando ? 'Salvando…' : 'Salvar'}
              </button>
            </div>
          </div>
        ) : escondido ? (
          <div className="card-resenha__spoiler">
            <p className="card-resenha__texto card-resenha__texto--borrado" aria-hidden="true">
              {textoVisivel}
            </p>
            <div className="card-resenha__aviso">
              <Avela tamanho={56} expressao="preocupado" variante={resenha.autor?.avatar_avela} somenteRosto decorativo />
              <span>Esta resenha contém spoiler!</span>
              <button type="button" className="botao botao--fantasma botao--p" onClick={() => setRevelado(true)}>
                Mostrar spoiler
              </button>
            </div>
          </div>
        ) : (
          <>
            {resenha.contem_spoiler && <span className="etiqueta etiqueta--alerta">Spoiler</span>}
            <p className="card-resenha__texto">{textoVisivel}</p>
            {longo && (
              <button type="button" className="botao-link" onClick={() => setExpandido((v) => !v)} aria-expanded={expandido}>
                {expandido ? 'Ler menos' : 'Ler mais'}
              </button>
            )}
          </>
        )}

        {!editando && (
          <div className="card-resenha__rodape">
            {aoCurtir ? (
              <BotaoCurtir
                ativo={resenha.eu_curti}
                total={resenha.total_curtidas}
                rotulo={resenha.eu_curti ? 'Descurtir resenha' : 'Curtir resenha'}
                tamanho={17}
                aoClicar={() => aoCurtir(resenha)}
              />
            ) : (
              <span className="card-resenha__curtidas">
                <Coracao tamanho={15} /> {resenha.total_curtidas || 0}
              </span>
            )}

            {(ehMinha || podeModerar) && (
              <div className="card-resenha__acoes">
                {ehMinha && aoEditar && (
                  <button type="button" className="botao-link" onClick={() => setEditando(true)}>
                    Editar
                  </button>
                )}
                {aoExcluir && (
                  <button type="button" className="botao-link botao-link--perigo" onClick={() => aoExcluir(resenha)}>
                    {ehMinha ? 'Excluir' : 'Moderar (excluir)'}
                  </button>
                )}
              </div>
            )}
          </div>
        )}
      </div>
    </li>
  );
}
