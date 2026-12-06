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
    expect(r.body).toEqual({ livro: LIVRO, minhaNota: null, favorito: false, curti: false, li: false });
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
      data: [{ id: 7, slug: 'fuvest-2027', titulo: 'FUVEST 2027', categoria: 'vestibular', dono_id: null }],
      error: null,
    });
    responder('colecao_livros', {
      data: [
        { colecao_id: 7, livro_id: 1, posicao: 1, livros: { id: 1, titulo: 'Dom Casmurro', autor: 'Machado de Assis' } },
        { colecao_id: 7, livro_id: 2, posicao: 2, livros: { id: 2, titulo: 'Nebulosas', autor: 'Narcisa Amália' } },
      ],
      error: null,
    });
    const r = await request(app).get('/api/colecoes');
    expect(r.status).toBe(200);
    expect(r.body.colecoes).toHaveLength(1);
    expect(r.body.colecoes[0]).toMatchObject({ slug: 'fuvest-2027', total: 2, lidos: 0 });
    // visitante só vê as oficiais (sem dono)
    expect(consultas('colecoes')[0].usou('is')).toEqual(['dono_id', null]);
  });

  it('devolve lista vazia quando não há coleções', async () => {
    responder('colecoes', { data: [], error: null });
    const r = await request(app).get('/api/colecoes');
    expect(r.status).toBe(200);
    expect(r.body).toEqual({ colecoes: [] });
    expect(consultas('colecao_livros')).toHaveLength(0);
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

describe('rota inexistente', () => {
  it('dá 404 em JSON', async () => {
    const r = await request(app).get('/api/nao-existe');
    expect(r.status).toBe(404);
    expect(r.body.erro).toMatch(/não existe/);
  });
});
