// Denunciar a foto ou a imagem de fundo de outra pessoa — RF48
import { useLayoutEffect, useRef, useState } from 'react';
import { useToast } from '../../contexts/ToastContext.jsx';
import { denunciasApi } from '../../services/api.js';

function JanelaDenuncia({ leitor, alvos, aoFechar }) {
  const { avisar } = useToast();
  const dialogo = useRef(null);
  const [alvo, setAlvo] = useState(alvos[0].id);
  const [motivo, setMotivo] = useState('');
  const [enviando, setEnviando] = useState(false);
  const [erro, setErro] = useState('');

  useLayoutEffect(() => {
    const el = dialogo.current;
    el.showModal();
    return () => el.close();
  }, []);

  async function enviar(evento) {
    evento.preventDefault();
    setEnviando(true);
    try {
      const r = await denunciasApi.enviar(leitor.id, { alvo, motivo });
      avisar(r.mensagem);
      aoFechar();
    } catch (e) {
      setErro(e.message);
      setEnviando(false);
    }
  }

  return (
    <dialog
      ref={dialogo}
      className="modal denuncia"
      aria-labelledby="titulo-denuncia"
      onCancel={(e) => {
        e.preventDefault();
        aoFechar();
      }}
    >
      <form onSubmit={enviar}>
        <h2 id="titulo-denuncia">Denunciar imagem</h2>
        <p>A equipe vai ver a imagem e decidir se ela sai do perfil. A pessoa não fica sabendo quem denunciou.</p>
        <fieldset>
          <legend>O que você quer denunciar?</legend>
          {alvos.map((a) => (
            <label key={a.id} className="caixa-marcar">
              <input type="radio" name="alvo-denuncia" checked={alvo === a.id} onChange={() => setAlvo(a.id)} />
              {a.rotulo}
            </label>
          ))}
        </fieldset>
        <label className="denuncia__motivo">
          O que há de errado? (opcional)
          <textarea rows={3} maxLength={300} value={motivo} onChange={(e) => setMotivo(e.target.value)} />
        </label>
        <p className="editar-perfil__erro" role="alert">
          {erro}
        </p>
        <div className="modal__acoes">
          <button type="button" className="botao botao--fantasma" onClick={aoFechar}>
            Cancelar
          </button>
          <button type="submit" className="botao botao--primario" disabled={enviando}>
            {enviando ? 'Enviando…' : 'Enviar denúncia'}
          </button>
        </div>
      </form>
    </dialog>
  );
}

export default function DenunciarPerfil({ leitor }) {
  const [aberta, setAberta] = useState(false);
  const alvos = [
    leitor.foto && { id: 'foto', rotulo: 'Foto' },
    leitor.fundo === 'imagem' && { id: 'fundo', rotulo: 'Imagem de fundo' },
  ].filter(Boolean);
  if (!alvos.length) return null;

  return (
    <>
      <button type="button" className="botao-link" onClick={() => setAberta(true)}>
        Denunciar imagem
      </button>
      {aberta && <JanelaDenuncia leitor={leitor} alvos={alvos} aoFechar={() => setAberta(false)} />}
    </>
  );
}
