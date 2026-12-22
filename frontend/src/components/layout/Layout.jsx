// Estrutura comum de todas as páginas: cabeçalho, conteúdo e rodapé
import { Suspense } from 'react';
import { Outlet } from 'react-router-dom';
import Cabecalho from './Cabecalho.jsx';
import Rodape from './Rodape.jsx';
import Tutorial from './Tutorial.jsx';
import TelaCarregamento from '../avela/TelaCarregamento.jsx';

export default function Layout() {
  return (
    <div className="pagina">
      <a href="#conteudo" className="pular-conteudo">
        Pular para o conteúdo
      </a>
      <Cabecalho />
      <main id="conteudo" className="pagina__conteudo">
        <Suspense fallback={<TelaCarregamento telaCheia={false} />}>
          <Outlet />
        </Suspense>
      </main>
      <Rodape />
      <Tutorial />
    </div>
  );
}
