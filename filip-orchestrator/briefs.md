# Briefs and batch proving (orchestrator)

## Brief file
- <campaign>/BRIEFS-<time>.md: one shared block, then one 3-8 line section per row.
- Spawn line: `You are <ID>. Brief: <campaign>/BRIEFS-<time>.md#<ID>.`
- Shared block: "Read /home/filip/.claude/skills/filip-orchestrator/SKILL.md first, then only <domain>.md." Do not paste the skill into the brief.
- Every delegate_task text ends with: "Follow /home/filip/devtools/autoclean/disk-rule.md: delete your scratch run dir + worktree at the end, zstd big output, df before >1 GB writes (stop under 30 GB free), last return line disk: X -> Y."
- Every brief says: "run all builds, tests, renders and python via /home/filip/devtools/bin/rb; never heavy CPU on filip-hp".

## Row template
```
## <ID> (<software|design-3d|research>)
Goal: <one testable sentence>. Where: <repo + branch | out dir>; worktree <campaign>/<ID>/.
Facts: <path:line, prior result, SHA, source>.
Do: <steps>.
Proof: <command or file> -> <expected output>.
Return: done "<evidence>" | blocked "<reason after the domain recovery steps>"; last line disk: X -> Y.
```

## Batch proving (many rows waiting on one expensive check)
1. Collect the waiting rows; close any already proven (`queue.sh landed <id>` for code, existing file for design).
2. Group by setup (same machine, same printer, same dataset). One group = one run.
3. Freeze ONE input set per group (heads, model versions, source snapshot) and write it at the top of the batch file.
4. Map each row to a step of the run: `<row> -> <step> <metric> <pass value>`, written before the run.
5. Run once, validate the run first; an invalid run marks no rows.
6. Mark each row done with evidence, or back to todo with the measured number. One failed row never blocks the rest.
