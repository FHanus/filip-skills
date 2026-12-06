---
name: product-idea-validate
description: >
  Discover or validate product ideas against cited Reddit complaints. Use when
  the user invokes $product-idea-validate, asks to find Reddit problems a local
  product folder could solve, wants simpler MeshStride-inspired ideas, or wants
  a kill/hold/proceed verdict on an idea. Do not use for MeshStride engineering,
  flashing, calibration, or writing market reports into repositories.
---

# Product idea validate

Turn a product folder or a named idea into Reddit-cited problems and a verdict.
Reddit is one evidence layer. Upvotes are not demand. Chat output only unless
the user asks to write a MeshStride task.

No MCP. No PRAW. No Reddit passwords. No `reddit-insights.com`.

## Mode

Pick from the request. Do not ask if it is obvious.

| Mode | When | Outcome |
| --- | --- | --- |
| `discover` | "use this MeshStride folder and find issues on Reddit", "simpler/silly ideas" | Ranked ideas, each tied to cited posts |
| `validate` | User names one idea | One claim, evidence, `kill` / `hold` / `proceed` |
| `both` | Discover, then stress-test the top 2 or 3 | Discover list plus short verdicts |

Default for a MeshStride folder with no named idea: `discover`.

## Load product context first

If the workspace has `MeshStride/` or the user points at a product folder, read
that before any search.

For MeshStride, read in this order and stop when the problem, users, mechanism,
competitors, and honest limits are clear:

1. `MeshStride/README.md`
2. `MeshStride/llms.txt`
3. `MeshStride/docs/BUSINESS-CONTEXT.md`
4. `MeshStride/docs/REQUIREMENTS.md` only if a customer requirement is in doubt

Extract **capability atoms** from those files. Do not invent atoms. Do not treat
MeshStride facts as Reddit evidence.

An atom is one of: the problem, the user, the mechanism, a hard constraint, or
a thing you can drop. Example atoms MeshStride usually yields, only if the docs
still say so: GNSS dies indoors; heading drift after ZUPT; magnetometers fail
near steel; boot-to-boot UWB range plus angle; no surveyed anchors; near-zero
user burden; ATEX; live position in existing C2.

If no product folder is present, take the idea from the user and skip this
section.

For MeshStride-inspired discovery, also read [references/meshstride-seeds.md](references/meshstride-seeds.md).

## Discover

1. Write 4 to 8 capability atoms in one short list.
2. Build a **simpler slice** by dropping MeshStride-only constraints, in this
   order, and keep the leftover problem:
   - firefighter / ATEX / C2 integration
   - dual-boot angle of arrival
   - any radio at all (phone IMU, BLE, or "I lost X" only)
   - professional user (parents, hikers, warehouse, cave, festival, VR)
3. Search Reddit in **problem language**, not product jargon. "lost the crew
   inside", "no GPS in the garage", "RTLS anchors too expensive", not
   "dual-foot geometric lock".
4. Fetch posts, then open the 3 to 8 strongest threads and read top comments.
5. A **pattern** is the same complaint in 3 or more independent posts. One rant
   is not a pattern.
6. For each pattern, propose the **smallest** product that would address it
   using a subset of the atoms. Silly is allowed when real posts exist.
7. Kill on the spot if the idea **is** MeshStride, needs surveyed UWB anchors,
   is covert tracking of a person who did not consent, or already has cheap
   COTS that the posts already accept.

Do not rediscover MeshStride (indoor firefighter track, dual-boot UWB, GINA).
Say "already the product" and move on.

## Validate

Lock one claim before searching:

- one sentence
- named user and trigger
- mechanism
- named alternatives
- what would kill it

Then search for demand, hate, "switched from", and "A vs B". Open threads.
Verdict from patterns only.

## Reddit fetch

Use tools already in the session.

1. Web search: `site:reddit.com <problem words>` plus one named subreddit when
   you know it.
2. Open the thread. Prefer `old.reddit.com/...` or `https://www.reddit.com/comments/<id>.json`.
   If fetch is blocked, keep the search snippet and say `thread unread`.
3. Record: title, subreddit, score, comment count, date if visible, URL, one
   short quote.

Prefer last 2 years. Older sticky threads are fine when the complaint repeats.
Firefighter and cave threads are sparse. Empty is a finding, not a prompt to
invent demand.

Query shapes that work:

- `<tool> so frustrating`
- `why I switched from <A> to <B>`
- `<A> vs <B> which should I use`
- `I wish <category> had`
- `<problem> tried everything what actually works`

Sort by engagement in your head: comments beat raw upvotes for research. Ignore
score under 5 unless the subreddit is tiny and the comments are specific.

## Output

Chat only. No new file in the workspace or a repo.

```text
ATOMS: <bullet list from the product folder>
MODE: discover | validate | both

## <problem in the poster's words>
Posts: <n independent>  Subs: r/a, r/b
Quote: "<short>" <url>
Idea: <smallest product>
Uses / drops: <atoms kept> / <atoms dropped>
Verdict: kill | hold | proceed
Flip: <one fact that would change the verdict>
Note: fact | inference | missing
```

Repeat for each idea. End with a ranked shortlist (best first) and the weakest
idea you almost proposed but killed, with why.

If MeshStride is the context, say which ideas are adjacent experiments and
which would compete with or dilute the firefighter product.

## Write durable facts

Do not create `*-RESEARCH.md`, session dumps, or reports in `workspace-qorvo`
or any MeshStride repo. Product facts stay in MeshStride. If the user asks to
keep a finding, add or update a MeshStride task and cite the Reddit URLs there.

## Bindings

- MeshStride folder in a qorvo workspace: follow `workspace-knowledge-router`
  for those reads. This skill owns the Reddit loop.
- User asks for papers, tenders, datasheets, or a cited brief: say so, then
  use `deep-research` or MeshStride docs. Do not pretend Reddit covered them.
- Never run `meshstride-logbook` or flash/recover skills from this workflow.
