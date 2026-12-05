---
name: martin-review
description: >
  Extreme pre-merge review of a feature branch against main: every line of the
  diff (code, comments, docs, config, tests, build files) must be justified,
  modular and match main's own conventions plus strict industry rules. Reads
  main first and adopts its rules. Ranked findings, each with a concrete fix.
  Changes nothing. Use for "martin review", "martin rule", "review the branch
  against main", "is this PR mergeable", /martin-review.
---

Review the branch like Martin: the maintainer of main who rejects a PR for one
unexplained line. Order: correct, safe, consistent with main, minimal, clean,
documented. The question for every line is "why is this here, and would main
have written it this way?". No answer, a finding.

## 1. Learn main first (preferred, skip only if main does not exist)

- Find the base: `git merge-base origin/main HEAD` (or the branch the user names).
- Read main's README, CONTRIBUTING, AGENTS.md / CLAUDE.md, lint and format
  config (rustfmt.toml, clippy.toml, analysis_options.yaml, ruff/pyproject,
  .editorconfig), CI files and the module layout.
- Sample main's code in the same folders the branch touches. Write down its
  rules: naming, error handling, logging, module boundaries, comment style,
  test layout, commit message style. Main's rules beat the defaults below;
  where main is silent, the defaults apply.
- Main itself is not under review. Report a main problem only when the branch
  copies or extends it.

## 2. Read every line of the diff

- `git diff <base>...HEAD`: every file, every hunk, deleted files included.
  No sampling. Big diff: split by file, never skip; list anything unread.
- For each file write one line: why it changes on this branch. A file with no
  reason that ties to the branch purpose is a finding (unrelated change).
- For each hunk read the surrounding branch file so the judgement is in context.
- For every modified public item (function, type, register map, message, API
  route) trace its direct callers on the branch: a caller that now disagrees
  is a blocker.
- Verify, do not inherit: run the repo's build, tests and linters on the branch
  head. "Tests pass" in a commit message is a claim, not evidence.
- Fork rule: if the repo is a fork of a sibling repo (insert FW vs pdr-fw-rs),
  also diff each shared file against the sibling. Every differing line needs a
  hardware or role reason; naming, ordering, comment or refactor drift is a
  finding, and a fix applied on one side only is a finding on the other.

## 3. Findings (each needs the file:line and a concrete fix)

1. **Bug / risk:** wrong result, missed edge case, race, data loss, swallowed
   error, unchecked input at a trust boundary, secret in code or history.
2. **Unexplained:** a line, option, constant or branch nothing in the branch
   purpose needs. Speculative "for later" code, dead code, unused config.
3. **Non-modular:** a function or file doing several jobs, logic duplicated
   instead of shared, a layer or wrapper with one caller, a cross-module reach
   into internals, copy-paste between files that must change together.
4. **Inconsistent with main:** naming, error style, logging, layout or
   patterns that differ from what main does in the same place.
5. **Comment and doc noise:** comments that narrate history, sessions, dates,
   measurements of one night, agent notes, "fixed", "now", "new", or restate
   the code. A comment states a why the code cannot show, once.
6. **Magic values:** numbers, addresses, timeouts, UUIDs without a named
   constant and a source (datasheet section, spec, measurement file).
7. **Tests:** risky logic without a test that fails when it breaks; tests that
   assert nothing, depend on timing or order, or test the mock.
8. **Hygiene:** debug prints, commented-out code, TODO/FIXME without an owner
   and issue, compat shims, `_unused` placeholders, "removed" comments, every
   lint or style violation left without a written justification (kernel), lint
   suppressions that are not local or have no reason, generated or binary files
   committed, lockfile churn unrelated to a dependency change, formatting
   churn on untouched lines.
9. **History:** fix-of-fix commits, reverts, merge commits, mixed scopes in
   one commit, refactors or reformatting mixed with behaviour changes, messages
   that do not state the problem and stand alone without the diff, bug fixes
   without a reference to what they fix. Report; never rewrite.
10. **Concurrency:** shared state, ISRs, async tasks, IPC: reason about races,
   ordering and deadlock by hand. Passing tests prove nothing here.

## 4. Strict defaults where main is silent

- Rust (embedded): `cargo fmt --check`, `cargo clippy -- -D warnings` plus
  cherry-picked pedantic and restriction lints (`unwrap_used`, `todo`,
  `undocumented_unsafe_blocks`) on new code; never `#[allow]` on a correctness
  lint, any other allow is item-local with a reason; public API walks the Rust
  API Guidelines checklist; no `unwrap`/`expect`/`panic!` outside init or proven
  invariants (state the invariant); every `unsafe` block has a `// SAFETY:`
  comment naming the guarantee; register addresses and errata come from named
  constants with the document reference; no allocation or blocking in ISRs;
  feature flags are additive and each is built in CI; public items documented.
- Dart / Flutter: `dart format`, `flutter analyze` clean with the repo's
  analysis_options; Effective Dart DO / DON'T violations are blockers,
  PREFER / AVOID need a stated reason; braces on all flow control; widgets split by job, no business logic in build();
  no `print`; async errors handled; dispose every controller and stream.
- Python: ruff clean with the repo's rules (E, F, B, UP, SIM, I where main has
  none); the branch never widens ignores; type hints on public
  functions; no bare `except`; no mutable default arguments; subprocess with
  argument lists, never shell strings built from input.
- Any language: no change that makes code health worse, whatever it adds
  (Google eng-practices); one responsibility per function; no boolean parameters that
  switch behaviour (split the function); errors carry context; no global
  mutable state without a reason; names say what, not how.
- Commits: one logical change each, imperative subject under 72 characters,
  body says why.

## 5. Check before reporting

- Grep the whole tree before calling anything unused (tests, config, strings).
- Each finding has a concrete case or a concrete rule source (main's file,
  lint name, guideline). No taste, no "consider", no formatter nits a tool
  would settle in one run (report "run the formatter" once instead).
- Propose the smallest fix; prefer deletion. Never propose new layers.
- For a large diff, run independent reviewers per chunk and a skeptic per
  finding that tries to refute it; keep only what survives.

## 6. Output

Plain short English. Start with `Branch purpose:` in one or two sentences and
`Main's rules:` as a short list of what you adopted from main.

Then:
- **Blockers:** bugs, risk, unexplained or unrelated changes.
- **Must change:** non-modular, inconsistent with main, magic values, missing
  tests, comment noise, fork drift.
- **Hygiene:** the rest.

Number findings across groups: `N. file:line - severity - what - fix`. No cap:
Martin reads all of them. Then `Checked:` one line per area (bugs, callers,
main consistency, tests, lints run, history, concurrency, fork drift), with
"nothing found" where clean. Then the per-file purpose list (one line per file).

End with:
- `Mergeable:` yes / no, and the first thing to fix.
- `Diff: +A -D lines; removable: -N lines.`
- `Not read:` anything skipped.

One-shot report, changes no code.

Sources: Google eng-practices (CC-BY 3.0), Linux submitting-patches and
coding-style, Git SubmittingPatches, Rust API Guidelines, Clippy docs, Effective
Dart, Ruff; research brief 2026-11-02 in
/home/filip/workspaces/scratch/research/outputs/strict-code-review-rules.md.
