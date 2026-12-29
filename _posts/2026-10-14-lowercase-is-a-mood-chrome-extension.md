---
layout: single
title: "Lowercase Is a Mood: a free Chrome extension that shows any website in lowercase"
date: 2026-10-14 12:00:00 -0400
last_modified_at: 2026-12-08
excerpt: "One a/A switch renders the site you are on in lowercase and remembers the choice per site. CSS-only, open source (MIT), no network requests. How it works, what it cannot change, and how it compares with Stylus, lil downcase and Make text easier to read."
description: "A free Chrome extension that shows any website in lowercase. One a/A switch, saved per site, display-only CSS, open source (MIT), no network requests."
categories:
  - design
  - projects
tags:
  - chrome-extension
  - css
  - typography
  - minimalism
author_profile: true
language_pair: lowercase-is-a-mood-chrome-extension
---

Lowercase Is a Mood is a free Chrome extension that shows the website you are on in lowercase. Click the `a/A` switch once and all the text on that site renders in lowercase; click again and the original case comes back. The choice is saved per site, so a site you switched stays lowercase on reload and in new tabs, and other sites are untouched.

[Add to Chrome](https://chromewebstore.google.com/detail/lowercase-is-a-mood/pdbkpobppnhekkcnahnabccppcbmahbe) · [Source on GitHub (MIT)](https://github.com/kovashikawa/lowercase-is-a-mood-extension) · 14 KiB · no network requests

This site has an `a/A` button that renders every page in lowercase. I liked it enough to want it everywhere, so I packaged it.

<div style="position:relative;padding-bottom:56.25%;height:0;overflow:hidden;">
  <iframe src="https://www.youtube-nocookie.com/embed/GwMf4hCyZHw" title="Lowercase Is a Mood, a Chrome extension that renders any site in lowercase" style="position:absolute;top:0;left:0;width:100%;height:100%;border:0;" allow="encrypted-media; picture-in-picture; fullscreen" allowfullscreen loading="lazy"></iframe>
</div>

[Watch on YouTube](https://youtu.be/GwMf4hCyZHw) if the player does not load.

## What it does

Click the extension's toolbar icon and press `a/A`. The bold letter is the active mode. The current site renders in lowercase, and a second click brings back the original case.

## The demo

The video is one screen recording with no cuts or speed-ups. It starts on Wikipedia's [Longest pages](https://en.wikipedia.org/wiki/Special:LongPages) list, switches it to lowercase, and opens the longest article on the list. Then it goes back and opens another long one. Both articles open already in lowercase, because the setting belongs to the site rather than the page.

## How it works

The extension does not rewrite page text, form values or page source. It adds one class to the page's root element, and a single CSS rule on that class sets `text-transform: lowercase`. It runs at document start, so a site you chose to see in lowercase never flashes in its original case.

That is the same rule you would write in a user-style manager like Stylus. The difference is one click, and the per-site memory is built in.

## Privacy

It collects nothing. There are no network requests, analytics or accounts, and the only thing stored is one on/off value per site in Chrome's local storage. The [code is public](https://github.com/kovashikawa/lowercase-is-a-mood-extension) under MIT, and each release is built in public CI with a signed provenance attestation. CI fails if `fetch`, `eval` or a remote script appears in the code.

## Questions people ask

**Does it change the text I type into forms?**
No. `text-transform` changes how text is drawn, not the text itself. What you type into a field is sent exactly as you typed it, and copying text keeps the original case.

**Is "per site" per domain or per subdomain?**
Per origin. `x.com` and `mobile.x.com` are separate switches. The end-to-end tests toggle two subdomains independently to prove it.

**Does the setting survive closing Chrome?**
Yes. It is stored in Chrome's local storage on your device, and the tests confirm it by relaunching the same browser profile. It does not sync to your other devices.

**Will the page flash in uppercase before it switches?**
No. The CSS is injected at document start, before the page paints.

**Does it lowercase code and acronyms too?**
Yes, everything on the page. That is the mood. If you need code blocks or inputs left alone, a user-style manager with selector exclusions is the better tool.

**What can't it change?**
Chrome's internal pages and the Web Store, and some embedded or shadow DOM content. Pages that were open before you installed it need one reload; the popup says so.

**Does it work in Firefox, Edge or Safari?**
It is published for Chrome. Chromium-based browsers that install from the Chrome Web Store generally work. There is no Firefox or Safari build.

**How much does it cost?**
Nothing. No ads, no premium tier, no account.

## Compared with the alternatives

Facts from each Chrome Web Store listing, read on 2026-12-08.

| | Lowercase Is a Mood | Stylus | lil downcase | Make text easier to read |
|---|---|---|---|---|
| What it is | one a/A switch, lowercase per site | user-style manager; you write the CSS | lowercases every site, with an exclude list | per-site "Lowercasify" toggle plus a half-bold "Boldify" mode |
| Mechanism | one CSS rule at document start | your CSS, injected by the extension | not stated on the listing | not stated on the listing |
| Per-site control | yes, saved per origin | yes, by domain, URL or regex | exclude list | per-website toggle, with a default for new sites |
| Last updated | Nov 18, 2026 (v1.0.0) | Nov 19, 2026 (v2.4.18) | Apr 4, 2023 (v1.0.0) | Oct 1, 2026 (v2.1) |
| Size | 14 KiB | 1.19 MiB | 7 KiB | 82 KiB |
| Open source | MIT, on GitHub | GPL-3.0, on GitHub | not stated | not stated |
| Network requests | none | none required for your own styles | "does not collect or use your data" (store badge) | "does not collect any of your information... does not contact any third party services" |
| Pick it when | you want one click and nothing else | you want other CSS changes too, or Firefox | you want lowercase on every site by default | you also want the half-bold reading mode |

no caps, the extension most people remember for this, no longer installs: its Chrome Web Store page returns "This item is not available". If that is why you are here, see [what to use instead]({% post_url 2026-12-08-no-caps-chrome-extension-alternatives %}).

## Limits

It lowercases everything on the page, including code and acronyms. Chrome does not let extensions change its internal pages or the Web Store, and some embedded or shadow DOM content cannot be changed. Pages that were open before you installed it need one reload.

For the original version of the idea, see [Lowercase Is a Mood]({% post_url 2026-08-28-lowercase-is-a-mood %}), the note on this site's own button.

<script type="application/ld+json">
{
  "@context": "https://schema.org",
  "@type": "SoftwareApplication",
  "name": "Lowercase Is a Mood",
  "applicationCategory": "BrowserApplication",
  "applicationSubCategory": "Browser extension",
  "operatingSystem": "Chrome",
  "description": "Chrome extension that shows the website you are on in lowercase. One a/A switch, saved per site. Display-only CSS, open source (MIT), no network requests.",
  "url": "https://kovashikawa.com/design/projects/lowercase-is-a-mood-chrome-extension/",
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
