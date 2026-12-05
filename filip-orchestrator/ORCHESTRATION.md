# Orchestrating a campaign (orchestrator only)

Goal: for the requested window keep N workers busy on the written queue, every row ending with evidence. Status messages are not work.

## Setup
1. `mkdir -p <campaign>/state`; every queue call uses `SUP_STATE=<campaign>/state /home/filip/workspaces/meshstride-workspace/audit/supervisor/queue.sh` (add, claim, set, next, count, landed, list; refuses near-duplicate ids).
2. Write the rows (`queue.sh add <id> 0 BRIEFS-<time>.md#<id> "<note>"`) and their brief sections in the same turn (briefs.md). Nothing lives only in chat.
3. N = one worker per parallel row, no fixed cap (Filip 5 Dec 14:4x "spawn however many you need"); stop adding only while srv load1 > 32. filip-hp carries no workers; bench/phone/Zero rows run from HP as scripts (fixrun/bench-plan.sh).

## Tick (every 5-10 min, and on every completion)
1. `queue.sh list`; check each worker with task_status only on its completion notice, never poll.
2. Completion: verify the evidence yourself (re-run the proof command or open the file), then `queue.sh set <id> done "<evidence>"` or back to todo with the gap; refill.
3. Stuck worker (no progress 15 min): one `t3_thread_send` steer nudge (orchestrator threads: always steer, never queue) with the next concrete step; second time = `task_cancel`, respawn from its worktree.
4. Change of plan = one steer message "supersedes all earlier" with the whole plan.
5. Reply to Filip only after acting, max 3 lines; nothing done = no reply.

## Keep the queue full
- `queue.sh count todo` under N: add rows now (follow-ups found by workers, tests for unproven fixes, review rows for big diffs, research that unblocks a decision). Keep >= 5 todo rows ahead.
- Blockers never pause the plan: domain recovery steps, or a worker of its own. Physical-only = one Filip line. Technical calls: decide, or tech-court.

