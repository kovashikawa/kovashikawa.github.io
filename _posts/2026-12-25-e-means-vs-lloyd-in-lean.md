---
layout: single
author_profile: true
title: "e-means vs. Lloyd's k-means, checked in Lean"
excerpt: "Lloyd's k-means and e-means target the same loss. A four-point example checked in Lean shows what changes when centroids update after each batch."
description: "Lloyd's k-means and e-means target the same loss. A four-point example checked in Lean shows what changes when centroids update after each batch."
date: 2026-12-25
categories:
  - ai
tags:
  - clustering
  - k-means
  - e-means
  - lean
header:
  og_image: /assets/images/og/e-means-vs-lloyd-in-lean.jpg
toc: false
---

In [my first post on e-means](/ai/e-means-k-means-worth-another-look/), I focused on how many passes it takes to reach the same loss as Lloyd's k-means. I'm learning Lean, so I started with a difference I could check by hand. A full pass of Lloyd's k-means can't raise the training loss. Does the update in e-means have the same guarantee?

## What each update sees

Both methods choose `k` centers, called centroids, to make points close to their nearest center. The loss is the sum of those squared distances. The paper reports the mean instead, but dividing by the same number of points doesn't change the comparison.

A Lloyd pass has two steps. First, assign every point to its nearest centroid. Then replace each nonempty cluster's centroid with the mean of its assigned points. The mean minimizes squared error for those assignments, and reassigning to the nearest new centroid can't make that error worse. That's why an exact Lloyd pass doesn't increase the full training loss, assuming empty centroids are left alone.

The [e-means update](https://arxiv.org/html/2611.09501v2#S4.SS1) assigns one batch at a time, using the centroids it has at that moment. For each cluster, it keeps a running count and sum. On each update, it gives the old count and sum weight `γ` and the new batch's contributions weight `1 - γ`. The new centroid is the running sum divided by the running count. That's an exponential moving average (EMA) of counts and sums, not an average of the batch centroids. A batch that sends more points to a cluster has more influence on its center, all else equal.

## Same points, different order

Take the points `0, 4, 20, 20` and start the centroids at `(2, 20)`. Lloyd leaves them there: the first two points average to `2`, and the other two are already at `20`.

For the EMA update, split the same points into batches `A = [0, 20]` and `B = [4, 20]`. The paper starts the running counts near zero and varies `γ`. To keep the arithmetic simple, start each count at `1`, set the sums to match the starting centroids, and use `γ = 1/2` for both batches. Each batch contributes one point per cluster, so the counts stay at `1`. The left centroid moves halfway toward `0` or `4` each time. The right centroid stays at `20`.

| Update | Left centroid after first batch | Final left centroid | Full squared error |
| --- | ---: | ---: | ---: |
| Start | | 2 | 8 |
| Lloyd, one pass | | 2 | 8 |
| EMA, A then B | 1 | 5/2 | 17/2 |
| EMA, B then A | 3 | 3/2 | 17/2 |

The last batch pulls the centroid toward itself. The order changes the final centroid, and either order raises the **total loss across all four points** after one pass. No point switches clusters here. The weighting alone is enough.

## Checking the example in Lean

Lean is a programming language and a proof assistant. Here the program defines the two updates and the loss, using exact fractions rather than floating-point numbers. The theorem says what I want to check about those definitions:

```lean
theorem ema_raises_full_loss :
    loss points (centers start) < loss points ab ∧
    loss points (centers start) < loss points ba := by
  decide +kernel
```

Read `∧` as "and." `points` is the full dataset, `centers start` is the starting pair, and `ab` and `ba` are the pairs after running the batches in each order. The proof uses [`decide +kernel`](https://lean-lang.org/doc/reference/latest/Tactic-Proofs/Tactic-Reference/#tactic-ref-decision) to check both comparisons by exact computation. One example is enough to rule out a guarantee that the EMA update never raises the loss. It isn't enough to tell me how often the loss goes up.

## From one value to every fixed decay

The next question for me was whether `1/2` was doing any special work. For the same four points, batches, and starting counts, Lean proves that **every fixed rational decay `0 < γ < 1` raises the total loss in either batch order**, before finalization.

The reason is that the left centroid stays between `0` and `4`, so the assignments stay put. If that centroid is `c`, the two points on the right contribute zero. The loss on the left is `c² + (4 − c)²`, or `8 + 2(c − 2)²`. After the two batches, the left centroid is `2 + 2(1 − γ)²` in one order and `2 − 2(1 − γ)²` in the other. Either way it moves away from `2`, and any such move costs loss.

That's the part I wanted to learn in Lean: first check the numbers, then leave `γ` unknown and prove what holds for all its allowed values. The [complete Lean file]({{ '/assets/code/e-means/EmeansVsLloyd.lean' | relative_url }}) has both proofs and runs on Lean 4.35.0 without Mathlib.

## Before and after finalization

This is a counterexample for the EMA update, not for the full e-means algorithm. The full method changes `γ` over time, can revive underused clusters, and has a [finalization step](https://arxiv.org/html/2611.09501v2#S4.SS2). By default it uses the mean of the points assigned to each cluster during the last epoch. For the worked example with `γ = 1/2`, Lean checks that this puts the centroids back at `(2, 20)` in either order.

Lloyd's guarantee says one pass can't raise the training loss. The Lean proof shows that the EMA update doesn't inherit that guarantee. Neither tells me which run reaches a given loss on held-out data first.
