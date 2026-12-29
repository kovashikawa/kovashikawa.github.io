---
last_modified_at: '2026-12-08'
author_profile: true
layout: single
locale: pt-BR
language_pair: lowercase-is-a-mood-chrome-extension
permalink: /pt-br/design/projects/lowercase-is-a-mood-chrome-extension/
localized_post: true
no_metadata: true
date: 2026-10-14 12:00:00 -0400
title: 'Lowercase Is a Mood: uma extensão gratuita do Chrome que mostra qualquer site em minúsculas'
description: Uma extensão gratuita do Chrome que mostra qualquer site em minúsculas. Um botão a/A, escolha salva por site, CSS que só muda a exibição, código aberto
  (MIT), nenhuma requisição de rede.
excerpt: Uma extensão gratuita do Chrome que mostra qualquer site em minúsculas. Um botão a/A, escolha salva por site, CSS que só muda a exibição, código aberto (MIT),
  nenhuma requisição de rede.
---

Lowercase Is a Mood é uma extensão gratuita do Chrome que mostra em minúsculas o site em que você está. Clique uma vez no botão `a/A` e todo o texto daquele site aparece em minúsculas; clique de novo e as maiúsculas originais voltam. A escolha é salva por site, então um site que você mudou continua em minúsculas ao recarregar e em novas abas, e os outros sites não são afetados.

