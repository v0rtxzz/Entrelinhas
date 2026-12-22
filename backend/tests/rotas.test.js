// Testes das rotas principais da API, com o Supabase simulado.
import request from 'supertest';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import { consultas, entrarComo, limpar, responder } from './supabaseFalso.js';

// Troca o cliente real do Supabase pelo de mentira antes de carregar a API
vi.mock('../src/config/supabase.js', () => import('./supabaseFalso.js'));
const { default: app } = await import('../src/app.js');

const LIVRO = {
  id: 1,
  codigo_acervo: 'ENT-0001',
  titulo: 'Dom Casmurro',
  autor: 'Machado de Assis',
  genero: 'Romance',
  classificacao_etaria: '12',
  status_disponibilidade: 'disponivel',
  media_estrelas: 4.5,
  total_avaliacoes: 2,
};
const LEITORA = { id: '11111111-1111-1111-1111-111111111111', nome: 'Leitora Teste', cargo: 'aluno', ativo: true };

beforeEach(() => limpar());

describe('GET /api/saude', () => {
  it('responde que a API está no ar', async () => {
    const r = await request(app).get('/api/saude');
    expect(r.status).toBe(200);
    expect(r.body).toMatchObject({ status: 'ok', sistema: 'Entrelinhas' });
    expect(new Date(r.body.hora).toString()).not.toBe('Invalid Date');
  });
});

describe('GET /api/livros', () => {
  it('lista os livros com total e páginas', async () => {
    responder('livros', { data: [LIVRO], count: 13, error: null });
    const r = await request(app).get('/api/livros');
    expect(r.status).toBe(200);
    expect(r.body.livros).toEqual([LIVRO]);
    expect(r.body).toMatchObject({ total: 13, pagina: 1, porPagina: 12, totalPaginas: 2 });
  });

  it('repassa busca, filtros e página para o banco', async () => {
    responder('livros', { data: [], count: 0, error: null });
    const r = await request(app).get('/api/livros?busca=casmurro&genero=Romance&classificacao=L,12,xx&pagina=2');
    expect(r.status).toBe(200);
    expect(r.body).toMatchObject({ livros: [], total: 0, pagina: 2, totalPaginas: 1 });
    const [c] = consultas('livros');
    expect(c.usou('or')[0]).toContain('titulo.ilike.%casmurro%');
    expect(c.usou('eq')).toEqual(['genero', 'Romance']);
    expect(c.usou('in')).toEqual(['classificacao_etaria', ['L', '12']]); // "xx" é ignorado
    expect(c.usou('range')).toEqual([12, 23]);
  });

  it('separa livros, mangás e HQs pelo tipo', async () => {
    responder('livros', { data: [], count: 0, error: null });
    await request(app).get('/api/livros?tipo=manga');
    await request(app).get('/api/livros?tipo=livro');
    await request(app).get('/api/livros?tipo=constructor');
    const [manga, livro, invalido] = consultas('livros');
    expect(manga.usou('eq')).toEqual(['genero', 'Mangá']);
    expect(livro.usou('not')).toEqual(['genero', 'in', '("Mangá","HQ")']);
    expect(invalido.usou('eq')).toBeNull();
  });

  it('página depois da última devolve lista vazia', async () => {
    responder('livros', { data: null, count: null, error: { code: 'PGRST103', message: 'range' } });
    const r = await request(app).get('/api/livros?pagina=99');
    expect(r.status).toBe(200);
    expect(r.body.livros).toEqual([]);
  });

  it('opções de filtro juntam todos os blocos de 1000 livros', async () => {
    responder('livros', (c) => {
      const [inicio] = c.usou('range');
      const tamanho = inicio === 0 ? 1000 : 1;
      return { data: Array.from({ length: tamanho }, () => ({ autor: `Autor ${inicio}` })), error: null };
    });
    const r = await request(app).get('/api/livros/opcoes-filtro');
    expect(r.body.autores).toEqual(['Autor 0', 'Autor 1000']);
  });

  it('transforma erro do banco em 500 com mensagem amigável', async () => {
    responder('livros', { data: null, error: { message: 'falhou', code: 'XX000' } });
    vi.spyOn(console, 'error').mockImplementation(() => {});
    const r = await request(app).get('/api/livros');
    expect(r.status).toBe(500);
    expect(r.body.erro).toBeTruthy();
  });
});

