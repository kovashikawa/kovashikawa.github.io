---
mathjax: true
layout: single
locale: pt-BR
language_pair: linkedin-cover
permalink: /pt-br/projects/design/linkedin-cover/
localized_post: true
no_metadata: true
date: '2026-08-22'
title: Uma capa de LinkedIn que não veio de banco de imagens
description: 'Uma linha de matemática, uma curva: uma capa de LinkedIn feita com movimento browniano geométrico, na mesma paleta deste blog. Por que ela é cinza,
  onde foi parar o texto e o truque de renderizar em 3x e depois reduzir para converter HTML em PNG com nitidez.'
excerpt: 'Uma linha de matemática, uma curva: uma capa de LinkedIn feita com movimento browniano geométrico, na mesma paleta deste blog. Por que ela é cinza, onde
  foi parar o texto e o truque de renderizar em 3x e depois reduzir para converter HTML em PNG com nitidez.'
---

Minha capa do LinkedIn é uma linha de matemática e uma curva:

![A capa](/assets/images/li-cover.png)

$$ dX_t = \mu X_t\,dt + \sigma X_t\,dW_t $$

É o movimento browniano geométrico, o processo que Black-Scholes supõe para o ativo subjacente. A curva é uma única trajetória realizada: deriva exponencial, ruído browniano. Prefiro um gráfico quieto, monocromático, na mesma paleta deste blog, então é isso que ela é.

Algumas decisões foram deliberadas.

## Uma capa deve ser discreta

O banner do LinkedIn é pano de fundo. As pessoas entram no perfil pela bio, pela experiência, pelo trabalho. Por isso a capa tem três elementos e mais nada: a curva, uma legenda e uma URL. Sem eixos, sem marcações, sem linhas de grade dentro do gráfico. Se os valores não importam, os andaimes são ruído. Mantive o quadriculado de papel milimetrado do fundo deste blog, porque ele dá à curva uma noção de lugar sem transformá-la em gráfico.

## Cinza, não preto, não azul

A literatura de visualização de dados converge para "cinza mais uma cor de destaque" em figuras nas quais um elemento específico importa. Mas uma capa é a situação oposta: nada nela deve competir com o conteúdo que vem abaixo. Por isso a curva e a legenda são de um cinza médio, a URL é um pouco mais escura para facilitar a leitura e não há matiz nenhum.

## Texto em capa morre

O posicionamento que sobreviveu é simétrico: URL no canto superior direito, equação no canto inferior direito, as duas alinhadas à direita na mesma coluna. Uma equação é conteúdo que descreve o visual, então fica sobre ele como uma legenda. A URL é uma assinatura, então fica no canto como uma assinatura. Dois elementos de texto, duas funções, nenhuma sobreposição.

## O problema da nitidez

Numa captura de tela do HTML em 1x, uma curva de 2px tem 2 pixels físicos. Ela sai borrada e serrilhada. A solução é um pipeline que agora uso toda vez que transformo HTML em imagem:

1. Renderizar no Chrome headless em 3x com `--force-device-scale-factor=3`, o que gera um arquivo mestre de 4752x1188.
2. Reduzir para o tamanho exato com o filtro de reamostragem LANCZOS do Pillow. O `sips -z` é bilinear e suaviza as bordas; LANCZOS é o filtro certo.
3. Salvar em PNG, ou em JPEG com q=90, mais ou menos, para um upload bem menor.

O texto precisou ser um pouquinho maior do que eu queria no começo (17px, não 15px). Com 1584px de largura, letras pequenas ficam no limite mínimo de legibilidade.

## A ferramenta

Tudo isso agora é um único arquivo Python, então a próxima capa é um comando:

```bash
kcover --seed 42 --out cover.png
```

Ele simula uma trajetória nova a cada execução. Mesma equação, realização diferente, e essa é a ideia. A seed fixa um sorteio específico, se você quiser guardar algum. Ele renderiza, reduz e verifica se a curva não colide com a equação nem com a URL.

Repositório: [github.com/kovashikawa/kcover](https://github.com/kovashikawa/kcover)

A capa está no ar no [meu perfil](https://www.linkedin.com/in/rkovashikawa/). Se você a encontrar por aí, a curva que está vendo é uma trajetória amostral de uma equação diferencial estocástica. A piada é só essa.
