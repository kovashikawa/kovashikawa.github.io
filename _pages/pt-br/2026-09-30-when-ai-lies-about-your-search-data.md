---
toc: true
toc_sticky: true
mathjax: true
author_profile: true
layout: single
locale: pt-BR
language_pair: when-ai-lies-about-your-search-data
permalink: /pt-br/ai/when-ai-lies-about-your-search-data/
localized_post: true
no_metadata: true
date: 2026-09-30 13:52:00 +0200
title: Quando a IA mente sobre os seus dados de busca
description: 'A versão longa da minha palestra no Search Central Live Deep Dive: por que o erro perigoso da IA é o fluente e como pedir que cada número mostre de
  onde veio.'
excerpt: 'A versão longa da minha palestra no Search Central Live Deep Dive: por que o erro perigoso da IA é o fluente e como pedir que cada número mostre de onde
  veio.'
toc_label: Neste texto
---

Em 30 de setembro, dei uma lightning talk de sete minutos no Google Search Central Live Deep Dive Europe 2026, em Barcelona. Em sete minutos cabe o argumento, mas não cabem os artigos, os casos de borda, nem mais do que uma frase sobre a vez em que o nosso próprio agente quebrou. Este post é a versão longa.

"Mentir" está no título da palestra e é um atalho meu. Um modelo não tem intenção, mas o leitor é enganado do mesmo jeito. O problema central é simples de enunciar: um modelo de linguagem entrega um número plausível, não necessariamente um número correto, e a tela fica idêntica nos dois casos. Na FUSE, não aceitamos a palavra do modelo quando se trata de um número. Pedimos que cada número mostre de onde veio.

## Uma frase plausível com o verbo errado

Imagine um chatbot resumindo a exportação do relatório de desempenho do Search Console do mês passado:

> "12.480 cliques orgânicos em agosto."
>
> "A posição média melhorou, subindo de 8,2 para 9,1."

