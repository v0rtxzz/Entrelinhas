// Formulário de criar/editar uma coleção pessoal.
import { useState } from 'react';
import Campo from '../ui/Campo.jsx';

export default function FormColecao({ inicial = {}, aoSalvar, aoCancelar, textoBotao = 'Criar coleção' }) {
  const [titulo, setTitulo] = useState(inicial.titulo || '');
  const [descricao, setDescricao] = useState(inicial.descricao || '');
  const [publica, setPublica] = useState(Boolean(inicial.publica));
  const [erros, setErros] = useState({});
  const [salvando, setSalvando] = useState(false);

  async function enviar(e) {
    e.preventDefault();
    if (!titulo.trim()) {
      setErros({ titulo: 'Dê um nome para a coleção.' });
      return;
    }
    setSalvando(true);
    try {
      await aoSalvar({ titulo: titulo.trim(), descricao: descricao.trim(), publica });
    } catch (falha) {
      setErros(falha.detalhes && Object.keys(falha.detalhes).length ? falha.detalhes : { titulo: falha.message });
      setSalvando(false);
    }
  }

  return (
    <form className="form-colecao cartao" onSubmit={enviar}>
      <Campo rotulo="Nome da coleção" erro={erros.titulo} obrigatorio>
        <input
          value={titulo}
          onChange={(e) => setTitulo(e.target.value)}
          maxLength={120}
          placeholder="Ex.: Leituras de férias, Estudo para a OAB…"
          autoFocus
        />
      </Campo>
      <Campo rotulo="Descrição" dica="Opcional" erro={erros.descricao}>
        <textarea value={descricao} onChange={(e) => setDescricao(e.target.value)} maxLength={1000} rows={3} />
      </Campo>
      <label className="form-colecao__publica">
        <input type="checkbox" checked={publica} onChange={(e) => setPublica(e.target.checked)} />
        <span>
          <strong>Pública</strong> — qualquer pessoa com o link pode ver. Livros da sua estante particular nunca
          aparecem para os outros.
        </span>
      </label>
      <div className="form-colecao__acoes">
        {aoCancelar && (
          <button type="button" className="botao botao--fantasma" onClick={aoCancelar} disabled={salvando}>
            Cancelar
          </button>
        )}
        <button type="submit" className="botao botao--primario" disabled={salvando}>
          {salvando ? 'Salvando…' : textoBotao}
        </button>
      </div>
    </form>
  );
}
