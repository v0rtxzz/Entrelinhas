// Topo do perfil: fundo, foto, nome e os três números.
import { useEffect, useState } from 'react';
import { urlImagem } from '../../services/imagensPerfil.js';
import Avatar from '../ui/Avatar.jsx';
import FundoPerfil, { temMovimento } from './FundoPerfil.jsx';

const consulta = () => window.matchMedia('(prefers-reduced-motion: reduce)');

export default function CabecalhoLeitor({ leitor, estatisticas, children }) {
  const [parado, setParado] = useState(() => consulta().matches);
  useEffect(() => {
    const preferencia = consulta();
    const mudou = () => setParado(preferencia.matches);
    preferencia.addEventListener('change', mudou);
    return () => preferencia.removeEventListener('change', mudou);
  }, []);

  const fundo = {
    fundo: leitor.fundo || 'estante',
    url: urlImagem(leitor.fundo_imagem),
    urlQuadro: urlImagem(leitor.fundo_quadro),
    altura: leitor.fundo_altura,
    luz: leitor.fundo_luz,
  };
  const numeros = [
    { valor: estatisticas.livrosLidos, rotulo: 'Livros lidos' },
    { valor: estatisticas.lidosNoAno, rotulo: `Em ${estatisticas.ano}` },
    { valor: estatisticas.totalResenhas, rotulo: 'Resenhas' },
  ];

  return (
    <header className="topo-perfil">
      <div className="topo-perfil__fundo">
        <FundoPerfil {...fundo} parado={parado} />
        {temMovimento(fundo) && (
          <button
            type="button"
            className="topo-perfil__pausa"
            aria-label={parado ? 'Animar o fundo' : 'Parar o fundo'}
            title={parado ? 'Animar o fundo' : 'Parar o fundo'}
            onClick={() => setParado((p) => !p)}
          >
            <svg viewBox="0 0 16 16" aria-hidden="true">
              <path d={parado ? 'M3 1l11 7-11 7z' : 'M3 1h4v14H3zM9 1h4v14H9z'} />
            </svg>
          </button>
        )}
      </div>
      <div className="topo-perfil__dados">
        <Avatar nome={leitor.nome} foto={leitor.foto} tamanho={136} />
        <div className="topo-perfil__nome">
          <h1>{leitor.nome}</h1>
          {leitor.desde && <p>Lendo desde {leitor.desde}</p>}
        </div>
        <dl className="topo-perfil__numeros">
          {numeros.map((n) => (
            <div key={n.rotulo}>
              <dt>{n.rotulo}</dt>
              <dd>{n.valor}</dd>
            </div>
          ))}
        </dl>
      </div>
      {children && <div className="topo-perfil__acoes">{children}</div>}
    </header>
  );
}
