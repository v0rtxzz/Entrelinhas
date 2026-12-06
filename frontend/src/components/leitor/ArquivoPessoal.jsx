// =====================================================================
// MEU ARQUIVO — enviar o PDF/EPUB que a pessoa tem e ler no site
// ---------------------------------------------------------------------
// Aparece na página dos livros que não têm texto no acervo. O arquivo é
// convertido no navegador e guardado numa pasta privada da conta.
// =====================================================================
import { useEffect, useRef, useState } from 'react';
import { Link } from 'react-router-dom';
import { useAuth } from '../../contexts/AuthContext.jsx';
import { useToast } from '../../contexts/ToastContext.jsx';
import { pessoaisApi } from '../../services/api.js';

export default function ArquivoPessoal({ livroId }) {
  const { logado, carregando } = useAuth();
  const { avisar } = useToast();
  const entrada = useRef(null);
  const [tem, setTem] = useState(null); // null = verificando
  const [progresso, setProgresso] = useState(null); // null | 0..1
  const [erro, setErro] = useState('');
  const [mensagem, setMensagem] = useState('');

  useEffect(() => {
    if (!logado) return undefined;
    let vivo = true;
    pessoaisApi
      .existe(livroId)
      .then((s) => vivo && setTem(s))
      .catch(() => vivo && setTem(false));
    return () => {
      vivo = false;
    };
  }, [livroId, logado]);

  if (carregando) return null;

  if (!logado) {
    return (
      <p className="detalhe__fonte-leitura">
        Tem este livro em PDF ou EPUB? <Link to="/entrar">Entre na sua conta</Link> para enviar e ler aqui.
      </p>
    );
  }

  async function aoEscolher(e) {
    const arquivo = e.target.files?.[0];
    e.target.value = '';
    if (!arquivo) return;
    if (tem && !window.confirm('Trocar o arquivo deste livro? Seus grifos podem ficar fora do lugar se o texto mudar.')) return;
    setErro('');
    setProgresso(0);
    try {
      const { converterArquivo } = await import('../../utils/converterArquivo.js');
      const texto = await converterArquivo(arquivo, (p, m) => {
        setProgresso(p * 0.9);
        if (m) setMensagem(m);
      });
      setProgresso(0.95);
      setMensagem('Guardando na sua conta…');
      await pessoaisApi.enviar(livroId, { ...texto, livro_id: Number(livroId) });
      setTem(true);
      avisar(`Pronto! ${texto.capitulos.length} ${texto.capitulos.length === 1 ? 'parte' : 'partes'} prontas para ler 📖`);
    } catch (falha) {
      setErro(falha.message || 'Não foi possível preparar este arquivo.');
    } finally {
      setProgresso(null);
      setMensagem('');
    }
  }

  async function apagar() {
    if (!window.confirm('Apagar o seu arquivo deste livro? Seu progresso e seus grifos continuam guardados.')) return;
    try {
      await pessoaisApi.remover(livroId);
      setTem(false);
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
        <Link to={`/ler/${livroId}`} className="botao botao--primario botao--bloco">
          📖 Ler meu arquivo
        </Link>
      ) : (
        <button
          type="button"
          className="botao botao--primario botao--bloco"
          onClick={() => entrada.current?.click()}
          disabled={ocupado || tem === null}
        >
          {ocupado ? `Preparando… ${Math.round(progresso * 100)}%` : '⬆ Enviar meu PDF ou EPUB'}
        </button>
      )}

      {ocupado && (
        <div className="arquivo-pessoal__barra" role="progressbar" aria-valuenow={Math.round(progresso * 100)} aria-valuemin={0} aria-valuemax={100}>
          <span style={{ width: `${Math.round(progresso * 100)}%` }} />
        </div>
      )}
      {ocupado && mensagem && (
        <p className="arquivo-pessoal__mensagem" aria-live="polite">
          {mensagem}
        </p>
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
          'O arquivo fica guardado só na sua conta, e o leitor lembra onde você parou.'
        )}
      </p>
    </div>
  );
}
