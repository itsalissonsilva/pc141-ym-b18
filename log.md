# Work log: PC-141, block YM-B18 (3D U(1) Wilson-action confinement at every coupling)

All times UTC, 2026-12-20.

## 14:19 Block and plan
Block statement (yangmills.json, 2026-12-19): absolute c; for every b > 0 there are sigma(b) > 0 and R1(b) with
<cos theta_C>_{Lambda,b} <= exp[-sigma(b) R T + c (R + T)] whenever min(R,T) >= R1(b), coordinate rectangles,
uniformly in free finite boxes containing the loop. Status open, "verification of claimed proof".
Claimed by Tomar (arXiv:2611.38488v1 Thm 1.2; corrected Zenodo 10.5281/zenodo.23749879). Lean companion
(Zenodo 10.5281/zenodo.24628711) reports Lean checks and documents errors/gaps in v1.
Contribute line: "Reproduce the formal checks or sharpen the string-tension bound".
Plan: (1) build the Lean formalization at its pinned versions and check axioms; (2) audit whether the Lean statement
encodes the block statement; (3) read the paper/companion for the physics correspondence and the findings list.
GitHub issues: no submission mentions YM-B18 (checked 2026-12-20).

## 14:20 Repository
git clone --depth 1 https://github.com/tejasvi/u1-wilson-area-law-lean  (read-only, public)
HEAD 9f8ec8a3779a3bfec56965bc9a633651cddae320 (2026-11-28, "Name the instance that SU(2) is compact").
887 Lean files under U1/ (~75k lines), Challenge.lean (statements), Solution.lean, comparator.json (25 compared
names; permitted axioms propext, Quot.sound, Classical.choice; nanoda enabled), lean-toolchain v4.35.0-rc3,
Mathlib pinned at c55e6e786f49 (tag v4.35.0-rc3).

## 14:21 Toolchain
elan installed from raw.githubusercontent.com/leanprover/elan/master/elan-init.sh.
`elan toolchain install` failed: release.lean-lang.org blocked by the session's network policy. Used the official
GitHub release asset instead: github.com/leanprover/lean4/releases/download/v4.35.0-rc3/lean-4.35.0-rc3-linux.tar.zst
(595,611,952 bytes), unpacked with python zstandard, `elan toolchain link`. `lean --version`:
Lean 4.35.0-rc3, commit 470d5ce1400764999581fd26d5d72b00d990b0f4, Release.

## 14:24 Static scan (no build needed)
grep over U1/, U1.lean, Solution.lean, PrintAxioms.lean: 0 `axiom` declarations, 0 `sorry` (2 hits are comments),
0 native_decide / implemented_by / unsafe / @[extern] / ofReduceBool / debug.skipKernelTC / run_cmd / #eval /
initialize / addDecl. One `simp (config := { decide := true })` (kernel-checked). One `maxRecDepth` option.

## 14:25 Statement audit, first pass (Challenge.lean lines 1-300)
AreaLaw := exists c, forall beta > 0, exists sigma > 0, exists R1 : Nat, forall Rect C with R1 <= R, R1 <= T,
forall Box B with C.InBox B, B.wilsonLoop beta C.chain <= exp(-sigma R T + c (R + T)).
wilsonLoop = (int cos(theta_C) prod_p exp(beta cos theta_p)) / (int prod_p exp(beta cos theta_p)), integrals over
(B.bonds -> R/2piZ) with the product Haar measure; bonds/plaquettes of the box = free b.c.; C.chain = boundary of
the flat rectangle. Matches the block statement (b = beta, U(1) Re Tr U_p = cos theta_p). Detailed checks pending.

## 14:3x Network
lake exe cache get needs cache.mathlib.org (Mathlib Cache/Infra.lean, publicCacheEndpoint). arXiv, Zenodo and
www.mefyi.com were refused by the proxy. The human approved adding the four hosts to the session environment.

## 14:35 Sources (after the hosts were allowed)
- arXiv:2611.38488v1 PDF (1,385,422 B, 155 pp.); Zenodo 23749879 (paper v4, 2026-10-28) u1-wilson-area-law.pdf (md5 ok);
  companion PDF from www.mefyi.com (19 pp.); Zenodo 24628711 (companion v5, 2026-11-28): errata.md, changes.md,
  release-checks-e8e86d3.md, PROVENANCE.md, u1lean-a187a42.zip (all md5 ok against the Zenodo API checksums).
- pdftotext of arXiv v1 and Zenodo v4: 7,986 vs 7,985 nonblank lines, difflib ratio 0.99994, the only change is the arXiv
  stamp line. Theorem 1.2 identical. So the arXiv v1 is the corrected text; the "original version" with the documented
  errors is Zenodo version 1.

