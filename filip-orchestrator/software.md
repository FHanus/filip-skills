# Software rows

- Order: reproduce, write a test that fails on the parent, fix, fmt + lint, full gate on the exact head (via rb), push the brief's branch. Never push before the gate.
- A failure that also happens on the base (run it there) does not block: name it and its owner.
- Branch moved after a green gate: clean rebase (no shared file touched upstream) + targeted tests on the new head is enough; say so.
- Smallest complete change (ponytail): reuse what the repo has, no new dependency for a few lines, no options nobody asked for.
- Parallel flags: `flutter test --concurrency=4`, `cargo -j4`, `pytest -n 4`; no artificial load.
- UI work: real screenshot (Playwright from /home/filip/devtools/ms-playwright via rb, or adb screencap) in the return; no explanatory text in the UI.
- Review: diff over 40 lines or more than 2 files, or security/shared code = a martin-review row by a second worker before done.
- Recovery before blocked: rerun on a clean worktree, check the toolchain version in the repo's pin, check rb host load and disk, read the first error not the last. ENV_BROKEN twice = blocked with the exact error.
- Prototype grinding with many variants: the 100x suite (`100x-grind`, `100x-judge`, `100x-overnight`) fits better than a queue row.
