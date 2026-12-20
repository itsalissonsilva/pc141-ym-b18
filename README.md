# PC-141 / YM-B18: independent verification of the Lean proof of 3D U(1) Wilson-action confinement at every coupling

**Problem:** Physics Commons PC-141 (Yang–Mills existence and mass gap), Yang–Mills collection, block **YM-B18**
"3D U(1) Wilson-action confinement at every coupling" (status open: research problem / verification of claimed proof).

**The result being verified is Tejasvi Singh Tomar's**:
- "Area law for three-dimensional U(1) lattice gauge theory with the Wilson action at every coupling", Theorem 1.2
  (arXiv:2611.38488v1; Zenodo version 4, doi:10.5281/zenodo.23749879);
- its Lean 4 formalization (github.com/tejasvi/u1-wilson-area-law-lean, commit `9f8ec8a`);
- the companion paper (doi:10.5281/zenodo.24628711).

This repository contributes an **independent reproduction of the formal checks**, which is the block's "Reproduce the
formal checks" item, and an **independent audit of the encoding**: does the Lean theorem state the block's claim about
the physical model?

## Result

The block asks for: an absolute c such that for every b > 0 there are σ(b) > 0 and R₁(b) with
⟨cos θ_{C_{R,T}}⟩_{Λ,b} ≤ exp[−σ(b)RT + c(R+T)] whenever min(R,T) ≥ R₁(b), for coordinate rectangles, uniformly in
free finite boxes containing the loop.

