// Botão "Entrar com Google" usado nas telas de Entrar e Criar conta.
// Usa o botão oficial do Google (Google Identity Services): a conta é
// escolhida numa janela pop-up e a tela do Google mostra o endereço do
// site. Se o script do Google não carregar, cai no login por
// redirecionamento do Supabase (botão próprio).
// Mostra também a linha "ou" que separa do formulário de e-mail e senha.
import { useEffect, useRef, useState } from 'react';
import { useAuth } from '../../contexts/AuthContext.jsx';

// O ID do cliente OAuth é público (vai para o navegador de qualquer jeito).
const CLIENT_ID =
  import.meta.env.VITE_GOOGLE_CLIENT_ID ||
  '352590508985-6r23n34n9mme6ed4bipmv9qb9i6re9u9.apps.googleusercontent.com';

let scriptGoogle; // carrega o script uma vez só
function carregarScriptGoogle() {
  if (window.google?.accounts?.id) return Promise.resolve();
  if (!scriptGoogle) {
    scriptGoogle = new Promise((resolve, reject) => {
      const s = document.createElement('script');
      s.src = 'https://accounts.google.com/gsi/client?hl=pt-BR';
      s.async = true;
      s.onload = resolve;
      s.onerror = () => {
        scriptGoogle = undefined;
        reject(new Error('script do Google não carregou'));
      };
      document.head.appendChild(s);
    });
  }
  return scriptGoogle;
}

// Nonce: o Google recebe o hash e o Supabase confere com o valor original.
async function gerarNonce() {
  const bytes = crypto.getRandomValues(new Uint8Array(32));
  const original = btoa(String.fromCharCode(...bytes));
  const hash = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(original));
  const hashHex = Array.from(new Uint8Array(hash), (b) => b.toString(16).padStart(2, '0')).join('');
  return { original, hashHex };
}

function LogoGoogle() {
  return (
    <svg width="20" height="20" viewBox="0 0 48 48" aria-hidden="true">
      <path fill="#EA4335" d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z" />
      <path fill="#4285F4" d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z" />
      <path fill="#FBBC05" d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z" />
      <path fill="#34A853" d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z" />
    </svg>
  );
}

export default function BotaoGoogle({ texto = 'Continuar com Google', aoErro }) {
  const { entrarComGoogle, entrarComTokenGoogle } = useAuth();
  const caixa = useRef(null);
  const [modo, setModo] = useState('carregando'); // carregando | oficial | reserva
  const [indo, setIndo] = useState(false);
  const cadastro = texto.toLowerCase().includes('criar');

  useEffect(() => {
    let ativo = true;
    (async () => {
      try {
        await carregarScriptGoogle();
        const { original, hashHex } = await gerarNonce();
        if (!ativo || !caixa.current) return;
        window.google.accounts.id.initialize({
          client_id: CLIENT_ID,
          nonce: hashHex,
          use_fedcm_for_button: true,
          callback: async ({ credential }) => {
            try {
              await entrarComTokenGoogle(credential, original);
            } catch (e) {
              aoErro?.(e.message);
            }
          },
        });
        const largura = Math.min(400, Math.max(200, caixa.current.offsetWidth || 320));
        window.google.accounts.id.renderButton(caixa.current, {
          type: 'standard',
          theme: 'outline',
          size: 'large',
          shape: 'rectangular',
          text: cadastro ? 'signup_with' : 'signin_with',
          logo_alignment: 'center',
          locale: 'pt-BR',
          width: largura,
        });
        setModo('oficial');
      } catch {
        if (ativo) setModo('reserva');
      }
    })();
    return () => {
      ativo = false;
    };
  }, [entrarComTokenGoogle, aoErro, cadastro]);

  async function clicarReserva() {
    setIndo(true);
    try {
      await entrarComGoogle(); // o navegador vai para o Google
    } catch (e) {
      aoErro?.(e.message);
      setIndo(false);
    }
  }

  return (
    <>
      <div
        ref={caixa}
        className="botao-google-oficial"
        style={{ display: modo === 'reserva' ? 'none' : 'flex' }}
        aria-busy={modo === 'carregando'}
      />
      {modo === 'reserva' && (
        <button type="button" className="botao botao--google botao--bloco" onClick={clicarReserva} disabled={indo}>
          <LogoGoogle />
          {indo ? 'Abrindo o Google…' : texto}
        </button>
      )}
      <div className="divisor-ou" role="separator">
        <span>ou</span>
      </div>
    </>
  );
}
