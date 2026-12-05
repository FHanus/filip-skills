# Recovery playbook (read BEFORE reporting anything as blocked)

Master copy; synced to /home/filip/workspaces/meshstride-workspace/RECOVERY.md. Almost every bench "blocker" was solved before: find it here, apply it, log one line (`ORCH HW-HICCUP-CLOSED <board> <what>`). Report blocked only if the recipe failed twice, and keep doing all other work. A new fix goes into this file in the same turn.

Automated: `fixrun/preflight.sh` lists what is broken before a session. `audit/fixrun/recover.sh <C1|FF|DE|E1> [--dry]` (`--selftest` = fake dc/swd/wake, no hardware) reads `dc.sh status` (live, mode, chosen, assigned) and `swd-status.sh --only <B>`, takes the bench, phone, zero and board locks (FIFO), applies the matching recipe, waits 90 s for live on ESB. Exit 0 = live on ESB, 1 = not recovered (reason printed).

## recover.sh recipes (steps by hand if the script cannot run)
| State seen | Recipe | Steps |
|---|---|---|
| Insert deaf, chosen but unassigned, or not live on ESB | A | `dc.sh board_mode <MAC>,esb`, then `dc.sh board_connect <MAC>,on` |
| PDR on ESB but not live (wrong set) | B | `swd-wake.sh <B> --gp1 0x03` (stay-BLE, reset), `dc.sh board_set <MAC>,0`, `swd-wake.sh <B> --esb`, `dc.sh esb_set 0,0,tl` |
| PDR held in BLE, not live | C | `dc.sh board_mode <MAC>,esb`; not live after 30 s: `swd-wake.sh <B> --esb` |
| Insert missing from the app, SWD answers (bootloader) | D | `swd-wake.sh <B> --recovery` (GPREGRET[0]=0x04, [1]=0x15, reset) |
| Anything else | none | Read `swd-status.sh` and `dc.sh status` by hand; do not guess |

