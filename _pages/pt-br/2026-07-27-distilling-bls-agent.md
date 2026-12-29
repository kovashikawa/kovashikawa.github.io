---
classes: wide
toc: true
toc_icon: brain
last_modified_at: '2026-12-15'
layout: single
locale: pt-BR
language_pair: distilling-bls-agent
permalink: /pt-br/ai/projects/distilling-bls-agent/
localized_post: true
no_metadata: true
date: '2026-07-27'
title: A medição foi mais difícil que o modelo
description: Destilei um modelo de 1.7B em um agente que chama ferramentas do BLS. Seis erros de medição seguidos, uma armadilha na loss de validação que era um bug
  de configuração, uma correção que veio de mudar o que o modelo diz em vez de como ele treina e uma lição sobre o que acontece quando as falhas no teste e os requisitos
  de usabilidade se sobrepõem.
excerpt: Destilei um modelo de 1.7B em um agente que chama ferramentas do BLS. Seis erros de medição seguidos, uma armadilha na loss de validação que era um bug de
  configuração, uma correção que veio de mudar o que o modelo diz em vez de como ele treina e uma lição sobre o que acontece quando as falhas no teste e os requisitos
  de usabilidade se sobrepõem.
toc_label: Neste texto
---

## A ideia

Pegar o Qwen3-1.7B, dar a ele um conjunto de ferramentas de dados econômicos do
BLS e destilá-lo em um especialista pequeno o bastante para rodar em um M4 Mini.
Se eu perguntar "what happened to food prices since 2021?" (o que aconteceu com os
preços dos alimentos desde 2021?), ele deve emitir `get_series(series_id="CUUR0000SAF1",
start="2021")`.

O pipeline: 205 perguntas-semente escritas à mão sobre 82 conceitos econômicos, 229
exemplos de treino, LoRA no MLX, um adaptador de 67MB, seis ferramentas.

Essa parte funcionou. Tudo em que eu acreditava no início sobre *quão bem* funcionava
estava errado, de várias maneiras distintas, e para encontrar cada uma delas foi preciso
refutar a anterior. A medição foi mais difícil que o modelo. A correção, quando
finalmente veio, não foi um hiperparâmetro, e sim uma mudança no que eu pedia para o
modelo dizer.

## Ato 1: o número que não era real

A primeira rodada parecia limpa. A loss de treino caiu de 3,4 para 0,027. Quinze exemplos
separados para teste, 87% de acurácia. Corrigi alguns problemas nos dados, retreinei e
cheguei a 93%. O modelo base marcava mais ou menos zero. Pode lançar.

Então fiz uma revisão adversarial separada do pipeline, e nada disso sobreviveu.

**O conjunto de teste separado não estava separado.** Eu tinha dividido as sementes antes
de expandi-las, o que parece certo. Mas o expansor sorteava de pools compartilhados (uma
lista de IDs de séries, uma lista de termos de busca), sem levar em conta a que divisão a
semente pertencia. Assim, uma semente de treino e uma de teste podiam, de forma
independente, emitir linhas idênticas byte a byte. 34% do meu conjunto de validação
aparecia literalmente no treino. Pior, o próprio arquivo de avaliação estava desatualizado:
era o conjunto separado da *primeira* rodada, e o novo embaralhamento da segunda tinha
movido todas aquelas 15 perguntas para o treino. Os 93% foram medidos em dados de treino.

**A métrica era a metade fácil.** "Acurácia" significava *ele escolheu a ferramenta certa?*:
uma classificação em 6 classes. Se a chamada emitida estava mesmo correta, isso nunca foi
pontuado.

