---
name: filip-orchestrator
description: Generic rules for long multi-worker jobs on filip-hp-huld (software, 3D/CAD design, research, any campaign of many rows run by delegate workers). Workers read this core; the domain file only for their row's domain. Orchestrators also read ORCHESTRATION.md. MeshStride: meshstride-fw.md (firmware, bench, app, Zero) or meshstride-algos.md (algorithms, data analysis).
---

# Filip orchestrator: worker core

A campaign = one folder /home/filip/workspaces/<project>/scratch/<campaign>/ (or /home/filip/workspaces/scratch/<campaign>/ when no project owns it) holding state/tasks.tsv (the queue), BRIEFS-<time>.md and one dir per row.

## Every row
1. Your row is in state/tasks.tsv. Close it only through queue.sh: `SUP_STATE=<campaign>/state /home/filip/workspaces/meshstride-workspace/audit/supervisor/queue.sh set <id> done "<evidence>"` or `blocked "<reason>"`. Evidence = SHA, file path:line, or render path. Blocked only after the domain file's recovery steps failed twice.
2. Repos: edit only in your own worktree <campaign>/<ID>/, never a shared checkout. Push only to the branch the brief names, never a new one. No `git add -A`. Remove the worktree when done.
3. Proof before claim: software = a test that fails on the parent, then the full gate on the exact head, then push. Design = the exported file plus a real render or measurement. Research = every claim has a source link or a command output. Never write done/ready/PASS without the output that shows it.
4. Never end your turn while a job runs: poll in the foreground until it exits, or t3_background_wait.
5. Where work runs (Filip, hard rule): filip-hp-huld and DESKTOP-1UPGJI4 run orchestrator chats only, never a worker or heavy process. CPU/RAM work runs on the Malnus server srv, GPU work on Huld_Cluster (compute). Builds, tests, renders, sims, python via `/home/filip/devtools/bin/rb` from inside the repo. On filip-hp: grep, git, edits only. Outputs back: `--sync-back` or `RB_EXCLUDE=results/`.
6. Disk: /home/filip/devtools/autoclean/disk-rule.md. `df -h /` before >1 GB writes, stop under 30 GB, zstd big output, delete your scratch at the end, last return line `disk: X -> Y`.
7. Never: `pkill -f` (kill recorded PIDs only); write outside /home/filip/workspaces/<project>/ and /home/filip/devtools/; read ~/.claude/projects/*.jsonl; ask Filip technical questions (decide, or tech-court).
9. Skills (Filip 5 Dec), where relevant and cheap: engineering-quality while working, ponytail-audit on your own diff before handing it back, cavecrew-terse return, unslop on any text Filip reads.
8. Rows in batches of 5; continue to 60 % context; every row ends with evidence or handed back with a reason.

## Domain files (same folder, open only the one you need)
- software.md: code, apps, firmware without a bench, reviews
- design-3d.md: 3D/CAD parts, enclosures, PCB mechanics, renders, printing
- research.md: literature, market, tool comparisons, datasheets
- meshstride-fw.md: MeshStride firmware, bench, app, Zero, phone (worker core; its meshstride-*.md topic files only when the row touches them)
- meshstride-algos.md: MeshStride algorithms and data analysis
- briefs.md: brief templates, batch proving (orchestrator)
- ORCHESTRATION.md: orchestrator only
