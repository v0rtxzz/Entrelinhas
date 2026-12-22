// =====================================================================
// MEU ARQUIVO — enviar o PDF/EPUB que a pessoa tem e ler no site
// ---------------------------------------------------------------------
// Aparece na página dos livros que não têm texto no acervo. O arquivo é
// convertido no navegador e guardado numa pasta privada da conta. PDF
// leva junto as páginas originais (mangá e HQ são lidos por elas).
// =====================================================================
import { useEffect, useRef, useState } from 'react';
import { Link } from 'react-router-dom';
import { useAuth } from '../../contexts/AuthContext.jsx';
import { useToast } from '../../contexts/ToastContext.jsx';
import { pessoaisApi } from '../../services/api.js';
import { chaveDoArquivo } from '../../utils/leitor.js';

export default function ArquivoPessoal({ livroId, volume = 0, aoMudar, aoOcupar }) {
  const chave = chaveDoArquivo(livroId, volume);
  const alvo = volume ? `do volume ${volume}` : 'deste livro';
  const { logado, carregando } = useAuth();
  const { avisar } = useToast();
  const entrada = useRef(null);
  const [tem, setTem] = useState(null); // null = verificando
  const [progresso, setProgresso] = useState(null); // null | 0..1
  const [erro, setErro] = useState('');
  const [mensagem, setMensagem] = useState('');
  const [convertendo, setConvertendo] = useState(false); // só nessa fase dá para "Parar"
  const controle = useRef(null);

  // saiu da página no meio da leitura: para o OCR e não salva nada
  useEffect(() => () => controle.current?.abort(), []);

  useEffect(() => {
    if (!logado) return undefined;
    let vivo = true;
    pessoaisApi
      .existe(chave)
      .then((s) => vivo && setTem(s))
      .catch(() => vivo && setTem(false));
    return () => {
      vivo = false;
    };
  }, [chave, logado]);

  if (carregando) return null;

  if (!logado) {
    return (
      <p className="detalhe__fonte-leitura">
        <Link to="/entrar">Entre na sua conta</Link> para enviar. Só você consegue abrir o arquivo.
      </p>
    );
  }

  async function aoEscolher(e) {
    const arquivo = e.target.files?.[0];
    e.target.value = '';
    if (!arquivo) return;
    if (tem && !window.confirm(`Trocar o arquivo ${alvo}? Seus grifos podem ficar fora do lugar se o texto mudar.`))
      return;
    setErro('');
    setProgresso(0);
    aoOcupar?.(true);
    const parada = new AbortController();
    controle.current = parada;
    setConvertendo(true);
    try {
      const { converterArquivo } = await import('../../utils/converterArquivo.js');
      const texto = await converterArquivo(
        arquivo,
        (p, m) => {
          setProgresso(p * 0.9);
          if (m) setMensagem(m);
        },
        { signal: parada.signal },
      );
      // só envia se a pessoa não parou: o arquivo anterior (se houver) continua intacto
      if (parada.signal.aborted) throw new DOMException('Parado', 'AbortError');
      setConvertendo(false);
      setProgresso(0.95);
      setMensagem('Guardando na sua conta…');
      const guardadas = await pessoaisApi.enviar(chave, { ...texto, livro_id: Number(livroId), ...(volume && { volume }) });
      setTem(true);
      aoMudar?.();
      const quantas = guardadas || texto.capitulos.length;
      const nome = guardadas ? 'página' : 'parte';
      if (texto.paginas && !guardadas) avisar('Pronto para ler em texto. As páginas originais não couberam na sua conta.');
      else avisar(`Pronto para ler: ${quantas} ${nome}${quantas === 1 ? '' : 's'}.`);
    } catch (falha) {
      if (falha?.name === 'AbortError')
        avisar(tem ? 'Leitura parada. Seu arquivo anterior continua igual.' : 'Leitura parada. Nada foi salvo.');
      else setErro(falha.message || 'Não foi possível preparar este arquivo.');
    } finally {
      controle.current = null;
      setConvertendo(false);
      setProgresso(null);
      aoOcupar?.(false);
      setMensagem('');
    }
  }

  async function apagar() {
    if (!window.confirm(`Apagar o seu arquivo ${alvo}? Seu progresso e seus grifos continuam guardados.`)) return;
    try {
      await pessoaisApi.remover(chave);
      setTem(false);
      aoMudar?.();
      avisar('Arquivo apagado.');
    } catch (falha) {
      avisar(falha.message, 'erro');
    }
  }

  const ocupado = progresso !== null;

  return (
    <div className="arquivo-pessoal">
      <input
        ref={entrada}
        type="file"
        accept=".pdf,.epub,application/pdf,application/epub+zip"
        hidden
        onChange={aoEscolher}
      />

      {tem ? (
        <Link to={`/ler/${livroId}${volume ? `?volume=${volume}` : ''}`} className="botao botao--primario botao--bloco">
          {volume ? `Ler o volume ${volume}` : 'Ler meu arquivo'}
        </Link>
      ) : (
        <button
          type="button"
          className="botao botao--primario botao--bloco"
          onClick={() => entrada.current?.click()}
          disabled={ocupado || tem === null}
        >
          {ocupado ? `Preparando… ${Math.round(progresso * 100)}%` : volume ? `Enviar o PDF ou EPUB do volume ${volume}` : 'Enviar meu PDF ou EPUB'}
        </button>
      )}

      {ocupado && (
        <div
          className="arquivo-pessoal__barra"
          role="progressbar"
          aria-valuenow={Math.round(progresso * 100)}
          aria-valuemin={0}
          aria-valuemax={100}
        >
          <span style={{ width: `${Math.round(progresso * 100)}%` }} />
        </div>
      )}
      {ocupado && mensagem && (
        <p className="arquivo-pessoal__mensagem" aria-live="polite">
          {mensagem}
        </p>
      )}
      {convertendo && (
        <button type="button" className="botao botao--perigo-suave botao--p" onClick={() => controle.current?.abort()}>
          ■ Parar
        </button>
      )}

      {erro && (
        <p className="arquivo-pessoal__erro" role="alert">
          {erro}
        </p>
      )}

      <p className="detalhe__fonte-leitura">
        {tem ? (
          <>
            Seu arquivo · só você vê ·{' '}
            <button type="button" className="link-botao" onClick={() => entrada.current?.click()} disabled={ocupado}>
              {ocupado ? `preparando ${Math.round(progresso * 100)}%` : 'trocar'}
            </button>{' '}
            ·{' '}
            <button type="button" className="link-botao" onClick={apagar} disabled={ocupado}>
              apagar
            </button>
          </>
        ) : (
          'Só você consegue abrir este arquivo: ele fica guardado na sua conta e não aparece para mais ninguém. O leitor lembra onde você parou.'
        )}
      </p>
    </div>
  );
}
