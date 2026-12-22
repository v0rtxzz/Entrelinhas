// Selo da classificação etária (RF19)
import { CLASSIFICACOES, rotuloDe } from '../../utils/constantes.js';

export function SeloClassificacao({ valor, grande = false }) {
  const rotulo = rotuloDe(CLASSIFICACOES, valor);
  return (
    <span
      className={`selo-idade selo-idade--${valor} ${grande ? 'selo-idade--g' : ''}`}
      title={`Classificação: ${rotulo}`}
      aria-label={`Classificação etária: ${rotulo}`}
    >
      {valor}
    </span>
  );
}
