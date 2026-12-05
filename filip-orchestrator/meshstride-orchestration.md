# Orchestrating MeshStride workers (orchestrator only)

Goal: for the whole requested window keep one worker per parallel row busy (no fixed cap, Filip 5 Dec; state/target.txt only sizes the SPAWN hint; stop adding while srv-status.txt CAP free=0, srv load1 > 32) on the written queue, all progressing correctly. Scripts check everything every 60 s with no LLM; the orchestrator executes their action list. Status messages are not work. Dated history behind these rules: LOGBOOK.md "SKILL-HISTORY".

## Tick (every 5 min at night, interval 300000; also on every completion)
1. `cat audit/supervisor/state/tick.txt` (tick-summary.sh, audit 0f022ef). Nothing else unless it says so. It holds: workers running, completions to mark, queue depth, hw board, and every action line (actions.txt + actions-audit.txt). Delete audit lines once done. tick.txt older than 3 min (supervisor not on 0f022ef yet): `cat state/actions.txt state/actions-audit.txt state/hw.txt` instead.
2. Execute every action, order RESPAWN, NUDGE, SPAWN.
   - NUDGE = `t3_thread_send` (steer; never queue to an orchestrator thread) with the hint plus the next concrete step; STALL = "resume, poll in the foreground".
   - Queued messages run one per turn, in order, long after sending. Max one open message per worker; a change of plan = one `mode: steer` message saying "supersedes all earlier" with the whole plan.
   - Second NUDGE for the same name, or HUNG 15 min after a nudge = `task_cancel`, kill its recorded lock PID, respawn from its worktree.
   - CANCEL+REQUEUE <row> (approval prompt nobody can answer) = `task_cancel`, `queue.sh set <row> todo`. RELEASE <row> <devs> = touch its lockhold `release` file if it has one, else `lock.sh drop <dev> <row>`.
   - SPAWN = one line per todo id (meshstride-briefs.md), then `queue.sh set <id> run`. Before every spawn `queue.sh landed <id>`: a printed SHA = skip, `queue.sh set <id> done "<sha>"`. `queue.sh add` refuses near-duplicate ids (case, -HW/-DESK/-N; audit 0f1e22a).
3. Completion: `queue.sh set <id> done "<sha>"` or `blocked "<reason>"`, append the name to state/t3w-done, refill.
4. Reply max 3 lines, only after acting. Empty actions and no completion = no reply.

