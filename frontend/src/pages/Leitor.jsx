// =====================================================================
// PERFIL PÚBLICO DE LEITOR — /leitores/:id (RF37)
// Só leitura: foto, fundo, nome, 4 favoritos, números, Diário, Resenhas e
// Notas. Nada de e-mail.
// =====================================================================
import { useEffect, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { useAuth } from '../contexts/AuthContext.jsx';
import { leiturasApi, usuariosApi } from '../services/api.js';
import EstadoVazio from '../components/avela/EstadoVazio.jsx';
import TelaCarregamento from '../components/avela/TelaCarregamento.jsx';
import DenunciarPerfil from '../components/perfil/DenunciarPerfil.jsx';
import PerfilLeitor from '../components/perfil/PerfilLeitor.jsx';

export default function Leitor() {
  const { id } = useParams();
  const { perfil, carregando } = useAuth();
  const [dados, setDados] = useState(null);
  const [leituras, setLeituras] = useState(null);
  const [erro, setErro] = useState(false);

  useEffect(() => {
    if (carregando) return;
    setDados(null);
    setLeituras(null);
    setErro(false);
    usuariosApi
      .perfilPublico(id)
      .then(setDados)
      .catch(() => setErro(true));
    leiturasApi
      .doUsuario(id)
      .then((r) => setLeituras(r.leituras))
      .catch(() => setLeituras([]));
  }, [id, carregando]);

  if (erro) {
    return (
      <div className="container">
        <EstadoVazio titulo="Leitor não encontrado" mensagem="Esse perfil não existe ou foi apagado." expressao="preocupado">
          <Link to="/" className="botao botao--primario">
            Voltar ao acervo
          </Link>
        </EstadoVazio>
      </div>
    );
  }

  if (!dados) return <TelaCarregamento telaCheia={false} />;

  return (
    <PerfilLeitor
      dados={dados}
      leituras={leituras}
      usuarioAtualId={perfil?.id}
      acoesCabecalho={
        perfil?.id === id ? (
          <Link to="/perfil" className="botao-link">
            Editar meu perfil
          </Link>
        ) : perfil ? (
          <DenunciarPerfil leitor={dados.leitor} />
        ) : null
      }
    />
  );
}
