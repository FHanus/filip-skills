---
name: engineering-loop
description: Run a compact evidence, implementation, verification, and review loop for software work. Use when asked to create or change code, fix or refactor behaviour, review a diff, simplify code, or audit a repository for removable complexity. Do not use for pure explanation or non-coding tasks.
---

# Engineering loop

Combine the installed `ponytail`, `engineering-quality`, and
`workspace-knowledge-router` skills. Keep `unslop` and the active communication
rules. Load project or hardware skills only when the target requires them.

Do not run separate loops for each skill. Use one loop and give each skill one
job:

- Router: find the relevant files, relationships, evidence, and authority.
- Ponytail: choose the smallest solution that preserves the contract.
- Engineering quality: implement, test, and review the result.
- Ponytail review: remove needless complexity from the resulting diff.
- Domain skill: enforce framework, repository, or hardware-specific gates.

## Select the mode

- **Build:** new code, feature, bug fix, or refactor. Edit and verify.
- **Review:** inspect supplied code or a diff. Do not edit unless asked to fix.
- **Audit:** inspect a repository for deletion and simplification candidates.
  Do not edit unless asked to implement accepted findings.

## Shared loop

1. **Baseline.** Complete Step 0. Read the task, relevant source, callers,
   tests, instructions, and current diff. Preserve existing changes. State one
   acceptance check.
2. **Choose.** Trace the real flow, then apply Ponytail in full mode: skip
   speculative work, reuse existing code, prefer standard-library or native
   features, use installed dependencies, then write the minimum remaining
   code.
3. **Act.** Make the smallest complete change, or produce evidence-backed
   review findings for read-only modes. Do not widen scope, add future
   scaffolding, or create duplicate documentation.
4. **Verify.** Run the smallest check that can disprove success. Reproduce bugs
   before fixing them. Use focused tests, then the narrow compiler, analyser,
   integration, UI, or hardware gate required by the changed behaviour.
5. **Review.** Check contract, correctness, security, boundaries, errors,
   compatibility, and test value. Then run a separate Ponytail complexity pass
   over the diff using `delete`, `stdlib`, `native`, `yagni`, and `shrink`.
6. **Repeat only on evidence.** Fix a valid finding, rerun the affected check,
   and review the new diff. Stop when the acceptance check passes and no
   high-confidence regression or needless-complexity finding remains.

Use one independent reviewer for substantial, high-risk, architectural, or
hardware changes when available. Skip multi-agent ceremony for small work.

## Mode rules

### Build

- Fix the root cause at the shared point used by all affected callers.
- Keep the diff narrow. No unrelated formatting, dependencies, comments, or
  refactors.
- Non-trivial new logic gets one focused runnable check.

### Review

- Review correctness, security, data loss, performance, and compatibility
  before complexity. Ponytail review covers complexity only.
- Rank findings by impact and confidence. Include exact locations, evidence,
  and a concrete fix. Say `Lean already. Ship.` when nothing should change.

### Audit

- Establish file and symbol coverage before removal claims.
- Check direct and indirect callers, tests, protocols, diagnostics, safety,
  and recovery before recommending deletion.
- Rank `delete`, `stdlib`, `native`, `yagni`, and `shrink` findings. Give a net
  reduction only when counted, not guessed.

## Completion

Report outcome first. Then only changed files or findings, verification,
uncertainty, and blockers. Include:

```text
TOOLS: tools actually used
EVIDENCE: files, commits, measurements, or index freshness
VERIFY: tests, builds, analysers, readbacks, or document checks
BLOCKERS: unresolved items or none
```

Do not commit, push, publish, flash, or create new project reports unless the
user requested that action.
