// Categorias das coleções, na ordem em que aparecem no site.
export const CATEGORIAS = [
  { id: 'vestibular', nome: 'Vestibular e ENEM', variante: 'formatura', resumo: 'Listas obrigatórias e os clássicos que mais caem.' },
  { id: 'estudo', nome: 'Estudo pessoal', variante: 'leitor', resumo: 'Trilhas para aprender um assunto do começo ao fim.' },
  { id: 'escolas', nome: 'Escolas literárias', variante: 'classico', resumo: 'Do Quinhentismo ao Modernismo, em ordem.' },
  { id: 'autores', nome: 'Autores', variante: 'laco', resumo: 'A obra de quem fez a literatura em língua portuguesa.' },
  { id: 'temas', nome: 'Temas', variante: 'cachecol', resumo: 'Livros que conversam sobre o mesmo assunto.' },
  { id: 'momento', nome: 'Para o seu momento', variante: 'noturno', resumo: 'Pelo tempo que você tem e pelo que quer sentir.' },
  { id: 'pessoal', nome: 'Minhas coleções', variante: 'classico', resumo: 'As listas que você montou.' },
];

/** Qual "figurino" do Avelã representa cada categoria. */
export const varianteDaCategoria = (id) => CATEGORIAS.find((c) => c.id === id)?.variante || 'classico';

export const nomeCategoria = (id) => CATEGORIAS.find((c) => c.id === id)?.nome || id;

export function agruparPorCategoria(colecoes) {
  return CATEGORIAS.map((cat) => ({ ...cat, colecoes: colecoes.filter((c) => c.categoria === cat.id) })).filter(
    (g) => g.colecoes.length,
  );
}

/** Agrupa os livros de uma coleção pelas seções (mantendo a ordem). */
export function agruparPorSecao(livros) {
  const grupos = [];
  for (const livro of livros) {
    const nome = livro.secao || '';
    let grupo = grupos[grupos.length - 1];
    if (!grupo || grupo.nome !== nome) {
      grupo = grupos.find((g) => g.nome === nome);
      if (!grupo) {
        grupo = { nome, livros: [] };
        grupos.push(grupo);
      }
    }
    grupo.livros.push(livro);
  }
  return grupos;
}
