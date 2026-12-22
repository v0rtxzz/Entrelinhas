// =====================================================================
// OBRAS 18+ — escondidas por padrão
// ---------------------------------------------------------------------
// Sem ?adulto=1 a API não devolve obra 18+ em lugar nenhum público:
// listas, coleções, destaques, perfis e ficha. O site só manda esse
// parâmetro depois que a pessoa libera no "Controle de idade".
// =====================================================================
export const FAIXA_ADULTA = '18';

export const querAdulto = (req) => req.query.adulto === '1';

/** Livro que o visitante pode ver agora? (o que é da própria pessoa não passa por aqui) */
export const podeMostrar = (livro, adulto) => adulto || livro?.classificacao_etaria !== FAIXA_ADULTA;

/** Tira as obras 18+ de uma consulta à tabela livros. */
export const semAdultas = (consulta, adulto) => (adulto ? consulta : consulta.neq('classificacao_etaria', FAIXA_ADULTA));
