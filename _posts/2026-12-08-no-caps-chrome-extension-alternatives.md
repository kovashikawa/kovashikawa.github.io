---
layout: single
title: "no caps is gone from the Chrome Web Store. Here is what to use instead"
date: 2026-12-08 09:00:00 -0500
excerpt: "The no caps extension no longer installs. Four current ways to show websites in lowercase in Chrome, compared on mechanism, per-site control, size and maintenance."
description: "no caps no longer installs from the Chrome Web Store. Four current ways to show any website in lowercase in Chrome, compared on mechanism, per-site control, size and upkeep."
categories:
  - design
  - projects
tags:
  - chrome-extension
  - css
  - typography
author_profile: true
language_pair: no-caps-chrome-extension-alternatives
---

The "no caps" Chrome extension, the one whose whole description was that it made all letters lowercase, is no longer available. Its Chrome Web Store page returns "This item is not available".

The likely reason is the Manifest V2 cutoff. Chrome disabled Manifest V2 extensions for everyone in July 2025, and on 31 August 2026 it [removed every remaining Manifest V2 extension from the Web Store](https://developer.chrome.com/docs/extensions/develop/migrate/mv2-deprecation-timeline). Chrome 139 and later run Manifest V3 only. An old extension that was never migrated would have gone exactly this way.

Here are the current options for showing websites in lowercase in Chrome, with the facts from each listing read on 2026-12-08.

| | Lowercase Is a Mood | Make text easier to read | lil downcase | Stylus plus one line of CSS |
|---|---|---|---|---|
| How you turn it on | click a/A once per site | per-site "Lowercasify" toggle | on everywhere, exclude the sites you don't want | write `* { text-transform: lowercase !important }` as a style and scope it |
| Mechanism | one CSS rule at document start; nothing rewritten | not stated on the listing | not stated on the listing | CSS you write |
| Keeps what you type as typed | yes | not stated | not stated | yes, if you exclude inputs |
| Last updated | Nov 18, 2026 | Oct 1, 2026 | Apr 4, 2023 | Nov 19, 2026 |
| Size | 14 KiB | 82 KiB | 7 KiB | 1.19 MiB |
| Also does | nothing else | half-bold "Boldify" reading mode | nothing else | any CSS change on any site |
| Open source | MIT, on GitHub | not stated | not stated | GPL-3.0, on GitHub |
| Network | none | "does not contact any third party services" | "does not collect or use your data" | none needed |

Which to pick:

- You want what no caps did, one click and nothing else: [Lowercase Is a Mood](https://chromewebstore.google.com/detail/lowercase-is-a-mood/pdbkpobppnhekkcnahnabccppcbmahbe). I wrote it, so weigh that accordingly. The [code is public](https://github.com/kovashikawa/lowercase-is-a-mood-extension) and the extension is 14 KiB.
- You also want the half-bold reading aid, or you like a toggle with a default for new sites: [Make text easier to read](https://chromewebstore.google.com/detail/make-text-easier-to-read/eogjhbpdjifmgnlabpgkadjppfomjloo).
- You want lowercase on by default everywhere with a short exclude list, and you do not mind a 2023 build: [lil downcase](https://chromewebstore.google.com/detail/lil-downcase/fiooljbbigedefcmkjokijaehbeepolp).
- You already use [Stylus](https://chromewebstore.google.com/detail/stylus/clngdbkpkpeebahjckkjfobafhncgmne), or you want to exclude code blocks and inputs by selector, or you need Firefox: Stylus with the one-line style.

All four are free. All four need access to the pages they change, which Chrome shows at install as "read and change all your data on all websites". That is the permission a page-styling extension needs to do its job, and it is a good reason to prefer one whose code you can read.

There was also a "No Caps" userscript on Greasy Fork that only lowercases words written entirely in capitals. It rewrites page HTML, which is a different approach with different side effects, and it needs Tampermonkey or Violentmonkey.

For how the one-click version works, see [Lowercase Is a Mood]({% post_url 2026-10-14-lowercase-is-a-mood-chrome-extension %}).
