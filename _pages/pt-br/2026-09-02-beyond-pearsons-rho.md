---
toc: true
toc_sticky: true
mathjax: true
author_profile: true
layout: single
locale: pt-BR
language_pair: beyond-pearsons-rho
permalink: /pt-br/statistics/beyond-pearsons-rho/
localized_post: true
no_metadata: true
date: 2026-09-02 12:00:00 -0400
title: 'Além da correlação: medindo dependência do jeito moderno'
description: 'Um guia sobre correlação de distância, o xi de Chatterjee, HSIC, informação mútua KSG e dependência de cauda: o que cada medida detecta e Pearson não
  vê, com um benchmark em nove conjuntos de dados sintéticos.'
excerpt: 'Um guia sobre correlação de distância, o xi de Chatterjee, HSIC, informação mútua KSG e dependência de cauda: o que cada medida detecta e Pearson não vê,
  com um benchmark em nove conjuntos de dados sintéticos.'
toc_label: Neste texto
---

A correlação de Pearson é zero para muitos pares totalmente dependentes. O caso canônico: $X \sim \mathcal{N}(0,1)$, $Y = \lvert X \rvert$. $\rho$ dá cerca de 0, mas $X$ determina $Y$ exatamente. A solução não é "usar uma medida não linear" em abstrato, é saber qual medida detecta qual modo de falha e o que cada uma de fato garante.

É isso que este post compara: correlação de distância, o xi de Chatterjee, HSIC, informação mútua KSG e dependência de cauda, em nove conjuntos de dados sintéticos construídos para quebrar Pearson de maneiras diferentes.

