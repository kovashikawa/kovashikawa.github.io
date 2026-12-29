---
toc: true
mathjax: true
layout: single
locale: pt-BR
language_pair: lack-of-correlation-not-independence
permalink: /pt-br/statistics/lack-of-correlation-not-independence/
localized_post: true
no_metadata: true
date: '2025-07-22'
title: Correlação zero não implica independência
description: Correlação zero só descarta uma relação linear. Veja por que Y = &#124;X&#124; escapa ao rho de Pearson e quais medidas captam a dependência escondida.
excerpt: Correlação zero só descarta uma relação linear. Veja por que Y = &#124;X&#124; escapa ao rho de Pearson e quais medidas captam a dependência escondida.
toc_label: Neste texto
---

> Correlação zero, por si só, não prova independência; ela só descarta uma relação linear. A dependência pode se esconder em padrões não lineares como Y = \|X\|, em que o rho de Pearson é igual a zero e, mesmo assim, X determina Y por completo.

## A intuição

Para um par de variáveis aleatórias **conjuntamente gaussianas**, o coeficiente de correlação de Pearson ($\rho$) capta toda a dependência. Ter marginais gaussianas não basta: um par com marginais normais pode ser não correlacionado e, ainda assim, totalmente dependente. Mas, fora do mundo conjuntamente gaussiano, $\rho$ pode deixar a dependência passar por completo.

Antes de entrar no assunto, vale lembrar a definição clássica:

$$
\rho_{X,Y}=\frac{\operatorname{cov}(X,Y)}{\sigma_X\sigma_Y},
$$

em que $\sigma$ é o desvio padrão. Os valores ficam no intervalo $[-1, 1]$. Um valor de 0 é *muitas vezes* confundido com "independência", mas ele só garante que **não há relação linear**.

---

## Um contraexemplo simples

Vamos considerar duas variáveis aleatórias:

- $X \sim \mathcal{N}(0,1)$
- $Y = \lvert X \rvert$

Intuitivamente, $Y$ é *completamente determinada* por $X$, então elas são **dependentes**. Vamos simular isso e ver o que diz o $\rho$ de Pearson.

```python
import numpy as np
import pandas as pd

n = 100_000
rng = np.random.default_rng(42)
x = rng.normal(0, 1, n)
df = pd.DataFrame({"X": x, "Y": np.abs(x)})

print(df.corr())
```

A saída esperada (com semente fixa, portanto reproduzível) é:

|      | X        | Y        |
|------|----------|----------|
| **X** | 1.000000 | -0.001842 |
| **Y** | -0.001842 | 1.000000 |

Como dá para ver, $\rho$ é aproximadamente $0$! A correlação de Pearson falha aqui porque a dependência é não linear e simétrica em torno de zero. Para ver por que $\rho$ é exatamente 0 na população: $\operatorname{cov}(X, \lvert X \rvert) = E[X\lvert X \rvert] - E[X]E[\lvert X \rvert]$, e os dois termos se anulam para qualquer distribuição simétrica em torno de zero com variância finita. O valor amostral é pequeno, mas não exatamente 0, já que o erro padrão amostral de $r$ é de cerca de $\sqrt{3/n} \approx 0.0055$ com esse tamanho de amostra, porque $Y$ é uma função de $X$.

---

## Principais conclusões

* Correlação zero não implica independência (a menos que as variáveis sejam conjuntamente gaussianas).
* Faça um gráfico do par quando puder. Para uma análise formal, use uma medida de dependência que não se limite a relações lineares ou monótonas, como a correlação de distância, a informação mútua ou o xi de Chatterjee. Note que as medidas baseadas em postos (Spearman, Kendall) também dão zero em $Y = \lvert X \rvert$, já que captam apenas associação monótona.
* Em análise de risco ou pesquisa de alfa, depender só da correlação de Pearson pode esconder dependência não linear e nas caudas.
