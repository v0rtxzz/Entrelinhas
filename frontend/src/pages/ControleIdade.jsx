// =====================================================================
// CONTROLE DE IDADE — mostrar ou esconder obras 18+ e trava com senha
// =====================================================================
import { useState } from 'react';
import { useToast } from '../contexts/ToastContext.jsx';
import Campo from '../components/ui/Campo.jsx';
import FormLiberar from '../components/idade/FormLiberar.jsx';
import { desligarTrava, esconderAdulto, ligarTrava, senhaValida, useAdulto } from '../utils/idade.js';

export default function ControleIdade() {
  const { liberado, travado } = useAdulto();
  const { avisar } = useToast();
  const [senha, setSenha] = useState('');
  const [repetida, setRepetida] = useState('');
  const [erros, setErros] = useState({});

  async function mudarTrava(e) {
    e.preventDefault();
    if (travado) {
      if (!(await desligarTrava(senha))) {
        setErros({ senha: 'Senha incorreta.' });
        setSenha('');
        return;
      }
      avisar('Trava desligada.');
    } else {
      const novos = {};
      if (!senhaValida(senha)) novos.senha = 'Use de 4 a 8 números.';
      else if (senha !== repetida) novos.repetida = 'As senhas não são iguais.';
      setErros(novos);
      if (Object.keys(novos).length) return;
      if (!(await ligarTrava(senha))) {
        setErros({ senha: 'Seu navegador não deixou guardar a trava. Saia da navegação privada e tente de novo.' });
        return;
      }
      avisar('Trava ligada. As obras 18+ estão escondidas.');
    }
    setErros({});
    setSenha('');
    setRepetida('');
  }

  const campoSenha = (valor, mudar) => ({
    type: 'password',
    inputMode: 'numeric',
    autoComplete: 'off',
    maxLength: 8,
    value: valor,
    onChange: (e) => mudar(e.target.value),
  });

  return (
    <div className="container idade idade--pagina">
      <h1>Controle de idade</h1>
      <p>
        Algumas obras são indicadas para maiores de 18 anos, por violência, sexo ou outros temas fortes. Elas ficam escondidas até
        alguém liberar neste aparelho.
      </p>

      <section aria-labelledby="idade-mostrar">
        <h2 id="idade-mostrar">Obras 18+</h2>
        <p role="status">
          Agora: <strong>{liberado ? 'aparecem no catálogo' : 'escondidas'}</strong>.
        </p>
        {liberado ? (
          <button type="button" className="botao botao--primario" onClick={esconderAdulto}>
            Esconder obras 18+
          </button>
        ) : (
          <FormLiberar />
        )}
      </section>

      <section aria-labelledby="idade-trava">
        <h2 id="idade-trava">Trava dos responsáveis</h2>
        <p>
          {travado
            ? 'A trava está ligada: só quem tem a senha pode mostrar as obras 18+ neste aparelho.'
            : 'Crie uma senha para que só você possa mostrar as obras 18+ neste aparelho.'}
        </p>
        <form className="idade__form" onSubmit={mudarTrava} noValidate>
          <Campo rotulo={travado ? 'Senha atual' : 'Nova senha'} dica={travado ? undefined : 'De 4 a 8 números.'} erro={erros.senha} obrigatorio>
            <input {...campoSenha(senha, setSenha)} />
          </Campo>
          {!travado && (
            <Campo rotulo="Repita a senha" erro={erros.repetida} obrigatorio>
              <input {...campoSenha(repetida, setRepetida)} />
            </Campo>
          )}
          <div className="idade__acoes">
            <button type="submit" className="botao botao--fantasma">
              {travado ? 'Desligar a trava' : 'Ligar a trava'}
            </button>
          </div>
        </form>
        <p className="idade__nota">
          A trava vale só para este navegador. Limpar os dados do navegador apaga a trava, e as obras 18+ voltam a ficar
          escondidas. Para uma proteção maior, use também o controle dos pais do celular ou do computador.
        </p>
      </section>
    </div>
  );
}
