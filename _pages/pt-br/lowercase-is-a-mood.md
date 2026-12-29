---
layout: single
locale: pt-BR
language_pair: lowercase-is-a-mood
permalink: /pt-br/design/projects/lowercase-is-a-mood/
localized_post: true
no_metadata: true
date: '2026-08-28'
title: Minúsculas são um estado de espírito
description: Um botão a/A deixa o site em minúsculas sem mexer no texto original. Por que fiz isso e como funciona.
excerpt: Um botão a/A deixa o site em minúsculas sem mexer no texto original. Por que fiz isso e como funciona.
---

O site inteiro fica em minúsculas com um clique. O botão `a/A` fica no cabeçalho, ao lado de Início. Clique e os títulos, as datas e os trechos dos textos aparecem em minúsculas. Clique de novo e tudo volta ao normal. A letra em negrito indica o modo ativo.

<video controls loop muted playsinline poster="/assets/videos/lc-lowercase-poster.png" width="100%" aria-label="Demonstração do botão de minúsculas">
  <source src="/assets/videos/lc-lowercase.mp4" type="video/mp4">
</video>

## Só muda a aparência

Quando o modo está ligado, uma regra de CSS se aplica ao corpo da página:

```css
body.lc, body.lc * {
  text-transform: lowercase !important;
}
```

É só isso. A regra muda a aparência, não o conteúdo. O texto original, os metadados, os títulos das páginas e o feed RSS mantêm as maiúsculas. Os buscadores continuam lendo o mesmo HTML. É uma preferência visual, sem custo para a legibilidade do texto original nem para o SEO.

## Por que fazer isso?

Minúsculas baixam o volume. Caixa alta dá peso e formalidade; minúsculas deixam o texto mais quieto. Para um site pessoal feito principalmente de notas curtas e links, esse tom me parece certo. Tem também uma piada: um site que usa poucas palavras e escolhe letras para dizê-las baixinho.

A escolha fica no `localStorage`, então o modo continua ligado quando recarrego a página.

## Um botão, duas letras

O botão é só um `a` e um `A` separados por uma barra. Sem caixa, sem borda, sem ícone. A letra ativa fica em negrito. É o menor controle capaz de mostrar uma escolha entre duas formas de exibir o texto. E é só isso que ele faz.