describe('GET /api/livros/:id', () => {
  it('devolve o livro para visitante', async () => {
    responder('livros', { data: LIVRO, error: null });
    const r = await request(app).get('/api/livros/1');
    expect(r.status).toBe(200);
    expect(r.body).toEqual({ livro: LIVRO, minhaNota: null, volumesLidos: [], favorito: false, curti: false, li: false });
    expect(consultas('livros')[0].usou('eq')).toEqual(['id', 1]);
  });

  it('dá 404 quando o livro não existe (ou é particular de outra pessoa)', async () => {
    responder('livros', { data: null, error: null });
    const r = await request(app).get('/api/livros/999');
    expect(r.status).toBe(404);
    expect(r.body.erro).toMatch(/não encontrado/i);
  });

  it('dá 404 para id que não é número, sem consultar o banco', async () => {
    const r = await request(app).get('/api/livros/abc');
    expect(r.status).toBe(404);
    expect(consultas('livros')).toHaveLength(0);
  });
});

describe('GET /api/colecoes', () => {
  it('lista as coleções oficiais com total e capas', async () => {
    responder('colecoes', {
      data: [
        {
          id: 7,
          slug: 'fuvest-2027',
          titulo: 'FUVEST 2027',
          categoria: 'vestibular',
          dono_id: null,
          contagem: [{ count: 1200 }],
          capas: [
            { posicao: 0, livros: { id: 1, titulo: 'Dom Casmurro', autor: 'Machado de Assis' } },
            { posicao: 1, livros: null },
          ],
        },
      ],
      error: null,
    });
    const r = await request(app).get('/api/colecoes');
    expect(r.status).toBe(200);
    expect(r.body.colecoes).toHaveLength(1);
    expect(r.body.colecoes[0]).toMatchObject({ slug: 'fuvest-2027', total: 1200, lidos: 0, minha: false });
    expect(r.body.colecoes[0].capas).toEqual([{ id: 1, titulo: 'Dom Casmurro', autor: 'Machado de Assis' }]);
    expect(r.body.colecoes[0]).not.toHaveProperty('contagem');
    // visitante não tem leituras para contar: só a conta das obras 18+
    expect(consultas('colecao_livros')).toHaveLength(1);
    expect(consultas('colecao_livros')[0].usou('eq')).toEqual(['livros.classificacao_etaria', '18']);
    // visitante só vê as oficiais (sem dono)
    expect(consultas('colecoes')[0].usou('is')).toEqual(['dono_id', null]);
  });

  it('com login conta os lidos mesmo passando de 1000 linhas', async () => {
    entrarComo('token-bom', LEITORA);
    responder('colecoes', { data: [{ id: 7, slug: 'marvel', dono_id: null, contagem: [{ count: 1500 }], capas: [] }], error: null });
    responder('colecao_livros', (c) => {
      if (c.usou('eq')[0] === 'livros.classificacao_etaria') return { data: [], error: null };
      const [inicio] = c.usou('range');
      return { data: Array.from({ length: inicio ? 3 : 1000 }, (_, i) => ({ colecao_id: 7, livro_id: inicio + i })), error: null };
    });
    const r = await request(app).get('/api/colecoes').set('Authorization', 'Bearer token-bom');
    expect(r.status).toBe(200);
    expect(r.body.colecoes[0]).toMatchObject({ total: 1500, lidos: 1003 });
    expect(consultas('colecao_livros')[0].usou('eq')).toEqual(['livros.leituras.usuario_id', LEITORA.id]);
  });

  it('devolve lista vazia quando não há coleções', async () => {
    responder('colecoes', { data: [], error: null });
    const r = await request(app).get('/api/colecoes');
    expect(r.status).toBe(200);
    expect(r.body).toEqual({ colecoes: [] });
  });
});

describe('/api/meus-livros', () => {
  it('sem login dá 401', async () => {
    const r = await request(app).get('/api/meus-livros');
    expect(r.status).toBe(401);
    expect(r.body.erro).toBeTruthy();
    expect(consultas('livros')).toHaveLength(0);
  });

  it('criar sem login também dá 401', async () => {
    const r = await request(app).post('/api/meus-livros').send({ titulo: 'Qualquer' });
    expect(r.status).toBe(401);
  });

  it('com token inválido dá 401', async () => {
    const r = await request(app).get('/api/meus-livros').set('Authorization', 'Bearer token-falso');
    expect(r.status).toBe(401);
  });

  it('com login lista só os livros da própria pessoa', async () => {
    entrarComo('token-bom', LEITORA);
    responder('livros', { data: [{ ...LIVRO, id: 50, dono_id: LEITORA.id }], error: null });
    const r = await request(app).get('/api/meus-livros').set('Authorization', 'Bearer token-bom');
    expect(r.status).toBe(200);
    expect(r.body.livros).toHaveLength(1);
    expect(consultas('livros')[0].usou('eq')).toEqual(['dono_id', LEITORA.id]);
  });
});

