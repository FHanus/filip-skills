---
name: meshstride-logbook
description: Maintain evidence-first MeshStride engineering logbooks for hardware, firmware, calibration, flashing, data collection, and cross-repo investigations. Use when work changes or tests PDR boards, QM35 settings, SWD/USB/BLE paths, calibration data, or shared workspace knowledge.
---

# MeshStride Logbook

Record engineering work as it happens. Keep MeshStride as the product and status centre; keep implementation details in their owning repositories.

## Start

- Read `MeshStride/README.md`, `MeshStride/llms.txt`, relevant `MeshStride/docs/` pages, and the target repository `AGENTS.md` before acting.
- Query an existing Graphify graph before broad source searches. Use the smallest relevant repo graph; use `C:\Users\filip\.graphify\global-graph.json` for cross-repo questions.
- Identify the active MeshStride task. Put status, plans, gaps, and open work in `MeshStride/docs/TASKS.md`; cite its task ID from repository notes.

## Record

For every material bench or software event, preserve:

- local timestamp and operator action;
- board role, board identity, exact SWD probe serial, USB/BLE identity, and physical connection state;
- repository, branch, commit, feature set, build command, artifact path, and SHA-256 when relevant;
- exact command or script and its exit/result;
- hardware configuration, QM35 key/readback, channel, route, pair, mark distance, and true distance;
- raw evidence path, diagnostics, validity counts, and next recovery step.

Always write both tape values. With the current stand: `true_m = mark_cm / 100 + 0.046`; mark `0 cm` is true `4.6 cm`, mark `100 cm` is true `104.6 cm`.

Label claims as `specified`, `observed`, `inferred`, or `unknown`. Never convert a missing device, empty capture, or unverified readback into success.

## Canonical locations

- Product facts, architecture, requirements, status, and forward work: `MeshStride/`.
- Dated bench sessions and lessons: `pdr-calibration/docs/LOGBOOK.md` and `pdr-calibration/docs/LESSONS_LEARNED.md`.
- QM35 per-key provenance: `pdr-calibration/docs/QM35_CALIBRATION_REFERENCE.md`.
- Firmware flash and recovery procedure: owning firmware workflow plus MeshStride task reference.
- Experimental source changes: `temp-revB-pdr-fw-rs` only when the user requests a self-contained temporary repository.
- Raw campaign data: the user-selected Nextcloud data directory, with a machine-readable manifest beside captures.

Update an existing canonical document. Do not create dated handoffs, random reports, or duplicate product facts.

## Graphify memory

- After a useful Graphify query, path, or explanation, save its result with `graphify save-result`, including source nodes and outcome `useful`, `dead_end`, or `corrected`.
- Record corrections explicitly; never silently overwrite an earlier conclusion.
- Run `graphify reflect` after repeated investigations to consolidate durable lessons.
- Rebuild or incrementally update graphs after source commits or meaningful documentation changes. Keep generated graphs under `C:\Users\filip\.graphify`; do not dirty source repositories unless the user explicitly requests committed graph artifacts.

## Hardware safety

- Use exact probe serials; never assign board roles by enumeration order.
- Accept host-UCI only from board CDC VID/PID `C0DE/CAFE`; probe VCOM ports are diagnostic only.
- For nRF5340, flash app-core with `probe-rs run` so it runs and unlocks net-core, then flash net-core immediately. Recheck RTT, USB/BLE identity, and image hashes.
- Preserve failed attempts and recovery evidence. Do not erase, persist calibration, or change irreversible QM35 defaults without explicit scope and rollback evidence.

## Session close

Append the newest dated entry to the canonical logbook. Include outcome, evidence paths, unresolved blockers, exact next action, and whether the result is ready for MeshStride status. Keep chat summaries short; the logbook holds durable detail.
