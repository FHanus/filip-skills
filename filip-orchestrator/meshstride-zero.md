# Zero (read before a Zero deploy, Zero test or Zero ssh)

- Deploy with zero/deploy-remote.sh (>= 8b83f7b): resets A5B5 (rxflash info) + TL and checks both receivers are accepted, else rolls back. A manual stop/start needs `rxflash.py info --target rx` in between. Deploy the full origin set incl. pi-logger/ (meshstride-recovery.md "writer tick").
- Bench Zero = 8ed358b (pin lifted 3 Dec), rollback copy bak-cc65a42 on the Zero. A Zero >= cc65a42 needs the repo's tl/tl/*.py copied into the venv site-packages and a TL speaking protocol >= 3 (LOGBOOK 3 Dec).
- Inserts silent, Zero logs "set None": reset the A5B5 with `zssh.sh 'cd ~/meshstride-zero && sudo -n systemctl stop meshstride-zero; venv/bin/python rxflash.py info --target rx --no-stop-service; sudo -n systemctl start meshstride-zero'`, then `swd-wake.sh <B> --esb` on any insert stuck in BLE.
- Quiet Wi-Fi: the Zero is unreachable while recording, by design. Never bulk-pull over Zero Wi-Fi while boards stream. Its watchdog turns Wi-Fi back on within ~60 s.
- Full suite (the one command, all four test dirs, one process each): `rb sh tools/test-all.sh` from the Zero repo root; `sh tools/test-all.sh --list` counts only. Never hand-pick `unittest` modules.
