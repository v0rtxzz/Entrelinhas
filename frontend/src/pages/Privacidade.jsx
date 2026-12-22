// Política de privacidade e termos de uso (exigidos pelo Google para o login com Google).
export default function Privacidade() {
  return (
    <div className="container" style={{ maxWidth: 760, padding: '2rem 1rem', lineHeight: 1.6 }}>
      <h1>Política de Privacidade e Termos de Uso</h1>
      <p>Última atualização: dezembro de 2026.</p>

      <h2>Quem somos</h2>
      <p>
        O Entrelinhas é uma biblioteca on-line criada para registrar leituras. Ele permite consultar o catálogo,
        avaliar livros, mangás e HQs e ler gratuitamente obras em domínio público.
      </p>

      <h2>Quais dados coletamos</h2>
      <ul>
        <li>Nome e e-mail, informados no cadastro ou recebidos do Google quando você usa "Entrar com Google".</li>
        <li>Avaliações, resenhas, coleções e o registro das suas leituras.</li>
        <li>O arquivo PDF ou EPUB que você decidir enviar, a página em que parou e os seus grifos.</li>
      </ul>
      <p>Não coletamos senhas do Google nem acessamos seus contatos, arquivos ou outros dados da sua conta Google.</p>

      <h2>Para que usamos</h2>
      <p>
        Apenas para identificar você no site, mostrar seu nome nas resenhas e permitir o acesso à sua área de usuário.
        Não vendemos nem compartilhamos seus dados com terceiros para publicidade.
      </p>

      <h2>Os arquivos que você envia</h2>
      <p>
        O PDF ou EPUB enviado fica guardado na sua conta e só abre para você, com o seu login. Ele não entra no
        catálogo, não aparece no seu perfil e não é compartilhado com outros leitores. Você pode apagá-lo quando quiser,
        na página do livro.
      </p>

      <h2>Onde ficam guardados</h2>
      <p>
        Os dados ficam no Supabase (banco de dados e autenticação), com acesso restrito. O site é hospedado na Vercel.
      </p>

      <h2>Seus direitos</h2>
      <p>
        Você pode editar seus dados na página de perfil ou pedir a exclusão da sua conta a qualquer momento
        entrando em contato com a administração do Entrelinhas.
      </p>

      <h2>Termos de uso</h2>
      <p>
        Ao usar o site, você se compromete a publicar resenhas respeitosas. Os livros oferecidos para leitura completa
        são de domínio público. Dos demais, o site mostra só a ficha (título, autor, ano e capa).
      </p>
      <p>
        Ao enviar um arquivo, você declara que tem o direito de usar aquela cópia e que ela é para a sua leitura
        pessoal. Se você é autor, editora ou representante e encontrou algo que não deveria estar aqui, avise a
        administração do Entrelinhas: o conteúdo é analisado e retirado quando for o caso.
      </p>
    </div>
  );
}
