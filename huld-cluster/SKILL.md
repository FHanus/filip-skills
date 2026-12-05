---
name: huld-cluster
description: Use whenever work targets Huld_Cluster / huld-compute / "compute" (the Windows gaming PC at HULD with the Debian WSL that runs T3 workers, Docker, flutter and sims), when compute is unreachable or "down", or when state/compute-gaming exists on filip-hp. Explains gaming mode (the owner's red desktop button), when the station is available, and what to do instead of waiting.
---

# Huld_Cluster (compute)

Huld_Cluster is a Windows 11 gaming PC that belongs to the Huld owner. Filip borrows it. The owner has priority: when he plays, Filip's work stops and the station cannot be reached at all. That is normal, not an outage.

## What it is

- Windows host `Huld_Cluster`, user `huld-`, LAN 192.168.20.177 (`huld-ethernet` from the laptop), i5-14400F, 32 GB RAM, RTX 5070.
- Debian WSL `huld-compute` = T3 environment "compute" (`0878f33b-199b-4ee1-b160-5a62419a4b92`). Reached via Windows sshd: `ssh compute` on filip-hp. HP tunnel unit `t3-compute-tunnel` (127.0.0.1:3774).
- Also Docker Desktop, Filip's scheduled tasks (KeepDockerUp, TerraLinkTick, Station Watchdog, pdrcam jobs), the JevJudge service.

## Gaming mode

The owner has two desktop buttons (`C:\ProgramData\HuldGameMode`, log in `log.txt` there):

- Red X "TURN OFF ALL FILIP'S STUFF - GAMING MODE": disables Filip's tasks and services, stops T3 in WSL, stops Docker and its containers, `wsl --shutdown`, kills leftovers, stops sshd and firewall-blocks 22/2222/3773/8000. Before going down it writes `~/workspaces/meshstride-workspace/audit/supervisor/state/compute-gaming` on filip-hp (time + the compute threads that were running). The supervisor raises `COMPUTE-GAMING` once.
- Green check, or automatically after 45 min with no game running, no input and an idle GPU: everything comes back (WSL boots, T3 starts, Docker starts), and the flag file is removed.

## Availability

- Usually available, especially at night and on work days. Gaming sessions are typically evenings and weekends, from minutes to a few hours.
- Expect it back on its own: the earliest is about 45 min after the owner stops playing. Nobody can speed that up remotely; SSH is blocked by design. Never ask Filip to unblock it and never try to work around the block.

## When compute is unreachable

1. Check `state/compute-gaming` on filip-hp. If it exists, the station is in gaming mode: do not probe, ping, link or ssh compute in a loop, and do not report it as an outage.
2. If no flag exists and compute does not answer, it is a real outage (WSL crash, reboot, network): check `ssh huld-ethernet` from the laptop once, then report.
3. Workers that were running on compute are dead. Their worktrees on compute survive. Respawn them when compute is back, or on another machine if the row can run there.
4. Do not idle. Every tick without compute:
   - Run rows that fit the laptop (`ca237b6e-6c2f-43e3-a16c-819f4d63cde9`, project `ef300cd6-a085-43fa-81bc-1d16337102d1`, D:\workspaces\workspace-meshstride, opencode-anthropic-api): repo-only desk work, reviews, docs, Rust/Python checks, research, briefs. The laptop has no flutter on PATH, and its goldens are Linux-rendered.
   - Rows that only compute can run (flutter suites, goldens, heavy Linux sims) stay queued and run first when the flag disappears.
   - If no queued row fits the laptop, REFILL: write new laptop-suitable rows from the open backlog (reviews, audits, write-ups, test planning, small fixes) and spawn them. "Everything waits for compute" is not an acceptable tick result.
5. When the flag disappears, wait about 3 min for T3 on compute, then respawn the parked compute rows first.

## Do not

- Do not start anything on Huld_Cluster's Windows side during gaming mode, and never touch `C:\ProgramData\HuldGameMode` or the owner's games.
- Do not re-enable the scheduled tasks or sshd by hand. Only the green button, the idle resume or Filip may end gaming mode.