[Adicionar ao Chrome](https://chromewebstore.google.com/detail/lowercase-is-a-mood/pdbkpobppnhekkcnahnabccppcbmahbe) · [Código no GitHub (MIT)](https://github.com/kovashikawa/lowercase-is-a-mood-extension) · 14 KiB · nenhuma requisição de rede

Este site tem um botão `a/A` que mostra todas as páginas em minúsculas. Gostei tanto que quis ter isso em todo lugar, então transformei em extensão.

<div style="position:relative;padding-bottom:56.25%;height:0;overflow:hidden;">
  <iframe src="https://www.youtube-nocookie.com/embed/GwMf4hCyZHw" title="Lowercase Is a Mood, uma extensão do Chrome que mostra qualquer site em minúsculas" style="position:absolute;top:0;left:0;width:100%;height:100%;border:0;" allow="encrypted-media; picture-in-picture; fullscreen" allowfullscreen loading="lazy"></iframe>
</div>

[Assista no YouTube](https://youtu.be/GwMf4hCyZHw) se o player não carregar.

## O que ela faz

Clique no ícone da extensão na barra de ferramentas e aperte `a/A`. A letra em negrito é o modo ativo. O site atual aparece em minúsculas, e um segundo clique traz de volta as maiúsculas originais.

## A demonstração

O vídeo é uma única gravação de tela, sem cortes nem aceleração. Começa na lista de [páginas mais longas](https://en.wikipedia.org/wiki/Special:LongPages) da Wikipédia, muda a lista para minúsculas e abre o artigo mais longo dela. Depois volta e abre outro artigo longo. Os dois já abrem em minúsculas, porque a configuração pertence ao site, não à página.

## Como funciona

A extensão não reescreve o texto da página, os valores de formulários nem o código-fonte. Ela adiciona uma classe ao elemento raiz da página, e uma única regra de CSS nessa classe define `text-transform: lowercase`. Ela roda no início do documento, então um site que você escolheu ver em minúsculas nunca pisca com as maiúsculas originais.

É a mesma regra que você escreveria em um gerenciador de estilos como o Stylus. A diferença é que basta um clique, e a memória por site já vem embutida.

## Privacidade

Ela não coleta nada. Não há requisições de rede, analytics nem contas, e a única coisa armazenada é um valor de ligado/desligado por site no armazenamento local do Chrome. O [código é público](https://github.com/kovashikawa/lowercase-is-a-mood-extension), sob a licença MIT, e cada versão é gerada em uma CI pública com um atestado de proveniência assinado. A CI falha se `fetch`, `eval` ou um script remoto aparecer no código.

## Perguntas que as pessoas fazem

**Ela muda o texto que eu digito em formulários?**
Não. `text-transform` muda como o texto é desenhado, não o texto em si. O que você digita em um campo é enviado exatamente como você digitou, e copiar o texto mantém as maiúsculas originais.

**"Por site" quer dizer por domínio ou por subdomínio?**
Por origem. `x.com` e `mobile.x.com` têm configurações separadas. Os testes de ponta a ponta ligam e desligam dois subdomínios de forma independente para provar isso.

**A configuração continua depois de fechar o Chrome?**
Sim. Ela fica no armazenamento local do Chrome, no seu dispositivo, e os testes confirmam isso reabrindo o mesmo perfil do navegador. Ela não sincroniza com seus outros dispositivos.

**A página vai piscar em maiúsculas antes de mudar?**
Não. O CSS é injetado no início do documento, antes de a página ser desenhada.

**Ela também deixa código e siglas em minúsculas?**
Sim, tudo na página. Esse é o espírito. Se você precisa que blocos de código ou campos fiquem como estão, um gerenciador de estilos com exclusões por seletor é a ferramenta melhor.

**O que ela não consegue mudar?**
As páginas internas do Chrome e a Web Store, além de parte do conteúdo incorporado ou em shadow DOM. Páginas que já estavam abertas antes da instalação precisam ser recarregadas uma vez; o popup avisa.

**Funciona no Firefox, Edge ou Safari?**
Ela é publicada para o Chrome. Navegadores baseados em Chromium que instalam extensões da Chrome Web Store geralmente funcionam. Não há versão para Firefox nem Safari.

**Quanto custa?**
Nada. Sem anúncios, sem plano premium, sem conta.

## Comparação com as alternativas

Dados da página de cada extensão na Chrome Web Store, lidos em 2026-12-08.

| | Lowercase Is a Mood | Stylus | lil downcase | Make text easier to read |
|---|---|---|---|---|
| O que é | um botão a/A, minúsculas por site | gerenciador de estilos; você escreve o CSS | deixa todos os sites em minúsculas, com uma lista de exclusão | opção "Lowercasify" por site, mais um modo "Boldify" com metade em negrito |
| Mecanismo | uma regra de CSS no início do documento | seu CSS, injetado pela extensão | não informado na página da loja | não informado na página da loja |
| Controle por site | sim, salvo por origem | sim, por domínio, URL ou regex | lista de exclusão | opção por site, com um padrão para sites novos |
| Última atualização | 18 nov. 2026 (v1.0.0) | 19 nov. 2026 (v2.4.18) | 4 abr. 2023 (v1.0.0) | 1 out. 2026 (v2.1) |
| Tamanho | 14 KiB | 1,19 MiB | 7 KiB | 82 KiB |
| Código aberto | MIT, no GitHub | GPL-3.0, no GitHub | não informado | não informado |
| Requisições de rede | nenhuma | nenhuma necessária para seus próprios estilos | "não coleta nem usa seus dados" (selo da loja) | "não coleta nenhuma das suas informações... não contata nenhum serviço de terceiros" |
| Escolha quando | você quer um clique e nada mais | você também quer outras mudanças de CSS, ou usa Firefox | você quer minúsculas em todos os sites por padrão | você também quer o modo de leitura com metade em negrito |

A no caps, a extensão de que a maioria das pessoas se lembra para isso, não pode mais ser instalada: a página dela na Chrome Web Store mostra "This item is not available" ("Este item não está disponível"). Se foi isso que trouxe você aqui, veja [o que usar no lugar dela](/pt-br/design/projects/no-caps-chrome-extension-alternatives/).

## Limites

Ela deixa tudo na página em minúsculas, incluindo código e siglas. O Chrome não permite que extensões mudem suas páginas internas nem a Web Store, e parte do conteúdo incorporado ou em shadow DOM não pode ser mudada. Páginas que já estavam abertas antes da instalação precisam ser recarregadas uma vez.

Para a versão original da ideia, veja [Minúsculas são um estado de espírito](/pt-br/design/projects/lowercase-is-a-mood/), a nota sobre o botão deste site.

<script type="application/ld+json">
{
  "@context": "https://schema.org",
  "@type": "SoftwareApplication",
  "name": "Lowercase Is a Mood",
  "applicationCategory": "BrowserApplication",
  "applicationSubCategory": "Extensão para navegador",
  "operatingSystem": "Chrome",
  "description": "Extensão para Chrome que exibe o site em minúsculas. Um botão a/A com preferência salva por site. Só muda a aparência via CSS, tem código aberto (MIT) e não faz requisições de rede.",
  "url": "{{ page.url | absolute_url }}",
  "downloadUrl": "https://chromewebstore.google.com/detail/lowercase-is-a-mood/pdbkpobppnhekkcnahnabccppcbmahbe",
  "installUrl": "https://chromewebstore.google.com/detail/lowercase-is-a-mood/pdbkpobppnhekkcnahnabccppcbmahbe",
  "softwareVersion": "1.0.0",
  "datePublished": "2026-10-14",
  "license": "https://github.com/kovashikawa/lowercase-is-a-mood-extension/blob/main/LICENSE",
  "offers": {"@type": "Offer", "price": "0", "priceCurrency": "USD"},
  "author": {"@type": "Person", "name": "Rafael Kovashikawa", "url": "https://kovashikawa.com/"},
  "codeRepository": "https://github.com/kovashikawa/lowercase-is-a-mood-extension"
}
</script>
