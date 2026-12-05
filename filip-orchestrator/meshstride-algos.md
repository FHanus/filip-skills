# MeshStride algorithms + data analysis rows

Owner: the ALGOS orchestrator thread (ec17dc72). Queue: `SUP_STATE=/home/filip/workspaces/scratch/algos-1205/state /home/filip/workspaces/meshstride-workspace/audit/supervisor/queue.sh`. Firmware, bench, app, Zero and phone rows belong to the FW orchestrator (efb0e644) and meshstride-fw.md; never work a row open in the FW queue.

## Scope
- filip-slop-algos, meshstride-pdr-lib-rs/pdr-live algo code (PositionAlgo registry, demo-all / demo-uwb / demo-inserts, branch night/stairs-v3), walk_postproc on new walks, the replay gate, matrix rounds, drift and UWB-helps proofs.
- Overlap point: zalgo/pdr-live on the Zero. ALGOS pushes pdr-live; FW deploys and gates it on the bench. Message the FW thread on every row that touches pdr-live or the Zero, and with a queue diff every ~30 min while work runs.

## Every analysis row
1. No hardware: no bench, locks, flashing, phone or Zero writes. A result that needs a new recording = a request to the FW thread with the exact recording wanted.
2. Data: reference recordings by path or hardlink (`cp -al`), never copy; stream files over 500 MB; big output straight to zstd.
3. Compute on srv (worker runs there, or via /home/filip/devtools/bin/rb); GPU only on compute. Nothing heavy on filip-hp or the laptop.
4. Metrics keep units and conditions: end-point error 3D and horizontal in m, worst walk named, sample rates as recorded (IMU1 800 Hz, IMU2 400 Hz). Report the worst foot/walk, not only the median.
5. Tuning is checked on held-out walks (named, not used for the pick); freeze the pick before the held-out run. "No regression shown" is not "proven": say which.
6. Every number in RESULT.md has the command that produced it and the commit of the algo code it ran on.
7. Champion changes reach the live app only through FW's deploy + gate; never claim "live on the phone" yourself.
