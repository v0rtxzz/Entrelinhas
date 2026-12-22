// =====================================================================
// MAPA DE ROTAS DA API  (todas começam com /api)
// ---------------------------------------------------------------------
// Legenda:  🌐 público   🔑 precisa de login
//           📚 equipe (bibliotecária/admin)   🛡️ só admin
// Documentação completa: docs/API.md
// =====================================================================
import { Router } from 'express';
import {
  autenticar,
  autenticarOpcional,
  somenteAdmin,
  somenteEquipe,
} from '../middlewares/autenticacao.js';

import * as livros from '../controllers/livrosController.js';
import * as avaliacoes from '../controllers/avaliacoesController.js';
import * as resenhas from '../controllers/resenhasController.js';
import * as favoritos from '../controllers/favoritosController.js';
import * as perfil from '../controllers/perfilController.js';
import * as admin from '../controllers/adminController.js';
import * as leituras from '../controllers/leiturasController.js';
import * as usuarios from '../controllers/usuariosController.js';
import * as leitor from '../controllers/leitorController.js';
import * as colecoes from '../controllers/colecoesController.js';
import * as volumes from '../controllers/volumesController.js';
import * as denuncias from '../controllers/denunciasController.js';
import * as meusLivros from '../controllers/meusLivrosController.js';

const rotas = Router();

// ---------- Saúde da API ----------
rotas.get('/saude', (_req, res) => res.json({ status: 'ok', sistema: 'Entrelinhas', hora: new Date().toISOString() }));

// ---------- Livros / Vitrine ----------
rotas.get('/livros', livros.listar); //                              🌐 RF12, RF14–RF21
rotas.get('/livros/opcoes-filtro', livros.opcoesFiltro); //          🌐
rotas.get('/livros/destaques', livros.destaques); //                 🌐 RF30
rotas.get('/livros/:id', autenticarOpcional, livros.buscarPorId); // 🌐 RF13
rotas.post('/livros', autenticar, somenteEquipe, livros.criar); //   📚 RF07
rotas.put('/livros/:id', autenticar, somenteEquipe, livros.atualizar); //         📚 RF10
rotas.patch('/livros/:id/status', autenticar, somenteEquipe, livros.alterarStatus); // 📚 RF08
rotas.delete('/livros/:id', autenticar, somenteEquipe, livros.excluir); //        📚 RF11

// ---------- Avaliações (estrelas com meia estrela + coração) ----------
rotas.get('/livros/:id/estatisticas', avaliacoes.estatisticas); //               🌐 RF36
rotas.put('/livros/:id/avaliacao', autenticar, avaliacoes.avaliar); //            🔑 RF23, RF31, RF33
rotas.delete('/livros/:id/avaliacao', autenticar, avaliacoes.removerAvaliacao); // 🔑

// ---------- Resenhas ----------
rotas.get('/livros/:id/resenhas', autenticarOpcional, resenhas.listarDoLivro); // 🌐 RF27
rotas.post('/livros/:id/resenhas', autenticar, resenhas.criar); //            🔑 RF25
rotas.get('/resenhas', autenticar, somenteEquipe, resenhas.listarParaModeracao); // 📚 RF28
rotas.put('/resenhas/:id', autenticar, resenhas.editar); //                   🔑 RF26
rotas.delete('/resenhas/:id', autenticar, resenhas.excluir); //               🔑 RF26 / 📚 RF28
rotas.post('/resenhas/:id/curtida', autenticar, resenhas.curtir); //          🔑 RF34
rotas.delete('/resenhas/:id/curtida', autenticar, resenhas.descurtir); //     🔑 RF34

// ---------- Diário de leitura ----------
rotas.post('/livros/:id/leituras', autenticar, leituras.registrar); //        🔑 RF32
rotas.delete('/livros/:id/leituras', autenticar, leituras.desmarcar); //      🔑 RF32 (desmarcar "Li")
rotas.get('/leituras/minhas', autenticar, leituras.minhas); //                🔑 RF32
rotas.put('/leituras/:id', autenticar, leituras.editar); //                   🔑 RF32
rotas.delete('/leituras/:id', autenticar, leituras.excluir); //               🔑 RF32