**Um nono dos rótulos estava errado.** Onze IDs de séries indicavam o conceito errado.
`CUUR0000SETG01` estava mapeado para "energy" (energia); o catálogo do BLS chama isso de
**airline fares** (passagens aéreas). `CUUR0000SAH1` era "housing" (habitação), mas significa
*shelter* (moradia); `CUUR0000SAM1` era "medical care" (cuidados médicos), mas significa
*medical care commodities* (produtos para cuidados médicos). Quatro IDs (`SAR1`, `SAC1`,
`SAS1`, `SEHA01`) não existem em nenhum catálogo do BLS. Eu os tinha inventado imitando o
padrão dos verdadeiros.

O número honesto, medido direito: **13,3% de correspondência exata.**

A lição que eu tiro não é "tome cuidado". É que *cada um desses bugs empurrou o número
para cima*. Ninguém investiga uma surpresa agradável com o mesmo afinco que uma
decepcionante, e essa assimetria é o problema inteiro.

## Ato 2: o que eu estava testando?

Corrigir o vazamento expôs um erro de design mais profundo.

A divisão deixava de fora *conceitos* inteiros. Se "medical care" aparecia só no conjunto
de teste, eu estava pedindo `CUUR0000SAM` sem ter ensinado esse mapeamento durante o
fine-tuning. Quatro dos onze itens pontuados caíam nessa categoria. Um modelo base até
poderia já conhecer um código, mas não era essa a pergunta que eu queria responder.

Eu queria saber se ele conseguia lidar com **formulações** novas de conceitos conhecidos:

- Cada conceito contribui com pelo menos uma formulação para o treino
- As formulações restantes vão para validação/teste
- O build **falha** se algum conceito ficar totalmente de fora do treino

Reescrevi os dados-semente como tabelas de conceitos (82 conceitos, cada um com 2+
formulações distintas) e adicionei asserções em tempo de build: todo ID de série precisa
existir no catálogo incluído no projeto, com 8.103 linhas, nenhum exemplo pode aparecer em
duas divisões, nenhum conceito pode faltar no treino. Asserções, não intenções. Duas delas
já dispararam comigo desde então.

## Ato 3: a descoberta

Com os dados limpos, varri checkpoints de 100 a 1400 iterações, planejando escolher a menor
loss de validação, como todo tutorial manda.

A loss de validação chegou ao mínimo na iteração 250 e subiu de forma constante depois
disso. Overfitting de manual. Mas eu também estava pontuando a acurácia real das chamadas
de ferramenta, e as duas discordavam violentamente:

| iter | loss de validação | correspondência exata |
|------|---------|-------------|
| 200 | **0,135** (mín.) | 37,2% |
| 400 | 0,135 | 65,1% |
| 600 | 0,147 | **90,7%** |
| 800 | 0,156 | 81,4% |
| 1000 | 0,169 | 88,4% |
| 1400 | 0,169 | 74,4% |

Parar no mínimo da loss de validação teria entregado um modelo de 37% em vez de um de 91%.
Escrevi isso como um achado: *a loss de validação é uma armadilha em tarefas de saída
estruturada.* Já tinha as citações prontas. Eu nem tinha verificado quais tokens estava
pontuando.

## Ato 4: refutando meu próprio achado

Antes de publicar, verifiquei um número que eu nunca tinha olhado: a razão entre o tamanho
da resposta gerada e o tamanho do prompt.

```
mean prompt tokens     : 134
mean completion tokens :  19
generation ratio       : 0.141
```

Cada linha de treino carregava um prompt de sistema de ~120 tokens, idêntico byte a byte em
todo o conjunto de dados, e uma chamada de ferramenta de ~19 tokens. E eu estava treinando
com a loss do prompt **sem máscara**.

**Cerca de 88% dos tokens estavam no prompt.** Isso inclui a pergunta, não só o preâmbulo
fixo. Originalmente eu chamei isso de 87,7% do gradiente. Eu não tinha medido gradientes.
Contagens de tokens não me dizem que parcela da loss ou do gradiente veio do prompt.

Eu estava calculando a média da loss sobre um prompt longo e quase todo repetido e uma
chamada curta. Queria ver o que acontecia se eu pontuasse só a chamada.