A primeira afirmação bate com a exportação. A segunda junta dois números corretos com o verbo errado. O Google define posição como ["uma classificação relativa da posição do seu link no Google, em que 1 é a posição mais alta"](https://support.google.com/webmasters/answer/7042828), calculada como a média da posição em cada impressão. Por isso, ir de 8,2 para 9,1 significa que o site apareceu, em média, mais longe do topo. "Subindo" é escorregadio até entre quem trabalha com isso: o próprio [guia do gráfico de bolhas](https://developers.google.com/search/docs/monitor-debug/bubble-chart-analysis) do Google coloca o 1 no topo do gráfico e fala da posição média de uma consulta mal posicionada que "sobe". Leia "subindo" de um jeito ou de outro, e "melhorou" continua errado.

Duas ressalvas, porque o pessoal do Search Console vai levantá-las.

Primeira: uma posição média pior não é automaticamente uma má notícia. A posição só é registrada quando há uma impressão, então um site que começa a aparecer para consultas novas, em posições mais baixas, pode ver o número da posição média aumentar enquanto ganha visibilidade. A ajuda do Google chama a posição de ["uma métrica complexa que pode ser enganosa se você não entender as sutilezas"](https://support.google.com/webmasters/answer/7042828) e [recomenda](https://support.google.com/webmasters/answer/17010961) dar mais atenção às tendências de impressões e cliques. O erro do exemplo é a palavra que indica a direção, não um julgamento de negócio.

Segunda: não estou afirmando que modelos de ponta cometem exatamente esse erro com frequência. Um modelo forte, configurado para raciocinar bastante, pode muito bem percebê-lo. O interessante não é a frequência. É a cara que a falha tem quando acontece: fluente, confiante e silenciosa.

Pascal tem uma frase para isso. Em uma nota intitulada "Langage", nos *Pensées* (Brunschvicg 27, Lafuma 559), ele compara escritores que forçam as palavras em antíteses bem-arrumadas a construtores que acrescentam janelas falsas por simetria. Na versão de Rudolf Arnheim em *Entropy and Art*: "their rule is not to speak right but to make right figures", ou seja, a regra deles não é falar certo, mas fazer figuras certas. Pascal falava de figuras de linguagem. Em inglês, "figures" também significa números, um sentido que ele nunca pretendeu, e lida assim a frase descreve o exemplo com exatidão. Os números, 8,2 e 9,1, estavam certos. A fala, não. "Melhorou" é uma janela falsa: está ali pela forma da frase, sem nada por trás. O comentário do próprio Arnheim, logo antes da citação, é o melhor resumo do problema em uma linha que conheço: "A forma pode ser bastante ordenada e ainda assim enganosa, porque sua estrutura não corresponde à ordem que ela representa."

## Por que fluente e errado é o padrão

Isso não é uma esquisitice de um modelo específico. Em parte, vem de como os modelos são treinados e avaliados.

O treinamento e a avaliação ["recompensam o chute em vez do reconhecimento da incerteza"](https://arxiv.org/abs/2509.04664). Funciona como uma prova de múltipla escolha: um chute pode pontuar, uma resposta em branco nunca pontua. O feedback humano pode empurrar na mesma direção. As pessoas, e os modelos de preferência treinados com as avaliações delas, [às vezes preferem uma resposta convincente a uma correta](https://arxiv.org/abs/2310.13548), e quando a OpenAI [reverteu uma atualização do GPT-4o](https://openai.com/index/sycophancy-in-gpt-4o/) que tinha ficado concordante demais, ela [escreveu](https://openai.com/index/expanding-on-sycophancy/) que o feedback dos usuários "às vezes pode favorecer respostas mais concordantes".

Modelos mais capazes ajudam, mas capacidade não é confiabilidade. No [AA-AnalystAgent](https://artificialanalysis.ai/articles/aa-analyst-agent), um benchmark de tarefas difíceis de analista, o melhor modelo no lançamento teve média de 64% em uma única tentativa, mas acertou todas as cinco tentativas em apenas 54% das tarefas. E quando uma tarefa deixa uma definição de fora, os agentes muitas vezes não perguntam. No [Ambig-DS](https://arxiv.org/abs/2605.09698), modelos que não foram informados sobre qual métrica otimizar muitas vezes falharam em silêncio: escolheram uma plausível, mas errada, ou entregaram um baseline.

Nada disso significa que os modelos mentem. Parte do sinal recompensa parecer certo, e uma janela de chat exibe uma resposta certa e uma errada exatamente da mesma forma.

## Erros viajam, correções não

Antes da FUSE, passei mais de três anos em um hedge fund construindo modelos de previsão de inflação, com muitos dados do Eurostat e alguns do Office for National Statistics (ONS), do Reino Unido, pelo caminho. O que ficou comigo é que um número de inflação é um insumo. Ele alimenta previsões, posições e limites de risco, e nada do que vem depois volta para reler a fonte.

O ONS deu um exemplo claro depois que eu já tinha saído. Em 21 de maio de 2025, publicou a taxa anual de inflação do CPI de abril em 3,5%. Em 5 de junho, [informou](https://www.ons.gov.uk/news/statementsandletters/vehicleexcisedutyimpactonconsumerpriceinflation) que dados incorretos do imposto sobre veículos, vindos do Departamento de Transportes, tinham superestimado a taxa em 0,1 ponto percentual, então o número correto era 3,4%. Em linha com sua política vigente, o ONS não alterou o número publicado. Sua [política atual de revisões](https://www.ons.gov.uk/economy/inflationandpriceindices/articles/revisionsandcorrectionoferrorspoliciesforconsumerpriceinflationstatistics/december2025) explica por quê: títulos públicos indexados (index-linked gilts), aposentadorias, tarifas de trem e contratos comerciais dependem dos números publicados. O RPI também ficou 0,1 ponto percentual alto demais, 4,5 em vez de 4,4, e é o RPI que define os pagamentos dos títulos públicos indexados britânicos. Um economista do Deutsche Bank que havia previsto 3,4 [disse à Reuters](https://www.reuters.com/world/uk/uk-car-tax-error-overstated-inflation-by-10-basis-points-ons-says-2025-06-05/) que "muitos clientes perderam muito dinheiro". O ONS admitiu o erro cerca de duas semanas depois, e o número oficial de abril continua sendo 3,5.

Os dados de busca têm o mesmo formato. Uma posição média vira uma linha em um relatório, o relatório vira um orçamento, e o orçamento vira uma decisão. Ninguém nessa cadeia volta às linhas.

Os agentes acrescentam um argumento de acúmulo, com ressalvas. A ilustração de sempre é multiplicativa: se $n$ etapas precisam dar certo e cada uma dá certo com probabilidade $p$, a execução inteira dá certo com probabilidade $p^n$, e com $p = 0.99$ isso cai para cerca de metade em $n = 69$ ($0.99^{69} \approx 0.4998$). É a versão por etapa do argumento $(1-e)^n$ que Yann LeCun [fez por token](https://www.linkedin.com/posts/yann-lecun_i-have-claimed-that-auto-regressive-llms-activity-7045908925660950528-hJGk), e pressupõe etapas independentes e nenhuma recuperação. Cadeias reais quebram essa premissa nos dois sentidos. Um modelo popular de falha de agentes, com taxa de risco constante, foi [revisado pelo próprio autor em 2026](https://www.tobyord.com/writing/hazard-rates-for-ai-agents-decline) depois que uma reanálise concluiu que as taxas de risco caem ao longo da tarefa: tarefas longas vão melhor do que o modelo simples prevê, e tarefas curtas das quais se exige alta confiabilidade vão pior. Três achados empíricos importam mais:

- **Autocondicionamento.** Os modelos [ficam mais propensos a errar](https://arxiv.org/abs/2509.09677) quando seus próprios erros anteriores estão no contexto. Os modelos de raciocínio testados resistiram ao efeito.
- **Bola de neve.** Depois que se compromete com uma resposta errada, um modelo [pode passar a justificá-la](https://proceedings.mlr.press/v235/zhang24ay.html) com afirmações que ele mesmo apontaria como erradas se fosse perguntado sobre elas separadamente. O GPT-4 identificou sozinho 87% dessas afirmações.
- **Números viram prosa.** Em [um estudo de 2026](https://arxiv.org/abs/2608.14588), erros numéricos plantados no começo de um pipeline financeiro de quatro agentes já tinham virado narrativa na última etapa, e a detecção do GPT-4o caiu de 72% para 51%. Conferir em cada passagem de bastão deixou 16% dos erros vivos, contra 58% com uma única checagem no final.

A conclusão prática: confira o número enquanto ele ainda é um número.

## O que aconteceu com o nosso próprio agente em janeiro

Aprendemos a outra metade da lição sobre contexto do jeito difícil: o que falta no contexto de um agente importa tanto quanto o que está nele. Por volta da virada do ano, uma refatoração dividiu o nosso agente de Search Console em duas etapas: buscar e depois analisar. O prompt com que ele rodava em janeiro dizia, em parte:

```
Your script's ONLY job is to retrieve the right data. Keep it simple:
[...]
DO NOT add any of these - they are handled automatically by the system:
- Summary calculations (totals, averages, percentages)
[...]
- CTR calculations or conversions
```

Em português: o ÚNICO trabalho do script é buscar os dados certos, mantendo tudo simples. NÃO deve acrescentar cálculos de resumo (totais, médias, porcentagens) nem cálculos ou conversões de CTR, porque o sistema cuida disso automaticamente.

O mesmo prompt pressupunha que uma etapa posterior iria "gerar um resumo detalhado com insights". Essa etapa não existia. As perguntas mais difíceis também seguiam por um caminho que não carregava mais a referência de campos nem os exemplos resolvidos. As linhas que ele buscava eram reais. A análise construída em cima delas tinha perdido o contexto de que precisava.

A primeira correção foi mais código, uma etapa de análise separada, e ela não se sustentou. A correção que funcionou quase não envolveu código: deixamos o script voltar a calcular e devolvemos o contexto, a referência de campos e mais exemplos resolvidos. A lição cabe em uma linha: o cérebro de um agente de IA está no contexto, não no código. Um detalhe diz muito. O prompt de janeiro apresentava `df['ctr_pct'] = df['ctr'] * 100` como exemplo de script complicado demais. Hoje, a mesma linha é o exemplo resolvido da regra número um das regras de Search Console do agente, que diz que CTR é uma fração, não uma porcentagem.

Restaurar o contexto restaurou a qualidade da análise. Só o contexto não torna a saída verificável, então construímos um sistema em volta do modelo.

## Emet: uma regra, três proteções

O Emet, da palavra hebraica para verdade, roda no tráfego de produção da FUSE. Ele se apoia em uma regra: um modelo nunca corrige a própria prova. O trabalho se divide em três proteções.

### 1. Declarar: todo número ganha um recibo

Quando o agente apresenta números vindos dos dados de uma ferramenta, ele é instruído a terminar a resposta com um recibo estruturado, que é removido do texto que o leitor vê. Cada entrada traz o valor como foi escrito, a métrica, de onde ele veio e, no caso de um número derivado, a fórmula:

```
ctr                2.42%    linha ctr 0.0242, vinda da API
ctr_rel_change    +14.7%    (0.0242 - 0.0211) / 0.0211 * 100
```

A segunda linha também é uma pequena lição sobre a escolha das palavras. Um CTR que vai de 2,11% para 2,42% tem uma variação relativa de 14,7% e uma variação absoluta de 0,31 ponto percentual, e uma resposta que diz "o CTR subiu 14,7%" deveria dizer a qual das duas se refere.

### 2. Verificar: código simples, sem modelo

Todo número que o modelo diz ter lido em uma ferramenta de dados é conferido com a saída da ferramenta salva no momento em que a resposta foi escrita. Não com a palavra do modelo, nem com uma consulta nova: as fontes mudam (os dados mais recentes do Search Console [podem ser preliminares](https://support.google.com/webmasters/answer/7576553)), e a pergunta aqui é se o modelo foi fiel às evidências que tinha.

A questão de design é o quão perto conta como igual. Uma tolerância percentual fixa cresce com o número: 5% de 10.000 cliques são 500 cliques de folga. O Emet não usa isso. A tolerância vem de como o número foi escrito. "12.480" precisa bater até o último clique, enquanto "12 mil" só se compromete com os milhares, então qualquer valor que arredonde para 12 mil pode bater. Um número escrito de forma vaga demais para provar grande coisa não ganha um sinal de verificado por cair em algum lugar perto da verdade. É a mesma regra que os metrologistas usam para uma leitura digital ([GUM](https://www.iso.org/sites/JCGM/GUM/JCGM100/C045315e-html/C045315e_FILES/MAIN_C045315e/AF_e.html), F.2.2.1) e que os relatórios financeiros usam para fatos arredondados ([XBRL Calculations 1.1](https://www.xbrl.org/Specification/calculation-1.1/REC-2023-02-22/calculation-1.1-REC-2023-02-22.html), seção 5.2.3).

Ele também nunca adivinha unidades. A API do Search Console devolve o CTR como uma fração de 0 a 1, enquanto o relatório mostra uma porcentagem, e um comparador não consegue distinguir uma fração de um erro de cem vezes se a unidade não estiver escrita. Por isso, uma divergência nunca é convertida em correspondência às escondidas.

Se não bate, não ganha o sinal de verificado.

### 3. Julgar e depois anotar

A checagem em código simples cobre os números. Muito do que engana está nas palavras em volta deles: direções, rankings, comparações. Para essas, um modelo extrai as afirmações factuais em que a resposta se apoia (valores, direções, rankings, contagens e datas), e um segundo modelo, escolhido de um provedor diferente daquele que escreveu a resposta, avalia cada afirmação em relação às linhas salvas como sustentada, imprecisa ou não sustentada. Se a afirmação indica a direção errada, os dados não a sustentam.

O provedor diferente não é enfeite. Modelos usados como juízes [reconhecem e favorecem o que eles mesmos geraram](https://arxiv.org/abs/2404.13076), e [um painel de modelos de famílias diferentes](https://arxiv.org/abs/2404.18796) mostrou menos viés intramodelo do que um único juiz grande. Nós rodamos um avaliador, não um painel. O que tiramos dos dois artigos é mantê-lo fora da família de quem escreveu.

Como o avaliador também é um modelo de linguagem, ele propõe em vez de sobrescrever: uma afirmação não sustentada recebe uma correção no painel de verificação abaixo da resposta, com o original riscado, o texto corrigido e o motivo, a um clique de distância. O texto da resposta em si nunca é alterado. Isso roda em segundo plano, então a resposta não fica parada enquanto é conferida.

## O que ele não faz

- **Ele confere a fidelidade às linhas, não a verdade das linhas.** O Emet não teria pegado o erro do ONS, porque o próprio insumo estava errado. Esse é um problema de outra camada.
- **As correções são propostas.** Elas ficam abaixo da resposta, e a resposta nunca é reescrita.
- **Um número que o modelo nunca declara nunca chega à checagem determinística.** Fechar essa lacuna é o próximo passo.

## A parte que você pode roubar

Parte disso funciona sem nenhum pipeline. A semântica das métricas é contexto, não código, e um modelo só pode usar o contexto que você dá a ele. Para o Search Console, quatro linhas cobrem as armadilhas mais comuns:

```
position  1 é o topo. Um número maior fica mais abaixo.
ctr       a API devolve de 0 a 1; o relatório mostra porcentagem. Mantenha as duas formas.
clicks    não são sessões. Search Console não é GA4.
combinar  some cliques e impressões. Nunca tire a média de CTR ou posição
          entre linhas: CTR = total de cliques / total de impressões, e
          a posição é ponderada pelas impressões.
```

Cada linha se apoia na documentação do próprio Google: [posição](https://support.google.com/webmasters/answer/7042828), [CTR na API](https://developers.google.com/webmaster-tools/v1/searchanalytics/query) e [cliques versus sessões](https://developers.google.com/search/docs/monitor-debug/google-analytics-search-console) ("Cliques e sessões são calculados de forma diferente").

Escreva essas linhas uma vez, em um lugar onde o seu assistente vá encontrá-las. No Claude, cole-as em um chat e peça que ele as transforme em uma [skill](https://support.claude.com/en/articles/12512180-use-skills-in-claude): uma ficha de receita que ele puxa quando aparece uma exportação do Search Console. As skills precisam da execução de código ativada, e [Agent Skills](https://agentskills.io) é um formato aberto que outras ferramentas também leem. As instruções de projeto funcionam mais como um post-it que ele lê em todo chat. No Gemini, as instruções de um Gem fazem o mesmo trabalho, assim como as instruções personalizadas no ChatGPT.

Um hábito não exige configuração nenhuma: peça as linhas de origem de cada número e compare com uma exportação que você mesmo baixou. Perguntar ao modelo se ele acertou é deixar que ele corrija a própria prova.

## Deixe as costuras à mostra

Em uma anotação de diário de 1843, Kierkegaard admite que a vida precisa ser entendida para trás, mas adverte que ela precisa ser vivida para a frente. A geração é a metade que vai para a frente. Um modelo escreve um token depois do outro e, embora as linhas estejam no contexto o tempo todo, nada nesse processo volta para testar uma frase contra elas depois de escrita. A verificação precisa fornecer a outra metade, rastreando cada afirmação de volta às linhas em que ela se apoia.

Construir isso deslocou a minha confiança do modelo para as evidências. Me fez insistir que todo número que ele declara possa ser rastreado até uma linha, e que o leitor possa ver o que foi conferido.

## Leituras complementares

1. Kalai, Nachum, Vempala, Zhang (2025). [Why Language Models Hallucinate](https://arxiv.org/abs/2509.04664). *arXiv:2509.04664*.
2. Sharma et al. (2023). [Towards Understanding Sycophancy in Language Models](https://arxiv.org/abs/2310.13548). *ICLR 2024*.
3. OpenAI (2025). [Sycophancy in GPT-4o: what happened and what we're doing about it](https://openai.com/index/sycophancy-in-gpt-4o/) e [Expanding on what we missed with sycophancy](https://openai.com/index/expanding-on-sycophancy/).
4. Artificial Analysis (2026). [Announcing AA-AnalystAgent: an agentic benchmark for quantitative analysis on real-world spreadsheets and documents](https://artificialanalysis.ai/articles/aa-analyst-agent).
5. Stoisser, Boubnovski Martell, Boldsen, Märtens, Kitchen (2026). [Ambig-DS: A Benchmark for Task-Framing Ambiguity in Data-Science Agents](https://arxiv.org/abs/2605.09698). *arXiv:2605.09698*.
6. Sinha, Arun, Goel, Staab, Geiping (2025). [The Illusion of Diminishing Returns: Measuring Long Horizon Execution in LLMs](https://arxiv.org/abs/2509.09677). *ICLR 2026*.
7. Zhang, Press, Merrill, Liu, Smith (2024). [How Language Model Hallucinations Can Snowball](https://proceedings.mlr.press/v235/zhang24ay.html). *ICML 2024*.
8. Singh, Pawar (2026). [The Hallucination Snowball: Modeling Error Propagation as State Transitions in Multi-Agent LLM Pipelines](https://arxiv.org/abs/2608.14588). *FAGEN Workshop, ICML 2026*.
9. LeCun (2023). [Post no LinkedIn sobre LLMs autorregressivos](https://www.linkedin.com/posts/yann-lecun_i-have-claimed-that-auto-regressive-llms-activity-7045908925660950528-hJGk), 27 de março de 2023.
10. Ord (2026). [Hazard Rates for AI Agents Decline as a Task Goes On](https://www.tobyord.com/writing/hazard-rates-for-ai-agents-decline).
11. Panickssery, Bowman, Feng (2024). [LLM Evaluators Recognize and Favor Their Own Generations](https://arxiv.org/abs/2404.13076). *NeurIPS 2024*.
12. Verga et al. (2024). [Replacing Judges with Juries: Evaluating LLM Generations with a Panel of Diverse Models](https://arxiv.org/abs/2404.18796). *arXiv:2404.18796*.
13. JCGM (2008). [Evaluation of measurement data: Guide to the expression of uncertainty in measurement (GUM)](https://www.iso.org/sites/JCGM/GUM/JCGM100/C045315e-html/C045315e_FILES/MAIN_C045315e/AF_e.html), anexo F.2.2.1.
14. XBRL International (2023). [Calculations 1.1](https://www.xbrl.org/Specification/calculation-1.1/REC-2023-02-22/calculation-1.1-REC-2023-02-22.html), seção 5.2.3.
15. Office for National Statistics (2025). [Vehicle Excise Duty impact on Consumer Price Inflation](https://www.ons.gov.uk/news/statementsandletters/vehicleexcisedutyimpactonconsumerpriceinflation).
16. Ajuda do Google Search Console. [What are impressions, position, and clicks?](https://support.google.com/webmasters/answer/7042828)
17. Google Search Central. [Using Search Console and Google Analytics data for SEO](https://developers.google.com/search/docs/monitor-debug/google-analytics-search-console).
18. Pascal, *Pensées*, Brunschvicg 27 / Lafuma 559 ([texto e comentário](https://www.penseesdepascal.fr/XXIII/XXIII13-approfondir.php)). Arnheim, R. (1971). *Entropy and Art: An Essay on Disorder and Order*. University of California Press.
