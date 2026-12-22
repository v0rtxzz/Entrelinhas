// =====================================================================
// ÁREA DE PERFIL DO USUÁRIO — RF04, RF29, RF32, RF35
// Foto, fundo, números, 4 favoritos, Diário, Resenhas e Notas
// + abas privadas: Quero Ler e Meus dados.
// =====================================================================
import { useCallback, useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { useAuth } from '../contexts/AuthContext.jsx';
import { useMarcas } from '../contexts/MarcasContext.jsx';
import { useToast } from '../contexts/ToastContext.jsx';
import { favoritosApi, leiturasApi, perfilApi, usuariosApi } from '../services/api.js';
import EstadoVazio from '../components/avela/EstadoVazio.jsx';
import TelaCarregamento from '../components/avela/TelaCarregamento.jsx';
import CardLivro from '../components/livros/CardLivro.jsx';
import ModalFotoFundo from '../components/perfil/ModalFotoFundo.jsx';
import PerfilLeitor from '../components/perfil/PerfilLeitor.jsx';
import Campo from '../components/ui/Campo.jsx';

export default function Perfil() {
  const { perfil, setPerfil } = useAuth();
  const { recarregar: recarregarMarcas } = useMarcas();
  const { avisar } = useToast();

  const [dados, setDados] = useState(null);
  const [leituras, setLeituras] = useState(null);
  const [favoritos, setFavoritos] = useState(null);
  const [form, setForm] = useState({ nome: perfil.nome });
  const [erros, setErros] = useState({});
  const [salvando, setSalvando] = useState(false);
  const [editandoImagens, setEditandoImagens] = useState(false);

  const carregar = useCallback(() => {
    usuariosApi
      .perfilPublico(perfil.id)
      .then(setDados)
      .catch((e) => avisar(e.message, 'erro'));
    leiturasApi
      .minhas()
      .then((r) => setLeituras(r.leituras))
      .catch((e) => avisar(e.message, 'erro'));
    favoritosApi
      .listar()
      .then((r) => setFavoritos(r.livros))
      .catch((e) => avisar(e.message, 'erro'));
  }, [perfil.id, avisar]);

  useEffect(() => {
    carregar();
  }, [carregar]);

  async function salvar(evento) {
    evento.preventDefault();
    setErros({});
    setSalvando(true);
    try {
      const r = await perfilApi.atualizar(form);
      setPerfil(r.perfil);
      setDados((d) => d && { ...d, leitor: { ...d.leitor, nome: r.perfil.nome } });
      avisar(r.mensagem);
    } catch (e) {
      setErros(e.detalhes);
      avisar(e.message, 'erro');
    } finally {
      setSalvando(false);
    }
  }

  function imagensSalvas({ perfil: novo, mensagem }) {
    const { foto, fundo, fundo_imagem, fundo_quadro, fundo_altura, fundo_luz } = novo;
    setPerfil(novo);
    setDados((d) => d && { ...d, leitor: { ...d.leitor, foto, fundo, fundo_imagem, fundo_quadro, fundo_altura, fundo_luz } });
    setEditandoImagens(false);
    avisar(mensagem);
  }

  async function removerFavorito(livroId) {
    try {
      const r = await favoritosApi.remover(livroId);
      setFavoritos((lista) => lista.filter((l) => l.id !== livroId));
      recarregarMarcas();
      avisar(r.mensagem);
    } catch (e) {
      avisar(e.message, 'erro');
    }
  }

  async function excluirLeitura(leitura) {
    try {
      const r = await leiturasApi.excluir(leitura.id);
      setLeituras((lista) => lista.filter((l) => l.id !== leitura.id));
      recarregarMarcas();
      usuariosApi.perfilPublico(perfil.id).then(setDados);
      avisar(r.mensagem);
    } catch (e) {
      avisar(e.message, 'erro');
    }
  }

  if (!dados) return <TelaCarregamento telaCheia={false} />;

  const queroLer =
    favoritos === null ? (
      <p className="texto-suave">Carregando…</p>
    ) : favoritos.length === 0 ? (
      <EstadoVazio titulo="Sua lista está vazia" mensagem="Toque em “Quero Ler” na página de um livro para guardar aqui.">
        <Link to="/" className="botao botao--primario">
          Explorar o acervo
        </Link>
      </EstadoVazio>
    ) : (
      <div className="grade-livros">
        {favoritos.map((livro) => (
          <div key={livro.id} className="favorito">
            <CardLivro livro={livro} />
            <button type="button" className="botao-link botao-link--perigo" onClick={() => removerFavorito(livro.id)}>
              Remover da lista
            </button>
          </div>
        ))}
      </div>
    );

  const meusDados = (
              <form className="cartao formulario perfil__form" onSubmit={salvar} noValidate>
          <Campo rotulo="Nome completo" erro={erros?.nome} obrigatorio>
            <input value={form.nome} onChange={(e) => setForm((f) => ({ ...f, nome: e.target.value }))} maxLength={120} />
          </Campo>
          <Campo rotulo="E-mail" dica="O e-mail não pode ser alterado por aqui.">
            <input value={perfil.email} disabled />
          </Campo>

          <button type="submit" className="botao botao--primario" disabled={salvando}>
            {salvando ? 'Salvando…' : 'Salvar alterações'}
          </button>
        </form>

  );

  return (
    <PerfilLeitor
      dados={dados}
      leituras={leituras}
      editavel
      usuarioAtualId={perfil.id}
      aoExcluirLeitura={excluirLeitura}
      acoesCabecalho={
        <>
          <button type="button" className="botao botao--primario" onClick={() => setEditandoImagens(true)}>
            Editar foto e fundo
          </button>
          <Link to={`/leitores/${perfil.id}`} className="botao-link">
            Ver como os outros veem
          </Link>
          {editandoImagens && (
            <ModalFotoFundo perfil={perfil} aoFechar={() => setEditandoImagens(false)} aoSalvar={imagensSalvas} />
          )}
        </>
      }
      abasExtras={[
        { id: 'quero-ler', rotulo: 'Quero Ler', contador: favoritos?.length, conteudo: queroLer },
        { id: 'dados', rotulo: 'Meus dados', conteudo: meusDados },
      ]}
    />
  );
}