Isso está documentado. Huerta-Enochian e Ko (2024) encontraram um efeito estatisticamente
significativo do peso da loss do prompt especificamente em dados com respostas curtas, e o
passo a passo de Vaughn sobre o mesmo fenômeno em um conjunto de dados de múltipla escolha
(razão de geração de 0,01) relata que parar no mínimo da loss de validação da sequência
completa resulta em 53% de acurácia enquanto a loss da resposta ainda está caindo. Reproduzi
um modo de falha conhecido e o confundi com uma descoberta.

Então mascarei o prompt e rodei de novo. Previsão: a loss de validação deveria voltar a
acompanhar a acurácia.

| iter | loss de validação (com máscara) | correspondência exata |
|------|------------------|-------------|
| 200 | 0,046 | 62,8% |
| 400 | 0,028 | 86,0% |
| 600 | **0,027** (mín.) | **90,7%** |
| 800 | 0,028 | 90,7% |

| | sem máscara | com máscara |
|---|---|---|
| escolha pelo mínimo da loss de validação | 37,2% | 86,8% |
| melhor checkpoint disponível | 90,7% | 88,4% |
| **penalidade por confiar na loss de validação** | **~50 pts** | **1,6 pts** |

Na varredura com máscara, o mínimo da loss coincidiu com um pico de acurácia. Também mudei
o formato de entrada, então isso não foi um teste isolado do mascaramento.

Mudar para dados em formato de chat, para permitir o mascaramento, corrigiu outras duas
coisas que eu vinha carregando sem notar: o template de chat do Qwen3 emite um bloco
`<think></think>` vazio, que é o mecanismo *de verdade* do modo sem raciocínio; eu vinha
pedindo isso em inglês no prompt de sistema, o que não é a mesma coisa. A mudança também
removeu um espaço perdido antes de cada chamada de ferramenta, que fazia o alvo de treino
ser tokenizado de um jeito diferente de tudo o que um caminho de inferência produziria.

## Ato 5: o que realmente importava

Este é o resultado com que eu deveria ter começado, e é o menos empolgante.

Eu vinha citando 90,7%. Para verificar a reprodutibilidade, retreinei com três seeds
aleatórias diferentes, sem mudar mais nada:

| seed | correspondência exata |
|---|---|
| 0 | 76,7% |
| 1 | 81,4% |
| 2 | **90,7%** |
| 3 | 88,4% |

**Média de 84,3%, desvio padrão de 6,4 pontos, amplitude de 14 pontos.**

90,7% não era o resultado. Era o melhor de quatro sorteios. Com um conjunto de dados desse
tamanho, uma única execução não diz quase nada, e todas as comparações que eu tinha feito
(incluindo uma em que concluí que uma correção nos dados havia causado uma regressão de 14
pontos) estavam dentro do ruído. Aquela "regressão" era a seed 0 caindo na ponta de baixo
da distribuição. Quase reverti uma correção certa por causa disso.

Depois das correções de configuração (mascaramento do prompt, todas as 28 camadas em vez de
16, rank 16, agendamento cosseno com warmup), em três seeds:

**Média de 88,4%, desvio padrão de 4,0.** Média melhor, dispersão menor e um sinal de
validação que agora aponta para o lado certo.

## Um interlúdio sobre medição

O fine-tuning com poucos dados tem uma ergonomia de medição terrível. Quase todo erro neste
projeto foi um erro de *medição*, não de modelagem:

1. Um conjunto de teste que não estava separado
2. Uma métrica que pontuava a metade fácil da tarefa
3. Rótulos errados, mas cheios de confiança
4. Um teste que pedia coisas nunca ensinadas
5. Uma loss que incluía um prompt em grande parte repetido
6. Números de uma única execução com 14 pontos de dispersão
7. Rótulos de referência em formato desatualizado, marcando respostas certas como erradas

