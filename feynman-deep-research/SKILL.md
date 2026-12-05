---
name: feynman-deep-research
description: Run a cited deep-research brief with the local Feynman CLI. Use for "deep research", "feynman", "$deep-research", or any question that needs primary sources checked.
---

# Feynman deep research

Runs the real Feynman CLI. Do not port its steps into this session.

1. Write a topic prompt that starts with: "Do not wait for plan review. Primary sources only (official docs, source code, man pages, vendor datasheets); mark anything else UNVERIFIED." Add the question and the expected output (a summary table, a word limit).
2. Run it in the background with Bash, from the one approved output folder:

   mkdir -p /home/filip/workspaces/scratch/research && cd /home/filip/workspaces/scratch/research && FEYNMAN_HOME=/home/filip/devtools/feynman/home FEYNMAN_TELEMETRY=off timeout 3000 /home/filip/devtools/bin/feynman deepresearch "<prompt>" 2>&1 | sed 's/\x1b\[[0-9;]*[a-zA-Z]//g' | tail -60

   Use run_in_background with a timeout of 3100000 ms, then end the turn and wait for the completion notice.
3. When it finishes, read the final brief in outputs/<slug>.md, and report the result first, the main points, the UNVERIFIED items and the verification status.
4. Give each file path in its own fenced code block, never inline.

Feynman writes only into this folder (approved by Filip):

```
/home/filip/workspaces/scratch/research
```

Model: anthropic/claude-sonnet-5-5 (set with `feynman model set`). If `feynman status` shows no model, ask Filip to run `feynman model login anthropic` himself.
