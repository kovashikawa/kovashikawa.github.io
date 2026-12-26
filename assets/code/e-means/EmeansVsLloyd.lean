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

#print axioms lloyd_fixed
#print axioms ema_batch_order
#print axioms ema_raises_full_loss
#print axioms trace_values
#print axioms finalization_restores_lloyd
#print axioms assignments_stay_fixed

end EmeansVsLloyd