describe('volumes da série', () => {
  const comLogin = (pedido) => pedido.set('Authorization', 'Bearer token-bom');
  const marcar = (corpo) => comLogin(request(app).put('/api/livros/1/volumes')).send(corpo);
  beforeEach(() => {
    entrarComo('token-bom', LEITORA);
    responder('livros', { data: { ...LIVRO, total_volumes: 34 }, error: null });
  });

  it('sem login dá 401', async () => {
    const r = await request(app).put('/api/livros/1/volumes').send({ de: 1, ate: 1, lido: true });
    expect(r.status).toBe(401);
    expect(consultas('volumes_lidos')).toHaveLength(0);
  });

  it('marca do primeiro ao escolhido, só para a própria pessoa', async () => {
    responder('volumes_lidos', (c) => ({ data: c.usou('upsert') ? null : [{ numero: 1 }, { numero: 2 }], error: null }));
    const r = await marcar({ de: 1, ate: 2, lido: true });
    expect(r.status).toBe(200);
    expect(r.body.volumesLidos).toEqual([1, 2]);
    expect(consultas('volumes_lidos')[0].usou('upsert')[0]).toEqual([
      { livro_id: 1, usuario_id: LEITORA.id, numero: 1 },
      { livro_id: 1, usuario_id: LEITORA.id, numero: 2 },
    ]);
  });

  it('desmarca só os volumes pedidos da própria pessoa', async () => {
    const r = await marcar({ de: 3, ate: 3, lido: false });
    expect(r.status).toBe(200);
    const [c] = consultas('volumes_lidos');
    expect(c.usou('delete')).not.toBeNull();
    expect(c.passos).toContainEqual(['eq', 'usuario_id', LEITORA.id]);
    expect(c.passos).toContainEqual(['eq', 'livro_id', 1]);
    expect(c.usou('gte')).toEqual(['numero', 3]);
    expect(c.usou('lte')).toEqual(['numero', 3]);
  });

  it.each([
    { de: 0, ate: 3, lido: true },
    { de: 1, ate: 35, lido: true },
    { de: 5, ate: 2, lido: true },
    { de: '1', ate: 2, lido: true },
    { de: 1, ate: 2 },
  ])('recusa pedido inválido %j', async (corpo) => {
    const r = await marcar(corpo);
    expect(r.status).toBe(400);
    expect(consultas('volumes_lidos')).toHaveLength(0);
  });

  it('obra única não tem volumes para marcar', async () => {
    responder('livros', { data: LIVRO, error: null });
    expect((await marcar({ de: 1, ate: 1, lido: true })).status).toBe(404);
  });

  it('a ficha traz os volumes lidos de quem entrou', async () => {
    responder('volumes_lidos', { data: [{ numero: 4 }], error: null });
    responder('avaliacoes', { data: null, error: null });
    responder('favoritos', { data: null, error: null });
    responder('curtidas_livro', { data: null, error: null });
    const r = await comLogin(request(app).get('/api/livros/1'));
    expect(r.body.volumesLidos).toEqual([4]);
    expect((await request(app).get('/api/livros/1')).body.volumesLidos).toEqual([]);
  });
});

describe('rota inexistente', () => {
  it('dá 404 em JSON', async () => {
    const r = await request(app).get('/api/nao-existe');
    expect(r.status).toBe(404);
    expect(r.body.erro).toMatch(/não existe/);
  });
});

