# Bench (read before any hardware step)

Paths are under /home/filip/workspaces/meshstride-workspace/audit/.

## Filip leaving = answer in under 60 s (STRICT, Filip 4 Dec)
"Are boards/SWD/Zero OK, can I leave?" gets an answer within 60 s. In the first tool call, run IN PARALLEL: `fixrun/swd-status.sh` (SWD_REC_FORCE=1 if the guard says unknown and the Zero recordings dir has no file newer than 2 min) and one Zero `journalctl _PID=<zero.py> --since -70s | grep "esb resend"` (lost per node). Then reply. Physical fixes (replug probe, charger) come first in the reply. No side investigations (dmesg, guards, history) before the answer. Why: LOGBOOK 4 Dec "TL probe unplugged overnight".

## Access and done
- Read `supervisor/state/hw.txt` (GREEN holder / ORANGE queued / RED broken). Do not poll locks. While ORANGE, do desk work.
- Need the bench: write the check into a bench-plan file, set the row `hw-wait`. The bench lane runs plans FIFO (meshstride-briefs.md "Batch proving").
- `fixrun/lock.sh info|take|beat|drop|show <dev> <owner>`, devs `bench phone zero tl e1 de ff c1`. Never steal or edit lock files. `LOCK_PID=$$`, beat every 60 s, drop on every exit. Wait with a background `lock.sh take` (FIFO, exit 144 = requeue). Take all locks at once; never hold one while waiting for another.
- Done = `supervisor/gate.sh` exit 0 on the newest heads with device readback, plus a per-board table (fw hash, rows lost). A missing board = FAIL. Verdicts come from `fixrun/validate-run.sh <run dir>` (VALID/INCOMPLETE/INVALID then PASS/FAIL; audit c87dce4); never write PASS by hand.
- Never run swd-status / probe-rs on the RP5 probes during a recording: an SWD attach pin-resets boards (499f987 refuses while the bench is locked).

## Scripts
- `supervisor/gate.sh [--out ABS_DIR]` = flash-all (6 nodes, readback) + final-gate (versions + 3-min .zero recording). Final-gate only: `GATE_FLASHRUN=<out>/flash GATE_A5B5_MDU=<rx.mdu> fixrun/final-gate.sh`.
- `fixrun/bench-plan.sh [--dry] <plan>` (unattended, OWNER=<name>, takes all locks; skips take/drop when the caller already holds them): `flash newest [B..]`, `rec ranging|radar:<profile> <sec>`, `outage <s> at <t>`, `idle`, `wake-check`, `ble-dfu <B> <mdu>`. Rows go to `<run>/RESULT.md`.
- `fixrun/dc.sh <cmd> [arg]`: app debug command over adb. `DC_OWNER=<you>` when someone else holds phone or zero. `status` always works.
- `fixrun/uxbreak.sh <round> <variant>...` (bench lane only, takes all bench locks): app-break rounds (Start/Stop/Save, link breaks) in the real .zero app; restores FF after ff-recover.
- `supervisor/swd-wake.sh <B> [--esb]`: SWD reset; `--esb` = GPREGRET 0x05 first, read back 0x15. Not for TL or A5B5.
- `fixrun/preflight.sh`: read-only check before any bench session, PASS/FAIL per item with its fix. `fixrun/recover.sh <B> [--dry]`: RECOVERY recipe for C1/FF/DE/E1, waits 90 s for live.
- `fixrun/gate-report.sh <gate run dir>`: per-board markdown table (fw, rows %, timing, PASS/FAIL) for MORNING files.
- `fixrun/swd-status.sh` (~5 s): probe + FICR per board. Prep tools (`--dry`, restore on exit): `rx-outage.sh`, `zero-pause.sh`, `zero-absent.sh`, `monitor.sh`, `bin/bench_esb.sh`.
- `fixrun/insert-set.sh <set> [--dry]`: insert set switch (C1/FF via BLE board_set then back to ESB, A5B5 via esb_set, readback; OWNER + locks). Sets 2/4/5 refused. Real path unproven until first bench use.

## Boards, probes, sets
- Probes (FICR-verified, `swd-status.sh --selftest` checks the map): HULD A5B59BDC9B307DFD = TL (nRF5340, FICR dd28ab8c_ee6e2414). RP5: B4715C75D893A7C2 = C1, 6C8494C2AD2611EC = E1, D537B55DE41A30D7 = DE, F4560825D2640829 = FF.
- A5B5 has no probe now: flash it over SPI-DFU (rxflash.py on the Zero). Its SWD target works (the old problem was a semi-working probe): never write it off as SPI-only. The A120 probe is not on the bench.
- Every script reads probe serials from fixrun/boards.json; never hard-code a serial. RP5 has its OWN boards.json (bench tools run there): a probe-map change goes to both copies; verify with swd-status.sh (reads FICR).
- ESB sets: inserts + A5B5 on set 1 (2476/2478/2482), TL + PDRs on set 0 (2466/2468/2470). Sets 2, 4, 5 sit on Wi-Fi ch 1 and are forbidden (Zero refuses them since 5d6210d). Set 6 = 2485/2489/2493 (tier 2).
- GPREGRET[1]: stay-BLE 0x03, stay-ESB 0x05.
- Boards at ~3 Hz = unassigned: `dc.sh board_connect <MAC>,on`.

## Bench scripts you write
`set -euo pipefail`. Drop locks on SIGTERM. Refuse empty paths before rsync/scp. Kill only recorded PIDs, never `pkill -f`. Unique output tags. Assert how long anything that takes a node off the air lasts.
