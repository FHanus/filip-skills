---
name: tech-court
description: The standing way to settle a technical question the orchestrator cannot answer alone. A court of juror agents reads the numbers, then sees the visual comparisons, debates, requests literature from feynman researchers, then votes. Use whenever a technical decision is stuck, results are ambiguous, or Filip asks for a court. Filip is an executive and is never asked the technical question.
---

# Tech court

Trigger: a technical question you (the orchestrator) cannot answer with confidence alone, a result you cannot explain, two plausible next actions, or a failed retry. Do not ask Filip; run the court and act on the verdict. Log verdict and how to undo it in the project log (DESIGN.md style).

## Evidence pack (you build it first, text and images stay small)
1. numbers.md: curated table of every relevant result, setup facts, what was tried, what failed, with line pointers to the log.
2. visual pack: side-by-side crops (ground truth vs ours vs reference) for the questions at hand. Raw data stays on the lab station (HULD); view renders transiently on RP5 under /tmp/court and delete them after the court ends.
3. Court dir: <project>/court/<YYYYMMDD>/ (numbers.md, opinions, literature, verdict.md). Text only.

## Procedure (4 to 5 jurors, one lens each, agent reviewer-sonnet; max 4 agents alive at once)
Lenses default: metrics statistician, training/representation expert, geometry/camera expert, skeptic/product owner. Swap lenses to fit the topic.
1. Phase A numbers: jurors get numbers.md only, no images. Each returns OPINION_A (ranked causes with cited numbers, what is not measured, cheapest decisive experiment, 2 literature questions).
2. Phase B visuals: SendMessage the same jurors the image paths. Each returns OPINION_B (what the images confirm or contradict).
3. Phase C debate: give every juror all A and B opinions via SendMessage. Each returns a revised position, the points they concede or dispute, and a ranked list of rabbitholes with a MEASURABLE goal each (metric, threshold, method, max one GPU run per attempt).
4. Phase D literature: merge the jurors' literature questions into at most 4 topics. Spawn one `researcher` (feynman deep-research) per topic, in parallel, each with: topic, search order (papers, github repos, docs), what NOT to search, return = ranked findings with URLs, licences, one-paragraph "how this applies to us". Researchers run only because the court requested them.
5. Phase E vote: each juror gets the literature and votes a ranked ballot over the rabbitholes (Borda count: n-1 points for first). You tally, break ties by cheaper-first, and write verdict.md: ordered list, goal and success threshold per item, kill criteria (two failed attempts ends an item), and the first action.
6. Execute the verdict item by item. Done = the item's measured threshold is met on a held-out check; otherwise record the measured reason and move on. If you get stuck mid-item, call the court again with the new evidence.

## Rules
- Jurors are read-only (Bash for reading numbers only). They never touch the station or deploy.
- Cite numbers with a source line; opinions without numbers are discarded.
- The court never asks Filip a technical question. Only hard gates go to Filip: consent, secrets, policy, spend beyond the stated budget.
- Court cost is real (usage limit): keep opinions under 25 lines, reuse jurors by SendMessage, one court per question.
