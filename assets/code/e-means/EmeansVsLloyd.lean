import Lean

/-
Exact, one-dimensional, two-centroid model. The EMA step implements
Equations (2)-(4) of https://arxiv.org/html/2611.09501v2#S4.SS1.
Initialization, scheduling and revival are out of scope. The example
also models last-epoch-mean finalization when no clusters are revived.

Run: elan run leanprover/lean4:v4.35.0 lean EmeansVsLloyd.lean
-/

namespace EmeansVsLloyd

abbrev Centers := Rat × Rat

def sqDist (x c : Rat) : Rat := (x - c) ^ 2

def loss (xs : List Rat) (c : Centers) : Rat :=
  (xs.map fun x => min (sqDist x c.1) (sqDist x c.2)).sum

def split (xs : List Rat) (c : Centers) : List Rat × List Rat :=
  xs.partition fun x => decide (sqDist x c.1 ≤ sqDist x c.2)

def meanOr (xs : List Rat) (old : Rat) : Rat :=
  if xs.isEmpty then old else xs.sum / (xs.length : Rat)

def lloydStep (xs : List Rat) (c : Centers) : Centers :=
  let (left, right) := split xs c
  (meanOr left c.1, meanOr right c.2)

structure Stats where
  count : Rat
  total : Rat

def Stats.center (s : Stats) : Rat := s.total / s.count

def emaUpdate (γ : Rat) (old : Stats) (xs : List Rat) : Stats :=
  ⟨γ * old.count + (1 - γ) * (xs.length : Rat),
   γ * old.total + (1 - γ) * xs.sum⟩

abbrev EmaState := Stats × Stats

def centers (s : EmaState) : Centers := (s.1.center, s.2.center)

def emaStep (γ : Rat) (s : EmaState) (batch : List Rat) : EmaState :=
  let (left, right) := split batch (centers s)
  (emaUpdate γ s.1 left, emaUpdate γ s.2 right)

def a : List Rat := [0, 20]
def b : List Rat := [4, 20]
def points : List Rat := a ++ b

def start : EmaState := (⟨1, 2⟩, ⟨1, 20⟩)
def half : Rat := 1 / 2

def afterA : EmaState := emaStep half start a
def afterB : EmaState := emaStep half start b
def ab : Centers := centers (emaStep half afterA b)
def ba : Centers := centers (emaStep half afterB a)

def lastEpochMean (γ : Rat) (s : EmaState) (first second : List Rat) : Centers :=
  let (l₁, r₁) := split first (centers s)
  let mid := emaStep γ s first
  let (l₂, r₂) := split second (centers mid)
  let finish := centers (emaStep γ mid second)
  (meanOr (l₁ ++ l₂) finish.1, meanOr (r₁ ++ r₂) finish.2)

theorem lloyd_fixed : lloydStep points (centers start) = (2, 20) := by
  decide +kernel

theorem ema_batch_order : ab ≠ ba := by
  decide +kernel

theorem ema_raises_full_loss :
    loss points (centers start) < loss points ab ∧
    loss points (centers start) < loss points ba := by
  decide +kernel

theorem trace_values :
    (centers start, centers afterA, centers afterB, ab, ba) =
      ((2, 20), (1, 20), (3, 20), (5 / 2, 20), (3 / 2, 20)) ∧
    (loss points (centers start), loss points (centers afterA),
      loss points (centers afterB), loss points ab, loss points ba) =
      (8, 10, 10, 17 / 2, 17 / 2) := by
  decide +kernel

theorem finalization_restores_lloyd :
    lastEpochMean half start a b = (2, 20) ∧
    lastEpochMean half start b a = (2, 20) := by
  decide +kernel

theorem assignments_stay_fixed :
    split a (centers start) = ([0], [20]) ∧
    split b (centers afterA) = ([4], [20]) ∧
    split b (centers start) = ([4], [20]) ∧
    split a (centers afterB) = ([0], [20]) := by
  decide +kernel

/- For left centroids in [0, 4], assignment is stable: 0 and 4
stay on the left, and 20 stays on the right. -/
private theorem near_left (x c : Rat) (hx₄ : x ≤ 4)
    (hc₀ : 0 ≤ c) (hc₄ : c ≤ 4) : sqDist x c ≤ sqDist x 20 := by
  have h : 0 ≤ (20 - c) * (20 + c - 2 * x) :=
    Rat.mul_nonneg (by grind) (by grind)
  unfold sqDist
  grind

private theorem twenty_goes_right (c : Rat) (hc₄ : c ≤ 4) :
    sqDist 20 20 < sqDist 20 c := by
  have h : 0 < (20 - c) * (20 - c) := Rat.mul_pos (by grind) (by grind)
  unfold sqDist
  grind

private theorem split_pair (x c : Rat) (hx₄ : x ≤ 4)
    (hc₀ : 0 ≤ c) (hc₄ : c ≤ 4) : split [x, 20] (c, 20) = ([x], [20]) := by
  have h₁ := near_left x c hx₄ hc₀ hc₄
  have h₂ := Rat.not_le.mpr (twenty_goes_right c hc₄)
  simp [split, List.partition, List.partition.loop, h₁, h₂]

