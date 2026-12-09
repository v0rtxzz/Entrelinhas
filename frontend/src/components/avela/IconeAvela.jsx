// Rostinho do Avelã usado como ícone (no lugar de emojis).
// Cada categoria tem um "figurino" do Avelã: formatura, leitor, cachecol...
import Avela from './Avela.jsx';
import { varianteDaCategoria } from '../../utils/colecoes.js';

export default function IconeAvela({ variante, categoria, expressao, tamanho = 26, className = '' }) {
  return (
    <Avela
      tamanho={tamanho}
      variante={variante || varianteDaCategoria(categoria)}
      expressao={expressao}
      somenteRosto
      decorativo
      className={`icone-avela ${className}`}
    />
  );
}

/** Avelã inteiro, sentado em cima de uma caixa de busca. */
export function AvelaSentado({ tamanho = 60, className = '' }) {
  return (
    <span className={`avela-sentado ${className}`} aria-hidden="true">
      <Avela tamanho={tamanho} variante="leitor" decorativo />
    </span>
  );
}
