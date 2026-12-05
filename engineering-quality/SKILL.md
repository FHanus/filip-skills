---
name: engineering-quality
description: Apply a simplicity-, scope-, and verification-first workflow to code, scripts, configuration, documentation, tests, debugging, and reviews. Use when implementing, changing, refactoring, or reviewing software in any workspace.
---

# Engineering quality

Make the smallest complete change that solves the requested problem. Keep code
simple, readable, tidy, and easy to remove. Verify the real outcome, not merely
the commands that were run.

## Before editing

1. Read the nearest `AGENTS.md`, project instructions, and every file to touch.
2. Inspect the existing pattern before introducing a new one.
3. State a short goal and acceptance check. For a multi-step task, state the
   file/repository scope and a compact plan.
4. Preserve unrelated worktree changes. Check `git status` and the diff before
   staging anything.
5. Ask only when an unresolved choice materially changes the result,
   authorization, safety, or rollback path. Otherwise choose the smallest
   sensible path and proceed.

## Scope and simplicity

- Change only what the request requires. Do not reformat unrelated code.
- Prefer direct code and the standard library over speculative abstractions or
  new dependencies.
- Do not generalise for hypothetical future requirements.
- Do not refactor neighbouring code "while here".
- Do not add retries, configuration, error handling, or compatibility layers
  for failures that cannot occur in the actual scope.
- Remove dead code, duplicate branches, unused imports, and temporary
  scaffolding introduced by the change.
- Do not add comments by default. Add one only for a non-obvious invariant,
  constraint, workaround, or surprising reason. Explain why, never obvious
  mechanics.
- Do not add TODOs, stubs, placeholders, or "implement later" paths to a
  completed change. Existing matches are not automatically yours: distinguish
  pre-existing text from new output.

## Verification

Choose checks for plausible failure modes. Do not chase a universal coverage
percentage and do not write tests for impossible or irrelevant branches.

| Change | Minimum useful verification |
| --- | --- |
| Prose, Markdown, or links | Diff review, parser or link check when available |
| Configuration or build metadata | Syntax/parser check and the narrow affected command |
| Pure refactor | Compiler/typecheck plus relevant existing tests |
| Bug fix | Reproduce the failure, add or run a focused regression check, verify the fix |
| New behaviour | Focused unit/integration test for the acceptance criteria |
| Public/API/serialization change | Boundary tests plus compatibility check |
| Security, data, or destructive operation | Adversarial review, rollback proof, and explicit scope |
| Hardware, device, flashing, or measurement work | Raw live evidence and the project's canonical logbook |

Testing is part of completion when the change can plausibly break behaviour.
For a docs-only or mechanical link change, a focused static check may be the
correct test. Do not make the user operate a device or reproduce a failure that
the agent can safely verify.

## Debugging

- Read the complete error and reproduce it before changing code.
- Form one concrete root-cause hypothesis.
- Make one focused change, then rerun the smallest proving check.
- Do not hide an unexpected failure with a broad catch, null guard, retry, or
  disabled assertion.
- If the hypothesis fails, record the evidence and revise it. Do not stack
  patches until the code becomes archaeology.
- Stop when the acceptance criteria pass. Do not optimise a solved task without
  a measurable reason.

## Self-review

Before reporting completion, review the final diff in two passes:

1. **Contract:** Does it satisfy the original request and acceptance checks?
   Is anything missing, over-built, or outside scope?
2. **Code quality:** Check names, control flow, imports, error paths, security,
   boundary values, dead code, comments, dependency changes, and test
   proportionality.

Delete any line that cannot be justified by the task. For significant,
high-risk, security-sensitive, architectural, or hardware changes, use an
independent evaluator/reviewer when available. Do not create a multi-agent
ceremony for a trivial change.

## Durable state and safety

- Use the project's canonical task tracker, changelog, logbook, and docs.
  Do not invent `IMPLEMENT.md`, `CHANGELOG.md`, `feature_list.json`, progress
  files, or session footers when the project has an existing source of truth.
- Do not create per-file backups or project archives by default. Use version
  control, a narrow diff, and disposable worktrees. Create an additional
  recoverable backup only when the operation is destructive, unrecoverable, or
  required by project policy.
- Never delete, reset, overwrite, or restart outside explicit scope. Resolve
  the exact target and recovery path first.
- Keep generated indexes, caches, mirrors, reports, and scratch artifacts in
  the workspace's designated external location.
- Record material changes with repository, branch, commit, command, artifact
  or hash, result, evidence path, and next step. Do not record secrets or
  private chain-of-thought.

## Writing style

Use direct, human British English in documentation, reports, commit messages,
and user-facing technical text:

- concrete words, short sentences, and specific evidence;
- no marketing filler, vague superlatives, or AI self-reference;
- no duplicate summaries when a canonical link is enough;
- preserve the project's established terminology and formatting.

## Completion report

Report only conclusions, evidence, verification, uncertainty, and blockers.
Include:

```text
TOOLS: tools actually used
EVIDENCE: files, commits, measurements, or index freshness
VERIFY: checks, tests, readbacks, or document validation
BLOCKERS: unresolved items or none
```