describe('Foto e fundo do perfil', () => {
  const OUTRA = '22222222-2222-2222-2222-222222222222';
  const logada = (metodo, rota) => request(app)[metodo](rota).set('Authorization', 'Bearer t');
  beforeEach(() => entrarComo('t', LEITORA));

  it('salva a foto e o fundo e apaga as imagens antigas', async () => {
    const foto = `${LEITORA.id}/foto-abc1.jpg`;
    responder('perfis', { data: { ...LEITORA, foto, fundo: 'cidade' }, error: null });
    responder('storage:perfis', { data: [{ name: 'foto-abc1.jpg' }, { name: 'foto-velha.jpg' }], error: null });
    const r = await logada('patch', '/api/perfil').send({ foto, fundo: 'cidade', fundo_altura: 900 });
    expect(r.status).toBe(200);
    const gravou = consultas('perfis').find((c) => c.usou('update')).usou('update')[0];
    expect(gravou).toEqual({ foto, fundo: 'cidade', fundo_imagem: null, fundo_quadro: null, fundo_altura: 100 });
    expect(consultas('storage:perfis').find((c) => c.usou('remove')).usou('remove')).toEqual([[`${LEITORA.id}/foto-velha.jpg`]]);
  });

  it('guarda o quanto o fundo foi escurecido ou clareado, dentro do limite', async () => {
    for (const [enviado, gravado] of [[-40, -40], [35, 35], [-999, -80], [999, 80], ['abc', 0]]) {
      responder('perfis', { data: { ...LEITORA, fundo_luz: gravado }, error: null });
      const r = await logada('patch', '/api/perfil').send({ fundo_luz: enviado });
      expect(r.status).toBe(200);
      const gravou = consultas('perfis').filter((c) => c.usou('update')).at(-1).usou('update')[0];
      expect(gravou).toEqual({ fundo_luz: gravado });
    }
  });

  it('recusa imagem da pasta de outra pessoa, caminho estranho e fundo que não existe', async () => {
    for (const corpo of [
      { foto: `${OUTRA}/foto-abc.jpg` },
      { foto: `${LEITORA.id}/../${OUTRA}/foto-abc.jpg` },
      { foto: 'https://exemplo.com/foto-a.jpg' },
      { fundo: 'imagem' },
      { fundo: 'imagem', fundo_imagem: `${LEITORA.id}/fundo-a.svg` },
      { fundo: 'constructor' },
    ]) {
      const r = await logada('patch', '/api/perfil').send(corpo);
      expect(r.status, JSON.stringify(corpo)).toBe(400);
    }
  });

  it('denuncia uma foto; repetir não dá erro; a própria não pode', async () => {
    responder('rpc:perfis_publicos', { data: [{ id: OUTRA, nome: 'Outra', foto: `${OUTRA}/foto-a.jpg`, fundo: 'tinta' }], error: null });
    responder('denuncias_perfil', { data: null, error: { code: '23505', message: 'duplicate' } });
    expect((await logada('post', `/api/usuarios/${OUTRA}/denuncias`).send({ alvo: 'foto' })).status).toBe(201);
    expect((await logada('post', `/api/usuarios/${OUTRA}/denuncias`).send({ alvo: 'fundo' })).status).toBe(404);
    expect((await logada('post', `/api/usuarios/${LEITORA.id}/denuncias`).send({ alvo: 'foto' })).status).toBe(400);
    expect((await request(app).post(`/api/usuarios/${OUTRA}/denuncias`).send({ alvo: 'foto' })).status).toBe(401);
  });

  it('só a equipe vê as denúncias e remove a imagem', async () => {
    expect((await logada('get', '/api/denuncias')).status).toBe(403);
    expect((await logada('delete', `/api/usuarios/${OUTRA}/imagens/foto`)).status).toBe(403);

    entrarComo('equipe', { ...LEITORA, cargo: 'bibliotecaria' });
    limparPerfil();
    responder('denuncias_perfil', {
      data: [
        { denunciado_id: OUTRA, alvo: 'foto', motivo: 'Ofensiva', created_at: '2026-12-22' },
        { denunciado_id: OUTRA, alvo: 'foto', motivo: '', created_at: '2026-12-23' },
      ],
      error: null,
    });
    responder('rpc:perfis_publicos', { data: [{ id: OUTRA, nome: 'Outra' }], error: null });
    const lista = await request(app).get('/api/denuncias').set('Authorization', 'Bearer equipe');
    expect(lista.body.denuncias).toMatchObject([{ usuario_id: OUTRA, alvo: 'foto', total: 2, motivos: ['Ofensiva'], perfil: { nome: 'Outra' } }]);

    responder('rpc:remover_imagem_perfil', { data: [`${OUTRA}/foto-a.jpg`], error: null });
    const r = await request(app).delete(`/api/usuarios/${OUTRA}/imagens/foto`).set('Authorization', 'Bearer equipe');
    expect(r.status).toBe(200);
    expect(consultas('storage:perfis')[0].usou('remove')).toEqual([[`${OUTRA}/foto-a.jpg`]]);
  });
});

// O perfil de quem entrou fica guardado: outro login precisa ler o seu
function limparPerfil() {
  responder('perfis', { data: { ...LEITORA, cargo: 'bibliotecaria' }, error: null });
}

