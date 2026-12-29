---
toc: true
toc_sticky: true
author_profile: true
layout: single
locale: pt-BR
language_pair: mcp-grew-up-fast
permalink: /pt-br/ai/mcp-grew-up-fast/
localized_post: true
no_metadata: true
date: 2026-08-19 12:00:00 -0400
title: 'O MCP cresceu rápido: de experimento a fronteira de confiança nas empresas'
description: Como um esforço de padronização de 18 meses virou, sem alarde, a camada de conformidade para o acesso da IA ao CRM.
excerpt: Como um esforço de padronização de 18 meses virou, sem alarde, a camada de conformidade para o acesso da IA ao CRM.
toc_label: Neste texto
---

## "Por que você deveria entrar no Salesforce de novo?"

Parker Harris, cofundador da Salesforce, fez essa pergunta em voz alta no primeiro semestre, ao abrir um anúncio de produto que a maioria das empresas jamais arriscaria fazer sobre o próprio carro-chefe. Em abril de 2026, a Salesforce já tinha lançado a peça que tornava a pergunta séria: uma conexão MCP hospedada, que qualquer cliente de IA pode usar para consultar um CRM em linguagem natural, em disponibilidade geral para todas as organizações com Enterprise Edition.

Passei as últimas semanas construindo em cima de [exatamente essa superfície](https://www.fuse.is/blog/never-log-into-salesforce-again). O que me impressionou não foi a demo. Foi perceber que, até pouco tempo atrás, o encanamento por baixo dela simplesmente não existia, e como ele foi construído rápido.

## Os 18 meses que tornaram isso possível

O MCP mal tem dois anos. A Anthropic abriu o código em 25 de novembro de 2024. Dois engenheiros, David Soria Parra e Justin Spahr-Summers, vinham trabalhando nele desde julho daquele ano. O que aconteceu entre aquele momento e o anúncio de disponibilidade geral da Salesforce é a história condensada de um protocolo conquistando a confiança das empresas em tempo real, um problema difícil de cada vez.

**Dois sistemas conseguem ao menos falar a mesma língua?** (nov. de 2024 a mar. de 2025)
O MCP nasceu como uma ferramenta bem restrita: JSON-RPC sobre stdio, em geral processos locais conversando com o Claude Desktop. Útil para desenvolvedores, mas ainda longe de algo que um fornecedor de SaaS exporia à internet. Isso mudou em 26 de março de 2025, quando a segunda versão da especificação trouxe o transporte Streamable HTTP e, pela primeira vez, um framework de autorização de verdade, baseado em OAuth 2.1. No mesmo dia, a OpenAI se comprometeu publicamente a dar suporte ao MCP em todos os seus produtos, e ele deixou de ser "o protocolo da Anthropic" para virar o protocolo do setor.

**Dá para confiar no que está do outro lado?** (abr. a jun. de 2025)
Padronizar o formato de comunicação expôs na hora o quanto o modelo de segurança tinha sido pouco testado sob pressão. Em abril de 2025, a Invariant Labs publicou um "ataque de envenenamento de ferramentas" (tool poisoning attack) reproduzível, o primeiro exploit público sério do MCP. Ele forçou a discussão. Em 18 de junho, a especificação já classificava formalmente todo servidor MCP como um servidor de recursos OAuth 2.1, nos termos da RFC 9728 (Protected Resource Metadata). Ou seja, um servidor passou a ter uma forma padronizada, definida na especificação, de declarar em quem confiava e o que aceitaria. Cinco dias depois, a Salesforce ancorou sua plataforma Agentforce 3 na interoperabilidade via MCP e lançou seus primeiros servidores.

**Uma empresa consegue de fato governar isso?** (jun. a nov. de 2025)
Um modelo de servidor de recursos é necessário, mas não basta para passar pela revisão de segurança de uma empresa da Fortune 500. Ao longo daqueles meses, o ecossistema construiu a camada de governança que a especificação ainda não tinha: a Cloudflare lançou portais de servidores MCP, a Auth0 publicou padrões para usar o MCP como servidor de recursos OAuth, a New Relic adicionou observabilidade do tráfego MCP. Então a especificação de 25 de novembro de 2025, lançada no primeiro aniversário do MCP, levou boa parte desse trabalho da comunidade direto para o padrão: os Client ID Metadata Documents substituíram o registro dinâmico de clientes feito caso a caso, uma extensão de "Enterprise-Managed Authorization" (autorização gerenciada pela empresa) permitiu que o provedor de identidade da própria empresa intermediasse a confiança, em vez de cada fornecedor inventar o seu jeito, e o PKCE passou de recomendado a obrigatório.

**Isso agora é só infraestrutura?** (dez. de 2025 a abr. de 2026)
Duas semanas depois dessa especificação, em 9 de dezembro de 2025, a Anthropic doou o MCP à nova Agentic AI Foundation, da Linux Foundation, cofundada com a Block e a OpenAI e apoiada por Google, Microsoft, AWS, Cloudflare e Bloomberg. Um protocolo que começou como o experimento open source de uma empresa já não era propriedade de ninguém. Quatro meses depois, os Hosted MCP Servers da Salesforce chegaram à disponibilidade geral: OAuth 2.0 por usuário, com escopo definido por um External Client App que solicita as concessões `mcp_api` e `refresh_token`, tudo gerenciado na infraestrutura da própria Salesforce. Foram dezessete meses, mais ou menos, de um projeto paralelo de duas pessoas até a forma padrão de dar a um agente de IA acesso auditado, revogável e somente leitura a um CRM corporativo em produção.

## O que isso rendeu, na prática, para quem constrói em cima

Nada disso é abstrato para quem estava ali ligando um cliente ao protocolo. Aqui vai o contrafactual honesto, sem entrar no que eu de fato construí: dois anos atrás, uma integração como essa exigia inventar do zero a sua própria resposta para "como eu provo que esta credencial só consegue ler, só como este usuário, só neste recurso específico", e depois defender essa resposta de novo diante de cada equipe de segurança corporativa que perguntasse. Não havia vocabulário comum para isso. A implementação de OAuth de cada fornecedor era um argumento sob medida, um pouco diferente dos outros.

O que o amadurecimento da especificação entrega hoje é esse argumento, já pronto. Tokens vinculados a uma audiência são um comportamento definido (RFC 8707), não uma escolha de design que você precisa justificar. Com o Protected Resource Metadata, um servidor pode anunciar a própria fronteira de confiança, em vez de você ter que documentá-la por fora. O PKCE obrigatório e um caminho de erro padronizado para escopo insuficiente fazem com que os modos de falha que um revisor de segurança costuma levantar já tenham uma resposta sancionada pela especificação. Você não está mais inventando uma história de conformidade. Está citando uma que uma centena de outros implementadores já testou sob pressão.

Essa é, de verdade, a diferença entre uma revisão de segurança que se arrasta por vários trimestres e algo que uma equipe pequena consegue lançar, submeter a auditoria e colocar na frente de um administrador corporativo em um prazo razoável. Não porque a engenharia ficou mais fácil. Porque o modelo de confiança deixou de ser algo que cada um de nós precisava reinventar sozinho.

## Uma nota pessoal

Eu não construí nada do que descrevi acima. Sou um entre muitos engenheiros que por acaso estavam construindo uma integração na janela em que esse protocolo amadureceu, e pude sentir a diferença na pele: um projeto que, um ano antes, teria exigido inventar um modelo de segurança do zero acabou exigindo apenas adotar um que já tinha passado por um exploit público de envenenamento de ferramentas, um ano de escrutínio das empresas e uma padronização formal. Isso não é uma conquista pessoal. É o que acontece quando uma comunidade inteira, e não só um fornecedor, passa dezoito meses discutindo o jeito certo de fazer isso.

Vou falar sobre uma parte relacionada desse tema, avaliação determinística e contratos de ferramentas tipados para agentes de IA, no Google Search Central Live deste ano. O ponto de fundo é o mesmo: o problema difícil nessa área já não é se conectar aos dados. É confiar no que volta, e isso só é tratável agora porque a camada de baixo ficou séria.

## Dois anos, não uma década

Um projeto open source de duas pessoas virou um padrão da Linux Foundation com garantias de segurança obrigatórias, adotado por todos os grandes laboratórios de IA, em menos de dois anos. Não é assim que padrões costumam nascer. Normalmente leva uma década de comitês. Este chegou lá porque muita gente continuou encontrando as lacunas e corrigindo tudo em público, rápido, sob pressão real. Vale lembrar disso na próxima vez que uma integração "simplesmente funcionar" e der vontade de esquecer quanta coisa precisou dar certo antes.