| Check | What was done here | Outcome |
|---|---|---|
| Build | clean `lake build U1 Challenge Solution` at commit 9f8ec8a, Lean 4.35.0-rc3, Mathlib c55e6e78 | PASS: "Build completed successfully (4291 jobs)", 888 library modules; the only `sorry` warnings are the 25 deliberate placeholders in the statement file `Challenge.lean` |
| Source scan | grep of all 887 + 1 library files | 0 `axiom`, 0 `sorry`, 0 `native_decide`, 0 `implemented_by`/`unsafe`/`@[extern]`/`ofReduceBool`/`skipKernelTC` |
| Axioms | `lake env lean PrintAxioms.lean` | PASS: all 17 theorems depend only on `propext`, `Classical.choice`, `Quot.sound` |
| Statement fidelity | clause-by-clause comparison of `U1.AreaLaw` with the block ([statement_audit.md](statement_audit.md)) | the Lean statement is the block's statement: same quantifier order, model, boundary conditions, a priori measure and observable |
| Non-vacuity probes | own Lean file [scripts/Probes.lean](scripts/Probes.lean), kernel-checked against the built library | PASS: the statement unfolds by `Iff.rfl` to the block's form; the expectation is a genuine normalized expectation (partition function > 0, ⟨const⟩ = const, empty loop = 1); the measure is the product Haar measure on ℝ/2πℤ; the loop of every rectangle is its oriented boundary |
| Statement/solution comparison and kernel replay | `lake comparator --config comparator.json`, **with the bubblewrap sandbox** (the author's documented run used `--inadvisably-no-sandbox`) | see [outputs/comparator.log](outputs/comparator.log): statements of all 25 compared declarations equal; nanoda kernel accepts; Lean default kernel accepts; final verdict "Your solution is okay!" |
| Audited code = registered code | [scripts/compare_archive.py](scripts/compare_archive.py): Zenodo archive `u1lean-a187a42.zip` (the audited formalization) against the GitHub port | with comments stripped, all 888 archived files match after the documented module-system port; the only code changes are the two the GitHub README lists |
| Paper versions | text diff of arXiv:2611.38488v1 and Zenodo v4 | identical apart from the arXiv stamp; the errors and gaps the companion documents concern version 1 |

**Conclusion.** The theorem `U1.Main.thm_1_2 : U1.AreaLaw` is a faithful formal statement of YM-B18, and its proof is
accepted by two independent kernels with only Lean's standard axioms, on a clean build here. This independently confirms
the claimed result in the block's own terms: for compact U(1) on the 3D Wilson lattice, the area law holds at every
coupling with an absolute perimeter constant, uniformly in free finite boxes.

## What this does not establish

* **The trusted base.** The verification trusts the Lean kernel and nanoda, Mathlib's definitions of `AddCircle`, the
  product measure and the Bochner integral, and the correctness of `lake comparator`. It does not trust the
  formalization's 221,290 lines of proofs, which the kernels checked.
* **The informal proof.** I did not referee the 155-page paper or its 185-page supplement. The formal proof makes that
  unnecessary for the truth of the stated theorem, but not for understanding it.
* **Beyond the block.** I checked only the YM-B18 statement (`thm_1_2`), plus `thm_1_2_explicit` and `rem_8_1` in the
  axiom and probe checks. Corollaries 1.3 and 1.4, Proposition 9.1 and Appendix E were built, axiom-checked and compared,
  but their statements were not audited here.
* **Toolchain provenance.** elan's default download host (release.lean-lang.org) was blocked in this environment, so the
  Lean toolchain came from the official GitHub release asset of `leanprover/lean4` v4.35.0-rc3. Its reported commit,
  470d5ce1, and the SHA-256 are in [outputs/sha256_inputs.txt](outputs/sha256_inputs.txt).

## Reproduce

```bash
git clone https://github.com/tejasvi/u1-wilson-area-law-lean && cd u1-wilson-area-law-lean
git checkout 9f8ec8a3779a3bfec56965bc9a633651cddae320
lake exe cache get
lake build U1 Challenge Solution
lake env lean PrintAxioms.lean
lake env lean /path/to/this/repo/scripts/Probes.lean
PATH=$(dirname $(elan which lean)):$PATH lake comparator --config comparator.json   # needs bubblewrap
python3 /path/to/this/repo/scripts/compare_archive.py <unzipped u1lean-a187a42> . --strip-comments
```

Timings here (4 cores, 15 GB): build 15 min 34 s; comparator 5 min 44 s (sandboxed, including its own rebuild, export and both kernels).

## Files

| file | content |
|---|---|
| [statement_audit.md](statement_audit.md) | clause-by-clause comparison of the Lean statement with the block |
| [scripts/Probes.lean](scripts/Probes.lean) | independent non-vacuity probes |
| [scripts/compare_archive.py](scripts/compare_archive.py) | archived (audited) vs registered code comparison |
| [outputs/](outputs/) | build log, axiom printout, probe output, comparator log, comparison reports, input checksums |
| [log.md](log.md) | work log |

## Sources (all opened)

* Physics Commons Yang–Mills collection, block YM-B18: https://openrsi.foundation/openrsi-physics/data/yangmills.json
* T. S. Tomar, Area law for three-dimensional U(1) lattice gauge theory with the Wilson action at every coupling,
  arXiv:2611.38488v1, https://arxiv.org/pdf/2611.38488v1; Zenodo v4, https://doi.org/10.5281/zenodo.23749879
* T. S. Tomar, A Lean 4 formalization of the area law for three-dimensional U(1) lattice gauge theory with the Wilson
  action, Zenodo v5, https://doi.org/10.5281/zenodo.24628711 (PDF from
  https://www.mefyi.com/papers/u1-wilson-area-law-lean/u1-wilson-area-law-lean.pdf; errata.md, release-checks-e8e86d3.md
  and u1lean-a187a42.zip from the record)
* T. S. Tomar, u1-wilson-area-law-lean, https://github.com/tejasvi/u1-wilson-area-law-lean, commit 9f8ec8a
* Mathlib4 at c55e6e78 (`Cache/Infra.lean`, for the cache host), https://github.com/leanprover-community/mathlib4

## Tools

Claude Code (Anthropic AI agent) under human direction; Lean 4.35.0-rc3 with Lake, nanoda, bubblewrap; Python 3.
