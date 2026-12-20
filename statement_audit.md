# YM-B18: does the Lean theorem state the block's claim?

Lean source: `Challenge.lean` of github.com/tejasvi/u1-wilson-area-law-lean at commit
`9f8ec8a3779a3bfec56965bc9a633651cddae320`; `lake comparator` ties these definitions to the ones that the proof uses.
Block text: Physics Commons Yang–Mills collection, `data/yangmills.json` (updated 2026-12-19), node YM-B18.

> For compact U(1) on the three-dimensional Wilson lattice, prove that there is an absolute c such that for every
> b > 0 there are σ(b) > 0 and R₁(b) with ⟨cos θ_{C_{R,T}}⟩_{Λ,b} ≤ exp[−σ(b)RT + c(R+T)] whenever min(R,T) ≥ R₁(b),
> for coordinate rectangles, uniformly in free finite boxes containing the loop.

The Lean statement, `U1.Main.thm_1_2 : U1.AreaLaw`, unfolds (checked by `Iff.rfl` in `scripts/Probes.lean`) to

```lean
∃ c : ℝ, ∀ β : ℝ, 0 < β → ∃ σ : ℝ, 0 < σ ∧ ∃ R₁ : ℕ,
  ∀ C : Rect, R₁ ≤ C.R → R₁ ≤ C.T → ∀ B : Box, C.InBox B →
    B.wilsonLoop β C.chain ≤ Real.exp (-σ * C.R * C.T + c * (C.R + C.T))
```

## Clause by clause

| Block clause | Lean | Verdict |
|---|---|---|
| "an absolute c" | `∃ c : ℝ` before `∀ β` | same; c is chosen before the coupling |
| "for every b > 0" | `∀ β : ℝ, 0 < β →` | same; the block's b is the coefficient of Re Tr U_p = cos θ_p, the Lean β multiplies cos θ_p (see weight row) |
| "there are σ(b) > 0 and R₁(b)" | `∃ σ : ℝ, 0 < σ ∧ ∃ R₁ : ℕ` after `β` | same (R₁ a natural number, which loses nothing for integer sides) |
| "whenever min(R,T) ≥ R₁(b)" | `R₁ ≤ C.R → R₁ ≤ C.T →` | same |
| "for coordinate rectangles" | `C : Rect`: corner `x₀ ∈ ℤ³`, directions `μ ≠ ν` in `Fin 3`, sides `R, T : ℕ` | same: every axis-parallel rectangle in every coordinate plane, any position, either orientation |
| "uniformly in free finite boxes containing the loop" | `∀ B : Box, C.InBox B →` after σ and R₁ | same; `InBox` asks the four corners to be sites of B, and boxes are products of integer intervals, so the whole rectangle and its loop lie in B |
| free boundary conditions | `Box.bonds`: both endpoints in B; `Box.plaqs`: all four corners in B | same as the paper's Definition 1.1 |
| the Wilson measure, U(1) | `wilsonWeight β θ = ∏_p exp(β · cos θ_p)`, `θ_p = Σ_e [p:e] θ_e` with the standard cubical incidences `plaqBondInc` | same; θ_e ∈ ℝ/2πℤ |
| a priori measure | `volume` on `B.complex.E → Angle` = product (`Measure.pi`) of Haar measures on `AddCircle (2π)` | checked in `Probes.lean` (`rfl`, `AddCircle.measure_univ`, `IsAddHaarMeasure`) |
| ⟨cos θ_C⟩_{Λ,b} | `B.wilsonLoop β C.chain = (∫ cos θ_C · weight) / (∫ weight)`, θ_C = Σ_e C_e θ_e | same; normalized (partition function > 0, expectation of a constant = the constant, empty loop = 1: `Probes.lean`) |
| the loop C_{R,T} | `C.chain = ∂Ξ`, boundary of the flat rectangle Ξ (2-chain with coefficients ±1 on its RT plaquettes) | same; checked on a 2 × 1 rectangle: ±1 on the six boundary bonds, 0 on the interior bond (`Probes.lean`, kernel `decide`) |
| exp[−σRT + c(R+T)] | `Real.exp (-σ * C.R * C.T + c * (C.R + C.T))` | same |

## Points a reader might worry about

* **Junk values.** Lean defines x/0 = 0 and the integral of a non-integrable function as 0, so a quotient could make
  the inequality true for a definitional reason. It does not here: the partition function is strictly positive
  (`integral_wilsonWeight_pos`), the expectation of a constant is that constant (`wilsonExp_const`) and the empty loop
  has Wilson loop exactly 1 (`Box.wilsonLoop_zero`). All three are re-checked in `Probes.lean`.
* **The measure.** Checked to be the product of Haar measures on ℝ/2πℤ, not a degenerate measure.
* **Absolute c.** The paper itself remarks (after Theorem 1.2) that an area law with a β-dependent perimeter constant
  c′(β) implies one with c = 0, at the cost of halving σ and enlarging R₁. So the absoluteness of c adds little; the
  content of the theorem is the uniformity over boxes. The block asks for exactly what the Lean theorem states.
* **Infinite volume.** The block asks only for the finite-box bound; `U1.Main.rem_8_1` additionally states it for
  `wilsonLoopInf`, the supremum over boxes, which is the paper's infinite-volume Wilson loop (Remark 8.1).
* **Which paper version.** arXiv:2611.38488v1 (28 Nov 2026) is, apart from the arXiv stamp, line-for-line the text of
  Zenodo version 4 (doi:10.5281/zenodo.23749879, 28 Oct 2026); Theorem 1.2 reads identically in both. The errors and
  gaps that the companion documents concern version 1 of the paper; versions 2 and later apply the corrections.

## Verdict on the encoding

The Lean statement `U1.AreaLaw` is the block's statement, with the same quantifier order, the same model (U(1)
Wilson action, free boundary conditions, Haar a priori measure) and the same observable, and its definitions take
no junk values. Nothing in the statement depends on parameters of the proof.
