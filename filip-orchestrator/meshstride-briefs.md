# Briefs and batch proving (orchestrator writing briefs; bench lane)

## Brief file
- scratch/<campaign>/BRIEFS-<time>.md: one shared block, then one 3-8 line section per row (goal, exact paths, rows, the proof wanted).
- Spawn line: `You are <ID>. Brief: BRIEFS-<time>.md#<ID>.` Non-Claude providers log no brief text: append `<delegate-task uuid> <NAME>` to state/t3w-taskmap at spawn.
- Shared block = "Read /home/filip/.claude/skills/filip-orchestrator/meshstride-fw.md (worker core) first; open its topic files only when the row touches them." plus the lines below. Do not paste the skill into the brief.
- Every delegate_task text ends with: "Follow /home/filip/devtools/autoclean/disk-rule.md: delete your scratch run dir + worktree at the end, zstd big output, df before >1 GB writes (stop under 30 GB free), last return line disk: X -> Y." finish-check refuses a row without it (7e20cfc).
- Every brief says: "run all builds, tests, python and decodes via /home/filip/devtools/bin/rb (srv/compute); never heavy CPU on filip-hp".

## Desk-phase template (hw 0)
```
## <ID> (desk, <repo>)
Goal: <one testable sentence>. Repo/branch: <repo> <branch>; worktree scratch/<campaign>/<ID>/.
Facts: <path:line, prior result, SHA>.
Do: <steps>. Test that fails on the parent first; full gate via rb on the exact head; push <branch>.
Proof: <command> -> <expected output>. If the fix needs hardware to prove: write the bench check as bench-plan lines in
scratch/<campaign>/BENCH-QUEUE.md under <ID> (what recording, which board, what number passes), set the row hw-wait.
Return: done "<sha>" | hw-wait "<sha> + plan lines" | blocked "<reason after meshstride-recovery.md>"; last line disk: X -> Y.
```

## Hardware-phase template (hw 1, bench lane only)
```
## <ID> (hw, bench lane)
Read meshstride-fw.md + meshstride-bench.md + meshstride-flashing.md (+ meshstride-phone-app.md / meshstride-zero.md if used). Preflight: fixrun/preflight.sh.
Build set: <repo sha per board>, all on origin, forward-only check passed.
Plan: <run>/plan = <bench-plan lines>. Run: OWNER=<ID> fixrun/bench-plan.sh <plan> (takes all locks, max 20-30 min hold).
Verdict: fixrun/validate-run.sh <run> first line + gate-report table; per proven row: queue.sh set <row> done "<run>/RESULT.md:<line>".
Off-air time asserted; locks dropped on exit; phone never locked.
```

## Batch proving (hw-wait rows, e.g. 97 waiting on 5 Dec)
1. Collect: `awk -F'\t' '$2=="hw-wait"' state/tasks.tsv`; drop rows already proven or superseded (`queue.sh landed <id>`, LOGBOOK), close those with evidence.
2. Group by setup (HW-BATCHES.md tags B0-B5: Zero+phone, single board on SWD, phone UI, 4 boards near radio, worn walk, radar). One batch = one setup = one bench hold.
3. Freeze ONE build set for the batch: newest origin heads of every repo whose fix the batch proves (INTEGRATE rule: every pushed fix reaches the bench). Forward-only check per board. Write the heads at the top of the batch file.
4. Flash all at once: `flash newest` (or gate.sh) once at the start of the hold, readback per board.
5. One plan, many rows: list each row's check against a step of the plan (a 3-min ranging recording checks every row whose proof is "no drop / rows >= 99.5 % / set readback / CRC"; one radar recording checks every radar row; one outage step checks every reconnect row). Write `<row> -> <step> <metric> <pass value>` lines in the batch file before the run.
6. Run once (bench-plan.sh), then `validate-run.sh <run>`; INVALID = rerun the step, never mark rows from an invalid run.
7. Mark per row: done with `<run>/RESULT.md:<line>` evidence, or back to todo with the measured number. A failed row never blocks the rest of the batch.