A curva de loss não me disse qual desses erros eu tinha cometido. O último deixou o número
tão ruim que quase abandonei uma boa ideia.

## Ato 6: a parte que os hiperparâmetros não resolviam

O trabalho de configuração levou os 84% a 88% e empacou. Todas as falhas restantes eram
confusões entre códigos irmãos quase idênticos: `CUUR0000SAF11` (alimentação no domicílio) e
`CUUR0000SAF1` (alimentação), `CUUR0000SAM` (cuidados médicos) e `CUUR0000SEMD` (serviços
hospitalares). Isso não é bug. É a cara que tem, na margem, memorizar um livro de códigos
nos pesos, e nenhuma taxa de aprendizado resolve.

Eu estava treinando um modelo de 1.7B para lembrar strings opacas de 13 caracteres, em que
um deslize de um caractere busca, em silêncio, outra série econômica. Tabelas de consulta
não pertencem aos pesos. Então, antes de escrever isso como opinião, eu medi.

### Medindo a alternativa

Primeiro, uma correção no meu próprio enquadramento. Eu vinha dizendo que o catálogo tem
8.103 séries e que, portanto, a memorização cobre 0,4% dele. Esse número engana. O catálogo
é, na verdade, **400 itens distintos repetidos em ~20 combinações de área e ajuste
sazonal**. "Housing" corresponde a 120 títulos porque o mesmo conceito aparece para a média
das cidades dos EUA, Nordeste, Nova Inglaterra, Chicago, com e sem ajuste sazonal.

Restringindo ao namespace que todas as minhas sementes de fato usam (média das cidades dos
EUA, sem ajuste sazonal): o corpus tem **400 linhas, e o nome do item é uma chave única**.
Isso muda o problema: não são 8.103 códigos para memorizar, e sim 400 itens bem nomeados
para *consultar*. Ainda é 11x mais do que os 35 que eu tinha condições de ensinar, mas é um
tipo de problema completamente diferente.

Medi o BM25 nas **32 de 43 perguntas com um ID de série do CPI**. O índice inclui os 400
nomes do CPI e cinco séries sobre o mercado de trabalho. As outras 11 perguntas não estão nesta comparação.
Não há série do CPI para recuperar em uma pergunta como "What BLS surveys are available?"
(Quais pesquisas do BLS estão disponíveis?)

| consulta | recall@1 | recall@5 |
|---|---|---|
| oráculo (o próprio nome do item de referência) | **100%** | 100% |
| **a pergunta crua do usuário, sem modelo nenhum** | **84,4%** | **93,8%** |

Originalmente, comparei os 84,4% com a correspondência exata do modelo em todas as 43
perguntas. Isso foi um erro. O BM25 colocou a série certa em primeiro lugar em 27 de 32 e
entre as cinco primeiras em 30 de 32. Ele não precisava escolher uma ferramenta nem extrair
uma data.

Estes são os dois erros no **recall@5**, não os únicos erros no recall@1:

```
want  Medical care                          from "Show me healthcare CPI..."
want  Owners' equivalent rent of primary…   from "What did OER do between…"
```

Os dois são lacunas de vocabulário: "healthcare" (saúde) e "OER" não aparecem nos nomes
oficiais dos itens. Então o passo óbvio é fazer o modelo reescrever as palavras do usuário
no vocabulário do catálogo e deixar a recuperação fazer a consulta. Muito mais fácil do que
emitir de memória um código de 13 caracteres, se o modelo conseguir achar as palavras certas.

Também testei isso, e ainda não funciona:

| origem da consulta | recall@1 | recall@5 |
|---|---|---|
| oráculo (nome do item de referência) | 100% | 100% |
| **pergunta crua, sem modelo nenhum** | **84,4%** | **93,8%** |
| Qwen3-1.7B base reescreve a pergunta | 75,0% | 84,4% |
| **meu modelo com fine-tuning a reescreve** | **62,5%** | 71,9% |

