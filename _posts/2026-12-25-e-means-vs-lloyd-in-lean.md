---
layout: single
author_profile: true
title: "e-means vs. k-means, checked in Lean"
language_pair: e-means-vs-lloyd-in-lean
excerpt: "Full-batch k-means and e-means target the same loss. A four-point example checked in Lean shows what changes when centroids update after each batch."
description: "Full-batch k-means and e-means target the same loss. A four-point example checked in Lean shows what changes when centroids update after each batch."
date: 2026-12-25
categories:
  - ai
tags:
  - clustering
  - k-means
  - e-means
  - lean
header:
  og_image: /assets/images/og/e-means-vs-lloyd-in-lean-plot.jpg
toc: false
---

In [my first post on e-means](/ai/e-means-k-means-worth-another-look/), I focused on how many passes it takes to reach the same loss as Lloyd's k-means and how Jevons paradox is moving some of the recent AI progress.

As I'm learning Lean, I started with a difference I could check by hand. A pass of Lloyd's algorithm, the full-batch version of k-means, can't raise the training loss. Does the update in e-means have the same guarantee? This is a fun formal verification exercise.

## What each update sees

Both methods choose `k` centers, called centroids, to minimize the sum of squared distances from each point to its nearest centroid. The paper reports the mean instead, but dividing by the same number of points doesn't change the comparison.

The full-batch update assigns every point to its nearest centroid before moving any of the centroids. Then it replaces each nonempty cluster's centroid with the mean of its assigned points. The mean minimizes squared error for those assignments, and reassigning to the nearest new centroid can't make that error worse. That's why the total training loss can't go up, assuming empty centroids are left alone.

The [e-means update](https://arxiv.org/html/2611.09501v2#S4.SS1) assigns one batch at a time, using the centroids it has at that moment. For each cluster, it keeps a running count and sum. On each update, it gives the old count and sum weight `γ` and the new batch's contributions weight `1 - γ`. The new centroid is the running sum divided by the running count. That's an exponential moving average (EMA) of counts and sums, not an average of the batch centroids. A batch that sends more points to a cluster has more influence on its center, all else equal.

## Same points, different order

I start with four points, `0, 4, 20, 20`, and choose centroids that the full-batch update would leave alone. The first two points average to `2`, and the other two are already at `20`, so the starting centroids are `(2, 20)`.

For the EMA update, split the same points into batches `A = [0, 20]` and `B = [4, 20]`. The paper starts the running counts near zero and varies `γ`. To keep the arithmetic simple, start each count at `1`, set the sums to match the starting centroids, and use `γ = 1/2` for both batches. Each batch contributes one point per cluster, so the counts stay at `1`. The left centroid moves halfway toward `0` or `4` each time. The right centroid stays at `20`.

| Update | Left centroid after first batch | Final left centroid | Total loss |
| --- | ---: | ---: | ---: |
| Start | | 2 | 8 |
| Lloyd, one pass | | 2 | 8 |
| EMA, A then B | 1 | 2.5 | 8.5 |
| EMA, B then A | 3 | 1.5 | 8.5 |

<figure style="max-width: 480px;">
  <img src="{{ '/assets/images/e-means-vs-lloyd-in-lean/centroid-loss.svg' | relative_url }}" alt="Total loss versus left centroid, with the right centroid fixed at 20. Lloyd leaves the left centroid at 2 with loss 8. After both EMA batches at decay one half, B then A ends at 1.5 and A then B ends at 2.5, both with loss 8.5." width="480" height="310" />
  <figcaption>At γ = 1/2, both batch orders end at total loss 8.5, on opposite sides of the starting point. Lloyd leaves the centroid at 2 with total loss 8.</figcaption>
</figure>

No point switches clusters here. The weighting alone is enough to move the centroid away from the minimum.

## Checking the example in Lean

[Lean](https://lean-lang.org/doc/reference/latest/Introduction/) is a programming language and a proof assistant. Here the program defines the two updates and the loss, using exact fractions rather than floating-point numbers. The theorem says what I want to check about those definitions:

```lean
theorem ema_raises_full_loss :
    loss points (centers start) < loss points ab ∧
    loss points (centers start) < loss points ba := by
  decide +kernel
```

Read `∧` as "and." `points` is the full dataset, `centers start` is the starting pair, and `ab` and `ba` are the pairs after running the batches in each order. The proof uses [`decide +kernel`](https://lean-lang.org/doc/reference/latest/Tactic-Proofs/Tactic-Reference/#tactic-ref-decision) to check both comparisons by exact computation. One example is enough to rule out a guarantee that the EMA update never raises the loss. It isn't enough to tell me how often the loss goes up.

## From one value to every fixed decay

The next question for me was whether `1/2` was doing any special work. For the same four points, batches, and starting counts, Lean proves that **every fixed rational decay `0 < γ < 1` raises the total loss in either batch order**, before finalization.

The left centroid stays between `0` and `4`, so the assignments stay put. If that centroid is `c`, the two points on the right contribute zero. The total loss is `c² + (4 − c)²`, or `8 + 2(c − 2)²`. After the two batches, the left centroid is `2 + 2(1 − γ)²` in one order and `2 − 2(1 − γ)²` in the other. Lean checks that both orders give the same final loss, `8 + 8(1 − γ)⁴`, which is strictly greater than `8`.

That's the part I wanted to learn in Lean: first check the numbers, then leave `γ` unknown and prove what holds for all its allowed values. The [complete Lean file]({{ '/assets/code/e-means/EmeansVsLloyd.lean' | relative_url }}) has both proofs and runs on Lean 4.35.0 without Mathlib.

## Before and after finalization

This is a counterexample for the EMA update, not for the full e-means algorithm. The full method changes `γ` over time, can revive underused clusters, and has a [finalization step](https://arxiv.org/html/2611.09501v2#S4.SS2). By default it uses the mean of the points assigned to each cluster during the last epoch. For the worked example with `γ = 1/2`, Lean checks that this puts the centroids back at `(2, 20)` in either order.

The full-batch update can't raise the training loss. The Lean proof shows that the EMA update doesn't inherit that guarantee. Neither tells me which run reaches a given loss on held-out data first.
