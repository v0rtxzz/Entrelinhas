// Botão "Tenho 18 anos ou mais". Se os responsáveis ligaram a trava, pede a senha.
import { useState } from 'react';
import Campo from '../ui/Campo.jsx';
import { liberarAdulto, useAdulto } from '../../utils/idade.js';

export default function FormLiberar({ children }) {
  const { travado } = useAdulto();
  const [senha, setSenha] = useState('');
  const [erro, setErro] = useState('');

  async function enviar(e) {
    e.preventDefault();
    if (await liberarAdulto(senha)) return;
    setErro(travado ? 'Senha incorreta.' : 'Seu navegador não deixou guardar a escolha. Saia da navegação privada e tente de novo.');
    setSenha('');
  }

  return (
    <form className="idade__form" onSubmit={enviar}>
      {travado && (
        <Campo rotulo="Senha dos responsáveis" erro={erro} obrigatorio>
          <input
            type="password"
            inputMode="numeric"
            autoComplete="off"
            maxLength={8}
            value={senha}
            onChange={(e) => {
              setSenha(e.target.value);
              setErro('');
            }}
          />
        </Campo>
      )}
      {!travado && erro && <p className="campo__mensagem-erro" role="alert">{erro}</p>}
      <div className="idade__acoes">
        <button type="submit" className="botao botao--primario">
          {travado ? 'Liberar com a senha' : 'Tenho 18 anos ou mais'}
        </button>
        {children}
      </div>
    </form>
  );
}
