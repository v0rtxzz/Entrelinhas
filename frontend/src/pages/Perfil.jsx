// =====================================================================
// ÁREA DE PERFIL DO USUÁRIO — RF04, RF29, RF32, RF35
// Perfil estilo Letterboxd (números, 4 favoritos, Diário, Resenhas,
// Notas) + abas privadas: Quero Ler e Meus dados (avatar do Avelã).
// =====================================================================
import { useCallback, useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { useAuth } from '../contexts/AuthContext.jsx';
import { useMarcas } from '../contexts/MarcasContext.jsx';
import { useToast } from '../contexts/ToastContext.jsx';
import { favoritosApi, leiturasApi, perfilApi, usuariosApi } from '../services/api.js';
import { AVATARES } from '../utils/constantes.js';
import Avela from '../components/avela/Avela.jsx';
import EstadoVazio from '../components/avela/EstadoVazio.jsx';
import TelaCarregamento from '../components/avela/TelaCarregamento.jsx';
import CardLivro from '../components/livros/CardLivro.jsx';
import PerfilLeitor from '../components/perfil/PerfilLeitor.jsx';
import Campo from '../components/ui/Campo.jsx';

export default function Perfil() {
  const { perfil, setPerfil } = useAuth();
  const { recarregar: recarregarMarcas } = useMarcas();
  const { avisar } = useToast();

  const [dados, setDados] = useState(null);
  const [leituras, setLeituras] = useState(null);
  const [favoritos, setFavoritos] = useState(null);
  const [form, setForm] = useState({ nome: perfil.nome, turma_unidade: perfil.turma_unidade || '', avatar_avela: perfil.avatar_avela });
  const [erros, setErros] = useState({});
  const [salvando, setSalvando] = useState(false);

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
      setDados((d) => d && { ...d, leitor: { ...d.leitor, nome: r.perfil.nome, avatar_avela: r.perfil.avatar_avela } });
      avisar(r.mensagem);
    } catch (e) {
      setErros(e.detalhes);
      avisar(e.message, 'erro');
    } finally {
      setSalvando(false);
    }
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
          <fieldset className="seletor-avatar">
            <legend>Escolha seu Avelã</legend>
            <div className="seletor-avatar__opcoes">
              {AVATARES.map((a) => (
                <label key={a.valor} className={`opcao-avatar ${form.avatar_avela === a.valor ? 'selecionado' : ''}`}>
                  <input
                    type="radio"
                    name="avatar"
                    value={a.valor}
                    checked={form.avatar_avela === a.valor}
                    onChange={() => setForm((f) => ({ ...f, avatar_avela: a.valor }))}
                  />
                  <Avela tamanho={64} variante={a.valor} somenteRosto decorativo />
                  <span>{a.rotulo}</span>
                </label>
              ))}
            </div>
          </fieldset>

          <Campo rotulo="Nome completo" erro={erros?.nome} obrigatorio>
            <input value={form.nome} onChange={(e) => setForm((f) => ({ ...f, nome: e.target.value }))} maxLength={120} />
          </Campo>
          <Campo rotulo="Unidade / Turma" erro={erros?.turma_unidade}>
            <input
              value={form.turma_unidade}
              onChange={(e) => setForm((f) => ({ ...f, turma_unidade: e.target.value }))}
              maxLength={120}
            />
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
        <Link to={`/leitores/${perfil.id}`} className="botao-link">
          Ver como os outros veem
        </Link>
      }
      abasExtras={[
        { id: 'quero-ler', rotulo: 'Quero Ler', contador: favoritos?.length, conteudo: queroLer },
        { id: 'dados', rotulo: 'Meus dados', conteudo: meusDados },
      ]}
    />
  );
}
