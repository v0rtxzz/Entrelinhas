// =====================================================================
// MEUS LIVROS — RF44
// A pessoa cadastra um livro que não está no acervo para ler o PDF/EPUB
// que ela tem. O livro fica com dono_id = ela: a RLS esconde de todo o
// resto (não aparece no acervo, na busca nem para a equipe pelo site).
// O arquivo vai para o bucket privado "pessoais" (o front envia).
// =====================================================================
import crypto from 'node:crypto';
import { dadosInvalidos, naoEncontrado, verificar } from '../utils/ErroApi.js';
import { inteiroOuNulo, limparTexto } from '../utils/sanitizar.js';
import { CLASSIFICACOES } from '../utils/constantes.js';
import { COLUNAS_CARD } from './livrosController.js';

const ANO_MAXIMO = new Date().getFullYear() + 1;
const CAPA = /^https:\/\/[^\s"'<>]{4,600}$/i;

function validar(corpo = {}, { parcial = false } = {}) {
  const erros = {};
  const dados = {};
  const texto = (campo, { obrigatorio = false, maximo, multilinha = false, rotulo }) => {
    if (parcial && corpo[campo] === undefined) return;
    const valor = limparTexto(corpo[campo], { maximo, multilinha });
    if (obrigatorio && !valor) erros[campo] = `${rotulo} é obrigatório.`;
    dados[campo] = valor || null;
  };
  texto('titulo', { obrigatorio: true, maximo: 200, rotulo: 'Título' });
  texto('autor', { maximo: 150, rotulo: 'Autor' }); // opcional: só o título é obrigatório
  texto('genero', { maximo: 60, rotulo: 'Gênero' });
  texto('sinopse', { maximo: 5000, multilinha: true, rotulo: 'Sinopse' });

  if (!parcial || corpo.ano_publicacao !== undefined) {
    const bruto = corpo.ano_publicacao;
    if (bruto === '' || bruto === null || bruto === undefined) dados.ano_publicacao = null;
    else {
      const ano = Number(bruto);
      if (!Number.isInteger(ano) || ano < 1000 || ano > ANO_MAXIMO) erros.ano_publicacao = `Ano entre 1000 e ${ANO_MAXIMO}.`;
      else dados.ano_publicacao = ano;
    }
  }
  if (!parcial || corpo.capa_url !== undefined) {
    const capa = limparTexto(corpo.capa_url, { maximo: 600 });
    if (capa && !CAPA.test(capa)) erros.capa_url = 'A capa precisa ser um link https.';
    dados.capa_url = capa || null;
  }
  if (Object.keys(erros).length) throw dadosInvalidos(erros);
  if (!parcial || dados.genero !== undefined) dados.genero = dados.genero || 'Meus livros';
  return dados;
}

// GET /api/meus-livros
export async function listar(req, res) {
  const livros = verificar(
    await req.db
      .from('livros')
      .select(`${COLUNAS_CARD}, sinopse, dono_id`)
      .eq('dono_id', req.usuario.id)
      .order('created_at', { ascending: false })
      .limit(500),
  );
  res.json({ livros });
}

// POST /api/meus-livros  { titulo, autor?, genero?, ano_publicacao?, sinopse?, capa_url? }
export async function criar(req, res) {
  const dados = validar(req.body);
  const livro = verificar(
    await req.db
      .from('livros')
      .insert({
        ...dados,
        codigo_acervo: `MEU-${crypto.randomBytes(5).toString('hex')}`,
        descricao: 'Livro da minha estante · só eu vejo.',
        classificacao_etaria: CLASSIFICACOES[0],
        status_disponibilidade: 'disponivel',
        dono_id: req.usuario.id,
      })
      .select(`${COLUNAS_CARD}, sinopse, dono_id`)
      .single(),
  );
  res.status(201).json({ livro, mensagem: 'Livro adicionado à sua estante!' });
}

// PUT /api/meus-livros/:id
export async function atualizar(req, res) {
  const id = inteiroOuNulo(req.params.id);
  if (!id) throw naoEncontrado('Livro não encontrado.');
  const dados = validar(req.body, { parcial: true });
  const livro = verificar(
    await req.db
      .from('livros')
      .update(dados)
      .eq('id', id)
      .eq('dono_id', req.usuario.id)
      .select(`${COLUNAS_CARD}, sinopse, dono_id`)
      .maybeSingle(),
  );
  if (!livro) throw naoEncontrado('Livro não encontrado.');
  res.json({ livro, mensagem: 'Livro atualizado.' });
}

// DELETE /api/meus-livros/:id  (o front apaga também o arquivo do bucket)
export async function excluir(req, res) {
  const id = inteiroOuNulo(req.params.id);
  if (!id) throw naoEncontrado('Livro não encontrado.');
  const apagados = verificar(
    await req.db.from('livros').delete().eq('id', id).eq('dono_id', req.usuario.id).select('id'),
  );
  if (!apagados.length) throw naoEncontrado('Livro não encontrado.');
  res.json({ mensagem: 'Livro removido da sua estante.' });
}
