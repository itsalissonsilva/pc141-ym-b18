import U1
/-!
Independent probes for PC-141 / YM-B18 (written for this audit, not part of the formalization).
Run from the root of u1-wilson-area-law-lean at commit 9f8ec8a:
    lake env lean /path/to/Probes.lean
Each `example` is checked by Lean's kernel; `#eval` lines are sanity printouts (not kernel-checked);
`#print axioms` lists the axioms of the main theorems.
-/
open U1 MeasureTheory

/-! ## 1. The statement compared with the YM-B18 block, unfolded -/

-- The main theorem has exactly the block's quantifier structure: an absolute c, then every β > 0,
-- then σ > 0 and R₁, then every rectangle with min(R,T) ≥ R₁ and every box containing it.
example : U1.AreaLaw ↔
    ∃ c : ℝ, ∀ β : ℝ, 0 < β → ∃ σ : ℝ, 0 < σ ∧ ∃ R₁ : ℕ,
      ∀ C : Rect, R₁ ≤ C.R → R₁ ≤ C.T → ∀ B : Box, C.InBox B →
        B.wilsonLoop β C.chain ≤ Real.exp (-σ * C.R * C.T + c * (C.R + C.T)) := Iff.rfl

-- The Wilson loop is the normalized expectation of cos θ_C with weight ∏_p exp(β cos θ_p).
example (B : Box) (β : ℝ) (C : Bond → ℤ) : B.wilsonLoop β C =
    (∫ θ, B.complex.cosObs (B.restrict C) θ * ∏ p, Real.exp (β * cosA (B.complex.plaqAngle θ p))) /
      ∫ θ, ∏ p, Real.exp (β * cosA (B.complex.plaqAngle θ p)) := rfl

/-! ## 2. No junk values: the expectation is a genuine normalized expectation -/

-- The partition function is positive, so the quotient is never Lean's 0/0 = 0.
example (B : Box) (β : ℝ) : 0 < ∫ θ, B.complex.wilsonWeight β θ :=
  B.complex.integral_wilsonWeight_pos β
-- Normalization: the expectation of a constant is that constant.
example (B : Box) (β c : ℝ) : B.complex.wilsonExp β (fun _ => c) = c :=
  B.complex.wilsonExp_const β c
-- The empty loop has Wilson loop exactly 1, and every Wilson loop lies in [-1, 1].
example (B : Box) (β : ℝ) : B.wilsonLoop β 0 = 1 := B.wilsonLoop_zero β
example (B : Box) (β : ℝ) (C : Bond → ℤ) : |B.wilsonLoop β C| ≤ 1 := B.abs_wilsonLoop_le_one β C

/-! ## 3. The measure is the product of Haar measures on the circle ℝ/2πℤ -/

example (X : FinComplex) :
    (volume : Measure (X.E → Angle)) = Measure.pi fun _ => (volume : Measure Angle) := rfl
example : (volume : Measure Angle) Set.univ = ENNReal.ofReal (2 * Real.pi) :=
  AddCircle.measure_univ (2 * Real.pi)
example : (volume : Measure Angle).IsAddHaarMeasure := inferInstance

/-! ## 4. The loop of a rectangle is its oriented boundary -/

/-- The rectangle with corner 0, sides 2 e₀ and 1 e₁. -/
def C21 : Rect := ⟨0, 0, 1, by decide, 2, 1⟩

-- For EVERY rectangle, the loop `C.chain` is +1 on the bonds ⟨x₀ + i e_μ, μ⟩ and ⟨x₀ + R e_μ + j e_ν, ν⟩,
-- −1 on ⟨x₀ + i e_μ + T e_ν, μ⟩ and ⟨x₀ + j e_ν, ν⟩ (i < R, j < T) and 0 elsewhere: the oriented boundary of the
-- rectangle. This is the library's kernel-checked `Rect.chain_eq_loop`, restated here with its grid sites unfolded.
example (C : Rect) (e : Bond) : C.chain e =
    (∑ i ∈ Finset.range C.R, if e = ⟨C.x₀ + (i : ℤ) • unit C.μ, C.μ⟩ then 1 else 0)
      + (∑ j ∈ Finset.range C.T,
          if e = ⟨C.x₀ + (C.R : ℤ) • unit C.μ + (j : ℤ) • unit C.ν, C.ν⟩ then 1 else 0)
      - (∑ i ∈ Finset.range C.R,
          if e = ⟨C.x₀ + (i : ℤ) • unit C.μ + (C.T : ℤ) • unit C.ν, C.μ⟩ then 1 else 0)
      - (∑ j ∈ Finset.range C.T, if e = ⟨C.x₀ + (j : ℤ) • unit C.ν, C.ν⟩ then 1 else 0) := by
  have h := C.chain_eq_loop e
  simp only [Rect.gridSite, Nat.cast_zero, zero_smul, add_zero] at h
  exact h

-- Sanity printout (not kernel-checked): all bonds of the window [-1,3]×[-1,2]×[-1,1] where the chain is nonzero.
def window : List (List Int × Fin 3 × Int) :=
  (List.range 5).flatMap fun x => (List.range 4).flatMap fun y => (List.range 3).flatMap fun z =>
    [(0 : Fin 3), 1, 2].filterMap fun d =>
      let s : Site := ![(x : Int) - 1, (y : Int) - 1, (z : Int) - 1]
      let v := C21.chain ⟨s, d⟩
      if v = 0 then none else some ([s 0, s 1, s 2], d, v)
#eval window

/-! ## 5. Axioms of the main theorems -/
#print axioms U1.Main.thm_1_2
#print axioms U1.Main.thm_1_2_explicit
#print axioms U1.Main.rem_8_1