## Symptom table (paths under meshstride-workspace/audit)
| Symptom | Fix |
|---|---|
| adb "connection refused" on 15037 or empty `dc.sh status` | `systemctl --user restart adbtunnel-night` (tunnel down, phone and app not dead); adb needs `ADB_SERVER_SOCKET=tcp:127.0.0.1:15037` |
| Phone locked (keyguard) | Only Filip's PIN unlocks it. Prevent: stay_on 15, timeout 1800000, phone-guard. Meanwhile run every non-phone lane |
| Phone battery low, relay USB not charging | One Filip line ("power bank / wall charger"). Battery saver on (`settings put global low_power 1`). Keep working down to 20 %. Never wait for it |
| Phone off USB (charging on wall) | Filip enables Wireless debugging + pairing code; `ADB_SERVER_SOCKET=tcp:127.0.0.1:15037 adb pair <ip:pairport> <code>` then `adb connect <ip:port>`; disconnect the duplicate mdns _adb-tls-connect entry (2 Dec) |
| Board LOST / Auto / "Not in BLE" (PDR or insert, on SWD) | `supervisor/swd-wake.sh <B> --esb` (expect ESB bit set, 0x05/0x15) |
| Insert deaf: releases to BLE after every reset (GPREGRET 0x53) | 1) `dc.sh status`: if `chosen True, assigned False`: `dc.sh board_mode <MAC>,esb`, then `board_connect <MAC>,on` (Zero 617d343 + app 2ea87c1 do this by themselves). 2) Zero logs "set None": reset the A5B5 with `rxflash.py info` (meshstride-fw.md recipe). 3) `swd-wake.sh <B> --esb` |
| PDR not heard after a flash or set change | TL + PDRs on set 0. GPREGRET1 0x03 + reset, `board_connect`, `board_set n,0`, `swd-wake.sh <B> --esb`, TL `esb_set 0,0,tl` |
| PDR hold or wake hits the wrong board | RP5's own boards.json is stale: fix both copies (E1 = 6C8494C2AD2611EC, DE = D537B55DE41A30D7, per boards.json). SWD `WRONG-BOARD` = same cause |
| Board stuck in BLE after an app BLE session | App >= 9770c9a puts it back. Otherwise `dc.sh board_mode <MAC>,esb` |
| Insert flash "air fw" stays old | Reflash that board, read back, then `swd-wake --esb` |
| Insert stuck in bootloader recovery (3 bad boots) | GPREGRET[0]=0x04, [1]=0x15, reset |
| SWD fails on a board | BLE DFU (`bench-plan ble-dfu <B> <mdu>`); never "needs Filip". `NO-TARGET` = reseat the SWD cable or power the board, rerun. `CORE-FAULT` = probe ok, core silent (check the chip row) |
| PDR (E1/DE) silent after a failed SWD attach or flash: no ESB/BLE, app core runs. Flash log says `Core 1 is locked. Erase procedure will be started`, or a net download ends `LockedUp` / `DeviceEn bit not set` | Net core (Core 1) was started by an ESB boot during the download. Cause (desk, from `flash-pdr.sh` + E1 log 5 Dec 09:43; hardware not re-run): the board sat on stay-ESB (GPREGRET[1] 0x05, from `swd-wake --esb` or an earlier ESB boot), and `flash-pdr.sh` does `app reset` before the net download, so the PDR booted ESB and started Core 1 mid-download. Recipe: 1) `swd-wake.sh <B> --gp1 0x03` (stay-BLE + reset; bench lock held by you or free). 2) `flash-pdr.sh <B> flash` (net, bootloader, app, read back, FICR). 3) Still "Core 1 is locked" or LockedUp: full-target net download `probe-rs download net-core.elf --chip nRF5340_xxAA --allow-erase-all`, then bootloader and app at once, no reset between (c-pdr README). Never stop after one image. 4) Then ESB: `swd-wake.sh <B> --esb`, live check via `dc.sh status`. Calibration survives (QSPI). Never a reflash without all three ELFs. |
| Boards at ~3 Hz | Unassigned: `dc.sh board_connect <MAC>,on` |
| Zero unreachable over ssh | Quiet Wi-Fi during a recording is by design. Otherwise retry `fixrun/zssh.sh` with a longer ConnectTimeout; Wi-Fi returns within ~60 s |
| Save after a recording fails "Hotspot" / no lease | Zero >= d2615d7 (DHCP guard) + app >= 8c19c5f (waits 240 s) |
| Save card stuck on "partial" / "files unsent" | The phone's own files need the OneDrive sign-in on the Pixel (Filip, once). Zero data is saved anyway (a36b133) |
| High CRC on one receiver | Check its set against the Wi-Fi channel (sets 2/4/5 forbidden). Zero Wi-Fi on ch 9 hurts after a recording (CRC-WIFI.md) |
| Gate fails "Stop button not exactly one match" | final-gate >= 91edab7 (Stop scoped to the bottom bar) |
| Gate fails "Zero files differ from repo" | Fast-forward the workspace checkout to origin, restart the meshstride-zero service |
| Lock held by a dead PID | lock.sh breaks it after 300 s; never edit lock files. A lock held by someone else is never broken; recover.sh waits in the FIFO up to `RECOVER_LOCK_TIMEOUT` (900 s), then refuses |
| Another lane grabs the bench during a gate | Orchestrator: TERM that holder's recorded PID, cancel the lane; the gate lane keeps the locks until done |
| Compute ssh drops mid-build | Retry once; still down: `RB_LOCAL=1` only for small jobs |
| Compute: ssh hangs / 'invalid format', rb exit 75, cargo SIGBUS or I/O errors | WSL Debian E_FAIL from a full C:. Fix yourself: `audit/fixrun/winrun.sh 'wsl --shutdown; Start-Sleep 8; wsl -d Debian -e true; wsl -l -v'` (Windows admin via RP5's key over a reverse tunnel), then `ssh compute 'sudo -n fstrim -v /'` and prune old target/ dirs. Check C: with `winrun.sh 'Get-PSDrive C'`. Never ask Filip (2 Dec 13:4x) |
| Disk filling on a host (DISK-LOW / DISK-GROWING: huld, compute_C, compute_wsl, rp5, rp4, zero, laptop_C, laptop_D) | Auto from `audit/supervisor/disk-check.sh` (every 10 cycles): cleans rebuildable build output only, detached, at most once an hour per host, logs `audit/supervisor/logs/disk.log` + `disk-clean.log`. compute_C: `fstrim`, then `wsl --shutdown` + VHD compact through `winrun.sh` when no heavy build runs (once per 12 h); deleted files free Windows C: only after that compact. Heavy builds keep it waiting: row stays LOW, do not interrupt builds. Laptop = monitor only. RP4 is reached through RP5 (unreachable = logged, not an event) |
| Recording writes 0 bytes / no rows on all boards; Zero journal "writer tick: AttributeError" | Partial Zero deploy (zero.py newer than pi-logger/esb_logger.py). Deploy the full origin set incl. pi-logger/, md5 every file vs repo, 30 s test recording before any gate (2 Dec 13:27) |
| Provider "usage limit" / quota / "Operation not allowed" | Mark it dead in CAPACITY.md, respawn every worker of it on the next provider in the same turn |
| A worker ended its turn "waiting for a Monitor" | It gets woken (provider-continuation). Act only if nothing came back after 30 min |

## Notes
- MAC = the full MAC from `dc.sh status` (`addr`); `dc.sh` commands need it.
- Node set (ESB set per PDR) is not in the app status. B is chosen from "PDR on ESB, not live"; check the set with the TL side (`esb_set` in the status top level).
- TL: no recipe here. A5B5: SWD works (its 28 Nov issue was a semi-working probe); SPI-DFU via rxflash.py is an extra path, not the only one.
- E1 net-core lock (5 Dec): open points for a hardware run, not yet done: (a) `flash-pdr.sh` writes its net step through the NETONLY target, while the c-pdr README says the full target is the fix for "DeviceEn bit not set"; (b) `flash-pdr.sh` has no stay-BLE write before `app reset` (proposed fix: GPREGRET[1] 0x03 before the reset in flash mode, then 0x15 at the end, as now); (c) the GPREGRET stay-BLE value differs: c-pdr README says bit 1 = 0x02, this file and swd-wake use 0x03 (use 0x03 until a board read-back says otherwise); (d) E1 reflash 5 Dec 09:42 ran with SWD_REC_FORCE=1 (recording and bench guards skipped).
- GPREGRET addresses: PDR nRF5340 GPREGRET[1] 0x50005520 (GPREGRET[0] 0x5000551C); insert nRF54L15 GPREGRET[1] 0x5010E504 (GPREGRET[0] 0x5010E500, derived from the [1] address, not yet read back on a board). Values: stay-BLE 0x03, stay-ESB 0x05, bootloader recovery 0x04 / 0x15.
- Lock names: `bench phone zero tl e1 de ff c1`.
- PDR heard on the TL set, not live, SWD OK (E1 5 Dec 11:33: deaf, Zero assign and reboot both unacked): E: `swd-wake.sh <B> --esb` (reset, stay-ESB), then `dc.sh status` live check. recover.sh = recipe E (selftest). Zero cannot revive it over ESB
