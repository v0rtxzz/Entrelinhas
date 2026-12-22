import { Link } from 'react-router-dom';
import Logo from '../avela/Logo.jsx';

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
          <Link to="/privacidade">Privacidade e termos de uso</Link>
        </p>
      </div>
    </footer>
  );
}
