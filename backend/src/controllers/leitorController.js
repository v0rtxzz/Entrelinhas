// =====================================================================
// LEITOR DENTRO DO SITE — RF38, RF39, RF40
// * O texto completo fica no Storage (bucket "textos"); a API só diz
//   qual é o arquivo e devolve o progresso e os grifos da pessoa.
// * Progresso e grifos são privados (RLS: só a própria pessoa).
// =====================================================================
import { dadosInvalidos, naoEncontrado, verificar } from '../utils/ErroApi.js';
import { inteiroOuNulo, limparTexto } from '../utils/sanitizar.js';

const CORES = ['amarelo', 'verde', 'rosa', 'azul'];
const UUID = /^[0-9a-f-]{36}$/i;
const COLUNAS_GRIFO =
  'id, capitulo, bloco_inicio, offset_inicio, bloco_fim, offset_fim, texto, cor, nota, created_at, updated_at';

function inteiroNaoNegativo(valor) {
  const n = Number(valor);
  return Number.isInteger(n) && n >= 0 && n < 1_000_000 ? n : null;
}

/** Volume da série (0 = obra única). Vem do ?volume= ou do corpo. */
function lerVolume(valor) {
  if (valor === undefined || valor === null || valor === '') return 0;
  const n = Number(valor);
  if (!Number.isInteger(n) || n < 0 || n > 999) throw dadosInvalidos({ volume: 'Volume inválido.' });
  return n;
}

// ---------------------------------------------------------------------
// GET /api/livros/:id/leitura?volume=
// { livro: { id, titulo, autor, arquivo_texto, capa_url, link_leitura }, pessoal,
//   progresso: { capitulo, bloco, percentual } | null, grifos: [...] }
// ---------------------------------------------------------------------
export async function abrir(req, res) {
  const livroId = inteiroOuNulo(req.params.id);
  if (!livroId) throw naoEncontrado('Livro não encontrado.');

  const volume = lerVolume(req.query.volume);

  const livro = verificar(
    await req.db
      .from('livros')
      .select('id, titulo, autor, genero, capa_url, link_leitura, arquivo_texto, dono_id')
      .eq('id', livroId)
      .maybeSingle(),
  );
  if (!livro) throw naoEncontrado('Livro não encontrado.');
  // Sem texto no acervo: só dá para ler o arquivo que a própria pessoa
  // enviou (fica no bucket privado "pessoais" e é baixado pelo navegador).
  const pessoal = !livro.arquivo_texto;
  if (pessoal && !req.usuario) {
    throw naoEncontrado('Entre na sua conta para ler o seu arquivo deste livro.');
  }

  let progresso = null;
  let grifos = [];
  if (req.usuario) {
    const [p, g] = await Promise.all([
      req.db
        .from('progresso_leitura')
        .select('capitulo, bloco, percentual, updated_at')
        .eq('livro_id', livroId)
        .eq('volume', volume)
        .eq('usuario_id', req.usuario.id)
        .maybeSingle(),
      req.db
        .from('grifos')
        .select(COLUNAS_GRIFO)
        .eq('livro_id', livroId)
        .eq('volume', volume)
        .eq('usuario_id', req.usuario.id)
        .order('capitulo')
        .order('bloco_inicio')
        .order('offset_inicio')
        .limit(5000),
    ]);
    progresso = verificar(p);
    grifos = verificar(g);
  }

  res.json({ livro, progresso, grifos, pessoal });
}

// ---------------------------------------------------------------------
// PUT /api/livros/:id/progresso   { capitulo, bloco, percentual, volume? }
// ---------------------------------------------------------------------
export async function salvarProgresso(req, res) {
  const livroId = inteiroOuNulo(req.params.id);
  if (!livroId) throw naoEncontrado('Livro não encontrado.');

  const volume = lerVolume(req.body?.volume);
  const capitulo = inteiroNaoNegativo(req.body?.capitulo);
  const bloco = inteiroNaoNegativo(req.body?.bloco);
  const percentual = Number(req.body?.percentual);
  if (capitulo === null || bloco === null || !Number.isFinite(percentual) || percentual < 0 || percentual > 100) {
    throw dadosInvalidos({ progresso: 'Posição de leitura inválida.' });
  }

  const progresso = verificar(
    await req.db
      .from('progresso_leitura')
      .upsert(
        {
          usuario_id: req.usuario.id,
          livro_id: livroId,
          volume,
          capitulo,
          bloco,
          percentual: Math.round(percentual * 100) / 100,
          updated_at: new Date().toISOString(),
        },
        { onConflict: 'usuario_id,livro_id,volume' },
      )
      .select('capitulo, bloco, percentual, updated_at')
      .single(),
  );
  res.json({ progresso });
}