Todos os números abaixo são reproduzíveis: usam seed fixa, e o repositório que acompanha o post é o [kovashikawa/correlation-models](https://github.com/kovashikawa/correlation-models).

Dois minutos cobrindo o mesmo terreno visualmente, passando por cada contraexemplo e cada medida que aparecem abaixo.

<video controls muted playsinline poster="/assets/videos/beyond-correlation-poster.png" width="100%">
  <source src="/assets/videos/beyond-correlation.mp4" type="video/mp4">
</video>

## A tabela do benchmark

| Medida | linear | quadrática | abs | seno | círculo | cruz | independente | cauda_pesada | cauda_t |
|---|---|---|---|---|---|---|---|---|---|
| Pearson | 0.980 | -0.017 | -0.015 | 0.004 | 0.004 | -0.028 | 0.000 | 0.729 | 0.484 |
| Spearman | 0.978 | -0.014 | -0.014 | 0.026 | 0.003 | -0.010 | 0.004 | 0.795 | 0.477 |
| Kendall | 0.874 | -0.011 | -0.011 | 0.023 | 0.000 | -0.007 | 0.003 | 0.614 | 0.343 |
| Xi de Chatterjee | 0.812 | 0.999 | 0.999 | 0.997 | 0.254 | 0.245 | -0.004 | 0.449 | 0.164 |
| Corr. de distância | 0.971 | 0.543 | 0.559 | 0.253 | 0.197 | 0.313 | 0.014 | 0.768 | 0.468 |
| HSIC | 0.088 | 0.045 | 0.051 | 0.008 | 0.019 | 0.033 | 0.000 | 0.043 | 0.010 |
| IM KSG | 1.639 | 6.102 | 6.378 | 4.716 | 5.167 | 6.194 | 0.001 | 0.568 | 0.192 |
| Dep. de cauda (q=0.95) | 0.856 | 0.498 | 0.498 | 0.090 | 0.000 | 0.462 | 0.032 | 0.500 | 0.376 |

<p style="font-size: 0.75em; color: var(--muted, #555555);" markdown="1">n = 10 mil, seed 42, código completo dos geradores no repositório.</p>

As três primeiras linhas são a caixa de ferramentas clássica, e nenhuma delas detecta quadrática, abs, seno, círculo ou cruz. O xi de Chatterjee, a correlação de distância e a IM KSG detectam as cinco. HSIC e dependência de cauda são casos mais sutis, tratados abaixo. Essa lacuna é o problema inteiro, quantificado.

Antes das seções sobre cada medida, vale destacar três pontos.

1. **Cruz é o contraexemplo mais contundente.** $Y = X \cdot W$, em que $W$ é um sinal aleatório independente de $X$. O sinal cancela qualquer relação linear, então Pearson, Spearman e Kendall ficam todos perto de zero. Mas $Y$ não é independente de $X$: $\lvert Y \rvert = \lvert X \rvert$ sempre. O xi de Chatterjee (0.245) e a correlação de distância (0.313) detectam isso. As duas marginais são normais padrão aqui, e ainda assim o par não é conjuntamente gaussiano, que é exatamente o caso em que "não correlacionado implica independente" falha.
2. **As medidas se dividem em duas perguntas.** Xi, correlação de distância, HSIC e IM KSG testam dependência na distribuição inteira. Dependência de cauda testa algo mais restrito: se os extremos se movem juntos, e é por isso que a coluna cauda_t existe. HSIC não é normalizado e a IM é medida em nats, então não compare magnitudes entre medidas. Use-as para detectar e ordenar, não para dar nota.
3. **A coluna independente é a referência nula.** Toda medida deveria ficar perto de zero ali, e fica: o xi de Chatterjee é -0.004, a correlação de distância 0.014, HSIC 0.000. Essa é a referência para julgar cada "detecção" acima. O desvio padrão do xi sob a hipótese nula é de cerca de $\sqrt{2/(5n)} \approx 0.0063$ com $n = 10{,}000$ (derivado abaixo), o que coloca o xi de 0.254 do círculo a cerca de 40 desvios padrão nulos de distância, não apenas "diferente de zero".

## Correlação de distância

Szekely, Rizzo e Bakirov (2007) introduziram a correlação de distância para corrigir exatamente esse ponto cego. A ideia: independência equivale à função característica conjunta se fatorar no produto das marginais. A covariância de distância é uma norma ponderada exatamente dessa diferença, e o estimador sai como uma dupla centralização das matrizes de distâncias entre pares:

$$\operatorname{dCor}(X,Y) = \frac{\operatorname{dCov}(X,Y)}{\sqrt{\operatorname{dCov}(X,X)\,\operatorname{dCov}(Y,Y)}}.$$

A propriedade que importa: $\operatorname{dCor} = 0$ se e somente se $X$ e $Y$ são independentes, para distribuições com primeiros momentos finitos, em qualquer dimensão. Pearson não pode afirmar isso. No caso normal bivariado, dCor é uma função determinística de $\lvert \rho \rvert$ e nunca o ultrapassa.

Custo: o estimador ingênuo usado aqui é $O(n^2)$ em memória e tempo, por causa das matrizes de distâncias entre pares. Tranquilo com 10 mil linhas, doloroso com 10 milhões. Existem algoritmos mais rápidos, $O(n \log n)$, para dados univariados (Huo e Szekely 2016).

## Correlação de postos de Chatterjee

Chatterjee (2021) seguiu outro caminho, com um coeficiente de uma simplicidade quase absurda. Ordene X em postos, reordene os postos máximos (*max-ranks*) de Y de acordo com X e meça quanto os postos adjacentes saltam:

$$\xi_n(X,Y) = 1 - \frac{A_1}{C_U}, \qquad A_1 = \frac{1}{2n}\sum_{i=1}^{n-1}\left|\frac{r_{i+1}}{n} - \frac{r_i}{n}\right|, \qquad C_U = \frac{1}{n}\sum_{i=1}^{n} g_i(1-g_i),$$

em que $r_i$ são os postos máximos de $Y$ reordenados por $X$ e $g_i = (\text{posto máximo de } -Y_i)/n$, de modo que $r_i/n$ e $g_i$ ficam em $[0, 1]$. Sem empates, isso se reduz a $\xi = 1 - \frac{3}{n^2-1}\sum_{i=1}^{n-1}\lvert r_{i+1} - r_i \rvert$. Para $Y$ não constante, o coeficiente populacional $\xi$ satisfaz: $\xi = 0$ se e somente se há independência, $\xi = 1$ se e somente se $Y$ é uma função mensurável de $X$. O cálculo é feito em $O(n \log n)$ e é completamente não paramétrico.

Três notas de rodapé. Primeiro, sob independência $\xi_n$ tem média zero e desvio padrão de cerca de $\sqrt{2/(5n)}$, então dá negativo mais ou menos metade das vezes; isso é esperado, não é um bug. Segundo, $\xi(X, Y)$ é assimétrico por construção: mede "quão bem Y se comporta como função de X", o que o artigo defende deliberadamente. Terceiro, o xi tem baixo poder contra muitas alternativas suaves (Shi, Drton e Han 2022), então trate um xi baixo como "nenhum sinal forte", não como "nenhuma dependência".

## HSIC

HSIC vem da literatura de métodos de kernel (Gretton et al. 2005) e se tornou uma ferramenta padrão em seleção não linear de variáveis (Song et al. 2012). Mapeie cada variável em um espaço de Hilbert com kernel reprodutor usando um kernel universal (RBF aqui) e tome a norma de Hilbert-Schmidt ao quadrado do operador de covariância cruzada entre os dois embeddings. HSIC = 0 se e somente se há independência, para kernels universais (Gretton 2005 em domínios compactos; Fukumizu et al. 2008 para o enunciado geral).

Neste benchmark, HSIC é a linha mais achatada: 0.088 em linear, caindo para 0.008 em seno e 0.000 em independente, tudo dentro de um fator de cerca de 11. Ainda separa dependente de independente, linear e cauda_pesada ficam bem acima do 0.000 nulo, mas a largura de banda do kernel RBF, dada pela distância mediana, não é ajustada para cada conjunto de dados aqui, então trate os valores exatos de HSIC como um detector grosseiro, e não como um ranking. Sua verdadeira força é escalar para X e Y vetoriais ou de alta dimensão, em que medidas baseadas em densidade, como a IM KSG, se tornam impraticáveis.

## Informação mútua KSG

A informação mútua (IM) $I(X; Y) = 0$ se e somente se há independência, ponto final. O estimador KSG (Kraskov, Stogbauer e Grassberger 2004) usa os k vizinhos mais próximos e adapta sua resolução nas duas marginais, o que corrige os problemas clássicos dos intervalos fixos de um histograma. É o que o `mutual_info_regression` do scikit-learn usa por baixo dos panos, com $k = 3$ vizinhos aqui.

Os valores não são comparáveis entre conjuntos de dados. Linear tem ruído aditivo e uma IM populacional finita de $-\frac{1}{2}\ln(1-\rho^2)$. Com o $\rho \approx 0.9806$ do gerador, isso dá cerca de 1.629 nats, compatível com a estimativa de 1.639. Quadrática, abs, seno, círculo e cruz não têm ruído aditivo: cada Y é totalmente determinado por X e por um cara ou coroa ou sorteio de ângulo, sem aleatoriedade residual, então a distribuição conjunta é singular e a IM populacional é infinita. A estimativa KSG para esses casos só cresce com $n$ e encolhe com $k$. Portanto, "6.4 nats em abs" não significa que abs seja quatro vezes mais dependente do que o 1.6 de linear. A IM responde "existe dependência?" de forma decisiva, e "quão forte?" só de forma aproximada.

O coeficiente de informação máxima (MIC, Reshef et al. 2011) é a outra medida baseada em informação mútua a que as pessoas recorrem, e maximiza a IM normalizada sobre esquemas de discretização em grade. Fez barulho na *Science* em 2011, mas suas alegações de equitabilidade foram demonstradas matematicamente impossíveis para qualquer medida não trivial (Kinney e Atwal 2014), e comparações posteriores de poder concluíram que ele tem menos poder do que a correlação de distância (Simon e Tibshirani 2014). Vieram depois variantes refinadas (Reshef et al. 2016). Trate o MIC, como as medidas acima, como um detector, e não como uma escala calibrada de força. Ele não está neste benchmark: `minepy`, a implementação padrão, exige uma extensão compilada e ficou de fora; a ferramenta MINE em Java, do laboratório de Reshef, é a implementação de referência.

## Dependência de cauda

As medidas acima testam dependência na distribuição inteira. O trabalho com risco se importa especificamente com as caudas: dado que um ativo está acima do seu percentil 95, qual é a probabilidade de o outro também estar? Os coeficientes de dependência de cauda remontam a Sibuya (1960); o tratamento moderno é o de Joe (1997).

A quantidade populacional é o limite, se ele existir:

$$\lambda_U = \lim_{q \to 1} P(F_Y(Y) > q \mid F_X(X) > q).$$

A linha do benchmark mostra o estimador de quantil finito $\lambda(q)$ em $q = 0.95$, um nível padrão de VaR, com exatamente 500 excedências condicionantes em $n = 10{,}000$. Sob independência, $\lambda(q) = 1 - q = 0.05$ exatamente. A coluna independente marca 0.032, cerca de 1.8 erro padrão abaixo (EP $\approx \sqrt{0.05 \cdot 0.95 / 500} \approx 0.0098$), consistente com a hipótese nula.

É aqui que a cópula gaussiana faz jus à má fama. Para qualquer correlação $\rho < 1$, a cópula gaussiana tem dependência de cauda zero no limite, mas a probabilidade de excedência conjunta desaparece devagar quando $q \to 1$. A coluna linear é gerada a partir de uma cópula gaussiana com $\rho \approx 0.9806$. A estimativa para um valor finito de $q$ dá 0.856 em $q = 0.95$, contra 0.838 na forma fechada. Essa distância diminui só aos poucos: cerca de 0.74 em $q = 0.999$ e 0.70 em $q = 0.9999$. Se o seu modelo de risco tem o formato de uma cópula gaussiana e você o alimenta com correlações de Pearson, está assumindo, por construção, que o risco conjunto de cauda não existe, só que com atraso.

A coluna cauda_t é o contraexemplo. É gerada a partir de uma cópula $t$ com $\nu = 3, \rho = 0.5$, que tem dependência de cauda assintótica positiva: $\lambda_U = 2T_4(-\sqrt{4/3}) \approx 0.31$. A estimativa empírica em $q = 0.95$ marca 0.376, acima do limite assintótico porque estimativas antes do limite superestimam $\lambda_U$ e convergem para ele devagar, o mesmo efeito visível na coluna linear acima.

A coluna cauda_pesada é um aviso contra tirar conclusões demais de um nome. É só $X$ mais um ruído $t_3$ independente, o que é assintoticamente independente na cauda apesar da marginal de cauda pesada. Simulações maiores ($n = 20$ milhões) mostram seu $\lambda(q)$ decaindo com $q$: 0.487 em $q = 0.95$, 0.011 em $q = 0.999$, abaixo de 0.001 em $q = 0.9999$. O 0.500 da tabela do benchmark é apenas a estimativa com $n = 10{,}000$ em $q = 0.95$, consistente com o primeiro ponto da simulação maior; o decaimento só aparece quando $q$ passa bem de 0.95. Sempre confira o gerador, não o rótulo.

## Quando usar o quê

- Bivariado, monotônico, quer um sinal: Spearman ou Kendall.
- Bivariado, qualquer forma, quer uma força em [0, 1]: correlação de distância ou xi de Chatterjee.
- Alta dimensão ou valores vetoriais: correlação de distância, HSIC.
- Triagem não linear de variáveis: HSIC, IM KSG.
- Portfólio e risco: dependência de cauda somada a uma medida global.
- Regra prática: nunca publique uma afirmação de *independência*, ou um número de força da relação, com base só em Pearson. Uma correlação de Pearson claramente diferente de zero já é, por si só, evidência suficiente de dependência.

## Como reproduzir

```bash
git clone https://github.com/kovashikawa/correlation-models
cd correlation-models
uv venv
uv pip install -e .
uv run python scripts/benchmark.py
```

O repositório também inclui um autoteste que confere o xi de Chatterjee com a formulação canônica do XICOR, a correlação de distância com casos conhecidos, a dependência de cauda com valores obtidos por fórmula fechada para $Y = X$ e $Y = \lvert X \rvert$, e a coluna da cópula t com seu $\lambda_U$ dado pela fórmula fechada.

## Leituras adicionais

1. Szekely, Rizzo, Bakirov (2007). [Measuring and testing dependence by correlation of distances](https://projecteuclid.org/journals/annals-of-statistics/volume-35/issue-6/Measuring-and-testing-dependence-by-correlation-of-distances/10.1214/009053607000000505.full). *Annals of Statistics*.
2. Szekely e Rizzo (2009). [Brownian distance covariance](https://projecteuclid.org/journals/annals-of-applied-statistics/volume-3/issue-4/Brownian-distance-covariance/10.1214/09-AOAS312.full). *Annals of Applied Statistics*.
3. Chatterjee (2021). [A new coefficient of correlation (PDF)](https://arxiv.org/pdf/1909.10140). *JASA*.
4. Gretton et al. (2005). [Measuring statistical dependence with Hilbert-Schmidt norms (PDF)](http://alex.smola.org/papers/2005/GreBouSmoSch05.pdf). *ALT*.
5. Kraskov, Stogbauer, Grassberger (2004). [Estimating mutual information (PDF)](https://arxiv.org/pdf/cond-mat/0305641). *Physical Review E*.
6. Reshef et al. (2011). [Detecting novel associations in large data sets](https://www.science.org/doi/10.1126/science.1205438). *Science*.
7. Kinney e Atwal (2014). [Equitability, mutual information, and the maximal information coefficient](https://www.pnas.org/doi/10.1073/pnas.1309933111). *PNAS*.
8. Sibuya (1960). Bivariate extreme statistics, I. *Annals of the Institute of Statistical Mathematics* 11(3):195-210.
9. Joe (1997). [Multivariate models and dependence concepts](https://doi.org/10.1201/b13150). Chapman and Hall.
10. Song et al. (2012). [Feature selection via dependence maximization (PDF)](https://www.jmlr.org/papers/volume13/song12a/song12a.pdf). *JMLR*.
11. Fukumizu, Gretton, Sun, Scholkopf (2008). [Kernel measures of conditional dependence (PDF)](https://papers.nips.cc/paper/3340-kernel-measures-of-conditional-dependence.pdf). *NIPS 20 (2008)*.
12. Huo e Szekely (2016). [Fast computing for distance covariance](https://www.tandfonline.com/doi/abs/10.1080/00401706.2015.1054435). *Technometrics*.
13. Shi, Drton, Han (2022). [On the power of Chatterjee's rank correlation (PDF)](https://arxiv.org/pdf/2008.06820). *Biometrika*.
14. Simon e Tibshirani (2014). [Comment on "Detecting novel associations in large data sets" by Reshef et al. (PDF)](https://arxiv.org/pdf/1401.7645). *arXiv:1401.7645*.
15. Reshef, Reshef, Mitzenmacher, Sabeti (2014). [Cleaning up the record on the maximal information coefficient and equitability](https://www.pnas.org/doi/10.1073/pnas.1408920111). *PNAS* 111(33):E3362-E3363.
16. Reshef, Reshef, Finucane, Sabeti, Mitzenmacher (2016). [Measuring dependence powerfully and equitably (PDF)](https://jmlr.csail.mit.edu/papers/volume17/15-308/15-308.pdf). *JMLR* 17(211):1-63.
