// Aparece no lugar da ficha quando a obra é 18+ e a pessoa ainda não liberou.
import { Link } from 'react-router-dom';
import { SeloClassificacao } from '../livros/Selos.jsx';
import FormLiberar from './FormLiberar.jsx';

export default function AvisoIdade({ titulo }) {
  return (
    <section className="idade" aria-labelledby="idade-titulo">
      <SeloClassificacao valor="18" grande />
      <h1 id="idade-titulo">{titulo} é para maiores de 18 anos</h1>
      <p>
        A obra tem violência, sexo ou outros temas fortes. Ao confirmar, as obras 18+ passam a aparecer no catálogo deste aparelho.
        Você pode esconder de novo no <Link to="/controle-de-idade">Controle de idade</Link>.
      </p>
      <FormLiberar>
        <Link to="/" className="botao botao--fantasma">
          Voltar ao acervo
        </Link>
      </FormLiberar>
    </section>
  );
}
