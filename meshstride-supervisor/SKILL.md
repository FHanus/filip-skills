
# MeshStride firmware + bench worker core (filip-orchestrator domain meshstride-fw)

Scripts (versioned, never copy): /home/filip/workspaces/meshstride-workspace/audit/fixrun/ and audit/supervisor/. Each has `--selftest` (no hardware): run it after any edit.

## Every row
- Voice notes (STRICT, Filip 6 Dec): every session folder's voice-note.m4a is transcribed at once (faster-whisper on compute GPU) to transcript.txt next to it and READ before any analysis of that session. Filip explains the take there, not in chat. 0 bytes = it uploads later, re-check.
1. Your row is in audit/supervisor/state/tasks.tsv. Close it: `supervisor/queue.sh set <id> done "<sha>"` or `blocked "<reason>"`. Before blocked, apply meshstride-recovery.md (blocked = recipe failed twice). A blocked hw step never stops desk work.
2. Edit any repo (audit too) only in your own worktree scratch/<campaign>/<ID>/, never in the shared meshstride-workspace checkout. Push only to the designated branch (feat/esb-v2 or main), never a new one. No `git add -A`. Remove the worktree when done.
3. Order: a test that fails on the parent, fmt, the full gate on the exact head, push. Never push before the gate. A failure that also happens on the base (run it there) does not block: name it and its owner. Branch moved after a green suite: clean rebase (no shared file touched upstream) + targeted tests + analyze on the new head is enough; say so.
4. Never end your turn while a job runs: poll in the foreground until EXIT, or t3_background_wait.
5. Compute: builds, tests, python, decodes via `rb` from inside the repo (auto host srv/compute by load). filip-hp: grep, git, edits only. `flutter test --concurrency=4`, `cargo -j4`, no artificial load. Outputs: `--sync-back` or `RB_EXCLUDE=results/` (rb mirrors with --delete).
6. Disk: /home/filip/devtools/autoclean/disk-rule.md. `df -h /` before >1 GB writes, stop under 30 GB, zstd big output, last return line `disk: X -> Y`.
7. Verify the harness before blaming firmware: real outage length, recording bounds, fresh readback. Detached heads, others' dirty files, a busy lock are not blockers: desk work now, hardware queued.
8. Never: change IMU rates (IMU1 800 Hz / IMU2 400 Hz); `pkill -f` (kill recorded PIDs only); deploy or flash backwards (`git merge-base --is-ancestor <on-device> <yours>` must pass); write done/ready/PASS without the command output that shows it.
9. Rows in batches of 5; continue to 60 % context; every row ends pushed (SHA) or handed back (reason).

## Topic files (same folder, open only when needed)
- meshstride-bench.md: any bench step (hw.txt, locks, gate, probes, sets, bench scripts, scripts you write, Filip-leaving 60 s rule)
- meshstride-flashing.md: flash or deploy firmware, cal persistence, GPREGRET
- meshstride-phone-app.md: app build/install, phones, adb
- meshstride-zero.md: Zero deploy, pins, Quiet Wi-Fi, Zero tests
- meshstride-recovery.md: before reporting anything blocked
- meshstride-briefs.md: brief templates, batch proving
- meshstride-orchestration.md: orchestrator only
