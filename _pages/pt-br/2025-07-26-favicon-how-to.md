---
toc: true
author_profile: true
layout: single
locale: pt-BR
language_pair: favicon-how-to
permalink: /pt-br/front/favicon-how-to/
localized_post: true
no_metadata: true
date: '2025-07-26'
title: Como adicionar um favicon ao seu site Jekyll
description: Como gerar um favicon e adicioná-lo a um site Jekyll com o tema Minimal Mistakes. O favicon é o pequeno ícone ao lado do título do site nas abas do navegador.
excerpt: Como gerar um favicon e adicioná-lo a um site Jekyll com o tema Minimal Mistakes. O favicon é o pequeno ícone ao lado do título do site nas abas do navegador.
toc_label: Neste texto
---

Adicionar um favicon ao seu site Jekyll é um jeito simples de personalizar o site e facilitar o reconhecimento dele nas abas e nos favoritos do navegador.

## O que é um favicon?

Um favicon é um pequeno ícone que aparece ao lado do título do seu site nas abas do navegador, nos favoritos e em dispositivos móveis. Ele ajuda as pessoas a identificar rapidamente o seu site entre muitas abas abertas.

## Como adicionar um favicon no Minimal Mistakes

1. **Gere os favicons:**
- Use o [RealFaviconGenerator](https://realfavicongenerator.net/) para criar um .zip com o conjunto de imagens e arquivos de favicon do seu site.
- É só enviar a imagem que você quer, e eles fazem o resto do trabalho por você.

2. **Adicione os arquivos do favicon:**
- Coloque os arquivos gerados no diretório `assets/images/favicon/` do seu site.

3. **Insira os links do favicon:**
- Edite `_includes/head/custom.html` e adicione as seguintes linhas:

   ```html
   <!-- Favicons -->
   <link rel="icon" type="image/png" href="/assets/images/favicon/favicon-96x96.png" sizes="96x96" />
   <link rel="icon" type="image/svg+xml" href="/assets/images/favicon/favicon.svg" />
   <link rel="shortcut icon" href="/assets/images/favicon/favicon.ico" />
   <link rel="apple-touch-icon" sizes="180x180" href="/assets/images/favicon/apple-touch-icon.png" />
   <link rel="manifest" href="/assets/images/favicon/site.webmanifest" />
   ```

4. **Confira o favicon:**
- Depois de gerar o site de novo, abra-o no navegador. Você deve ver o seu favicon personalizado na aba, assim:

<div style="text-align: center;">
  <img src="/assets/images/favicon/favicon-96x96.png" alt="Exemplo de favicon">
</div>

## Resultado final

Agora o seu site vai mostrar o favicon escolhido em diferentes navegadores e dispositivos, com um toque profissional e único!

Um bônus: você pode salvar o site na tela de início do iPhone, e ele pode ficar mais ou menos assim:

<img src="/assets/images/iphone_homepage.jpeg" alt="Exemplo no iPhone" style="max-width: 300px; display: block; margin: 1em auto;">

---

*Boa personalização!*