Todo modelo na cadeia *piora* a recuperação. O modelo base degrada consultas boas.
Perguntado sobre "tuition, other school fees, and childcare" (mensalidades, outras taxas
escolares e cuidados infantis), que é literalmente o nome oficial do item, ele, muito
prestativo, reescreve para "Education expenses" (despesas com educação). Perguntado sobre
OER, ele expande a sigla para "Educational Resources (OER)" (recursos educacionais), que é
um termo real de uma área totalmente diferente.

Meu modelo com fine-tuning é pior ainda, e o motivo é a parte interessante. Quando peço uma
expressão de busca, ele emite IDs de séries:

```
"What did education and communication prices do…"  →  CUUR0000SAEDECU01
"Show me tuition and childcare CPI…"               →  CUUR0000SEEB
"Show me healthcare CPI…"                          →  search_phrase:CUUR0000SEMD Healthcare
```

Ele se especializou tanto em emitir códigos que não consegue mais parafrasear. Repare na
segunda linha: `CUUR0000SEEB` é a *resposta correta*. O modelo conhece o mapeamento. Só não
consegue expressá-lo de uma forma que o recuperador possa usar, porque o índice é feito de
nomes de itens e ele só fala em IDs.

Esse é um resultado negativo útil. Significa que não dá para acoplar a recuperação a este
adaptador: o fine-tuning de memorização destruiu exatamente a capacidade de que a
recuperação depende. O sistema de duas etapas precisa ser treinado a partir do modelo base,
com traces que incluam a etapa de busca, e o alerta da Anthropic sobre modelos pequenos e
formulação de consultas agora é algo que medi nos meus próprios dados, em vez de só citar.

### Ato 7: a correção era o formato de saída

O ecossistema de agentes convergiu para a recuperação em um problema estruturalmente
idêntico, um nível acima. O Hermes Agent, o mcp-sieve e vários plugins de roteamento de
ferramentas substituem "carregar o esquema de todas as ferramentas" por uma ponte
`search` → `describe` → `call`. As avaliações de MCP da Anthropic mostram a acurácia
*melhorando* quando as ferramentas são carregadas sob demanda (49% → 74% no Opus
4), porque catálogos grandes causam paralisia de decisão.

O gargalo deles é ter ferramentas demais. O meu eram 400 valores em um único argumento.
Então eu estava prestes a construir o sistema de duas etapas quando notei que dava para
obter a maior parte do benefício mudando uma coisa só: **o que se pede para o modelo emitir.**

```
get_series(series_id="CUUR0000SAF11")   →   get_series(item="Food at home")
```

O modelo diz o nome do item. Dentro daquele namespace, um nome completo do catálogo
identifica uma única série. Isso não quer dizer que seja seguro usar um nome parcial, nem
que um nome válido seja aquele que o usuário tinha em mente.

Achei que o modelo teria mais facilidade para distinguir *Food at home* de *Food* do que
`SAF11` de `SAF1`.

Cinco seeds, as mesmas 43 formulações separadas para teste:

| formato do alvo | exata | dp |
|---|---|---|
| `get_series(series_id="CUUR0000SAF11")` | 88,8% | 3,0 |
| `get_series(item="Food at home")` | 92,1% | 1,3 |
| **+ resolvedor ciente da hierarquia** | **94,4%** | **1,3** |

Mudar o alvo respondeu por 3,3 pontos da diferença observada. O resolvedor acrescentou
outros 2,3. São diferenças nas mesmas perguntas, não um teste de significância para
pedidos novos.

{% include bls-progression.html %}

O resolvedor antigo escolhia o nome mais curto que começasse com as palavras que eu dava a
ele. Eu queria que "tobacco" (tabaco) encontrasse *Tobacco and smoking products*. Depois
removi essa regra e o fallback por substring. Um nome curto não é necessariamente uma
categoria-pai.

