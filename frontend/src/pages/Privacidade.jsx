// Política de privacidade e termos de uso (exigidos pelo Google para o login com Google).
export default function Privacidade() {
  return (
    <div className="container" style={{ maxWidth: 760, padding: '2rem 1rem', lineHeight: 1.6 }}>
      <h1>Política de Privacidade e Termos de Uso</h1>
      <p>Última atualização: dezembro de 2026.</p>

      <h2>Quem somos</h2>
      <p>
        O Entrelinhas é uma biblioteca on-line criada como projeto de estudo. Ele permite consultar o acervo,
        avaliar livros e ler gratuitamente obras em domínio público.
      </p>

      <h2>Quais dados coletamos</h2>
      <ul>
        <li>Nome e e-mail, informados no cadastro ou recebidos do Google quando você usa "Entrar com Google".</li>
        <li>Turma/unidade, se você preencher.</li>
        <li>Avaliações e resenhas que você publicar.</li>
      </ul>
      <p>Não coletamos senhas do Google nem acessamos seus contatos, arquivos ou outros dados da sua conta Google.</p>

      <h2>Para que usamos</h2>
      <p>
        Apenas para identificar você no site, mostrar seu nome nas resenhas e permitir o acesso à sua área de usuário.
        Não vendemos nem compartilhamos seus dados com terceiros para publicidade.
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
        Ao usar o site, você se compromete a publicar resenhas respeitosas. Os livros oferecidos para leitura gratuita
        são de domínio público e abertos em sites externos (como o Wikisource).
      </p>
    </div>
  );
}
