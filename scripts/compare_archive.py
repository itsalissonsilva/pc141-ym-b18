#!/usr/bin/env python3
"""
Compare the archived, audited formalization (Zenodo 10.5281/zenodo.24628711, u1lean-a187a42.zip) with the
registered GitHub port (commit 9f8ec8a), file by file, after removing exactly the changes the GitHub README lists:
  1. module-system syntax: the `module` line, `public import` -> `import`, `@[expose] public section` lines
     (and the matching closing `end` that the section adds, which we tolerate by ignoring bare `end` lines);
  2. extra imports (five files gained an import; the 14 files gained `import U1.Defs`);
  3. declarations moved verbatim into U1/Defs.lean (so the moved text disappears from 14 files and appears there).
Everything else must be identical. The script reports, per file, whether the normalized texts agree, and for files
that differ, whether every archived line that is missing from the port occurs verbatim in U1/Defs.lean.
Usage: compare_archive.py ARCHIVE_ROOT REPO_ROOT [--strip-comments]
"""
import sys, os, re

arch, repo = sys.argv[1], sys.argv[2]
STRIP = '--strip-comments' in sys.argv

def lean_files(root):
    out = {}
    for d, _, fs in os.walk(root):
        if '/.lake' in d or '/audit' in d or '/.git' in d:
            continue
        for f in fs:
            if f.endswith('.lean'):
                p = os.path.relpath(os.path.join(d, f), root)
                out[p] = os.path.join(d, f)
    return out

def strip_comments(text):
    """remove Lean comments: nested /- ... -/ blocks (docstrings included) and -- line comments"""
    out, i, depth, n = [], 0, 0, len(text)
    while i < n:
        if text.startswith('/-', i):
            depth += 1; i += 2; continue
        if depth and text.startswith('-/', i):
            depth -= 1; i += 2; continue
        if depth:
            if text[i] == '\n': out.append('\n')
            i += 1; continue
        if text.startswith('--', i):
            j = text.find('\n', i)
            i = n if j < 0 else j
            continue
        out.append(text[i]); i += 1
    return ''.join(out)

def norm(text):
    lines = []
    if STRIP:
        text = strip_comments(text)
    for l in text.splitlines():
        s = l.rstrip()
        if s.strip() == 'module':
            continue
        if re.match(r'^@\[expose\] public section\s*$', s) or s.strip() == 'public section':
            continue
        s = re.sub(r'^public import ', 'import ', s)
        lines.append(s)
    return lines

A, R = lean_files(arch), lean_files(repo)
defs = set(l.strip() for l in norm(open(R['U1/Defs.lean']).read()) if l.strip())
only_a = sorted(set(A) - set(R))
only_r = sorted(set(R) - set(A))
same, diff_ok, diff_bad = [], [], []
for p in sorted(set(A) & set(R)):
    a, r = norm(open(A[p]).read()), norm(open(R[p]).read())
    if a == r:
        same.append(p)
        continue
    a_set, r_set = set(x.strip() for x in a), set(x.strip() for x in r)
    missing = [x for x in a if x.strip() and x.strip() not in r_set]          # archived lines not in the port
    added = [x for x in r if x.strip() and x.strip() not in a_set]            # port lines not in the archive
    missing_unexplained = [x for x in missing if x.strip() not in defs]
    added_unexplained = [x for x in added
                         if not re.match(r'^\s*import ', x) and x.strip() != 'end'
                         and x.strip() not in defs]
    rec = (p, len(missing), len(added), missing_unexplained[:3], added_unexplained[:3])
    (diff_ok if not missing_unexplained and not added_unexplained else diff_bad).append(rec)

print(f"archive .lean files (excluding audit/): {len(A)}; port .lean files: {len(R)}")
print(f"only in archive: {only_a}")
print(f"only in port: {only_r}")
print(f"identical after normalization: {len(same)}")
print(f"different, fully explained by moved declarations / added imports: {len(diff_ok)}")
for p, m, a, _, _ in diff_ok:
    print(f"   {p}: {m} archived lines moved out, {a} lines added (imports or Defs text)")
print(f"different and NOT explained: {len(diff_bad)}")
for p, m, a, mu, au in diff_bad:
    print(f"   {p}: missing {m}, added {a}; unexplained missing e.g. {mu}; unexplained added e.g. {au}")
