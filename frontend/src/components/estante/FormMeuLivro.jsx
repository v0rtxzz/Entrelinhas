// Formulário para cadastrar/editar um livro da estante particular (RF44).
// Ao criar, dá para já escolher o PDF/EPUB — ele é convertido no
// navegador e guardado na pasta privada da pessoa.
import { useState } from 'react';
import Campo from '../ui/Campo.jsx';

export default function FormMeuLivro({
  inicial = {},
  comArquivo = false,
  aoSalvar,
  aoCancelar,
  textoBotao = 'Adicionar à estante',
}) {
  const [dados, setDados] = useState({
    titulo: inicial.titulo || '',
    autor: inicial.autor || '',
    ano_publicacao: inicial.ano_publicacao || '',
    genero: inicial.genero && inicial.genero !== 'Meus livros' ? inicial.genero : '',
    sinopse: inicial.sinopse || '',
    capa_url: inicial.capa_url || '',
  });
  const [arquivo, setArquivo] = useState(null);
  const [erros, setErros] = useState({});
  const [etapa, setEtapa] = useState(null); // texto do que está acontecendo

  const mudar = (campo) => (e) => setDados((d) => ({ ...d, [campo]: e.target.value }));

  async function enviar(e) {
    e.preventDefault();
    const novos = {};
    if (!dados.titulo.trim()) novos.titulo = 'Título é obrigatório.';
    setErros(novos);
    if (Object.keys(novos).length) return;
    setEtapa('Salvando…');
    try {
      await aoSalvar(dados, arquivo, setEtapa);
    } catch (falha) {
      setErros(falha.detalhes && Object.keys(falha.detalhes).length ? falha.detalhes : { geral: falha.message });
      setEtapa(null);
    }
  }

  return (
    <form className="form-meu-livro cartao" onSubmit={enviar} noValidate>
      <div className="form-meu-livro__linha">
        <Campo rotulo="Título" erro={erros.titulo} obrigatorio>
          <input value={dados.titulo} onChange={mudar('titulo')} maxLength={200} autoFocus />
        </Campo>
        <Campo rotulo="Autor(a)" erro={erros.autor} dica="Opcional">
          <input value={dados.autor} onChange={mudar('autor')} maxLength={150} />
        </Campo>
      </div>
      <div className="form-meu-livro__linha form-meu-livro__linha--3">
        <Campo rotulo="Ano" dica="Opcional" erro={erros.ano_publicacao}>
          <input
            type="number"
            inputMode="numeric"
            value={dados.ano_publicacao}
            onChange={mudar('ano_publicacao')}
            min={1000}
            max={2100}
          />
        </Campo>
        <Campo rotulo="Gênero" dica="Opcional" erro={erros.genero}>
          <input value={dados.genero} onChange={mudar('genero')} maxLength={60} placeholder="Ex.: Romance, Estudo…" />
        </Campo>
        <Campo rotulo="Link da capa" dica="Opcional · endereço https de uma imagem" erro={erros.capa_url}>
          <input
            type="url"
            value={dados.capa_url}
            onChange={mudar('capa_url')}
            maxLength={600}
            placeholder="https://…"
          />
        </Campo>
      </div>
      <Campo rotulo="Sinopse ou anotações" dica="Opcional" erro={erros.sinopse}>
        <textarea value={dados.sinopse} onChange={mudar('sinopse')} rows={3} maxLength={5000} />
      </Campo>
      {comArquivo && (
        <Campo rotulo="Arquivo do livro" dica="PDF ou EPUB · fica guardado só na sua conta (pode enviar depois também)">
          <input
            type="file"
            accept=".pdf,.epub,application/pdf,application/epub+zip"
            onChange={(e) => setArquivo(e.target.files?.[0] || null)}
          />
        </Campo>
      )}
      {erros.geral && (
        <p className="arquivo-pessoal__erro" role="alert">
          {erros.geral}
        </p>
      )}
      <div className="form-colecao__acoes">
        {aoCancelar && (
          <button type="button" className="botao botao--fantasma" onClick={aoCancelar} disabled={Boolean(etapa)}>
            Cancelar
          </button>
        )}
        <button type="submit" className="botao botao--primario" disabled={Boolean(etapa)}>
          {etapa || textoBotao}
        </button>
        {etapa?.startsWith('Reconhecendo') && (
          <p className="form-meu-livro__aviso" aria-live="polite">
            Este PDF não traz o texto pronto, então o site está lendo as páginas como imagem. Deixe esta aba aberta.
          </p>
        )}
      </div>
    </form>
  );
}
