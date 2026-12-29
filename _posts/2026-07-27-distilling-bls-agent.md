---
title: "The Measurement Was Harder Than the Model"
excerpt: "I distilled a 1.7B model into a BLS tool-calling agent. Six measurement mistakes in a row, a val-loss trap that was a config bug, a fix that came from changing what the model says rather than how it trains, and a lesson about what happens when your test failures and your usability requirements overlap."
date: 2026-07-27
last_modified_at: 2026-12-15
categories:
  - ai
  - projects
tags:
  - distillation
  - lora
  - mlx
  - mcp
  - tool-calling
  - qwen
  - evaluation
classes: wide
toc: true
toc_label: "On this page"
toc_icon: "brain"
header:
  og_image: /assets/images/og/distilling-bls-agent.jpg
language_pair: distilling-bls-agent
---

## The idea

Take Qwen3-1.7B, give it a set of BLS economic data tools, and distill it into a
specialist small enough to run on an M4 Mini. Ask it "what happened to food
prices since 2021?" and it should emit `get_series(series_id="CUUR0000SAF1",
start="2021")`.

The pipeline: 205 hand-written seed questions over 82 economic concepts, 229
training examples, MLX LoRA, a 67MB adapter, six tools.

That part worked. Everything I initially believed about *how well* it worked was
wrong, in several separate ways, and finding each one required disproving the
previous one. The measurement was harder than the model. The fix, when it
finally came, was not a hyperparameter but a change to what the model was asked
to say.

## Act 1: the number that wasn't real

Round one looked clean. Train loss fell from 3.4 to 0.027. Fifteen held-out
examples, 87% accuracy. I fixed some data issues, retrained, got 93%. Base model
scored roughly zero. Ship it.

Then I ran a separate adversarial review of the pipeline, and none of it survived.

**The held-out set was not held out.** I had split the seeds before expanding
them, which sounds right. But the expander drew from shared pools (a list of
series IDs, a list of search terms) regardless of which split a seed belonged
to. So a training seed and a test seed could independently emit byte-identical
rows. 34% of my validation set appeared verbatim in training. Worse, the eval
file itself was stale: it was the *first* round's holdout, and the second round's
reshuffle had moved all 15 of those questions into training. The 93% was
measured on training data.

**The metric was the easy half.** "Accuracy" meant *did it pick the right tool*:
a 6-way classification. Whether the emitted call was actually correct was never
scored.

**A ninth of the labels were wrong.** Eleven series IDs named the wrong concept.
`CUUR0000SETG01` was mapped to "energy"; the BLS catalog calls it **airline
fares**. `CUUR0000SAH1` was "housing" but means *shelter*; `CUUR0000SAM1` was
"medical care" but means *medical care commodities*. Four IDs (`SAR1`, `SAC1`,
`SAS1`, `SEHA01`) do not exist in any BLS catalog at all. I had invented them by
pattern-matching the real ones.

Honest number, measured properly: **13.3% exact match.**

The lesson I'd draw is not "be careful." It's that *every one of these bugs
pushed the number up*. Nobody investigates a pleasant surprise as hard as a
disappointing one, and that asymmetry is the whole problem.

## Act 2: what was I testing?

Fixing the leak exposed a deeper design error.

The split held out whole *concepts*. If "medical care" appeared only in the test
set, I was asking for `CUUR0000SAM` without teaching that mapping during
fine-tuning. Four of eleven scored items fell into that category. A base model
might already know a code, but that wasn't the question I wanted to answer.

I wanted to know if it could handle new **phrasings** of familiar concepts:

- Every concept contributes at least one phrasing to training
- Remaining phrasings go to val/test
- The build **fails** if any concept is held out entirely

I rewrote the seed data as concept tables (82 concepts, each with 2+ distinct
phrasings) and added build-time assertions: every series ID must exist in the
bundled 8,103-row catalog, no example may appear in two splits, no concept may be
missing from train. Assertions, not intentions. Two of them have fired on me
since.

## Act 3: the discovery

With clean data I swept checkpoints from 100 to 1400 iterations, planning to pick
the lowest validation loss like every tutorial says.

Val loss bottomed at iteration 250 and rose steadily afterward. Textbook
overfitting. But I was also scoring actual tool-call accuracy, and the two
disagreed violently:

| iter | val loss | exact match |
|------|---------|-------------|
| 200 | **0.135** (min) | 37.2% |
| 400 | 0.135 | 65.1% |
| 600 | 0.147 | **90.7%** |
| 800 | 0.156 | 81.4% |
| 1000 | 0.169 | 88.4% |
| 1400 | 0.169 | 74.4% |

Stopping at the val-loss minimum would have shipped a 37% model instead of a 91%
one. I wrote this up as a finding: *val loss is a trap for structured-output
tasks.* I had citations lined up. I hadn't even checked which tokens I was scoring.

## Act 4: disproving my own finding

Before publishing I checked one number I had never looked at: the ratio of
completion length to prompt length.

```
mean prompt tokens     : 134
mean completion tokens :  19
generation ratio       : 0.141
```

Every training row carried a ~120-token system prompt, byte-identical across the
dataset, and a ~19-token tool call. And I was training with prompt loss
**unmasked**.

**About 88% of the tokens were in the prompt.** That includes the question,
not just the fixed preamble. I originally called this 87.7% of the gradient.
I hadn't measured gradients. Token counts don't tell me what share of the loss
or gradient came from the prompt.

I was averaging the loss over a long, mostly repeated prompt and a short call.
I wanted to see what happened if I scored just the call.

This is documented. Huerta-Enochian and Ko (2024) found a statistically
significant effect of prompt-loss weight specifically for short-completion data,
and Vaughn's walkthrough of the same phenomenon on a multiple-choice dataset
(generation ratio 0.01) reports that stopping at the full-sequence val-loss
minimum yields 53% accuracy while completion loss is still falling. I reproduced
a known failure mode and mistook it for a discovery.

So I masked the prompt and reran. Prediction: val loss should re-couple with
accuracy.

| iter | val loss (masked) | exact match |
|------|------------------|-------------|
| 200 | 0.046 | 62.8% |
| 400 | 0.028 | 86.0% |
| 600 | **0.027** (min) | **90.7%** |
| 800 | 0.028 | 90.7% |

| | unmasked | masked |
|---|---|---|
| pick by val-loss minimum | 37.2% | 86.8% |
| best checkpoint available | 90.7% | 88.4% |
| **penalty for trusting val loss** | **~50 pts** | **1.6 pts** |

In the masked sweep the loss minimum lined up with a peak in accuracy.
I also changed the input format, so this wasn't an isolated test of masking.

Switching to chat-format data to enable masking fixed two other things I had been
carrying without noticing: Qwen3's chat template emits an empty
`<think></think>` block, which is the *actual* mechanism for non-thinking mode;
I had been asking for it in English in the system prompt, which is not the same
thing. It also removed a stray leading space before every tool call that made the
training target tokenize differently from anything an inference path would
produce.

## Act 5: the thing that actually mattered

Here is the result I should have led with, and it is the least exciting one.

I had been quoting 90.7%. To check reproducibility I retrained with three
different random seeds, changing nothing else:

| seed | exact match |
|---|---|
| 0 | 76.7% |
| 1 | 81.4% |
| 2 | **90.7%** |
| 3 | 88.4% |

**Mean 84.3%, standard deviation 6.4 points, range 14 points.**

90.7% was not the result. It was the best of four draws. At this dataset size a
single run tells you almost nothing, and every comparison I had made (including
one where I concluded a data fix had caused a 14-point regression) was inside
the noise. That "regression" was seed 0 landing at the bottom of the
distribution. I nearly reverted a correct fix because of it.

After the config fixes (prompt masking, all 28 layers instead of 16, rank 16,
cosine schedule with warmup), across three seeds:

**Mean 88.4%, standard deviation 4.0.** Better mean, tighter spread, and a
validation signal that now points the right way.

## An interlude on measurement

Small-data fine-tuning has terrible measurement ergonomics. Nearly every mistake
in this project was a *measurement* mistake, not a modelling one:

1. A test set that wasn't held out
2. A metric that scored the easy half of the task
3. Labels that were confidently wrong
4. A test that asked for things never taught
5. A loss that included a largely repeated prompt
6. Single-run numbers with 14 points of spread
7. Gold labels in a stale format, scoring correct answers as wrong

The loss curve didn't tell me which of these mistakes I had made. The last
one made the number look so bad I nearly abandoned a good idea.

## Act 6: the part hyperparameters couldn't fix

The config work moved 84% to 88% and stalled. Every remaining failure was sibling
confusion between near-identical codes: `CUUR0000SAF11` (food at home) vs
`CUUR0000SAF1` (food), `CUUR0000SAM` (medical care) vs `CUUR0000SEMD` (hospital
services). Those aren't bugs. That's what memorizing a codebook into weights looks
like at the margin, and no learning rate fixes it.

I was training a 1.7B model to recall 13-character opaque strings where a
one-character slip silently fetches a different economic series. Lookup tables
don't belong in weights. So before writing that as an opinion, I measured it.

### Measuring the alternative

First a correction to my own framing. I had been saying the catalog has 8,103
series, so memorization covers 0.4% of it. That number is misleading. The catalog
is really **400 distinct items repeated across ~20 area and seasonal-adjustment
combinations**. "Housing" matches 120 titles because the same concept appears for
US city average, Northeast, New England, Chicago, seasonally adjusted and not.

Constrained to the namespace every one of my seeds actually uses (US city
average, not seasonally adjusted): the corpus is **400 rows, and the item name is
a unique key**. That reframes the problem: not 8,103 codes to memorize, but 400
well-named items to *look up*. Still 11x more than the 35 I could afford to
teach, but a completely different kind of problem.

I measured BM25 on the **32 of 43 questions with a CPI series ID**. The
index includes the 400 CPI names and five labor series. The other 11 questions
aren't in this comparison. There's no CPI series to retrieve for a question
like "What BLS surveys are available?"

| query | recall@1 | recall@5 |
|---|---|---|
| oracle (the gold item's own name) | **100%** | 100% |
| **the raw user question, no model at all** | **84.4%** | **93.8%** |

I originally compared 84.4% with the model's exact match on all 43 questions.
That was a mistake. BM25 put the right series first on 27 of 32, and in the
first five on 30 of 32. It didn't have to pick a tool or extract a date.

These are the two misses at **five**, not the only misses at one:

```
want  Medical care                          from "Show me healthcare CPI..."
want  Owners' equivalent rent of primary…   from "What did OER do between…"
```

Both are vocabulary gaps: "healthcare" and "OER" don't appear in the official
item names. So the obvious move is to have the model rewrite the user's words
into catalog vocabulary and let retrieval do the lookup. Much easier than
emitting a 13-character code from memory, if the model can find the right words.

I tested that too, and it does not work yet:

| query source | recall@1 | recall@5 |
|---|---|---|
| oracle (gold item name) | 100% | 100% |
| **raw question, no model at all** | **84.4%** | **93.8%** |
| base Qwen3-1.7B rewrites the question | 75.0% | 84.4% |
| **my fine-tuned model rewrites it** | **62.5%** | 71.9% |

Every model in the chain makes retrieval *worse*. The base model degrades good
queries. Asked about "tuition, other school fees, and childcare", which is
verbatim the official item name, it helpfully rewrites it to "Education
expenses". Asked about OER it expands the acronym to "Educational Resources
(OER)", which is a real term from a different field entirely.

My fine-tuned model is worse still, and the reason is the interesting part.
Asked for a search phrase, it emits series IDs:

```
"What did education and communication prices do…"  →  CUUR0000SAEDECU01
"Show me tuition and childcare CPI…"               →  CUUR0000SEEB
"Show me healthcare CPI…"                          →  search_phrase:CUUR0000SEMD Healthcare
```

It has specialized so hard on emitting codes that it can no longer paraphrase.
Note the second line: `CUUR0000SEEB` is the *correct answer*. The model knows the
mapping. It just can't express it in a form the retriever can use, because the
index is over item names and it only speaks in IDs.

That is a useful negative result. It means retrieval cannot be bolted onto this
adapter: the memorization fine-tune destroyed the exact capability retrieval
depends on. The two-step system has to be trained from base, on traces that
include the search step, and Anthropic's caution about small models and query
formulation is now something I've measured on my own data rather than quoted.

### Act 7: the fix was the output format

The agent ecosystem has converged on retrieval for a structurally identical
problem one level up. Hermes Agent, mcp-sieve, and various tool-router plugins
all replace "load every tool schema" with a `search` → `describe` → `call`
bridge. Anthropic's MCP evaluations show accuracy *improving* when tools are
deferred rather than preloaded (49% → 74% on Opus 4) because large catalogs
cause decision paralysis.

Their bottleneck is too many tools. Mine was 400 values in one argument slot. So
I was about to build the two-step system, and then noticed I could get most of
the benefit by changing one thing: **what the model is asked to emit.**

```
get_series(series_id="CUUR0000SAF11")   →   get_series(item="Food at home")
```

The model names the item. Within that namespace a complete catalog name
identifies a single series. That doesn't mean a partial name is safe to use,
or that a valid name is the one the user meant.

I thought the model would find it easier to distinguish *Food at home* from
*Food* than `SAF11` from `SAF1`.

Five seeds, same 43 held-out phrasings:

| target format | exact | sd |
|---|---|---|
| `get_series(series_id="CUUR0000SAF11")` | 88.8% | 3.0 |
| `get_series(item="Food at home")` | 92.1% | 1.3 |
| **+ hierarchy-aware resolver** | **94.4%** | **1.3** |

Changing the target accounted for 3.3 points of the observed difference. The
resolver added another 2.3. These are differences on the same questions,
not a significance test for new requests.

{% include bls-progression.html %}

The old resolver picked the shortest name starting with the words I gave it. I wanted
"tobacco" to find *Tobacco and smoking products*. I later removed that rule
and the substring fallback. A short name isn't necessarily a parent category.

Two failures kept showing up: "healthcare" and "OER". I had already seen
both in the test set by the time I started working on aliases.

**And the first run of this experiment reported 23.3%.** A catastrophic
regression that would have killed the idea. It was a scoring bug: the held-out
file still stored raw `series_id` while the model now emitted item names, so
every *correct* answer scored wrong. I caught it because 10 of 43 passed, and
exactly 10 test items have no series ID. I started rendering the expected call with the training formatter. I now
check that it maps back to the original label independently of the resolver.

That's the second phantom regression in this project. Both times the number said
"your change broke it" and both times the number was the broken thing.

A note on the "100% accuracy" claims circulating in the tool-router ecosystem: I
read them. One is 10 out of 10 test cases. Another is 100% on synthetic
validation data generated the same way as its training data. Both are the same
species of number as my original 93%. Copy the architecture; don't quote the
benchmarks.

### Act 8: the alias table

The two failures were "healthcare" → *Medical care* and "OER" → *Owners'
equivalent rent*. I said I was leaving them in. Then I shipped the alias table.

The number, same five adapters, model untouched:

| | exact | sd |
|---|---|---|
| fine-tuned, item names | 94.4% | 1.3 |
| + resolver alias table | 96.7% | 1.3 |

The entire +2.3 points came from `healthcare`. I added the alias knowing it
was a test failure. I originally put that result in a footnote and treated
94.4% as clean. By then I had used the same questions to guide earlier
changes too. Both numbers describe the system on examples I knew.

The tension is that `healthcare` is simultaneously the most obvious synonym a
real user types and one of my two known test failures. Omitting it from a
user-facing resolver to protect a benchmark would be absurd. So no option was
both maximally useful and maximally clean.

OER is still failing. The model emits `item="Education and communication"`, a
hallucination the resolver cannot repair. That is a model error, not a vocabulary
gap, and an alias does nothing for it.

## What the resolver never saw

I tried three questions with the saved adapter:

- Show me energy CPI from 2023 to 2024.
- Show me energy CPI in Chicago from 2023 to 2024.
- Show me energy prices excluding gasoline from 2023 to 2024.

All three produced the same call:

```python
get_series(item="Energy", start="2023", end="2024")
```

If I pass `Energy in Chicago` to the old resolver, it silently chooses the
US average. I can fix that by refusing partial matches. But here the model
had already dropped Chicago. No change to the lookup table could recover it.

I added an optional check that compares a proposed `get_series` call with the
original question. It accepts a narrow set of phrasings with a literal CPI
name and matching years. Otherwise the caller has to ask. It let the first
question through and stopped the other two. On the original 24 `get_series`
questions it accepted 14 and referred 10 for confirmation. I used some of
those phrasings to write the check, so that's a measure of coverage on known
examples, not a safety guarantee.

I also checked two requests against the live BLS API. For energy and airline
fares, the MCP results matched the 24 monthly observations I fetched directly
by ID for each series in 2023 and 2024. That verifies the path for those
requests. It doesn't validate every answer the model can produce.

## What I would do differently

**Check which tokens contribute to the loss.** On short completions I'd
compare masked and unmasked runs before trusting a stopping rule.

**Report a distribution, not a run.** Three seeds minimum, five if the difference
matters. At n=43 with a standard deviation of about 6 points, a single number is close to
meaningless. If you only rerun the results you dislike, you will systematically
publish your luckiest draws.

**Write assertions, not intentions.** "The splits are disjoint" is a claim. A
build that fails when they aren't is a guarantee. Mine now refuses to run if any
series ID is absent from the catalog, if any example appears twice, if any
concept is missing from training, or if any label mentions dates its question
doesn't.

**Choose the split for the question.** New phrasings and new concepts test
different things. I only tested the former in the final comparison.

**Measure the baseline on the same task.** For search, compare the top ID
on the same CPI questions. For tool calls, score the function and arguments.

**Once you've read your test failures, you can't un-read them.** The honest
options narrow. If you're building something that touches items you know failed,
validate it on val, not test. I didn't; I reported both numbers and disclosed the
contamination. Honest, not maximally rigorous. The difference matters.

## Results

I reran the saved v10 adapter (seed 0) with the stricter scorer and aliases.
It got **42 of 43** complete calls right before the optional check. OER was
the miss. For CPI ID retrieval alone it got **31 of 32**, versus **27 of 32**
for raw BM25. These are regression checks, not a new blind test.

The expanded set was less flattering. It includes those 43 questions and 33
more. The adapter picked the right tool on **76 of 76** but got the full call
right on **62 of 76**. That's just **20 of 33** on the added examples. Asked
for the energy series by its actual ID, `CUUR0000SA0E`, it named *Education
and communication*. When I already have the ID, I should skip the model.

The historical results below used the old scorer. I reused the same 43
phrasings throughout these runs. They were absent from training, but I saw
failures during development. The fine-tuned rows show means and standard
deviations across five training seeds. They don't measure uncertainty over
new questions. That requires a fresh set after freezing the system.

| | tool | entity | exact |
|---|------|--------|-------|
| base Qwen3-1.7B | 72.1% | 9.3% | 9.3% |
| fine-tuned, emitting series IDs | 99.1% +/- 1.3 | 89.8% +/- 2.1 | 88.8% +/- 3.0 |
| **fine-tuned, emitting item names** | **99.1% +/- 1.3** | **94.4% +/- 1.3** | **94.4% +/- 1.3** |
| &nbsp;&nbsp;+ resolver alias table | 99.1% +/- 1.3 | 96.7% +/- 1.3 | 96.7% +/- 1.3 <sup>†</sup> |

- **tool**: correct function chosen, out of six
- **entity**: plus the load-bearing argument (series ID / query / survey)
- **exact**: all parsed keyword arguments matched after resolving names

<sup>†</sup> Same five adapters, model untouched. The entire +2.3pp is the
`healthcare` alias, added knowing it was a held-out failure. See Act 8.

A 67MB adapter on an M4 Mini, for the 35 concepts it was taught. I want to
resist rounding that 99.1% to "100%"; four of five seeds hit 43/43 and the
temptation to quote the clean number is exactly the reflex this whole exercise
was about.

Worth stating the cost honestly: the config fix took the adapter from 19MB to
67MB, because it raised LoRA rank from 8 to 16 and adapted all 28 transformer
blocks instead of the last 16. So +4.5 points of exact match came with 3.5x the
adapter size. I did not sweep that tradeoff; rank 8 across all layers might get
most of the gain at half the size, and I have not checked.

One last operational note, learned the annoying way: I ran an evaluation
concurrently with a training job on the same GPU and got different numbers for
identical weights. Not non-determinism (two isolated runs are byte-identical),
but under memory pressure MLX returned different results rather than simply
running slower. I nearly wrote up a phantom regression from it. Score on a quiet
machine.

Code: [github.com/kovashikawa/bls_data](https://github.com/kovashikawa/bls_data).

## References

- Huerta-Enochian, M. & Ko, S. Y. (2024). "Instruction Fine-Tuning: Does Prompt
  Loss Matter?" EMNLP 2024. [arXiv:2401.13586](https://arxiv.org/abs/2401.13586)
- Guo, H., Dennis, S., Patil, R., & Shabahang, K. (2026). "When Mean CE Fails:
  Median CE Can Better Track Language Model Quality."
  [arXiv:2605.24667](https://arxiv.org/abs/2605.24667). Finds mean cross-entropy
  rising while held-out accuracy stays near peak, in Qwen2.5-1.5B SFT.
- Apicella, A., Isgrò, F., Pollastro, A., & Prevete, R. (2026). "Don't stop me
  now: Rethinking Validation Criteria for Model Parameter Selection."
  [arXiv:2602.22107](https://arxiv.org/abs/2602.22107). Finds early stopping on
  validation *accuracy* performs worst for neural classifiers, favouring
  loss-based criteria. Worth reading against this post: their objection is to
  early stopping specifically, and they find post-hoc selection across all epochs
  comparable to loss-based selection.
- Chatterjee, A., Renduchintala, H. S. V. N. S. K., Bhatia, S., & Chakraborty, T.
  (2025). "On the Effect of Instruction Tuning Loss on Generalization."
  [arXiv:2507.07817](https://arxiv.org/abs/2507.07817). Finds fully masking
  prompt tokens is rarely optimal either; a low-to-moderate prompt weight usually
  beats both extremes.
- Vaughn, D. (2024). "To Mask or Not to Mask: The Effect of Prompt Tokens on
  Instruction Tuning." Towards Data Science.
