// =====================================================================
// MAPA DE TELAS (rotas do front-end)
// ---------------------------------------------------------------------
//  /                          Acervo (vitrine + filtros + destaques)
//  /mangas  /hqs              Acervo só de mangás / só de HQs
//  /livros/:id                Ficha do livro + resenhas
//  /ler/:id                   Leitura do livro dentro do site (tela cheia)
//  /privacidade              Política de privacidade e termos
//  /controle-de-idade       Mostrar ou esconder obras 18+ e trava dos responsáveis
//  /leitores/:id             Perfil público de um leitor
//  /entrar  /cadastrar        Login e cadastro
//  /esqueci-senha /nova-senha Recuperação de senha
//  /perfil                    (login) Área do usuário
//  /painel                    (equipe) Painel da Biblioteca (bibliotecária/admin)
//  /painel/livros/novo        (equipe) Cadastrar livro
//  /painel/livros/:id/editar  (equipe) Editar livro
//  /admin                     (admin) Painel Administrativo (só admin)
// =====================================================================
import { lazy, Suspense, useState } from 'react';
import { Route, Routes } from 'react-router-dom';
import { useAuth } from './contexts/AuthContext.jsx';
import Layout from './components/layout/Layout.jsx';
import RotaProtegida from './components/rotas/RotaProtegida.jsx';
import TelaCarregamento from './components/avela/TelaCarregamento.jsx';

import Acervo from './pages/Acervo.jsx';
import DetalheLivro from './pages/DetalheLivro.jsx';
import NaoEncontrado from './pages/NaoEncontrado.jsx';

// Telas que só são baixadas quando a pessoa abre: o acervo carrega mais rápido
const Perfil = lazy(() => import('./pages/Perfil.jsx'));
const Privacidade = lazy(() => import('./pages/Privacidade.jsx'));
const ControleIdade = lazy(() => import('./pages/ControleIdade.jsx'));
const Leitor = lazy(() => import('./pages/Leitor.jsx'));
const LeituraLivro = lazy(() => import('./pages/LeituraLivro.jsx'));
const Colecoes = lazy(() => import('./pages/Colecoes.jsx'));
const Colecao = lazy(() => import('./pages/Colecao.jsx'));
const MinhaEstante = lazy(() => import('./pages/MinhaEstante.jsx'));
const Entrar = lazy(() => import('./pages/auth/Entrar.jsx'));
const Cadastrar = lazy(() => import('./pages/auth/Cadastrar.jsx'));
const EsqueciSenha = lazy(() => import('./pages/auth/EsqueciSenha.jsx'));
const NovaSenha = lazy(() => import('./pages/auth/NovaSenha.jsx'));
const PainelBiblioteca = lazy(() => import('./pages/painel/PainelBiblioteca.jsx'));
const FormLivro = lazy(() => import('./pages/painel/FormLivro.jsx'));
const PainelAdmin = lazy(() => import('./pages/painel/PainelAdmin.jsx'));

const EQUIPE = ['bibliotecaria', 'admin'];

export default function App() {
  const { carregando } = useAuth();
  const [abertura, setAbertura] = useState(true);

  // RNF03 — Avelã + novelo + patinhas na abertura do site
  if (abertura) {
    return <TelaCarregamento pronto={!carregando} aoTerminar={() => setAbertura(false)} />;
  }

  return (
    <Routes>
      <Route
        path="ler/:id"
        element={
          <Suspense fallback={<TelaCarregamento />}>
            <LeituraLivro />
          </Suspense>
        }
      />
      <Route element={<Layout />}>
        <Route index element={<Acervo key="livro" />} />
        <Route path="mangas" element={<Acervo key="manga" tipo="manga" />} />
        <Route path="hqs" element={<Acervo key="hq" tipo="hq" />} />
        <Route path="livros/:id" element={<DetalheLivro />} />
        <Route path="colecoes" element={<Colecoes />} />
        <Route path="colecoes/:slug" element={<Colecao />} />
        <Route
          path="estante"
          element={
            <RotaProtegida>
              <MinhaEstante />
            </RotaProtegida>
          }
        />

        <Route path="privacidade" element={<Privacidade />} />
        <Route path="controle-de-idade" element={<ControleIdade />} />
        <Route path="leitores/:id" element={<Leitor />} />
        <Route path="entrar" element={<Entrar />} />
        <Route path="cadastrar" element={<Cadastrar />} />
        <Route path="esqueci-senha" element={<EsqueciSenha />} />
        <Route path="nova-senha" element={<NovaSenha />} />

        <Route
          path="perfil"
          element={
            <RotaProtegida>
              <Perfil />
            </RotaProtegida>
          }
        />

        <Route
          path="painel"
          element={
            <RotaProtegida cargos={EQUIPE}>
              <PainelBiblioteca />
            </RotaProtegida>
          }
        />
        <Route
          path="painel/livros/novo"
          element={
            <RotaProtegida cargos={EQUIPE}>
              <FormLivro />
            </RotaProtegida>
          }
        />
        <Route
          path="painel/livros/:id/editar"
          element={
            <RotaProtegida cargos={EQUIPE}>
              <FormLivro />
            </RotaProtegida>
          }
        />

        <Route
          path="admin"
          element={
            <RotaProtegida cargos={['admin']}>
              <PainelAdmin />
            </RotaProtegida>
          }
        />

        <Route path="*" element={<NaoEncontrado />} />
      </Route>
    </Routes>
  );
}