// ---------------------------------------------------------------------
// GET /api/leituras/em-andamento — "Continuar lendo"
// ---------------------------------------------------------------------
export async function emAndamento(req, res) {
  const lista = verificar(
    await req.db
      .from('progresso_leitura')
      .select('volume, capitulo, bloco, percentual, updated_at, livros ( id, titulo, autor, capa_url, genero )')
      .eq('usuario_id', req.usuario.id)
      .lt('percentual', 99.5)
      .order('updated_at', { ascending: false })
      .limit(12),
  );
  res.json({ livros: lista.filter((p) => p.livros) });
}

// ---------------------------------------------------------------------
// GRIFOS
// POST /api/livros/:id/grifos
//   { capitulo, bloco_inicio, offset_inicio, bloco_fim, offset_fim,
//     texto, cor?, nota?, volume? }
// ---------------------------------------------------------------------
function validarGrifo(corpo = {}, { parcial = false } = {}) {
  const erros = {};
  const dados = {};

  if (!parcial) {
    for (const campo of ['capitulo', 'bloco_inicio', 'offset_inicio', 'bloco_fim', 'offset_fim']) {
      const v = inteiroNaoNegativo(corpo[campo]);
      if (v === null) erros[campo] = 'Posição inválida.';
      dados[campo] = v;
    }
    const fimDepois =
      dados.bloco_fim > dados.bloco_inicio ||
      (dados.bloco_fim === dados.bloco_inicio && dados.offset_fim > dados.offset_inicio);
    if (!Object.keys(erros).length && !fimDepois) erros.trecho = 'Selecione um trecho do texto.';

    const texto = limparTexto(corpo.texto, { maximo: 3000, multilinha: true });
    if (!texto) erros.texto = 'Selecione um trecho do texto.';
    dados.texto = texto;
  }

  if (corpo.cor !== undefined || !parcial) {
    const cor = corpo.cor ?? 'amarelo';
    if (!CORES.includes(cor)) erros.cor = 'Cor inválida.';
    dados.cor = cor;
  }
  if (corpo.nota !== undefined) {
    dados.nota = limparTexto(corpo.nota, { maximo: 1000, multilinha: true }) || null;
  }

  if (Object.keys(erros).length) throw dadosInvalidos(erros);
  if (parcial && !Object.keys(dados).length) throw dadosInvalidos({ geral: 'Nada para atualizar.' });
  return dados;
}

export async function criarGrifo(req, res) {
  const livroId = inteiroOuNulo(req.params.id);
  if (!livroId) throw naoEncontrado('Livro não encontrado.');
  const dados = validarGrifo(req.body);
  const volume = lerVolume(req.body?.volume);

  const grifo = verificar(
    await req.db
      .from('grifos')
      .insert({ ...dados, livro_id: livroId, volume, usuario_id: req.usuario.id })
      .select(COLUNAS_GRIFO)
      .single(),
  );
  res.status(201).json({ grifo, mensagem: dados.nota ? 'Nota salva ✎' : 'Trecho grifado ✓' });
}

// PUT /api/grifos/:id   { cor?, nota? }
export async function editarGrifo(req, res) {
  if (!UUID.test(req.params.id)) throw naoEncontrado('Grifo não encontrado.');
  const dados = validarGrifo(req.body, { parcial: true });

  const grifo = verificar(
    await req.db
      .from('grifos')
      .update(dados)
      .eq('id', req.params.id)
      .eq('usuario_id', req.usuario.id)
      .select(COLUNAS_GRIFO)
      .maybeSingle(),
  );
  if (!grifo) throw naoEncontrado('Grifo não encontrado.');
  res.json({ grifo, mensagem: 'Grifo atualizado.' });
}

// DELETE /api/grifos/:id
export async function excluirGrifo(req, res) {
  if (!UUID.test(req.params.id)) throw naoEncontrado('Grifo não encontrado.');
  const apagados = verificar(
    await req.db.from('grifos').delete().eq('id', req.params.id).eq('usuario_id', req.usuario.id).select('id'),
  );
  if (!apagados.length) throw naoEncontrado('Grifo não encontrado.');
  res.json({ mensagem: 'Grifo removido.' });
}