Duas falhas continuavam aparecendo: "healthcare" e "OER". Eu já tinha visto as duas no
conjunto de teste quando comecei a trabalhar nos aliases.

**E a primeira execução deste experimento registrou 23,3%.** Uma regressão catastrófica que
teria matado a ideia. Era um bug de pontuação: o arquivo de teste separado ainda guardava o
`series_id` cru, enquanto o modelo agora emitia nomes de itens, então toda resposta
*correta* era marcada como errada. Percebi porque 10 de 43 passaram, e exatamente 10 itens
de teste não têm ID de série. Passei a renderizar a chamada esperada com o formatador do
treino. Agora verifico se ela leva de volta ao rótulo original, independentemente do
resolvedor.

Essa é a segunda regressão fantasma deste projeto. Nas duas vezes o número dizia "sua
mudança quebrou isso" e nas duas vezes o que estava quebrado era o número.

Uma observação sobre as alegações de "100% de acurácia" que circulam no ecossistema de
roteamento de ferramentas: eu li. Uma é de 10 em 10 casos de teste. Outra é de 100% em dados
sintéticos de validação gerados do mesmo jeito que os dados de treino. As duas são da mesma
espécie de número que os meus 93% originais. Copie a arquitetura; não cite os benchmarks.

### Ato 8: a tabela de aliases

As duas falhas eram "healthcare" → *Medical care* e "OER" → *Owners' equivalent rent*. Eu
disse que ia deixá-las como estavam. Depois lancei a tabela de aliases.

O número, com os mesmos cinco adaptadores e sem tocar no modelo:

| | exata | dp |
|---|---|---|
| com fine-tuning, nomes de itens | 94,4% | 1,3 |
| + tabela de aliases no resolvedor | 96,7% | 1,3 |

Os +2,3 pontos vieram inteiros de `healthcare`. Adicionei o alias sabendo que era uma falha
no teste. Originalmente, coloquei esse resultado em uma nota de rodapé e tratei os 94,4%
como limpos. Àquela altura, eu também já tinha usado as mesmas perguntas para orientar
mudanças anteriores. Os dois números descrevem o sistema em exemplos que eu conhecia.

A tensão é que `healthcare` é, ao mesmo tempo, o sinônimo mais óbvio que um usuário real
digita e uma das minhas duas falhas conhecidas no teste. Omiti-lo de um resolvedor voltado
para o usuário, só para proteger um benchmark, seria absurdo. Então nenhuma opção era, ao
mesmo tempo, a mais útil e a mais limpa possível.

OER continua falhando. O modelo emite `item="Education and communication"`, uma alucinação
que o resolvedor não consegue consertar. É um erro do modelo, não uma lacuna de vocabulário,
e um alias não ajuda em nada.

## O que o resolvedor nunca viu

Testei três perguntas com o adaptador salvo:

- "Show me energy CPI from 2023 to 2024." (Mostre o CPI de energia de 2023 a 2024.)
- "Show me energy CPI in Chicago from 2023 to 2024." (Mostre o CPI de energia em Chicago de 2023 a 2024.)
- "Show me energy prices excluding gasoline from 2023 to 2024." (Mostre os preços de energia, excluindo gasolina, de 2023 a 2024.)

As três produziram a mesma chamada:

```python
get_series(item="Energy", start="2023", end="2024")
```

Se eu passar `Energy in Chicago` para o resolvedor antigo, ele escolhe, em silêncio, a média
dos EUA. Posso corrigir isso recusando correspondências parciais. Mas aqui o modelo já tinha
descartado Chicago. Nenhuma mudança na tabela de consulta conseguiria recuperar isso.

