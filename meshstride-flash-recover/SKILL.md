---
name: meshstride-flash-recover
description: Recover and flash MeshStride PDR Rev-B nRF5340 boards over SWD, including exact-probe role mapping, app-core-first net-core sequencing, Core-1 unlock fallback, RTT verification, and safe post-flash checks. Use for PDR firmware flashing, net-core recovery, probe-rs failures, or board BLE/USB recovery.
---

# MeshStride flash and recovery

Use this procedure for PDR Rev-B SWD work. Keep experimental firmware inside
`D:\workspaces\workspace-qorvo\temp-revB-pdr-fw-rs` or a detached worktree of
that temporary repository. Do not edit or flash from the original repositories
unless the user explicitly requests it.

## Authority and preflight

Read, in order:

1. `D:\workspaces\workspace-qorvo\MeshStride\README.md`
2. `D:\workspaces\workspace-qorvo\MeshStride\llms.txt`
3. `D:\workspaces\workspace-qorvo\MeshStride\docs\STARTING-GUIDE.md`
4. target repository `README.md` and `AGENTS.md`, if present
5. `D:\workspaces\workspace-qorvo\pdr-calibration\docs\LOGBOOK.md`

Hardware evidence is authoritative. Record exact commands, probe serials,
image hashes, RTT output, identities, and connection state in the canonical
`pdr-calibration\docs\LOGBOOK.md`.

Run `probe-rs list` and assign boards by exact probe serial plus RTT/BLE
identity. Never assign E7/ED by probe enumeration order or COM number. COM4 and
COM5 CMSIS-DAP VCOMs are diagnostic ports, not host-UCI board ports. Accept
host-UCI only from VID `C0DE`, PID `CAFE`; require both FFC links before a
campaign.

Known validated mapping:

- E7 controller: BLE `E7:D9:21:B1:56:4B`, ranging MAC `0x0000`
- ED controlee: BLE `ED:30:21:CE:AE:AE`, ranging MAC `0x0001`

If only power and SWD are connected, do not claim C0DE/CAFE or start a
host-UCI collection. SWD/RTT can verify firmware; it does not replace the
USB-over-FFC data path.

## Build

Build from the temporary repository. For net-core on Windows, set
`$env:LIBCLANG_PATH='C:\Temp\LLVMExtract\bin'` before Cargo when bindgen needs
libclang. Pin role and session variables before each app build:

```powershell
$env:PDR_FW_BUILD_ID='...'
$env:PDR_FW_FEATURE_PROFILE='rev-b ranging dual-channel-concurrent pdoa-diag'
$env:RANGING_ROLE='controller' # or controlee
$env:RANGING_SELF_MAC='0x0000'  # controlee: 0x0001
$env:RANGING_PEER_MAC='0x0001'  # controlee: 0x0000
$env:RANGING_SESSION_ID='42'
cargo build --release --no-default-features --features 'rev-b ranging dual-channel-concurrent pdoa-diag'
```

Build net-core with `--features 'rev-b'`. Hash every ELF with SHA-256 before
flashing. Record commit, features, role, path, and hash.

## Required flash order

Core 0/app-core must be running before Core 1/net-core can be accessed. Use
app-only target description for app-core. `probe-rs run` is deliberate: do not
replace it with `download`, which leaves app-core halted.

```powershell
$probe='<exact CMSIS-DAP probe serial>'
$appChip='TG5340_xxAA_APPONLY'
$appDesc='.\.probe-rs\nrf5340-apponly.yaml'

probe-rs run --chip $appChip --chip-description-path $appDesc --probe $probe --speed 1000 --preverify <app.elf>
```

After app RTT shows boot/identity, flash net-core. With probe-rs 0.32.0, the
custom `TG5340_xxAA_NETONLY` target can fail Core-1 AP1 unlock with
`DeviceEn bit not set`. Do not loop on that target. Use the full chip target;
it performs the required Core-1 unlock erase:

```powershell
probe-rs download --chip nRF5340_xxAA --allow-erase-all --probe $probe --speed 1000 --verify <net-core.elf>
probe-rs reset --chip $appChip --chip-description-path $appDesc --probe $probe --speed 1000
```

Then run the app ELF again through the app-only target and keep the RTT proof.
For two boards, complete app then net for E7, then app then net for ED, using
the exact serial assigned to each role. Reboot/stop RTT only after both cores
on both boards are programmed.

`--allow-erase-all` can erase recoverable contents. Before using it, verify
the exact probe and target. If it is used, immediately restore app-core,
download net-core with the full target, reset, and verify RTT.

## Acceptance evidence

Require all of:

- RTT identity matches intended board and role.
- BLE advertising starts.
- QM35 boot reaches `READY`; known-good Rev-B evidence is about 503 ms.
- Calibration preset/readback evidence matches expected image/configuration.
- `probe-rs info --chip nRF5340_xxAA --probe <serial>` detects the full target.
- Host-UCI campaigns additionally show exactly two C0DE/CAFE CDC devices and
  successful `get_device_info`; never substitute COM4/COM5.

On loss of BLE or a locked Core 1, repeat the documented recovery sequence:
app-core `run` first, full-chip net-core `download`, app-only reset/run, then
identity/RTT verification. Preserve the failed output and recovery result in
the logbook. Do not count a capture or claim calibration from an unverified
readback.

For the QM35 ranging campaign, record tape mark and true distance separately:
`true_m = mark_cm / 100 + 0.046`; mark `0 cm` is `4.6 cm`, mark `100 cm` is
`104.6 cm`.
