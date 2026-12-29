---
classes: wide
toc: true
toc_icon: brain
last_modified_at: '2026-01-09'
layout: single
locale: pt-BR
language_pair: google-cloud-ai-hackathon-winner
permalink: /pt-br/projects/ai/google-cloud-ai-hackathon-winner/
localized_post: true
no_metadata: true
date: '2026-01-09'
title: 'Como vencemos o Google Cloud AI Hackathon: anotação médica multimodal em escala'
description: Como projetamos um sistema multimodal voltado para produção para anotar imagens médicas e vencemos o Google Cloud AI Hackathon de dezembro de 2025.
excerpt: Como projetamos um sistema multimodal voltado para produção para anotar imagens médicas e vencemos o Google Cloud AI Hackathon de dezembro de 2025.
toc_label: Neste texto
---

## Visão geral

No mês passado, participei do **Google Cloud AI Hackathon**, uma competição em ritmo acelerado voltada para a construção de sistemas de IA aplicada com restrições reais de implantação.

Nosso projeto, o **MedAnnotator**, foi escolhido como um dos vencedores.<br />
O anúncio oficial está disponível aqui:<br />
👉 https://opendatascience.com/highlighting-the-winners-of-the-december-2025-google-cloud-ai-hackathon/

O problema que atacamos é bem conhecido em IA médica:

> A anotação de imagens médicas é cara, lenta, inconsistente e difícil de escalar, mas continua sendo uma dependência crítica para fluxos de trabalho clínicos, pesquisa e desenvolvimento de modelos.

Nosso objetivo era projetar um sistema que priorizasse **correção, estrutura e viabilidade de implantação**, em vez de novidade.

---

## Definição do problema

Identificamos três gargalos centrais nos fluxos de anotação de imagens médicas existentes:

1. **Escalabilidade limitada**: A anotação depende muito do tempo de especialistas, que não acompanha o crescimento do volume de dados.

2. **Alta variância nos rótulos**: A discordância entre anotadores introduz ruído e reduz a confiabilidade dos modelos treinados depois com esses dados.

3. **Saídas não estruturadas**: Anotações em texto livre são difíceis de validar, auditar ou integrar a pipelines.

O sistema foi projetado para gerar **anotações estruturadas e revisáveis** a partir de imagens médicas, com suporte explícito à supervisão humana.

---

## Arquitetura do sistema

### 1. Design com dois níveis de modelos

Em vez de depender de um único modelo, decompusemos a tarefa:

- **MedGemma**: Responsável pela compreensão de imagens médicas, específica do domínio. Esse modelo cuidou do raciocínio no nível da imagem e da extração de características.

- **Gemini (API)**: Usado para validação, raciocínio sobre as saídas do MedGemma e produção de anotações estruturadas, em conformidade com o esquema.

Essa separação reduziu o acoplamento, acelerou as iterações e tornou os modos de falha mais fáceis de entender.

---

### 2. Saídas estruturadas como restrição de primeira ordem

Todas as anotações foram geradas com esquemas predefinidos.<br />
Evitamos texto livre de propósito.

Isso permitiu:
- Validação determinística
- Revisão e correção humana mais fáceis
- Uso imediato nas etapas seguintes (armazenamento, análise, retreinamento)

As saídas estruturadas também simplificaram a depuração durante a demo e deixaram o comportamento do modelo mais transparente.

---

### 3. Human-in-the-loop desde a concepção

O fluxo de trabalho dava suporte explícito a:
1. Anotações iniciais geradas pelo modelo
2. Revisão e edição humanas
3. Saídas finais auditáveis

Em um contexto de saúde, essa escolha é intencional.<br />
Poder revisar e rastrear importa mais do que autonomia total.

---

### 4. Decisões orientadas à implantação

O MedGemma é computacionalmente pesado, então nós o implantamos em computação na nuvem para:
- Manter a latência dentro de limites interativos
- Evitar o bloqueio dos fluxos da interface
- Permitir iterações rápidas durante o hackathon

Isso nos permitiu focar no comportamento e na avaliação do sistema, e não em limitações de infraestrutura.

---

## Por que o projeto funcionou

Vários fatores contribuíram para o resultado:

- **Escopo enxuto**: Focamos em um gargalo concreto em vez de construir uma plataforma genérica.

- **Limites claros no sistema**: Cada componente tinha uma responsabilidade bem definida.

- **Mentalidade de produção**: Latência, estrutura e implantação foram tratadas como requisitos centrais, não como detalhes para depois.

- **Design guiado por restrições**: Os limites do hackathon nos obrigaram a ter clareza na arquitetura.

---

## Principais aprendizados

Essa experiência reforçou vários princípios que se confirmam de forma consistente em IA aplicada:

- O design do sistema costuma importar mais do que o tamanho do modelo.
- Saídas estruturadas superam prompts engenhosos em ambientes de produção.
- Fluxos com human-in-the-loop continuam essenciais em domínios de alto risco.
- Restrições de implantação melhoram, em vez de limitar, a qualidade do design.

---

## Extensões futuras

O protótipo pode ser estendido em várias direções:
- Pipelines de anotação em lote para conjuntos de dados de grande escala
- Integração com PACS ou sistemas de dados clínicos
- Ciclos de aprendizado ativo usando anotações corrigidas
- Ferramentas de avaliação quantitativa para a qualidade e o drift das anotações

Se você trabalha com sistemas multimodais aplicados, especialmente na área da saúde, estou sempre aberto a conversas técnicas.

---

*Obrigado aos meus colegas de equipe, à ODSC e ao Google Cloud por realizarem um hackathon tecnicamente rigoroso e bem executado.*