Adicionei uma verificação opcional que compara uma chamada `get_series` proposta com a
pergunta original. Ela aceita um conjunto restrito de formulações com um nome literal do CPI
e anos correspondentes. Caso contrário, quem chamou precisa perguntar. Ela deixou passar a
primeira pergunta e barrou as outras duas. Nas 24 perguntas originais de `get_series`,
aceitou 14 e encaminhou 10 para confirmação. Usei algumas dessas formulações para escrever a
verificação, então isso é uma medida de cobertura em exemplos conhecidos, não uma garantia
de segurança.

Também conferi dois pedidos com a API do BLS ao vivo. Para energia e passagens aéreas, os
resultados do MCP bateram com as 24 observações mensais de cada série, de 2023 e 2024,
que busquei diretamente pelo ID. Isso verifica o caminho para esses pedidos. Não valida toda
resposta que o modelo pode produzir.

## O que eu faria diferente

**Verificar quais tokens contribuem para a loss.** Em respostas curtas, eu compararia
execuções com e sem máscara antes de confiar em uma regra de parada.

**Relatar uma distribuição, não uma execução.** Três seeds no mínimo, cinco se a diferença
importar. Com n=43 e um desvio padrão de cerca de 6 pontos, um único número quase não tem
significado. Se você só roda de novo os resultados de que não gosta, vai publicar
sistematicamente os seus sorteios mais afortunados.

**Escrever asserções, não intenções.** "As divisões são disjuntas" é uma alegação. Um build
que falha quando elas não são é uma garantia. O meu agora se recusa a rodar se algum ID de
série não estiver no catálogo, se algum exemplo aparecer duas vezes, se algum conceito
faltar no treino ou se algum rótulo mencionar datas que a pergunta não menciona.

**Escolher a divisão de acordo com a pergunta.** Formulações novas e conceitos novos testam
coisas diferentes. Só testei as primeiras na comparação final.

**Medir a linha de base na mesma tarefa.** Para busca, compare o primeiro ID nas mesmas
perguntas de CPI. Para chamadas de ferramenta, pontue a função e os argumentos.

**Depois de ler as suas falhas no teste, não dá para desler.** As opções honestas diminuem.
Se você está construindo algo que toca em itens que sabe que falharam, valide na validação,
não no teste. Eu não fiz isso; relatei os dois números e declarei a contaminação. Honesto,
mas não com o máximo rigor. A diferença importa.

## Resultados

Rodei de novo o adaptador v10 salvo (seed 0) com o pontuador mais rigoroso e os aliases. Ele
acertou **42 de 43** chamadas completas antes da verificação opcional. OER foi o erro. Só na
recuperação de IDs do CPI, acertou **31 de 32**, contra **27 de 32** do BM25 cru. São
verificações de regressão, não um novo teste cego.

O conjunto ampliado foi menos lisonjeiro. Ele inclui essas 43 perguntas e mais 33. O
adaptador escolheu a ferramenta certa em **76 de 76**, mas acertou a chamada completa em
**62 de 76**. Isso dá só **20 de 33** nos exemplos adicionados. Quando pedi a série de
energia pelo ID de verdade, `CUUR0000SA0E`, ele respondeu *Education and communication*.
Quando eu já tenho o ID, devo pular o modelo.

Os resultados históricos abaixo usaram o pontuador antigo. Reutilizei as mesmas 43
formulações em todas essas execuções. Elas não estavam no treino, mas vi falhas durante o
desenvolvimento. As linhas com fine-tuning mostram médias e desvios padrão em cinco seeds de
treino. Elas não medem a incerteza em perguntas novas. Para isso, é preciso um conjunto
inédito depois de congelar o sistema.

| | ferramenta | entidade | exata |
|---|------|--------|-------|
| Qwen3-1.7B base | 72,1% | 9,3% | 9,3% |
| com fine-tuning, emitindo IDs de séries | 99,1% +/- 1,3 | 89,8% +/- 2,1 | 88,8% +/- 3,0 |
| **com fine-tuning, emitindo nomes de itens** | **99,1% +/- 1,3** | **94,4% +/- 1,3** | **94,4% +/- 1,3** |
| &nbsp;&nbsp;+ tabela de aliases no resolvedor | 99,1% +/- 1,3 | 96,7% +/- 1,3 | 96,7% +/- 1,3 <sup>†</sup> |

