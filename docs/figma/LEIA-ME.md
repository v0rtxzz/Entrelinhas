# 🎨 Entrelinhas no Figma

Kit para montar o projeto do Entrelinhas no Figma (atividade).

| Arquivo | O que é |
|---|---|
| `guia-de-estilo.svg` | Guia de estilo **editável**: cores, tipografia, botões, selos, estrelas, campo, card e o mascote Avelã |
| `guia-de-estilo.png` | Mesma prancha em imagem (para conferir) |
| `avela.svg` / `avela-rosto.svg` | Mascote Avelã em vetor (corpo inteiro e rosto do logo) |
| `telas/*-desktop.png` | Telas do site em 1440 px (2x) |
| `telas/*-celular.png` | Telas do site em 390 px (2x) |

Telas: 01 Início/Acervo · 02 Detalhe do livro · 03 Entrar · 04 Cadastrar · 05 Esqueci a senha · 06 Página 404.

## Passo a passo

1. Em <https://figma.com>, crie um **Design file** chamado **Entrelinhas**.
2. Instale as fontes **Fraunces** e **Nunito** (Google Fonts) no computador, para os textos do SVG aparecerem certos.
3. Crie 3 páginas (painel da esquerda, "Pages"): **Guia de estilo**, **Telas desktop**, **Telas celular**.
4. **Guia de estilo:** arraste o `guia-de-estilo.svg` para o Figma. Ele vira camadas editáveis (textos, retângulos, mascote).
   - Dica: selecione cada quadrado de cor → no painel direito, em *Fill*, clique no ícone de estilos → **Create style** com o nome da cor. Assim você tem a paleta oficial como *Color styles*.
5. **Telas:** em cada página, aperte **F** (Frame), escolha *Desktop (1440)* ou *iPhone 14 (390)* e arraste o PNG da tela para dentro do frame. Dê o nome da tela ao frame.
6. **(Opcional) Protótipo:** na aba **Prototype**, ligue os frames: botão "Entrar" → frame *03 Entrar*; card do livro → *02 Detalhe*; "Criar conta" → *04 Cadastrar*.

## Quer as telas 100% editáveis (camadas em vez de imagem)?

Use o plugin gratuito **html.to.design** no Figma:
*Plugins → html.to.design → cole a URL → Import*. URLs do site:

- https://entrelinhas-site-six.vercel.app/
- https://entrelinhas-site-six.vercel.app/livros/5
- https://entrelinhas-site-six.vercel.app/entrar
- https://entrelinhas-site-six.vercel.app/cadastrar

Ele recria cada página como camadas editáveis do Figma (o plano grátis tem limite de importações por mês).

> As telas com login (Perfil, Painel da Biblioteca, Painel Admin) não estão no kit porque exigem uma conta logada.