// ---------- Volumes das séries (mangás e HQs) ----------
rotas.put('/livros/:id/volumes', autenticar, volumes.marcar); // login: { de, ate, lido }

// ---------- Leitor dentro do site ----------
rotas.get('/livros/:id/leitura', autenticarOpcional, leitor.abrir); //        🌐 RF38 (+ progresso/grifos se logado)
rotas.put('/livros/:id/progresso', autenticar, leitor.salvarProgresso); //    🔑 RF39
rotas.get('/leituras/em-andamento', autenticar, leitor.emAndamento); //       🔑 RF39 "Continuar lendo"
rotas.post('/livros/:id/grifos', autenticar, leitor.criarGrifo); //           🔑 RF40
rotas.put('/grifos/:id', autenticar, leitor.editarGrifo); //                  🔑 RF40
rotas.delete('/grifos/:id', autenticar, leitor.excluirGrifo); //              🔑 RF40

// ---------- Coleções (ENEM, FUVEST, escolas, trilhas... e as minhas) ----------
rotas.get('/colecoes', autenticarOpcional, colecoes.listar); //               🌐 RF42
rotas.get('/colecoes/:slug', autenticarOpcional, colecoes.buscar); //         🌐 RF42 (+ progresso se logado)
rotas.get('/livros/:id/colecoes', autenticarOpcional, colecoes.doLivro); //   🌐 RF42
rotas.post('/colecoes', autenticar, colecoes.criar); //                       🔑 RF43
rotas.put('/colecoes/:id', autenticar, colecoes.atualizar); //                🔑 RF43
rotas.delete('/colecoes/:id', autenticar, colecoes.excluir); //               🔑 RF43
rotas.post('/colecoes/:id/livros', autenticar, colecoes.adicionarLivro); //   🔑 RF43
rotas.delete('/colecoes/:id/livros/:livroId', autenticar, colecoes.removerLivro); // 🔑 RF43

// ---------- Meus livros (só o dono vê) ----------
rotas.get('/meus-livros', autenticar, meusLivros.listar); //             🔑 RF44
rotas.post('/meus-livros', autenticar, meusLivros.criar); //             🔑 RF44
rotas.put('/meus-livros/:id', autenticar, meusLivros.atualizar); //      🔑 RF44
rotas.delete('/meus-livros/:id', autenticar, meusLivros.excluir); //     🔑 RF44

// ---------- Perfil público de leitor ----------
rotas.get('/usuarios/:id/perfil-publico', autenticarOpcional, usuarios.perfilPublico); // 🌐 RF37
rotas.get('/usuarios/:id/leituras', leituras.doUsuario); //                   🌐 RF37

// ---------- Denúncias de foto e fundo de perfil ----------
rotas.post('/usuarios/:id/denuncias', autenticar, denuncias.denunciar); //    login RF48
rotas.get('/denuncias', autenticar, somenteEquipe, denuncias.listar); //      equipe RF48
rotas.delete('/usuarios/:id/imagens/:alvo', autenticar, somenteEquipe, denuncias.removerImagem); // equipe RF48
rotas.delete('/usuarios/:id/denuncias/:alvo', autenticar, somenteEquipe, denuncias.encerrar); //    equipe RF48

// ---------- Favoritos ("Quero Ler") ----------
rotas.get('/favoritos', autenticar, favoritos.listar); //                 🔑 RF29
rotas.post('/favoritos/:livroId', autenticar, favoritos.adicionar); //    🔑
rotas.delete('/favoritos/:livroId', autenticar, favoritos.remover); //    🔑

// ---------- Perfil do usuário logado ----------
rotas.get('/perfil', autenticar, perfil.meuPerfil); //    🔑 RF04
rotas.patch('/perfil', autenticar, perfil.atualizar); //  🔑 RF04
rotas.put('/perfil/favoritos', autenticar, perfil.salvarTop4); //  🔑 RF35 (top 4)
rotas.get('/perfil/marcas', autenticar, perfil.marcas); //         🔑 selinhos dos cards

// ---------- Painel Admin ----------
rotas.get('/admin/usuarios', autenticar, somenteAdmin, admin.listarUsuarios); //        🛡️ RF06
rotas.patch('/admin/usuarios/:id', autenticar, somenteAdmin, admin.alterarUsuario); //  🛡️ RF06

export default rotas;
