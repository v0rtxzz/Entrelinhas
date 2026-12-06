// =====================================================================
// REGISTRAR LEITURA — o "Log" do Letterboxd (RF32)
// Data em que leu (padrão: hoje), "Já li antes" (releitura), estrelas,
// coração e resenha opcional com "Contém spoiler".
// Visual igual ao ModalConfirmar (cartão creme, <dialog> nativo).
// =====================================================================
import { useEffect, useRef, useState } from 'react';
import { leiturasApi } from '../../services/api.js';
import CapaLivro from '../livros/CapaLivro.jsx';
import { SeletorEstrelas } from '../livros/Estrelas.jsx';
import BotaoCurtir from '../ui/BotaoCurtir.jsx';

const LIMITE_TEXTO = 2000;

function hoje() {
  const d = new Date();
  d.setMinutes(d.getMinutes() - d.getTimezoneOffset());
  return d.toISOString().slice(0, 10);
}

export default function ModalRegistrarLeitura({ aberto, livro, notaAtual, curtiuAtual, jaLeu, aoFechar, aoRegistrar }) {
  const dialogo = useRef(null);
  const [form, setForm] = useState({});
  const [erros, setErros] = useState({});
  const [enviando, setEnviando] = useState(false);

  // Reinicia o formulário sempre que abre
  useEffect(() => {
    if (!aberto) return;
    setForm({
      lido_em: hoje(),
      semData: false,
      releitura: Boolean(jaLeu),
      nota: notaAtual || null,
      curtiu: Boolean(curtiuAtual),
      texto: '',
      contem_spoiler: false,
    });
    setErros({});
  }, [aberto, notaAtual, curtiuAtual, jaLeu]);

  useEffect(() => {
    const el = dialogo.current;
    if (!el) return;
    if (aberto && !el.open) el.showModal();
    if (!aberto && el.open) el.close();
  }, [aberto]);

  const mudar = (campo, valor) => setForm((f) => ({ ...f, [campo]: valor }));

  async function enviar(evento) {
    evento.preventDefault();
    if (form.texto.trim() && form.texto.trim().length < 3) {
      setErros({ texto: 'Escreva pelo menos 3 caracteres (ou deixe em branco).' });
      return;
    }
    setEnviando(true);
    setErros({});
    try {
      const r = await leiturasApi.registrar(livro.id, {
        lido_em: form.semData ? null : form.lido_em,
        releitura: form.releitura,
        nota: form.nota,
        curtiu: form.curtiu,
        texto: form.texto.trim() || undefined,
        contem_spoiler: form.contem_spoiler,
      });
      aoRegistrar?.(r, { nota: form.nota, curtiu: form.curtiu, comResenha: Boolean(form.texto.trim()) });
    } catch (e) {
      setErros({ ...e.detalhes, geral: e.message });
    } finally {
      setEnviando(false);
    }
  }

  return (
    <dialog ref={dialogo} className="modal modal-leitura" onCancel={aoFechar} aria-labelledby="titulo-registrar">
      {livro && (
        <form onSubmit={enviar} noValidate>
          <div className="modal-leitura__topo">
            <div className="modal-leitura__capa">
              <CapaLivro livro={livro} />
            </div>
            <div>
              <p className="modal-leitura__sobre">Registrar leitura</p>
              <h2 id="titulo-registrar">{livro.titulo}</h2>
              {livro.autor && <p className="texto-suave">{livro.autor}</p>}
            </div>
          </div>

          <div className="modal-leitura__linha">
            <label className="modal-leitura__data">
              <span>Li em</span>
              <input
                type="date"
                value={form.lido_em || ''}
                max={hoje()}
                disabled={form.semData}
                onChange={(e) => mudar('lido_em', e.target.value)}
              />
            </label>
            <label className="caixa-marcar">
              <input type="checkbox" checked={form.semData || false} onChange={(e) => mudar('semData', e.target.checked)} />
              Não lembro a data
            </label>
            <label className="caixa-marcar">
              <input type="checkbox" checked={form.releitura || false} onChange={(e) => mudar('releitura', e.target.checked)} />
              ↻ Já li antes
            </label>
          </div>
          {erros.lido_em && <p className="campo__mensagem-erro" role="alert">{erros.lido_em}</p>}

          <div className="modal-leitura__linha modal-leitura__avaliar">
            <SeletorEstrelas valor={form.nota} aoMudar={(n) => mudar('nota', n)} tamanho={30} rotulo="Nota desta leitura" />
            <BotaoCurtir
              ativo={form.curtiu}
              rotulo={form.curtiu ? 'Tirar o coração' : 'Curtir o livro'}
              tamanho={28}
              aoClicar={() => mudar('curtiu', !form.curtiu)}
            />
          </div>

          <label htmlFor="texto-leitura" className="modal-leitura__rotulo">
            Resenha <span className="texto-suave">(opcional)</span>
          </label>
          <textarea
            id="texto-leitura"
            rows={4}
            maxLength={LIMITE_TEXTO}
            placeholder="O que você achou?"
            value={form.texto || ''}
            onChange={(e) => mudar('texto', e.target.value)}
          />
          <div className="modal-leitura__linha modal-leitura__linha--entre">
            <label className="caixa-marcar">
              <input
                type="checkbox"
                checked={form.contem_spoiler || false}
                onChange={(e) => mudar('contem_spoiler', e.target.checked)}
                disabled={!form.texto?.trim()}
              />
              Contém spoiler
            </label>
            <small className="texto-suave">
              {(form.texto || '').length}/{LIMITE_TEXTO}
            </small>
          </div>
          {(erros.texto || erros.nota || erros.geral) && (
            <p className="campo__mensagem-erro" role="alert">{erros.texto || erros.nota || erros.geral}</p>
          )}

          <div className="modal__acoes">
            <button type="button" className="botao botao--fantasma" onClick={aoFechar} disabled={enviando}>
              Cancelar
            </button>
            <button type="submit" className="botao botao--primario" disabled={enviando}>
              {enviando ? 'Salvando…' : 'Salvar no diário'}
            </button>
          </div>
        </form>
      )}
    </dialog>
  );
}