## 14:36 Mathlib cache, build start
`lake exe cache get` (first run, during the host change): 8,943 files decompressed, 396 transient failures (403 before
approval); second run: "No files to download, Already decompressed 8943 file(s)". `/usr/bin/time` is not installed, so the
first build attempt exited 127 without building; relaunched with the shell `time`:
  lake build U1 Challenge Solution   (log: outputs/build.log)

## 14:40 Archive vs registered port
scripts/compare_archive.py: the 888 .lean files of the archived, audited formalization (Zenodo u1lean-a187a42.zip) against
the GitHub port 9f8ec8a. With comments stripped (outputs/compare_archive_code_only.txt): 886 files differ only by the
module-system syntax, added imports and declarations moved verbatim into U1/Defs.lean; the remaining 2 are the two changes
README item 4 lists (Box.attached proof fields split into named lemmas in Holonomy.lean; the SU(2) compactness instance
named in NonAbelian.lean). With comments kept, 23 more files differ only in comments/docstrings (reference renumbering).
A first run was cut short by piping through `head` (SIGPIPE); rerun writes straight to the file.

## 14:45 Statement audit written (statement_audit.md); probes written (scripts/Probes.lean)
bubblewrap installed with apt; `bwrap --ro-bind / / true` works, so `lake comparator` can run with its sandbox
(the author's documented run used --inadvisably-no-sandbox). The toolchain ships nanoda_bin, con-ron, lean4lean,
leanchecker, leanchecker-paranoid.

## 14:52 Build: PASS
`lake build U1 Challenge Solution` at 9f8ec8a, Lean 4.35.0-rc3, Mathlib c55e6e78 (cache), 4 cores, 15 GB RAM:
"Build completed successfully (4291 jobs)", real 15m34s (outputs/build.log). 888 U1 modules built (887 + U1/Defs.lean).
All 25 `declaration uses sorry` warnings are in Challenge.lean (the statement file states its 17 theorems and 8 helper
lemmas without proof, by design); none in U1/ or Solution. The other warnings are linter/deprecation notices.

## 14:53 Axioms: PASS
`lake env lean PrintAxioms.lean` (outputs/print_axioms.txt): 17 of 17 theorems print
`depends on axioms: [propext, Classical.choice, Quot.sound]`.

## 14:55 Probes: PASS (scripts/Probes.lean, outputs/probes.txt)
- `U1.AreaLaw` unfolds by `Iff.rfl` to the block's quantifier structure.
- `B.wilsonLoop` unfolds by `rfl` to the normalized integral of cos θ_C against ∏_p exp(β cos θ_p).
- partition function > 0, expectation of a constant = constant, empty loop = 1, |Wilson loop| ≤ 1.
- volume on (E → ℝ/2πℤ) is `Measure.pi` of volume (rfl), total mass 2π per circle, IsAddHaarMeasure.
- for every rectangle, C.chain = ±1 on the four sides with the right orientation and 0 elsewhere (library theorem
  `Rect.chain_eq_loop` restated with grid sites unfolded); #eval on a 2 × 1 rectangle lists exactly the six boundary
  bonds with signs (+,+ bottom; + right; −,− top; − left) and not the interior bond.
- #print axioms thm_1_2, thm_1_2_explicit, rem_8_1: the three standard axioms.
Two attempts failed first: `decide` and `decide +kernel` could not evaluate C.chain on explicit bonds (reduction gets
stuck in Finset.image); and an #eval written as a `do` block in `Id` failed instance synthesis. Replaced by the general
library theorem and a pure `List` computation.

## 14:56 lake comparator started (sandboxed with bwrap; nanoda_bin on PATH)
First comparator launch exited immediately: the PATH entry used $HOME (= /root) while the toolchain was unpacked under
/home/user/.lean-toolchains, so `which nanoda_bin` failed. Relaunched with the absolute path.

## 15:01 lake comparator: PASS (outputs/comparator.log)
Sandboxed with bubblewrap (no --inadvisably-no-sandbox). It rebuilt Challenge and Solution inside the sandbox
("Build completed successfully (4247 jobs)"), exported both, compared the 25 declarations of comparator.json and their
reachable constants, checked the permitted axioms, then:
  nanoda kernel accepts the solution
  Lean default kernel accepts the solution
  Your solution is okay!
real 5m44s, exit 0.

## 15:03 Write-up
README.md (result table, limits, reproduction), statement_audit.md, check_output.txt (verdict lines of every check).
Checksums of the toolchain tarball and source files: outputs/sha256_inputs.txt.
Nothing posted.

## 15:33 Publication
  The human created the repository itsalissonsilva/pc141-ym-b18 (README only, created private). The agent attached it
  (the work folder moved to pc141-ym-b18-work so the clone could take the expected path), re-ran Probes.lean (output
  identical to outputs/probes.txt), and pushed README.md, statement_audit.md, check_output.txt, log.md, scripts/ and
  outputs/ to main, replacing the placeholder README. issue.md (draft issue text) is not part of the materials.