/-- With one point per cluster, both running counts remain one. -/
private theorem one_point_step (γ c x : Rat) (hx₄ : x ≤ 4)
    (hc₀ : 0 ≤ c) (hc₄ : c ≤ 4) :
    emaStep γ (⟨1, c⟩, ⟨1, 20⟩) [x, 20] =
      (⟨1, γ * c + (1 - γ) * x⟩, ⟨1, 20⟩) := by
  have hcenters : centers (⟨1, c⟩, ⟨1, 20⟩) = (c, 20) := by
    simp [centers, Stats.center]
    grind
  unfold emaStep
  rw [hcenters, split_pair x c hx₄ hc₀ hc₄]
  simp [emaUpdate] <;> grind

private theorem loss_on_left (c : Rat) (hc₀ : 0 ≤ c) (hc₄ : c ≤ 4) :
    loss points (c, 20) = 8 + 2 * (c - 2)^2 := by
  have h₀ := near_left 0 c (by decide +kernel) hc₀ hc₄
  have h₄ := near_left 4 c (by decide +kernel) hc₀ hc₄
  have h₂₀ := Rat.not_le.mpr (twenty_goes_right c hc₄)
  simp [loss, points, a, b, Rat.min_def, h₀, h₄, h₂₀]
  unfold sqDist
  grind

private theorem ema_centroids_for_fixed_decay (γ : Rat) (hγ₀ : 0 < γ) (hγ₁ : γ < 1) :
    centers (emaStep γ (emaStep γ start a) b) = (2 + 2 * (1 - γ)^2, 20) ∧
    centers (emaStep γ (emaStep γ start b) a) = (2 - 2 * (1 - γ)^2, 20) := by
  have ha : emaStep γ start a = (⟨1, 2 * γ⟩, ⟨1, 20⟩) := by
    unfold start a
    rw [one_point_step γ 2 0 (by decide +kernel)
      (by decide +kernel) (by decide +kernel)]
    congr 2 <;> grind
  have hb : emaStep γ start b = (⟨1, 4 - 2 * γ⟩, ⟨1, 20⟩) := by
    unfold start b
    rw [one_point_step γ 2 4 (by decide +kernel)
      (by decide +kernel) (by decide +kernel)]
    congr 2 <;> grind
  constructor
  · rw [ha]
    unfold b
    rw [one_point_step γ (2 * γ) 4 (by decide +kernel)
      (by grind) (by grind)]
    simp [centers, Stats.center]
    grind
  · rw [hb]
    unfold a
    rw [one_point_step γ (4 - 2 * γ) 0 (by decide +kernel)
      (by grind) (by grind)]
    simp [centers, Stats.center]
    grind

/-- For the four-point example, both batch orders give the same exact full
loss before finalization, despite ending at different centroids. -/
theorem ema_exact_final_loss_for_fixed_decay (γ : Rat) (hγ₀ : 0 < γ) (hγ₁ : γ < 1) :
    loss points (centers (emaStep γ (emaStep γ start a) b)) = 8 + 8 * (1 - γ)^4 ∧
    loss points (centers (emaStep γ (emaStep γ start b) a)) = 8 + 8 * (1 - γ)^4 := by
  obtain ⟨hab, hba⟩ := ema_centroids_for_fixed_decay γ hγ₀ hγ₁
  have hdecay : 0 < 1 - γ := by grind
  have hpos : 0 < (1 - γ)^2 := by
    have := Rat.mul_pos hdecay hdecay
    grind
  have hq : (1 - γ)^2 ≤ 1 := by
    have h : 0 ≤ γ * (2 - γ) := Rat.mul_nonneg (by grind) (by grind)
    grind
  rw [hab, hba, loss_on_left _ (by grind) (by grind), loss_on_left _ (by grind) (by grind)]
  grind

/-- With these points and initial counts, any fixed rational decay strictly
between zero and one raises the full loss in either order before finalization. -/
theorem ema_raises_full_loss_for_fixed_decay (γ : Rat) (hγ₀ : 0 < γ) (hγ₁ : γ < 1) :
    loss points (centers start) < loss points (centers (emaStep γ (emaStep γ start a) b)) ∧
    loss points (centers start) < loss points (centers (emaStep γ (emaStep γ start b) a)) := by
  obtain ⟨hab, hba⟩ := ema_exact_final_loss_for_fixed_decay γ hγ₀ hγ₁
  have hstart : loss points (centers start) = 8 := by decide +kernel
  have hdecay : 0 < 1 - γ := by grind
  have hsquare := Rat.mul_pos hdecay hdecay
  have hfourth := Rat.mul_pos hsquare hsquare
  rw [hab, hba, hstart]
  grind

#print axioms ema_exact_final_loss_for_fixed_decay
#print axioms ema_raises_full_loss_for_fixed_decay
#print axioms lloyd_fixed
#print axioms ema_batch_order
#print axioms ema_raises_full_loss
#print axioms trace_values
#print axioms finalization_restores_lloyd
#print axioms assignments_stay_fixed

end EmeansVsLloyd
