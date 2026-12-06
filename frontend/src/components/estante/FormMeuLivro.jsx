// Formulário para cadastrar/editar um livro da estante particular (RF44).
// Ao criar, dá para já escolher o PDF/EPUB — ele é convertido no
// navegador e guardado na pasta privada da pessoa.
import { useEffect, useRef, useState } from 'react';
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
  const [detalhe, setDetalhe] = useState(''); // ex.: "página 12 de 68 · falta cerca de 2 minutos"
  const [podeParar, setPodeParar] = useState(false); // enquanto o arquivo é lido
  const [aviso, setAviso] = useState('');
  const controle = useRef(null);

  // fechou o formulário ou saiu da página: para a leitura do arquivo
  useEffect(() => () => controle.current?.abort(), []);

  const mudar = (campo) => (e) => setDados((d) => ({ ...d, [campo]: e.target.value }));

  async function enviar(e) {
    e.preventDefault();
    const novos = {};
    if (!dados.titulo.trim()) novos.titulo = 'Título é obrigatório.';
    setErros(novos);
    if (Object.keys(novos).length) return;
    setEtapa('Salvando…');
    setAviso('');
    const parada = new AbortController();
    controle.current = parada;
    try {
      await aoSalvar(dados, arquivo, {
        etapa: setEtapa,
        detalhe: setDetalhe,
        podeParar: setPodeParar,
        signal: parada.signal,
      });
    } catch (falha) {
      if (falha?.name === 'AbortError') setAviso('Você parou a leitura do arquivo. Nada foi salvo.');
      else setErros(falha.detalhes && Object.keys(falha.detalhes).length ? falha.detalhes : { geral: falha.message });
      setEtapa(null);
    } finally {
      controle.current = null;
      setDetalhe('');
      setPodeParar(false);
    }
  }

  function parar() {
    controle.current?.abort();
  }

  function cancelar() {
    parar(); // se estiver lendo o arquivo, para antes de fechar
    aoCancelar();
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
      {aviso && (
        <p className="form-meu-livro__parado" role="status">
          {aviso}
        </p>
      )}
      <div className="form-colecao__acoes">
        {aoCancelar && (
          // durante a leitura do arquivo o Cancelar continua liberado (para e fecha);
          // só fica bloqueado nos poucos segundos em que o livro está sendo salvo
          <button
            type="button"
            className="botao botao--fantasma"
            onClick={cancelar}
            disabled={Boolean(etapa) && !podeParar}
          >
            Cancelar
          </button>
        )}
        {podeParar && (
          <button type="button" className="botao botao--perigo-suave" onClick={parar}>
            ■ Parar
          </button>
        )}
        <button type="submit" className="botao botao--primario" disabled={Boolean(etapa)}>
          {etapa || textoBotao}
        </button>
        {detalhe && (
          <p className="form-meu-livro__aviso" aria-live="polite">
            {detalhe}
            {detalhe.startsWith('Reconhecendo') &&
              '. Este PDF não traz o texto pronto, então o site lê as páginas como imagem — deixe esta aba aberta.'}
          </p>
        )}
      </div>
    </form>
  );
}
