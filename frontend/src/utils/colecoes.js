// Categorias das coleções, na ordem em que aparecem no site.
export const CATEGORIAS = [
  { id: 'ordem-hqs', nome: 'Em ordem cronológica', variante: 'classico', resumo: 'Por onde começar e o que ler depois, separado por época.' },
  { id: 'ordem-livros', nome: 'Em ordem cronológica', variante: 'classico', resumo: 'As grandes sagas na ordem em que a história acontece.' },
  { id: 'herois', nome: 'Marvel, DC e heróis', variante: 'classico', resumo: 'Cada universo no seu lugar, e cada herói na sua prateleira.' },
  { id: 'quadrinhos', nome: 'HQs', variante: 'classico', resumo: 'Turma da Mônica, tirinhas, quadrinhos brasileiros, europeus e autorais.' },
  { id: 'mangas', nome: 'Mangás', variante: 'classico', resumo: 'Por revista, por assunto e por autor.' },
  { id: 'sagas', nome: 'Sagas e séries', variante: 'classico', resumo: 'Os livros de cada série, na ordem de leitura.' },
  { id: 'generos', nome: 'Gêneros', variante: 'classico', resumo: 'Suspense, fantasia, romance e literatura de cada canto do mundo.' },
  { id: 'vestibular', nome: 'Vestibular e ENEM', variante: 'formatura', resumo: 'Listas obrigatórias e os clássicos que mais caem.' },
  { id: 'estudo', nome: 'Estudo pessoal', variante: 'leitor', resumo: 'Trilhas para aprender um assunto do começo ao fim.' },
  { id: 'escolas', nome: 'Escolas literárias', variante: 'classico', resumo: 'Do Quinhentismo ao Modernismo, em ordem.' },
  { id: 'autores', nome: 'Autores', variante: 'laco', resumo: 'Tudo o que temos de cada escritor.' },
  { id: 'conhecimento', nome: 'Não ficção', variante: 'classico', resumo: 'Ciência, história, filosofia, dinheiro e vidas reais.' },
  { id: 'temas', nome: 'Temas', variante: 'cachecol', resumo: 'Livros que conversam sobre o mesmo assunto.' },
  { id: 'momento', nome: 'Para o seu momento', variante: 'noturno', resumo: 'Pelo tempo que você tem e pelo que quer sentir.' },
  { id: 'pessoal', nome: 'Minhas coleções', variante: 'classico', resumo: 'As listas que você montou.' },
];

/** Em que aba do site cada categoria mora: HQs, Mangás ou Livros. */
export function tipoDaCategoria(id) {
  if (id === 'pessoal') return '';
  return { 'ordem-hqs': 'hq', herois: 'hq', quadrinhos: 'hq', mangas: 'manga' }[id] || 'livro';
}

/** Coleções em que o número de cada obra na fila importa. */
export const temOrdem = (categoria) => String(categoria).startsWith('ordem-');

/** Qual "figurino" do Avelã representa cada categoria. */
export const varianteDaCategoria = (id) => CATEGORIAS.find((c) => c.id === id)?.variante || 'classico';

/** "12 HQs", "1 mangá", "30 títulos": o nome certo para o que a coleção guarda. */
export function contarObras(total, categoria) {
  const [um, varios] = { 'ordem-hqs': ['HQ', 'HQs'], herois: ['HQ', 'HQs'], quadrinhos: ['HQ', 'HQs'], mangas: ['mangá', 'mangás'] }[categoria] || [
    'título',
    'títulos',
  ];
  return `${total} ${total === 1 ? um : varios}`;
}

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
