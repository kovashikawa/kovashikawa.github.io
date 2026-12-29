---
toc: false
author_profile: true
layout: single
locale: pt-BR
language_pair: e-means-vs-lloyd-in-lean
permalink: /pt-br/ai/e-means-vs-lloyd-in-lean/
localized_post: true
no_metadata: true
date: '2026-12-25'
title: 'e-means e k-means: o que verifiquei em Lean'
description: Os dois métodos buscam minimizar a mesma loss. Um exemplo com quatro pontos, verificado em Lean, mostra o que muda quando os centroides são atualizados
  a cada mini-batch.
excerpt: Os dois métodos buscam minimizar a mesma loss. Um exemplo com quatro pontos, verificado em Lean, mostra o que muda quando os centroides são atualizados
  a cada mini-batch.
---

No [meu primeiro texto sobre e-means](/pt-br/ai/e-means-k-means-worth-another-look/), olhei para quantas passagens pelos dados o método leva para chegar à mesma loss que o k-means de Lloyd e para o papel do paradoxo de Jevons em parte do avanço recente da IA.

Como estou aprendendo Lean, comecei por uma diferença que dava para conferir à mão. Uma passagem do algoritmo de Lloyd, a versão full-batch do k-means, não aumenta a loss de treino. A atualização do e-means tem a mesma garantia? Achei um bom exercício de verificação formal.

## O que cada atualização vê

Os dois métodos escolhem `k` centros, chamados centroides, para minimizar a soma das distâncias ao quadrado de cada ponto ao seu centroide mais próximo. O artigo apresenta a média, mas dividir pelo mesmo número de pontos não muda a comparação.

Na atualização full-batch, cada ponto vai para o centroide mais próximo antes que qualquer centroide mude de lugar. Depois, o centroide de cada cluster não vazio passa a ser a média dos pontos que ficaram nele. A média minimiza o erro quadrático para essa atribuição. Atribuir os pontos de novo ao centroide mais próximo só pode manter ou reduzir esse erro. Por isso a loss total de treino não aumenta, desde que os centroides dos clusters vazios fiquem onde estão.

