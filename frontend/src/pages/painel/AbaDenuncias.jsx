// Aba "Fotos e fundos": imagens de perfil denunciadas (equipe) — RF48
import { useCallback, useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import EstadoVazio from '../../components/avela/EstadoVazio.jsx';
import ModalConfirmar from '../../components/ui/ModalConfirmar.jsx';
import { useToast } from '../../contexts/ToastContext.jsx';
import { denunciasApi } from '../../services/api.js';
import { urlImagem } from '../../services/imagensPerfil.js';
import { formatarData, plural } from '../../utils/formatar.js';

const NOMES = { foto: 'Foto', fundo: 'Fundo' };

export default function AbaDenuncias() {
  const { avisar } = useToast();
  const [denuncias, setDenuncias] = useState(null);
  const [paraRemover, setParaRemover] = useState(null);
  const [processando, setProcessando] = useState(false);

  const carregar = useCallback(async () => {
    try {
      setDenuncias((await denunciasApi.listar()).denuncias);
    } catch (e) {
      avisar(e.message, 'erro');
    }
  }, [avisar]);

  useEffect(() => {
    carregar();
  }, [carregar]);

  async function resolver(acao, d) {
    setProcessando(true);
    try {
      const r = await denunciasApi[acao](d.usuario_id, d.alvo);
      avisar(r.mensagem);
      setParaRemover(null);
      await carregar();
    } catch (e) {
      avisar(e.message, 'erro');
    } finally {
      setProcessando(false);
    }
  }

  if (!denuncias) return <p className="texto-suave">Carregando…</p>;
  if (!denuncias.length) {
    return <EstadoVazio titulo="Nenhuma denúncia" mensagem="Fotos e fundos denunciados pelos leitores aparecem aqui." />;
  }

  return (
    <>
      <p className="texto-suave">Imagens de perfil denunciadas, da mais antiga para a mais nova.</p>
      <ul className="denuncias">
        {denuncias.map((d) => {
          const nome = d.perfil?.nome || 'Leitor(a)';
          const url = urlImagem(d.alvo === 'foto' ? d.perfil?.foto : d.perfil?.fundo_imagem);
          return (
            <li key={`${d.usuario_id}:${d.alvo}`} className="denuncias__item">
              {url ? (
                <img src={url} alt={`${NOMES[d.alvo]} de ${nome}`} className={`denuncias__imagem denuncias__imagem--${d.alvo}`} />
              ) : (
                <span className="texto-suave">A pessoa já trocou esta imagem.</span>
              )}
              <div className="denuncias__texto">
                <strong>
                  {NOMES[d.alvo]} de <Link to={`/leitores/${d.usuario_id}`}>{nome}</Link>
                </strong>
                <span className="texto-suave">
                  {plural(d.total, 'denúncia', 'denúncias')} desde {formatarData(d.desde)}
                </span>
                {d.motivos.length > 0 && (
                  <ul>
                    {d.motivos.map((m, i) => (
                      <li key={i}>{m}</li>
                    ))}
                  </ul>
                )}
                <div className="denuncias__acoes">
                  {url && (
                    <button type="button" className="botao botao--perigo botao--p" disabled={processando} onClick={() => setParaRemover(d)}>
                      Remover do perfil
                    </button>
                  )}
                  <button type="button" className="botao botao--fantasma botao--p" disabled={processando} onClick={() => resolver('encerrar', d)}>
                    {url ? 'Manter imagem' : 'Encerrar denúncia'}
                  </button>
                </div>
              </div>
            </li>
          );
        })}
      </ul>
      <ModalConfirmar
        aberto={Boolean(paraRemover)}
        titulo="Remover esta imagem do perfil?"
        mensagem="O arquivo é apagado e não dá para desfazer. A conta da pessoa continua ativa."
        textoConfirmar="Remover"
        perigo
        processando={processando}
        aoConfirmar={() => resolver('removerImagem', paraRemover)}
        aoCancelar={() => setParaRemover(null)}
      />
    </>
  );
}
