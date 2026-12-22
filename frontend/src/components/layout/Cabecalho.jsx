// Cabeçalho com menu que muda conforme o perfil (RF02)
import Avatar from '../ui/Avatar.jsx';
import { Link, NavLink, useLocation, useNavigate, useSearchParams } from 'react-router-dom';
import { useAuth } from '../../contexts/AuthContext.jsx';
import BotaoTema from './BotaoTema.jsx';
import Logo from '../avela/Logo.jsx';
import { primeiroNome } from '../../utils/formatar.js';

export default function Cabecalho() {
  const { logado, perfil, ehEquipe, ehAdmin, sair } = useAuth();
  const { pathname } = useLocation();
  const [params] = useSearchParams();
  const navegar = useNavigate();

  // A busca vale para a aba em que a pessoa está (Livros, Mangás ou HQs)
  const abaAtual = ['/mangas', '/hqs'].includes(pathname) ? pathname : '/';
  const buscaAtual = ['/', '/mangas', '/hqs'].includes(pathname) ? params.get('busca') || '' : '';
  function buscar(e) {
    e.preventDefault();
    const texto = new FormData(e.currentTarget).get('busca').trim();
    navegar({ pathname: abaAtual, search: texto ? `?busca=${encodeURIComponent(texto)}` : '' });
  }

  return (
    <header className="cabecalho">
      <div className="cabecalho__conteudo container">
        <Link to="/" className="cabecalho__marca" aria-label="Entrelinhas — página inicial">
          <Logo />
        </Link>

        <nav className="cabecalho__nav" aria-label="Principal">
          <NavLink to="/" end>
            Livros
          </NavLink>
          <NavLink to="/mangas">Mangás</NavLink>
          <NavLink to="/hqs">HQs</NavLink>
          <NavLink to="/colecoes">Coleções</NavLink>
          {logado && <NavLink to="/estante">Minha estante</NavLink>}

          {ehEquipe && <NavLink to="/painel">Painel</NavLink>}
          {ehAdmin && <NavLink to="/admin">Admin</NavLink>}
        </nav>

        <form className="cabecalho__busca" role="search" onSubmit={buscar}>
          <input
            key={`${abaAtual}${buscaAtual}`}
            name="busca"
            type="search"
            defaultValue={buscaAtual}
            placeholder="Buscar título ou autor"
            aria-label="Buscar título ou autor"
          />
        </form>

        <BotaoTema />

        {logado ? (
          <div className="cabecalho__usuario">
            <NavLink to="/perfil" className="cabecalho__perfil" aria-label="Meu perfil">
              <Avatar nome={perfil.nome} foto={perfil.foto} tamanho={30} />
              <span>{primeiroNome(perfil.nome)}</span>
            </NavLink>
            <button type="button" className="botao botao--fantasma botao--p" onClick={sair}>
              Sair
            </button>
          </div>
        ) : (
          <div className="cabecalho__usuario">
            <NavLink to="/entrar">Entrar</NavLink>
            <Link to="/cadastrar" className="botao botao--primario botao--p">
              Criar conta
            </Link>
          </div>
        )}
      </div>
    </header>
  );
}