describe('leitura por volume', () => {
  const comLogin = (pedido) => pedido.set('Authorization', 'Bearer token-bom');
  beforeEach(() => {
    entrarComo('token-bom', LEITORA);
    responder('livros', { data: { ...LIVRO, arquivo_texto: null }, error: null });
    responder('grifos', { data: [], error: null });
    responder('progresso_leitura', { data: { volume: 3, capitulo: 0, bloco: 0, percentual: 40 }, error: null });
  });

  it('guarda o ponto da leitura no volume pedido', async () => {
    const r = await comLogin(request(app).put('/api/livros/1/progresso')).send({ capitulo: 0, bloco: 0, percentual: 40, volume: 3 });
    expect(r.status).toBe(200);
    const [linha, opcoes] = consultas('progresso_leitura')[0].usou('upsert');
    expect(linha).toMatchObject({ livro_id: 1, usuario_id: LEITORA.id, volume: 3 });
    expect(opcoes).toEqual({ onConflict: 'usuario_id,livro_id,volume' });
  });

  it('sem volume, vale como obra única', async () => {
    await comLogin(request(app).put('/api/livros/1/progresso')).send({ capitulo: 0, bloco: 0, percentual: 40 });
    expect(consultas('progresso_leitura')[0].usou('upsert')[0].volume).toBe(0);
  });

  it('recusa volume que não existe', async () => {
    const r = await comLogin(request(app).get('/api/livros/1/leitura?volume=abc'));
    expect(r.status).toBe(400);
    expect(consultas('progresso_leitura')).toHaveLength(0);
  });
});

describe('obras 18+ (controle de idade)', () => {
  const ADULTA = { ...LIVRO, id: 2, titulo: 'Berserk', classificacao_etaria: '18', capa_url: 'capa', sinopse: 'texto' };

  it('somem das listas até a pessoa liberar', async () => {
    responder('livros', { data: [], count: 0, error: null });
    for (const rota of ['/api/livros', '/api/livros/opcoes-filtro', '/api/livros/destaques']) {
      await request(app).get(rota);
      await request(app).get(`${rota}?adulto=1`);
    }
    consultas('livros').forEach((c, i) =>
      expect(c.usou('neq')).toEqual(i % 2 ? null : ['classificacao_etaria', '18']),
    );
    expect(consultas('livros')).toHaveLength(6);
  });

  it('a ficha sem liberação não entrega capa nem sinopse', async () => {
    responder('livros', { data: ADULTA, error: null });
    const r = await request(app).get('/api/livros/2');
    expect(r.body).toEqual({
      restrito: true,
      livro: { id: 2, titulo: 'Berserk', genero: 'Romance', classificacao_etaria: '18' },
    });
    const liberada = await request(app).get('/api/livros/2?adulto=1');
    expect(liberada.body.restrito).toBeUndefined();
    expect(liberada.body.livro.sinopse).toBe('texto');
  });

  it('coleção só com obras 18+ não aparece até liberar', async () => {
    responder('colecoes', { data: [{ id: 7, slug: 'x', contagem: [{ count: 1 }], capas: [{ livros: ADULTA }] }], error: null });
    responder('colecao_livros', { data: [{ colecao_id: 7, livro_id: 2 }], error: null });
    expect((await request(app).get('/api/colecoes')).body.colecoes).toEqual([]);
    expect((await request(app).get('/api/colecoes?adulto=1')).body.colecoes).toHaveLength(1);
  });

  it('saem da coleção, das capas e do total', async () => {
    responder('colecoes', (c) =>
      c.usou('maybeSingle')
        ? { data: { id: 7, slug: 'x', titulo: 'X', dono_id: null }, error: null }
        : {
            data: [{ id: 7, slug: 'x', contagem: [{ count: 2 }], capas: [{ livros: ADULTA }, { livros: LIVRO }] }],
            error: null,
          },
    );
    responder('colecao_livros', (c) => ({
      data: c.usou('eq')[0] === 'livros.classificacao_etaria'
        ? [{ colecao_id: 7, livro_id: 2 }]
        : [{ livro_id: 1, livros: LIVRO }, { livro_id: 2, livros: ADULTA }],
      error: null,
    }));
    const lista = await request(app).get('/api/colecoes');
    expect(lista.body.colecoes[0].total).toBe(1);
    expect(lista.body.colecoes[0].capas.map((l) => l.id)).toEqual([1]);
    const uma = await request(app).get('/api/colecoes/x');
    expect(uma.body.livros.map((l) => l.id)).toEqual([1]);
    const liberada = await request(app).get('/api/colecoes/x?adulto=1');
    expect(liberada.body.livros.map((l) => l.id)).toEqual([1, 2]);
  });
});
