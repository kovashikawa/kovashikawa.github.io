---
author_profile: true
layout: single
locale: pt-BR
language_pair: worldbank-datadive-hackathon
permalink: /pt-br/ai/data-science/labor/worldbank-datadive-hackathon/
localized_post: true
no_metadata: true
date: '2025-12-08'
title: Analisando o impacto dos empregos em IA no World Bank DataDive 2025
description: Nossa equipe criou um painel interativo que analisa tendências globais do mercado de trabalho em IA e lacunas de competências em 66 países, com dados
  do Stanford HAI e indicadores de trabalho do Banco Mundial.
excerpt: Nossa equipe criou um painel interativo que analisa tendências globais do mercado de trabalho em IA e lacunas de competências em 66 países, com dados do
  Stanford HAI e indicadores de trabalho do Banco Mundial.
---

# Criando o JobsLens AI no World Bank DataDive 2025

Na semana passada, participei do **World Bank DataDive 2025**, um hackathon de 8 horas focado em extrair insights de dados do mercado de trabalho global. Nossa equipe de cinco pessoas (Maryam Shahbaz Ali, Paul Suhwan Lee, Stevens Cadet, Yingquan Li e eu) encarou o [**Desafio 8: Análise da Demanda e Oferta de Empregos Digitais e em IA**](https://www.dc2.org/datadive).

**Resumo**: Criamos o [JobsLens AI](https://huggingface.co/spaces/rkovashikawa/jobslens-ai), um painel interativo em Gradio que visualiza tendências do mercado de trabalho em IA entre países, identifica lacunas de competências e projeta a demanda futura.

---

## O desafio

O Banco Mundial queria entender **onde as oportunidades de emprego digitais e em IA estão crescendo ou ficando para trás** entre países, setores e tipos de competência. O objetivo era ajudar formuladores de políticas públicas a identificar:

- Países com alta demanda por empregos em IA, mas baixa oferta de mão de obra qualificada (lacunas de competências)
- Mercados emergentes com setores de IA em crescimento
- Tendências na concentração de talentos e no investimento em IA

---

## Os dados

Trabalhamos com dois conjuntos de dados principais:

1. **Stanford HAI AI Index 2025** (528 observações, 232 colunas)
   - Dados em painel de 2017-2024 para 66 países
   - Métricas principais: vagas de IA, penetração de competências, concentração de talentos, patentes, investimento
   - Variável-alvo: `ai_job_postings_perc_of_all_job_postings`

2. **World Bank Global Labor Database** (154 países, dados transversais)
   - Taxas de emprego por setor e nível de escolaridade
   - Participação na força de trabalho, taxas de desemprego
   - Dados demográficos e estatísticas populacionais

---

## Abordagem técnica

### O desafio de integrar os dados

O problema fundamental era juntar **preditores transversais** (Banco Mundial) com **resultados em painel** (HAI):

- HAI: vários anos por país (2017-2024)
- Banco Mundial: uma única observação por país

Usamos um **merge de muitos para um (many-to-one)**, supondo que as características do mercado de trabalho permanecem relativamente estáveis ao longo do tempo.

### Desenvolvimento do painel

Feito com **Gradio 4.0** e **Plotly**, o painel tem 5 abas interativas:

1. **🌍 Visão global**: mapa coroplético com as lacunas entre oferta e demanda
2. **📊 Comparação entre países**: análise de tendências de vários países (padrão: Brasil, Argentina, EUA, Japão)
3. **🏆 Rankings**: principais países por demanda de empregos em IA, oferta de competências, investimento, startups
4. **🔮 Projeções**: projeções para 2024-2025 feitas com uma linha de base minimalista de tendência linear, depois que modelos mais ricos se mostraram pouco confiáveis diante das restrições de tempo e de dados
5. **🔬 Análise detalhada por país**: estatísticas detalhadas de cada país

---

## Implantação

Publicamos no **Hugging Face Spaces**, que oferece hospedagem gratuita:

```bash
# Project structure
Team_Projects/JobsLens_AI/
├── app.py                    # Gradio dashboard
├── data/
│   ├── hai_full_database.csv
│   └── forecasts_2024_2025.csv
├── hf_space/                 # Git repo for HF Spaces
└── notebooks/
    └── EDA.ipynb
```

**Tecnologias usadas**:
- **Frontend**: Gradio 4.0 com visualizações personalizadas em Plotly
- **Dados**: pandas, numpy
- **ML**: scikit-learn (Ridge, Random Forest, Gradient Boosting)
- **Implantação**: Hugging Face Spaces (plano gratuito com CPU)

---

## Principais insights dos dados

### Líderes em lacuna de competências (alta demanda/baixa oferta)
- **Suíça**: 1,41% de demanda por empregos em IA (a maior projetada)
- **Países Baixos**: 1,25%
- **Estados Unidos**: 1,36%

### Equilíbrio entre oferta e demanda
O mercado global de trabalho em IA mostra:
- Demanda crescente, superando a oferta de competências nas economias desenvolvidas
- Mercados emergentes (Brasil, México) com crescimento moderado
- Investimento concentrado nos EUA, na China e na UE

### Tendências ao longo do tempo (2017-2024)
- As vagas de IA cresceram cerca de 3-5% ao ano nos principais mercados
- A penetração de competências está 2-3 anos atrasada
- A COVID-19 acelerou as contratações remotas em IA (pico em 2020-2021)

---

## O que aprendi

### Parte técnica
1. **Poucos dados ≠ deep learning**: com apenas 83 observações, modelos mais simples (Ridge) superaram os complexos
2. **Engenharia de features importa**: a falta de 14/24 features limitou muito o desempenho dos modelos
3. **Juntar dados transversais e em painel**: exige suposições cuidadosas sobre a estabilidade ao longo do tempo
4. **O Gradio é poderoso**: criamos um painel interativo completo em menos de 2 horas

### Estratégia de hackathon
1. **Itere rápido**: fomos de EDA → modelo → painel → implantação em menos de 8 horas
2. **Visualize cedo**: gráficos interativos nos ajudaram a encontrar problemas nos dados rapidamente
3. **Publique cedo**: ter uma URL no ar nos motivou a refinar o produto final
4. **Papéis na equipe**: divididos em dados/modelagem (eu + Yingquan), visualização (Paul), storytelling (Maryam), infraestrutura (Stevens)

---

## Resultados e reconhecimento

- **Painel no ar**: [jobslens-ai no HF Spaces](https://huggingface.co/spaces/rkovashikawa/jobslens-ai)
- **Apresentação**: [slides no Canva](https://www.canva.com/design/DAG6ftQIfSA/pW-b5By0racKOTOgHcUY6A/view)
- **Código**: [repositório no GitHub](https://github.com/datacommunitydc/DataDive25)

A projeção foi a parte mais difícil: com apenas algumas horas para tratar dados desconhecidos, nenhum dos modelos mais ricos que tentamos conseguiu ser preciso, robusto ou minimamente confiável. Recorri a um modelo simplista de tendência linear para que as projeções ficassem dentro de limitações bem compreendidas. Mesmo assim, o **painel exploratório mostra as tendências históricas** e oferece a formuladores de políticas públicas insights acionáveis sobre as lacunas globais de competências em IA.

---

## Melhorias futuras

Se eu fosse continuar este projeto:

1. **Usar a subamostra "All"** em vez de "Urban" para ter 24/24 features
2. **Modelos de séries temporais**: ARIMA ou suavização exponencial poderiam superar ML com poucos dados
3. **Dados externos**: adicionar estatísticas de educação da OCDE e dados de commits do GitHub por país
4. **Análise setorial**: detalhar os empregos em IA por setor (saúde, finanças etc.)
5. **Filtros interativos**: permitir que os usuários escolham grupos de países e métricas personalizados

---

## Experimente

🔗 **Painel no ar**: [https://huggingface.co/spaces/rkovashikawa/jobslens-ai](https://huggingface.co/spaces/rkovashikawa/jobslens-ai)

Explore as tendências de empregos em IA de 66 países, compare Brasil e EUA ou mergulhe no ecossistema de IA da Suíça. O painel é gratuito e não exige login.

---

*Hackathon: World Bank DataDive 2025*
*Equipe: JobsLens AI*
*Duração: 8 horas*
*Tecnologias: Python, Gradio, Plotly, scikit-learn, Hugging Face Spaces*
