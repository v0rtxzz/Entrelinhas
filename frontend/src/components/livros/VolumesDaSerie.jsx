// =====================================================================
// VOLUMES DA SÉRIE — mangás e HQs que são um título só no acervo.
// Mostra os volumes dentro da página da obra; a pessoa marca o que leu.
// =====================================================================
import { useState } from 'react';
import { useToast } from '../../contexts/ToastContext.jsx';
import { useMarcas } from '../../contexts/MarcasContext.jsx';
import { livrosApi } from '../../services/api.js';
import ModalConfirmar from '../ui/ModalConfirmar.jsx';

const MOSTRAR_ATE = 40; // séries longas abrem encurtadas

export default function VolumesDaSerie({ livro, lidosIniciais = [] }) {
  const total = livro.total_volumes;
  const { avisar } = useToast();
  const { exigirLogin } = useMarcas();
  const [lidos, setLidos] = useState(() => new Set(lidosIniciais));
  const [tudo, setTudo] = useState(total <= MOSTRAR_ATE + 10 || Math.max(0, ...lidosIniciais) > MOSTRAR_ATE);
  const [ate, setAte] = useState('');
  const [salvando, setSalvando] = useState(false);
  const [confirmando, setConfirmando] = useState(false);

  async function marcar(de, fim, lido) {
    if (salvando || !exigirLogin()) return false;
    const antes = lidos;
    // muda na hora; se o servidor recusar, volta como estava
    const novos = new Set(lidos);
    for (let n = de; n <= fim; n += 1) {
      if (lido) novos.add(n);
      else novos.delete(n);
    }
    setLidos(novos);
    setSalvando(true);
    try {
      const r = await livrosApi.marcarVolumes(livro.id, { de, ate: fim, lido });
      setLidos(new Set(r.volumesLidos));
      return true;
    } catch (erro) {
      setLidos(antes);
      avisar(erro.message, 'erro');
      return false;
    } finally {
      setSalvando(false);
    }
  }

  async function marcarAte(evento) {
    evento.preventDefault();
    const n = Number(ate);
    if (!Number.isInteger(n) || n < 1 || n > total) {
      avisar(`Escolha um volume de 1 a ${total}.`, 'erro');
      return;
    }
    if (await marcar(1, n, true)) {
      setAte('');
      if (n > MOSTRAR_ATE) setTudo(true);
    }
  }

  async function limpar() {
    setConfirmando(false);
    await marcar(1, total, false);
  }

  const visiveis = tudo ? total : MOSTRAR_ATE;

  return (
    <section className="volumes" aria-labelledby="volumes-titulo">
      <div className="volumes__topo">
        <h2 id="volumes-titulo">Volumes</h2>
        <p aria-live="polite">
          {lidos.size ? `${lidos.size} de ${total} lidos` : `${total} volumes`}
          {livro.serie_em_andamento && ', ainda em publicação'}
        </p>
      </div>
      <progress className="volumes__barra" max={total} value={lidos.size} aria-label="Volumes lidos" />
      <p className="volumes__ajuda">Toque nos volumes que você já leu.</p>

      <ol className="volumes__lista">
        {Array.from({ length: visiveis }, (_, i) => i + 1).map((n) => (
          <li key={n}>
            <button
              type="button"
              className="volumes__numero"
              aria-pressed={lidos.has(n)}
              aria-label={`Li o volume ${n}`}
              onClick={() => marcar(n, n, !lidos.has(n))}
            >
              {n}
            </button>
          </li>
        ))}
      </ol>

      {!tudo && (
        <button type="button" className="botao botao--fantasma botao--p" onClick={() => setTudo(true)}>
          Mostrar os {total} volumes
        </button>
      )}

      <form className="volumes__ate" onSubmit={marcarAte} noValidate>
        <label htmlFor="volumes-ate">Li até o volume</label>
        <input
          id="volumes-ate"
          type="number"
          inputMode="numeric"
          min="1"
          max={total}
          value={ate}
          onChange={(e) => setAte(e.target.value)}
        />
        <button type="submit" className="botao botao--fantasma botao--p" disabled={salvando || !ate}>
          Marcar
        </button>
        {lidos.size > 0 && (
          <button type="button" className="volumes__limpar" onClick={() => setConfirmando(true)}>
            Desmarcar todos
          </button>
        )}
      </form>

      <ModalConfirmar
        aberto={confirmando}
        titulo="Desmarcar todos os volumes?"
        mensagem={`Os ${lidos.size} volumes marcados de ${livro.titulo} voltam a ficar como não lidos.`}
        textoConfirmar="Desmarcar"
        perigo
        aoConfirmar={limpar}
        aoCancelar={() => setConfirmando(false)}
      />
    </section>
  );
}