A [atualização do e-means](https://arxiv.org/html/2611.09501v2#S4.SS1) processa um mini-batch por vez, usando os centroides que tem naquele momento. Para cada cluster, ela mantém uma contagem e uma soma acumuladas. A cada atualização, dá peso `γ` à contagem e à soma anteriores e peso `1 - γ` às contribuições do novo mini-batch. O novo centroide é a soma acumulada dividida pela contagem acumulada. É uma média móvel exponencial (EMA, na sigla em inglês) das contagens e das somas, não uma média dos centroides de cada mini-batch. Se um mini-batch manda mais pontos para um cluster, ele pesa mais na posição do centroide, se o resto não mudar.

## Os mesmos pontos, em outra ordem

Começo com quatro pontos, `0, 4, 20, 20`, e escolho centroides que Lloyd deixaria onde estão. A média dos dois primeiros pontos é `2`, e os outros dois já estão em `20`, então os centroides iniciais são `(2, 20)`.

Para a atualização por EMA, divido os mesmos pontos em dois mini-batches, `A = [0, 20]` e `B = [4, 20]`. O artigo começa com as contagens perto de zero e varia `γ`. Para simplificar as contas, começo cada contagem em `1`, ajusto as somas aos centroides iniciais e uso `γ = 1/2` nos dois mini-batches. Cada mini-batch contribui com um ponto por cluster, então as contagens continuam em `1`. O centroide da esquerda anda metade do caminho até `0` ou `4` a cada atualização. O da direita fica em `20`.

| Atualização | Centroide esquerdo depois do primeiro mini-batch | Centroide esquerdo ao final | Perda total |
| --- | ---: | ---: | ---: |
| Início | | 2 | 8 |
| Lloyd, uma passagem | | 2 | 8 |
| EMA, A e depois B | 1 | 2,5 | 8,5 |
| EMA, B e depois A | 3 | 1,5 | 8,5 |

<figure style="max-width: 480px;">
  <img src="{{ '/assets/images/e-means-vs-lloyd-in-lean/centroid-loss.svg' | relative_url }}" alt="Perda total em função do centroide esquerdo, com o direito fixo em 20. Lloyd deixa o esquerdo em 2, com perda 8. Após os dois mini-batches da EMA com γ = 1/2, B seguido de A termina em 1,5 e A seguido de B em 2,5. A perda é 8,5 nos dois casos." width="480" height="310" />
  <figcaption>Com γ = 1/2, as duas ordens terminam com perda total de 8,5, em lados opostos do ponto de partida. Lloyd deixa o centroide em 2, com perda total de 8.</figcaption>
</figure>

Nenhum ponto muda de cluster. Só o peso dado a cada mini-batch já basta para afastar o centroide do mínimo.

## Conferindo o exemplo em Lean

[Lean](https://lean-lang.org/doc/reference/latest/Introduction/) é uma linguagem de programação e um assistente de provas. Aqui, o programa define as duas atualizações e a loss usando frações exatas, sem números de ponto flutuante. O teorema diz o que quero conferir nessas definições:

```lean
theorem ema_raises_full_loss :
    loss points (centers start) < loss points ab ∧
    loss points (centers start) < loss points ba := by
  decide +kernel
```

Leia `∧` como "e". `points` é o conjunto completo de dados, `centers start` são os dois centroides iniciais, e `ab` e `ba` são os pares que resultam de processar os mini-batches em cada ordem. A prova usa [`decide +kernel`](https://lean-lang.org/doc/reference/latest/Tactic-Proofs/Tactic-Reference/#tactic-ref-decision) para checar as duas comparações com cálculos exatos. Um exemplo basta para descartar a garantia de que a atualização por EMA nunca aumenta a loss. Não basta para dizer com que frequência ela aumenta.

## O que vale para qualquer γ fixo

Minha próxima pergunta foi se havia algo de especial em `1/2`. Para os mesmos quatro pontos, mini-batches e contagens iniciais, Lean prova que **a loss total aumenta nas duas ordens para qualquer `γ` racional fixo com `0 < γ < 1`**, antes da finalização.

O centroide esquerdo fica entre `0` e `4`, então as atribuições não mudam. Se esse centroide está em `c`, os dois pontos da direita não contribuem para a loss. A loss total é `c² + (4 − c)²`, ou `8 + 2(c − 2)²`. Depois dos dois mini-batches, o centroide esquerdo fica em `2 + 2(1 − γ)²` numa ordem e em `2 − 2(1 − γ)²` na outra. Lean verifica que a loss final é a mesma nas duas ordens, `8 + 8(1 − γ)⁴`, e é estritamente maior que `8`.

Essa era a parte que eu queria aprender em Lean: primeiro conferir os números, depois deixar `γ` em aberto e provar o que vale para todos os valores permitidos. O [arquivo Lean completo]({{ '/assets/code/e-means/EmeansVsLloyd.lean' | relative_url }}) tem as duas provas e roda no Lean 4.35.0 sem Mathlib.

## Antes e depois da finalização

Esse é um contraexemplo para a atualização por EMA, não para o algoritmo e-means completo. O método completo muda `γ` com o tempo, pode reativar clusters com poucos pontos e tem uma [etapa de finalização](https://arxiv.org/html/2611.09501v2#S4.SS2). Por padrão, ela usa a média dos pontos atribuídos a cada cluster na última época. No exemplo com `γ = 1/2`, Lean verifica que isso devolve os centroides a `(2, 20)` nas duas ordens.

A atualização full-batch não aumenta a loss de treino. A prova em Lean mostra que a atualização por EMA não herda essa garantia. Nenhum desses resultados me diz qual execução atinge primeiro uma determinada loss em dados que ficaram fora do treino.
