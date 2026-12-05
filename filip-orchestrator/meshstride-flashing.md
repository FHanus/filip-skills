# Flashing and deploys (read before any flash or deploy)

Locks and gate rules: meshstride-bench.md. Recovery recipes: meshstride-recovery.md.

- Forward only: `git merge-base --is-ancestor <on-device sha> <your sha>` must pass, else deploy the origin head. Why: LOGBOOK 2 Dec "UP-1".
- Calibration, pairing and settings survive a flash (results/CAL-FLASH-PERSIST.md): PDR SWD flash (flash-pdr.sh) keeps them (QSPI CONFIGS 0x300000, outside the probe-rs chip map). Insert flash-insert.sh restores RRAM 0x73000+ byte-exact. Only ERASEALL (CTRL-AP erase-all, `--allow-erase-all` on a locked insert) wipes insert cal: dump 0x73000..0x7D000 first on any such recovery. The old "--allow-erase-all wipes the PDR set" claim is unproven and superseded.
- Insert: GPREGRET survives an SWD flash. After 3 bad boots the bootloader holds in recovery: GPREGRET[0]=0x04, [1]=0x15, reset. Never `probe-rs run` on a DFU-layout board. SWD fails = BLE DFU (`bench-plan ble-dfu <B> <mdu>`).
- PDR mode/set commands go over BLE only. Recipe: SWD GPREGRET1 0x50005520=0x03 + reset, `board_set n,<set>`, `swd-wake.sh <B> --esb`, TL `esb_set <set>,0,tl`.
- PDR reflash always with all three ELFs (net, bootloader, app); net-core lock recipe in meshstride-recovery.md.
- TL flashes by USB DFU (key `secrets/tl-mdu-key.pem`); its SWD probe can read FICR. TL pin lifted to terralink-fw ceb9ea7 (protocol 4, SPI-DFU hash 465da03a), only together with Zero >= cc65a42. terralink-fw a2105b8 (MSI2 images) stays off until TL-MSI2-ZERO-RXFLASH lands (Zero rxflash.py reads MSI1 only). flash-all must get the TL sha explicitly.
- A5B5: SPI-DFU over rxflash.py on the Zero (no probe now); its SWD target works.
- `make dfu-bins` via rb: pass PDR_FW_BUILD_ID / COMMIT_TIME / DIRTY.
- Insert set switch: meshstride-bench.md `insert-set.sh`.