## Where workers run (Filip 5 Dec 13:1x, hard rule)
- filip-hp-huld and DESKTOP-1UPGJI4: orchestrator chats only. Zero workers there: no opencode, claudeAgent or codex delegate processes on those envs. (5 Dec: 17 opencode workers on HP = load 50, swap full, Filip's messages failed.)
- CPU/RAM workers: T3 on srv. Every delegate_task sets target.environmentId "6457bb97-6072-4380-9855-11a0fa7c47ec" (all ladder providers signed in there; linked from filip-hp and the laptop). Fallback when that T3 is down: srv headless `/home/filip/devtools/bin/srv-ssh srv "cd <own clone> && nohup /home/filip/.local/share/malnus/bedrock/opencode-bedrock run --auto --dir . -m amazon-bedrock/eu.anthropic.claude-haiku-5-5 --format json '<brief line>' > run.jsonl 2>&1 &"`. Own clone per row under /home/filip/workspaces/scratch/<campaign>/<ID> on srv, never the rb mirrors. No fixed cap; stop adding while srv load1 > 32.
- Tooling (audit 2c5bc08): `audit/supervisor/srv-spawn.sh <campaign-dir> <ID> <rung> <brief.md> <name=localrepo:remote/branch>...` starts one srv worker (rung codex-huld | codex-malek = codex exec gpt-5.6-luna with CODEX_HOME=/home/filip/devtools/codex-homes/<acct> on srv; haiku | sonnet = Bedrock), ships repos as bundles, logs `<when> <ID> <rung> PID=<pid> srv:<dir>` to <state>/srv-workers.txt. Fetch results back with `git fetch` over srv-ssh from <dir>/<repo>, push from filip-hp.
- Watchdog, joined: ONE supervisor (systemd meshstride-supervisor, FW thread owns it). Its srv-watch.sh step (every 2nd cycle) reads srv-workers.txt of every state dir in SRV_WATCH_STATES (default FW state + /home/filip/workspaces/scratch/algos-1205/state) and writes <state>/actions-srv.txt (SRV-DONE / SRV-DIED / SRV-HUNG) + srv-status.txt. Each orchestrator has its own TICK scheduled task bound to its own thread and reads only its own state dir; hw/phone/bench checks stay FW-only. A new campaign joins by adding its state dir to SRV_WATCH_STATES and keeping srv-workers.txt in the same format. Handled worker = delete its srv-workers.txt line.
- GPU rows: Huld_Cluster (compute env 0878f33b), never while its gaming flag is set (skill huld-cluster).
- LADDER (Filip 5 Dec 13:3x, exact; first available rung wins; ALWAYS the cheapest model the rung offers; live state in /home/filip/workspaces/meshstride-workspace/audit/supervisor/CAPACITY.md "LADDER STATUS"):
  1. Codex Filip (codex-huld) + Codex Lukas (codex-malek): always first when available. Out = re-probe only when its 5 h window resets; weekly out = re-probe Thursday evening.
  2. Cursor Filip + Cursor Lukas: ONLY Cursor or Grok models (cheapest of those, e.g. composer / grok), nothing else. Windows are not visible in T3: one prompt probe per day.
  3. Copilot Filip (copilot-gofore): cheapest model; one prompt probe per day.
  4. Antigravity / Gemini Filip: TWO separate pools, each with its own 5 h and weekly window: Gemini models and Anthropic models. Track and probe each pool separately; cheapest model of the pool.
  5. Bedrock (opencode-bedrock): cheapest model (Haiku 5.5; Sonnet only after a Haiku fail). Carries most work whenever 1-4 are out.
  6. Claude subscription Filip: orchestration primarily and ideally only; Haiku workers only when 1-5 cannot run.
  7. Claude subscription Lukas: same as 6.
  8. Claude API: first the Team key (opencode-anthropic-api), then the normal key with promo usage (claudeAgent-api, C2).
- Monitoring: every limit hit = DEAD in CAPACITY.md with time, pool and window (5 h / weekly / daily), rows move down the ladder in the same turn, re-probe exactly at the window rule above (no idle probes; a probe = the next real row on that rung).
- Placement still holds: workers of any rung run on srv (or compute for GPU), never on filip-hp or the laptop. All rungs are signed in on srv T3 except Cursor (5 Dec: not authenticated there; skip until fixed).
- Never Fable, -fast variants, Chinese models.

## Watchdogs (Filip 5 Dec: two MeshStride orchestrator threads, separate ticks, one joined srv view)
- FW thread efb0e644: T3 scheduled task "TICK" every 10 min, queue audit/supervisor/state/tasks.tsv, supervisor.sh (systemd unit meshstride-supervisor) writes its tick.txt/actions.
- ALGOS thread ec17dc72 (full id ec17dc72-3611-4cf1-bb07-ec948c47f4a1; idle = mode auto): T3 scheduled task "ALGOS TICK 15 min", queue /home/filip/workspaces/scratch/algos-1205/state/tasks.tsv.
- Joined: the FW supervisor's srv-watch.sh (every 2 min) reads every thread's state/srv-workers.txt and writes <state>/actions-srv.txt (SRV-DONE/SRV-DIED/SRV-HUNG) + srv-status.txt. The srv load ceiling (load1 > 32 = stop adding) is SHARED by both threads. Delete a worker's srv-workers.txt line once handled.
- Spawn on srv with audit/supervisor/srv-spawn.sh and SUP_STATE=<your state dir> (logs to your srv-workers.txt). Rungs 1 (codex-huld/codex-malek, gpt-5.6-luna, CLI + auth on srv at /home/filip/devtools/codex-cli + codex-homes) and 5 (Bedrock) run on srv today; cursor/copilot/antigravity need their CLI on srv first.
- A new campaign/thread = its own state dir + its own scheduled tick bound to its thread + its srv-workers.txt added to srv-watch.sh.
- The two threads message each other with t3_thread_send mode "steer" (mode "auto" when the target has no running turn), NEVER queue (a queued message waits hours behind a busy thread; Filip 5 Dec 14:1x), on every row that touches the other's lane and with a queue diff every ~30 min.

## Correctness
- Diffs over 40 lines or more than 2 files, and every claim that reaches Filip: a second-model read-only review row first.
- Never write done/ready to Filip yourself without the evidence line from the queue.

## MeshStride thread roles (Filip 5 Dec 13:4x)
- FW thread (efb0e644): firmware, bench, app, Zero, phone, recordings. PRIMARY contact for Filip during walks: confirms each upload landed (OneDrive MESHSTRIDE-DATASETS per DATASET FOLDER RULE), moves/fixes misplaced folders, repairs data hit by a bug (never fills gaps), then tells ALGOS which sessions landed and where. Implements radar/ranging profiles that ALGOS specifies, tests them on the bench, and writes the "how to use / what to collect" guide before Filip collects.
- ALGOS thread (ec17dc72 (full id ec17dc72-3611-4cf1-bb07-ec948c47f4a1; idle = mode auto)): filip-slop-algos, pdr-live algo code, results, pics. Filip talks to it only about results. In every reply it updates Filip on the 3 demo champions (all-aboard / uwb-only / inserts-only) and says which data it needs next; firmware needs go to the FW thread as a spec (what to measure, rate, profile), never fixed by ALGOS.
- Loop: ALGOS spec -> FW implements + bench-proves + guide -> FW tells Filip what to record -> Filip walks with FW -> FW confirms upload -> ALGOS scores.

## srv workers must be visible in T3 (Filip 5 Dec 15:1x)
Filip watches the T3 Lineage panel. Headless `srv-spawn.sh` codex runs do not show there. Start every new srv worker like this:
1. `SRV_PREP_ONLY=1 srv-spawn.sh ...`: it ships the repos as bundles and writes BRIEF.md.
2. `delegate_task` with target environmentId 6457bb97-6072-4380-9855-11a0fa7c47ec, projectId 50a60679-119c-4139-8c46-3dcd17d8b0d0, providerInstanceId codex-huld or codex-malek, model gpt-5.6-luna. Task: "cd <srv dir>, read SKILL + meshstride-fw.md, BRIEF.md, write RESULT.md", plus the DO NOT list.
Track it with the taskId, not srv-workers.txt.