- **ferramenta**: função correta escolhida, entre seis
- **entidade**: mais o argumento decisivo (ID da série / consulta / pesquisa)
- **exata**: todos os argumentos nomeados extraídos corresponderam depois de resolver os nomes

<sup>†</sup> Os mesmos cinco adaptadores, sem tocar no modelo. Os +2,3 pp vêm inteiros do
alias `healthcare`, adicionado sabendo que era uma falha no conjunto de teste separado. Veja
o Ato 8.

Um adaptador de 67MB em um M4 Mini, para os 35 conceitos que lhe foram ensinados. Quero
resistir a arredondar esses 99,1% para "100%"; quatro das cinco seeds chegaram a 43/43, e a
tentação de citar o número limpo é exatamente o reflexo de que trata todo este exercício.

Vale declarar o custo com honestidade: a correção de configuração levou o adaptador de 19MB
para 67MB, porque aumentou o rank do LoRA de 8 para 16 e adaptou todos os 28 blocos
transformer em vez dos últimos 16. Então os +4,5 pontos de correspondência exata vieram com
3,5x o tamanho do adaptador. Não fiz uma varredura desse tradeoff; rank 8 em todas as camadas
pode obter a maior parte do ganho com metade do tamanho, e eu não verifiquei.

Uma última nota operacional, aprendida do jeito chato: rodei uma avaliação ao mesmo tempo
que um treinamento na mesma GPU e obtive números diferentes para pesos idênticos. Não era
não determinismo (duas execuções isoladas são idênticas byte a byte), mas, sob pressão de
memória, o MLX retornou resultados diferentes em vez de simplesmente rodar mais devagar.
Quase relatei uma regressão fantasma por causa disso. Pontue em uma máquina ociosa.

Código: [github.com/kovashikawa/bls_data](https://github.com/kovashikawa/bls_data).

## Referências

- Huerta-Enochian, M. & Ko, S. Y. (2024). "Instruction Fine-Tuning: Does Prompt
  Loss Matter?" EMNLP 2024. [arXiv:2401.13586](https://arxiv.org/abs/2401.13586)
- Guo, H., Dennis, S., Patil, R., & Shabahang, K. (2026). "When Mean CE Fails:
  Median CE Can Better Track Language Model Quality."
  [arXiv:2605.24667](https://arxiv.org/abs/2605.24667). Encontra a entropia cruzada
  média subindo enquanto a acurácia em dados separados fica perto do pico, em SFT do
  Qwen2.5-1.5B.
- Apicella, A., Isgrò, F., Pollastro, A., & Prevete, R. (2026). "Don't stop me
  now: Rethinking Validation Criteria for Model Parameter Selection."
  [arXiv:2602.22107](https://arxiv.org/abs/2602.22107). Conclui que a parada antecipada
  pela *acurácia* de validação tem o pior desempenho em classificadores neurais, o que
  favorece critérios baseados na loss. Vale ler em contraponto a este post: a objeção
  deles é especificamente à parada antecipada, e eles concluem que a seleção post hoc
  entre todas as épocas é comparável à seleção baseada na loss.
- Chatterjee, A., Renduchintala, H. S. V. N. S. K., Bhatia, S., & Chakraborty, T.
  (2025). "On the Effect of Instruction Tuning Loss on Generalization."
  [arXiv:2507.07817](https://arxiv.org/abs/2507.07817). Conclui que mascarar totalmente
  os tokens do prompt também raramente é ideal; um peso de baixo a moderado para o prompt
  costuma superar os dois extremos.
- Vaughn, D. (2024). "To Mask or Not to Mask: The Effect of Prompt Tokens on
  Instruction Tuning." Towards Data Science.
