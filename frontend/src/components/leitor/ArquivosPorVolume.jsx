// =====================================================================
// MEUS ARQUIVOS DA SÉRIE — um PDF/EPUB para cada volume
// ---------------------------------------------------------------------
// Aparece nas obras com vários volumes: a pessoa escolhe o volume e envia
// o arquivo dele. Cada volume lembra a própria página e os próprios grifos.
// =====================================================================
import { useCallback, useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { useAuth } from '../../contexts/AuthContext.jsx';
import { pessoaisApi } from '../../services/api.js';
import ArquivoPessoal from './ArquivoPessoal.jsx';

export default function ArquivosPorVolume({ livroId, total }) {
  const { logado } = useAuth();
  const [volume, setVolume] = useState(1);
  const [enviados, setEnviados] = useState([]); // 0 = enviado antes de existir a escolha de volume
  const [ocupado, setOcupado] = useState(false);

  const atualizar = useCallback(async () => {
    const lista = await pessoaisApi.volumes(livroId);
    setEnviados(lista);
    return lista;
  }, [livroId]);

  useEffect(() => {
    if (!logado) return undefined;
    let vivo = true;
    pessoaisApi.volumes(livroId).then((lista) => {
      if (!vivo) return;
      setEnviados(lista);
      // abre no primeiro volume que ainda não tem arquivo
      const tem = new Set(lista);
      const livre = Array.from({ length: total }, (_, i) => i + 1).find((n) => !tem.has(n));
      if (livre) setVolume(livre);
    });
    return () => {
      vivo = false;
    };
  }, [livroId, logado, total]);

  const deVolumes = enviados.filter((n) => n > 0);

  return (
    <div className="arquivos-volume">
      {deVolumes.length > 0 && (
        <>
          <h3 id="meus-volumes">Meus volumes</h3>
          <ul className="arquivos-volume__lista" aria-labelledby="meus-volumes">
            {deVolumes.map((n) => (
              <li key={n}>
                <Link to={`/ler/${livroId}?volume=${n}`} className="botao botao--fantasma botao--p">
                  Ler o volume {n}
                </Link>
              </li>
            ))}
          </ul>
        </>
      )}

      {logado && (
        <p className="arquivos-volume__escolha">
          <label htmlFor="arquivo-volume">Volume do arquivo</label>
          <select
            id="arquivo-volume"
            value={volume}
            disabled={ocupado}
            onChange={(e) => setVolume(Number(e.target.value))}
          >
            {Array.from({ length: total }, (_, i) => i + 1).map((n) => (
              <option key={n} value={n}>
                Volume {n}
                {enviados.includes(n) ? ' (enviado)' : ''}
              </option>
            ))}
          </select>
        </p>
      )}
      <ArquivoPessoal key={volume} livroId={livroId} volume={volume} aoMudar={atualizar} aoOcupar={setOcupado} />

      {enviados.includes(0) && (
        <div className="arquivos-volume__antigo">
          <h3>Arquivo sem volume</h3>
          <p>Você enviou este arquivo antes de o site separar por volume. Ele continua funcionando.</p>
          <ArquivoPessoal livroId={livroId} aoMudar={atualizar} />
        </div>
      )}
    </div>
  );
}
