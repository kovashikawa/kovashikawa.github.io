---
author_profile: true
layout: single
locale: pt-BR
language_pair: no-caps-chrome-extension-alternatives
permalink: /pt-br/design/projects/no-caps-chrome-extension-alternatives/
localized_post: true
no_metadata: true
date: 2026-12-08 09:00:00 -0500
title: A no caps saiu da Chrome Web Store. Veja o que usar no lugar dela
description: A no caps não pode mais ser instalada pela Chrome Web Store. Quatro formas atuais de mostrar qualquer site em minúsculas no Chrome, comparadas por mecanismo,
  controle por site, tamanho e manutenção.
excerpt: A no caps não pode mais ser instalada pela Chrome Web Store. Quatro formas atuais de mostrar qualquer site em minúsculas no Chrome, comparadas por mecanismo,
  controle por site, tamanho e manutenção.
---

A extensão "no caps" do Chrome, aquela cuja descrição inteira dizia que ela deixava todas as letras em minúsculas, não está mais disponível. A página dela na Chrome Web Store mostra "This item is not available" ("Este item não está disponível").

O motivo provável é o fim do Manifest V2. O Chrome desativou as extensões Manifest V2 para todo mundo em julho de 2025 e, em 31 de agosto de 2026, [removeu da Web Store todas as extensões Manifest V2 que restavam](https://developer.chrome.com/docs/extensions/develop/migrate/mv2-deprecation-timeline). O Chrome 139 e as versões seguintes só rodam Manifest V3. Uma extensão antiga que nunca foi migrada teria sumido exatamente assim.

Aqui estão as opções atuais para mostrar sites em minúsculas no Chrome, com os dados da página de cada extensão na loja, lidos em 2026-12-08.

| | Lowercase Is a Mood | Make text easier to read | lil downcase | Stylus mais uma linha de CSS |
|---|---|---|---|---|
| Como ligar | clique em a/A uma vez por site | opção "Lowercasify" por site | ligada em todo lugar, exclua os sites que você não quer | escreva `* { text-transform: lowercase !important }` como estilo e defina onde ele vale |
| Mecanismo | uma regra de CSS no início do documento; nada é reescrito | não informado na página da loja | não informado na página da loja | CSS que você escreve |
| Mantém o que você digita como foi digitado | sim | não informado | não informado | sim, se você excluir os campos |
| Última atualização | 18 nov. 2026 | 1 out. 2026 | 4 abr. 2023 | 19 nov. 2026 |
| Tamanho | 14 KiB | 82 KiB | 7 KiB | 1,19 MiB |
| O que mais faz | nada mais | modo de leitura "Boldify", com metade em negrito | nada mais | qualquer mudança de CSS em qualquer site |
| Código aberto | MIT, no GitHub | não informado | não informado | GPL-3.0, no GitHub |
| Rede | nenhuma | "não contata nenhum serviço de terceiros" | "não coleta nem usa seus dados" | nenhuma necessária |

Qual escolher:

- Você quer o que a no caps fazia, um clique e nada mais: [Lowercase Is a Mood](https://chromewebstore.google.com/detail/lowercase-is-a-mood/pdbkpobppnhekkcnahnabccppcbmahbe). Fui eu que fiz, então leve isso em conta. O [código é público](https://github.com/kovashikawa/lowercase-is-a-mood-extension) e a extensão tem 14 KiB.
- Você também quer o auxílio de leitura com metade em negrito, ou gosta de uma opção com um padrão para sites novos: [Make text easier to read](https://chromewebstore.google.com/detail/make-text-easier-to-read/eogjhbpdjifmgnlabpgkadjppfomjloo).
- Você quer minúsculas ligadas por padrão em todo lugar, com uma lista curta de exclusão, e não se importa com uma versão de 2023: [lil downcase](https://chromewebstore.google.com/detail/lil-downcase/fiooljbbigedefcmkjokijaehbeepolp).
- Você já usa o [Stylus](https://chromewebstore.google.com/detail/stylus/clngdbkpkpeebahjckkjfobafhncgmne), quer excluir blocos de código e campos por seletor, ou precisa do Firefox: Stylus com o estilo de uma linha.

As quatro são gratuitas. As quatro precisam de acesso às páginas que mudam, o que o Chrome mostra na instalação como "ler e alterar todos os seus dados em todos os sites". Essa é a permissão de que uma extensão que estiliza páginas precisa para fazer seu trabalho, e é um bom motivo para preferir uma cujo código você possa ler.

Havia também um userscript "No Caps" no Greasy Fork que só passa para minúsculas as palavras escritas inteiramente em maiúsculas. Ele reescreve o HTML da página, o que é uma abordagem diferente, com efeitos colaterais diferentes, e precisa do Tampermonkey ou do Violentmonkey.

Para saber como funciona a versão de um clique, veja [Lowercase Is a Mood](/pt-br/design/projects/lowercase-is-a-mood-chrome-extension/).
