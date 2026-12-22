import { Link } from 'react-router-dom';
import Logo from '../avela/Logo.jsx';
import { abrirTutorial } from './Tutorial.jsx';

export default function Rodape() {
  return (
    <footer className="rodape">
      <div className="container rodape__conteudo">
        <Logo />
        <p>
          Dados e capas de parte do catálogo:{' '}
          <a href="https://openlibrary.org" target="_blank" rel="noopener noreferrer">Open Library</a>.
        </p>
        <p>
          <button type="button" className="link-botao" onClick={abrirTutorial}>
            Como funciona e como instalar
          </button>
          {' · '}
          <Link to="/controle-de-idade">Controle de idade</Link>
          {' · '}
          <Link to="/privacidade">Privacidade e termos de uso</Link>
        </p>
      </div>
    </footer>
  );
}
