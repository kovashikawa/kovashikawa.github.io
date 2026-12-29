---
toc: false
last_modified_at: '2026-11-12'
author_profile: true
layout: single
locale: pt-BR
language_pair: e-means-k-means-worth-another-look
permalink: /pt-br/ai/e-means-k-means-worth-another-look/
localized_post: true
no_metadata: true
date: '2026-11-11'
title: Com o e-means, o k-means merece outra olhada
description: O e-means chega à qualidade do k-means padrão com bem menos passagens. O que muda, o que continua igual e por que clustering mais barato merece outra
  olhada.
excerpt: O e-means chega à qualidade do k-means padrão com bem menos passagens. O que muda, o que continua igual e por que clustering mais barato merece outra olhada.
---

Usei e pesquisei muito o k-means, então o e-means chamou minha atenção. Ele resolve o mesmo problema conhecido: escolher k centroides e minimizar a distância ao quadrado de cada ponto até o centroide mais próximo. O interessante é o quanto ele chega lá mais rápido.

[O artigo](https://arxiv.org/html/2611.09501) relata o agrupamento de 10 bilhões de embeddings DINO em cerca de 16,7 milhões de clusters em 2,5 épocas, igualando a loss de teste do k-means full-batch em 25 épocas. É um décimo das passagens pelos pontos de treino.

## O que muda

O k-means full-batch atribui o conjunto de dados inteiro aos centroides antes de atualizá-los. O e-means atualiza ao longo de cada passagem, usando mini-batches e médias móveis exponenciais das contagens e somas de cada cluster. As atribuições mais antigas perdem peso aos poucos.

Mini-batches e médias móveis já existiam. A contribuição é a receita em torno deles: uma taxa de atualização que diminui ao longo do treino, uma inicialização melhorada, a reativação de centroides subutilizados por meio da divisão de clusters ativos e uma etapa de finalização. O método usa scaling laws ajustadas aos experimentos para escolher o tamanho do mini-batch e a taxa de atualização, dados o tamanho do dataset, o número de clusters e o número de épocas disponível. Os kernels de GPU mantêm cada passagem eficiente, então menos passagens se traduzem em economia de tempo de execução.

As configurações automáticas importam para mim. Não quero trocar o tempo economizado no treino por mais uma busca de hiperparâmetros.

## O que continua igual

O e-means ainda otimiza o objetivo do k-means. Todo ponto vai para o centroide mais próximo, e não há um rótulo de ruído para pontos que não se encaixam em lugar nenhum.

Então o velho limite geométrico continua. As regiões de centroide mais próximo são convexas, o que significa que isto ainda não é clustering baseado em densidade, e uma loss menor não significa necessariamente categorias com mais sentido.

## Experimente no navegador

O [site do projeto](https://e-means.github.io) explica o método com animações. Há também um [playground interativo](https://e-means.github.io/playground.html) onde você pode mudar a forma dos dados, o número de clusters e o número de épocas, e depois comparar os movimentos dos centroides e a loss de treino e a de teste. É uma ilustração em 2D, não uma reprodução do benchmark em grande escala; a demonstração também desativa a reativação de clusters mortos nesses exemplos de baixa dimensão. Os autores também alertam que essas scaling laws não são ótimas para conjuntos de dados minúsculos e de dimensão muito baixa.

## Execuções mais baratas, mais execuções

Uma execução de k-means que custa um décimo não significa que eu gaste um décimo. Significa que paro de escolher k uma vez só. Eu testaria dez valores, mudaria as features e rodaria de novo.

É o que Jevons viu no carvão: as máquinas a vapor ficaram mais eficientes, e a Grã-Bretanha queimou mais carvão. [A TypeSafe batizou o Jev em homenagem a ele](https://typesafe.ai/blog/introducing-system-one-models-and-jev). O Jev devolve uma decisão com tipo definido e uma probabilidade e nunca escreve texto, o que torna uma chamada barata a ponto de a documentação recomendar [fazer muitas perguntas pequenas](https://docs.typesafe.ai/concepts/how-to-build-with-system-one.md). Ele abre mão da prosa para chegar lá. O e-means mantém o mesmo objetivo e os mesmos dados, mas precisa de menos passagens.

Não espero que minha conta de computação caia. Espero parar de me contentar com o primeiro k.