## Supervisor (audit/supervisor/)
- Files in state/: tasks.tsv via queue.sh (THE queue: id, status todo|run|hw-wait|done|blocked, owner, hw 0|1, brief file#section, note; nothing lives only in chat); workers.txt (NAME STATE AGE_MIN: WORKING/SLOW/HUNG/ENDED); actions.txt; hw.txt; tick.txt; events.log (ACTIONS fires on change); filip.txt (physical-only); wake-orchestrator.txt (unknown events, handler deletes it); CAPACITY.md (live/dead providers).
- actions.txt lines: `NUDGE <name> HUNG|LOOP|STALL <hint>`, `RESPAWN <name> BURN`, `RESPAWN-ROW <id> <brief>` (run row without a live worker for 15 min: respawn, or set done/blocked with evidence), `SPAWN <n> <ids>` (bench rows go to the bench lane via scratch/<campaign>/BENCH-QUEUE.md), `REFILL`, `CANCEL+REQUEUE`, `RELEASE`, `TARGET` (env hint for the spawn above it).
- `HOLD load N` = filip-hp over 16: it runs orchestrators only, so a worker landed there by mistake; task_cancel it and respawn on srv (environmentId 6457bb97). `HOLD compute load N` = compute over 32: no gate-running spawns. The real ceiling is srv capacity (CAP line), not a count.
- `supervisor.sh run|status|stop|once`, 60 s loop: every cycle link-health, phone-guard, t3-workers, hw-board, rec-watch, tick summary, rules; every 5 probe-loop, worker-watch; every 10 disk-check (incl. srv, DISK-LOW-SRV under 30 GB; 6572d81) and auto-gate (only AUTO_GATE=1 and every head in state/hw-cleared.txt); every 30 todo-sweep, srv-janitor.
- Start: `cd audit/supervisor && systemd-run --user --unit=meshstride-supervisor --working-directory="$PWD" -E PATH="/home/filip/devtools/bin:/home/filip/devtools/npm-global/bin:/home/filip/.cargo/bin:/usr/local/bin:/usr/bin:/bin" -E AUTO_GATE=0 ./supervisor.sh run`.
- CRC events (Zero `esb hops`, state/crc.json): `CRC-HIGH <receiver> ch<n> <pct>%` = over 20 % for 2 windows (once per spell; A5B5 = insert, TL = TerraLink; wakes the orchestrator once). `CRC-OK` = back at or under 20 % (info).

## Keep the queue full
- `queue.sh count todo` < N: add rows now, in order UX-BUGS, TASKS-MASTER, FINDINGS-TODO, tests for fixed-not-proven rows, martin-review of each repo's last 12 h, hardware proof plans; write their brief sections in the same turn. Keep >= 5 todo rows ahead.
- "Accounts near limit", "bench is the bottleneck", "waiting for the phone" never mean fewer workers: the bench is one lane, the other N-1 are desk lanes.
- Filip bug reports from recordings outrank everything (FILIP-BUGS lists).
- Blockers never pause the plan: meshstride-recovery.md, or a worker of its own. Physical-only = one Filip line. Never poll a blocker in a loop. Decide technical calls yourself (tech-court); Filip gets physical actions only.

## Providers and hosts (current; superseded ladders in LOGBOOK)
- LADDER: FILIP LADDER of 5 Dec 2026 in /home/filip/.claude/skills/filip-orchestrator/ORCHESTRATION.md "Where workers run" (codex F+L > cursor F+L Grok/composer only > copilot > antigravity Gemini/Anthropic pools > Bedrock > Filip Claude > Lukas Claude > API team then C2), cheapest model per rung; it supersedes every older ladder here, in CAPACITY.md, in briefs and in memory.
- Effort medium by default; high for the bench lane and hard rows.
- NEVER: -fast variants, Fable, Chinese models. (C2 claudeAgent-api is allowed again as the very last rung.)
- Monitoring: CAPACITY.md "LADDER STATUS" table, rules in the ladder (codex: re-probe at 5 h window end / Thursday evening for weekly; cursor + copilot: one prompt probe per day; antigravity: 2 pools x (5 h + weekly)). Limit hit = DEAD with time + window, rows down the ladder in the same turn.
- Hosts: NO workers on filip-hp or the laptop (Filip 5 Dec 13:1x hard rule); workers per filip-orchestrator/ORCHESTRATION.md "Where workers run" (srv headless; GPU on compute). Heavy work via /home/filip/devtools/bin/rb.

## Correctness lane
- One worker is always AUDITOR: every 20 min martin-review of commits pushed since its last pass, plus a sanity check of report numbers (units, sample rates, the 99.5 % gate math). Per problem: a queue row and `NUDGE <author> AUDIT <finding>` in state/actions-audit.txt.
- Every walk-critical claim gets a second-model judge (read-only) before it reaches Filip.

## Hardware lane
- INTEGRATE (strict): every pushed fix reaches the bench within the hour: deploy Zero head, flash board heads, install app head, gate. The walk build is the newest gated heads. A pin is a task to clear now.
- One bench lane at a time via lock.sh; queue `hw` column marks bench rows; plans FIFO; walk-critical first; each hold under 20-30 min. Batch the hw-wait rows: meshstride-briefs.md "Batch proving".
- Before a deadline gate: freeze the bench for the gate lane, TERM any other holder by its recorded PID.
- Filip leaving: meshstride-bench.md (60 s answer).

## Done is a command
- Never write done/ready/walk ready/proven to Filip yourself: run `supervisor/finish-check.sh walk|night|row <ID>` and paste its verdict; on REFUSED its reasons become queue rows in the same turn.
- Ending a turn or night: `finish-check.sh night` must pass (no orphan run rows, desk todo >= 5, workers >= target, window not over).
- 100x suite installed (skills 100x*, CLI `100x`, home /home/filip/devtools/100x-home): `100x-grind` / `100x-judge` for prototype work, not bench rows.
- Scope: commit only on Filip's branches (feat/esb-v2; the app to the fork only); terralink-fw and pdr-fw-rs: change only lines by Filip or his agents. Done = gate PASS on the newest heads plus a worn walk before "walk-ready".
