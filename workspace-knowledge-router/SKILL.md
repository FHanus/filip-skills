---
name: workspace-knowledge-router
description: "Evidence-first routing for repository, architecture, cross-repo documentation, git-history, health, firmware, hardware, and mixed workspace tasks. Select CRG, Semble, Graphify, Repowise, rg, or raw evidence, then verify against an authoritative source."
---

# Workspace Knowledge Router

Classify evidence first. Use smallest sufficient retrieval layer. Verify every
derived result against authority.

Operator README: `D:\workspaces\workspace\filip-acer-predator-setup\agent-tooling\README.md`.

## Session contract

1. Find nearest `AGENTS.md`; read it before repository work.
2. For `D:\workspaces\workspace-qorvo`, read `MeshStride\README.md`,
   `MeshStride\llms.txt`, relevant `MeshStride\docs\`, then target-repository
   instructions.
3. Classify required evidence.
4. Check tool availability before use.
5. Report `ROUTE`, `EVIDENCE`, `AUTHORITY`, and `VERIFY`.

Global `AGENTS.md` mandates CAVEMAN: private `wenyan`, visible `ultra`. Never
expose hidden reasoning.

## Evidence classification

| Evidence need | Primary route | Required verification |
| --- | --- | --- |
| Lexical text, identifier, literal | `rg` | Open matching source file |
| Natural-language code retrieval | Semble | Source file and tests |
| Symbols, callers, importers, tests, impact | CRG | Source, compiler, or tests |
| Cross-repo architecture or rich docs | Graphify | Canonical source or document |
| History, co-change, ownership, health | Repowise mirror | `git show` / source / tests |
| SWD, flashing, RTT, USB/BLE, ADB, calibration, capture | Raw evidence | Live readback, measurement, logbook |

Mixed tasks may use multiple routes in parallel. Do not force every task through
every index. A result from an index is a lead, not authority.

## CRG: exact local structure

Use C:-side CRG for one repository or worktree:

- executable: `C:\DevTools\agent-tools\code-review-graph\.venv\Scripts\code-review-graph.exe`;
- database root: `C:\Users\filip\.code-review-graph\`;
- set `$env:PYTHONIOENCODING = 'utf-8'` before `--brief` on Windows;
- use a separate `--data-dir` for each divergent worktree or commit;
- use CLI only; no CRG MCP or hooks until measured Windows latency passes;
- never write its database into a D: repository.

Use `rg` first when the request is a literal search. Use CRG when relationship
structure, callers, tests, or change impact matters.

## Semble: semantic retrieval

Use C:-side `semble search` for natural-language code retrieval when lexical or
structural retrieval does not identify the implementation.

- Check `Test-Path C:\DevTools\agent-tools\workspace-knowledge-tools\semble-compatible.py` first.
- Keep cache and model data under `C:\Users\filip\.workspace-knowledge\`.
- Invoke `C:\DevTools\agent-tools\workspace-knowledge-tools\semble-compatible.py`.
  Semble 0.5.4 passes a removed `backend` keyword to the supported pathspec
  API; this wrapper drops only that obsolete keyword.
- Use CLI first; do not add MCP by default.
- Treat snippets as leads. Verify exact claims in source and tests.
- If unavailable, report `Semble unavailable` and continue with `rg`, CRG, or
  Graphify. Do not install merely because a route mentions it.

## Graphify: cross-repo and rich documentation

Use existing Graphify graphs for cross-repository relationships, architecture,
PDFs, images, manufacturer documentation, and mixed code/document corpora.

- cross-repo: `C:\Users\filip\.graphify\global-manifest.json`;
- local: repository `graphify-out\graph.json`;
- save useful, dead-end, and corrected queries with `graphify save-result`;
- use `graphify reflect` for recurring lessons;
- preserve per-repository graphs plus curated global manifest; do not build one
  giant graph without a concrete need;
- Graphify proposes cross-repo/document links. Verify facts in canonical source.

## Repowise: history and health

Use Repowise only when git history, co-change, ownership, architectural
decisions, dead code, or health adds evidence source structure cannot provide.

- check `Get-Command repowise` first;
- use `C:\DevTools\agent-tools\workspace-knowledge-tools\repowise-snapshot.ps1`;
- snapshot live D: repositories into C: before indexing;
- run `C:\DevTools\agent-tools\workspace-knowledge-tools\repowise-index.ps1`
  against the C: mirror; it applies safe init flags, uses an external C:
  database, and removes known C-mirror-only editor/MCP sidecars emitted by
  Repowise 0.39.0;
- set `REPOWISE_SKIP_EDITOR_SETUP=1` as a second safety guard;
- set external `REPOWISE_DB_URL` under C: when indexing;
- disable telemetry;
- never initialize a live D: repository because Repowise writes `.repowise`
  state/config beside its target;
- do not enable MCP, hooks, watchers, workspace-wide indexing, or automatic
  updates without latency and staleness measurements;
- verify findings with `git show`, source, compiler, or tests;
- report Repowise unavailable or stale rather than treating its output as fact.

## Raw evidence and hardware

Use raw files and canonical logbooks for SWD, `probe-rs`, RTT, USB/BLE, ADB,
flashing, recovery, board identity, captures, calibration, and measurements.

- load `meshstride-logbook` for PDR work;
- preserve raw command output; never pass hardware diagnostics through RTK;
- record board roles, exact probe serials, identities, commits, features, image
  hashes, commands, readbacks, and recovery steps;
- append bench evidence to the owning logbook, especially
  `pdr-calibration\docs\LOGBOOK.md`;
- keep product facts, status, and tasks in MeshStride;
- record both tape mark and true distance where relevant.

## Authority model

Use this precedence when evidence conflicts:

1. live measurement or hardware readback;
2. manufacturer datasheet/SDK or canonical product documentation;
3. source code, compiler, and tests;
4. git history and reviewed decisions;
5. CRG, Semble, Graphify, or Repowise derived output;
6. model inference.

Never upgrade derived evidence to authority. Separate extracted facts, inferred
links, and unresolved hypotheses.

## Reporting

For routed work, keep visible report concise:

```text
ROUTE: <evidence class> | <tools used or unavailable>
EVIDENCE: <paths, commits, measurements, or index freshness>
AUTHORITY: <source that establishes truth>
VERIFY: <command, test, readback, or document check>
```

Never claim a graph, index, command, or measurement was consulted when it was
not. Include stale-index or mirror limitations.

## Workspace-qorvo gates

For PDR firmware or hardware changes:

- start from MeshStride docs and target repository instructions;
- use CRG for local impact, Graphify for cross-repo/vendor docs;
- use raw hardware evidence and `meshstride-logbook` for flashing, recovery,
  capture, calibration, and board identity;
- run relevant build/test gates;
- verify image provenance and readbacks before reporting success.

## Other workspaces

Global C: policy and this skill apply to every workspace under this Windows
profile. Do not copy this skill into each project. Add project-specific source
of truth and safety boundaries to that project's nearest `AGENTS.md`.

## C:-side operator scripts

Use these scripts when installed:

- `C:\DevTools\agent-tools\workspace-knowledge-tools\activate.ps1`
- `C:\DevTools\agent-tools\workspace-knowledge-tools\repowise-snapshot.ps1`
- `C:\DevTools\agent-tools\workspace-knowledge-tools\repowise-index.ps1`
- `C:\DevTools\agent-tools\workspace-knowledge-tools\semble-compatible.py`
- `C:\DevTools\agent-tools\workspace-knowledge-tools\pdf-route-probe.py`
- `C:\DevTools\agent-tools\workspace-knowledge-tools\router-smoke-test.ps1`

Scripts must keep installations, caches, mirrors, indexes, and reports on C:.
