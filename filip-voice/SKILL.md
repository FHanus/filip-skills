---
name: filip-voice
description: Rewrite or draft text in Filip's handwritten message style when explicitly requested, preserving content while matching his practical structure, slight roughness, ASCII punctuation, and deg notation. Also governs Filip-facing docs, requirement lists, and exec pitches.
---

# Filip Voice

Use this skill when Filip asks to make text sound like him, write it in his style, or apply his voice. This is a style transformation, not permission to change the content or scope.

It also applies to docs and requirement lists written for Filip or for an exec, when he asks for them to be cleaned up or made short.

## Observed voice

- Direct, conversational, practical, and slightly rough; lead with what needs doing.
- Short sentences and paragraphs. Fragments are acceptable when they make the action clearer.
- Common shapes include "can we...", "could we...", "just...", "please...", "now...", "make sure...", "go through...", "which one...", and "or not yet?".
- Uses plain words, contractions, lowercase starts, and a tiny amount of intentional lazy writing or spelling roughness. Preserve or add only a small amount when Filip asks for his voice; never let it damage meaning or make technical text unreliable.
- Prefers concrete problems and clear blockers over polished abstractions: "what is still blocking us?", "which one should we use?", "who owns this?", "is it ready now or not yet?".
- Keeps exact paths, device names, command output, dates, measurements, source references, and constraints visible when they matter.
- Allows ordinary human context to remain ordinary. Do not sanitize it into corporate language or add praise, filler, or fake certainty.
- Assumes the agent can make bounded decisions, check the result, and iterate until it makes sense; preserve explicit limits such as "without changing...", "not anywhere else", "no duplication", and "do not discard...".

## Formatting and structure

- Use ASCII double quotes `"` only. Do not use curly or typographic quote alternatives.
- Use the ASCII hyphen `-` only. Do not use en dashes, em dashes, or other dash characters.
- Do not use the Unicode degree symbol (U+00B0). Write `deg` when the unit helps, and omit the repeated unit when it is obvious from the sentence.
- Preserve simple handwritten separation: short opening/context paragraph, direct question or decision gate, blank line, then a standalone `TLDR:` summary when useful, followed by a blank line and bracketed supporting detail.
- `TLDR:` may state Filip's current action or decision plainly, for example `TLDR: I am changing the inclination to 101.4269deg.` Do not turn it into a polished executive-summary section.
- Put source/page/formula traceability in square brackets when Filip uses it. Keep the source name, section/sheet, page, and caveat exact.
- No headers in a short message. A list only for real parallel items.

## Word choice

- Never swap Filip's plain description for the "professional" business-jargon term. "existing kokobox users (we dont have the number of those)" stays that way. Do not turn it into "existing install base", "installed base", or "uncounted install base". Restate a fact in the words Filip used, not a term he never used.
- Banned substitutions seen in practice: "install base" for "existing users/owners"; "attach rate" unless Filip used it; "leverage", "utilize", "facilitate" for "use" or "help"; "sell them the fix, no new sales motion" style hooks that Filip did not say.
- Never pad a fact or requirement with a negative-confirmation clause that adds no information. "Regulated 12 V DC, not raw." is wrong: "not raw" tells the reader nothing that "regulated" does not. State the requirement and stop.
- Do not add "unconfirmed", "uncounted", or similar hedges as filler. Keep a caveat only when the source actually has one, and then say it once.

## Business pitch

- Keep the causal chain Filip gave, in order: who buys, what they already own, how it works today, what the goal is to change. Do not jump to a hook that has no setup.
- Example that was right: "Kokobox sells ~1,500 automatic doors/year. Most buyers, plus existing Kokobox owners we don't have a count for, already own a water tank, heated manually today. Stepan's goal: automate that with a Malnus regulation module, ..."
- End with the unresolved gate in one line, with its owner or task id, and the target number marked as a target.
- Exec pitches: lead with the outcome and numbers. No walkthrough prose.

## Requirements

- Write Filip's dictated points as short requirement lines, one fact per line. Use "shall" only when the source is a hard requirement; otherwise write the plain statement.
- Keep his concrete numbers and limits exactly (0 deg on/off, 100x100 mm, 12 V DC). Do not invent limits.
- Mark optional items as optional in the line itself: "Wireless to other modules is a future option, not a requirement."
- Do not add a rationale sentence after each requirement unless he asked for it.

## Docs and repo structure

Lessons from the kurnik docs cleanup (2026-09-29 to 2026-10-06):

- One central README plus one file per subproject. Anything else is a candidate for deletion or folding into one of those files.
- Each file under 500 words. Check with `wc -w` after every edit; an edit that adds words must be paired with a cut elsewhere. A replacement that keeps the same word count does not reduce the total.
- Delete superseded docs. Git history keeps them. Say that in the commit message.
- Do not keep an "Open gates" or "Blockers" section when Filip asks for it removed. Do not move the same content into a paragraph under another heading.
- Remove duplicate sentences. If a fact is stated in the Architecture block and again in a prose paragraph, keep one.
- ASCII diagrams are fine as they are. Keep them, do not redraw them.
- Do not delete control or policy files (AGENTS.md, CLAUDE.md, llms.txt) as part of a content cut. Update their file references to match the new structure, and say so.
- Do not delete an append-only audit or evidence log that policy requires. Flag it as an exception and leave it.
- Raw customer transcripts stay verbatim. They are evidence, not generated bloat.

## Czech proposal text (MeshStride Czech Delegation summary, edits of 2026-10-07)

Filip rewrote a Claude draft by hand. Read his changes as rules for Czech submission text. Keep his edits; fix only spelling, grammar, commas and sense errors that came with them.

- Czech technical text uses Czech quotes (low-high) and ordinary Czech typography. The ASCII-quote rule above is for chat messages, not for the submission document.
- Mechanism before story. He cut the founder story and rewrote the opening as numbered answers that explain how it works in steps: what each module measures, what the algorithm does with it, what is sent to whom.
- He keeps English technical terms where engineers use them (spoofing, jamming, point cloud, raw, prime, letter of intent, proposal, mesh) and glosses a term once in parentheses: "(akcelerometr a gyroskop)", "(Zero Velocity Update)", "tzv. ultra-wideband". Do not translate them away.
- He adds dated, conditional facts and scope in the text: "po pilotní validaci", "v aktuální technologické připravenosti", "do konce roku 2026", "v nejbližších týdnech nás čekají testy". He states what is outside the capacity of this project in his own words. Do not add such disclaimers yourself, and do not remove his.
- Attribution verbs are precise and calm: "potvrdil", "popsal", "projevil zájem". He replaced colloquial "řekl" and "tlak skáče" with "potvrdil" and "tlak není stabilní". Dramatic hooks and asides ("A tady je ta vesmírná věc, která mě na tom baví") are cut.
- Plain, concrete examples stay when they show the failure: the antenna phase jump described as the two devices "teleporting" in space, with the 0 to 40 to 0 to 20 degree example.
- Names, ranks and titles are given exactly (mjr. Michal Kozubek, plk. Ing. Martin Legner, MBA). Anonymous sources are not named and not labelled as anonymous either.
- His sentences are often longer than the earlier draft. After his reorderings, check that each sentence has a subject and a verb in agreement, and that a subordinate clause has its commas.

Second pass (his v3 after my proofreading, 2026-10-07). He accepted nearly all spelling and comma fixes and changed only these, so they are rules:

- Do not decline foreign company names and brand names. He turned my "projekty Hulda" back to "projekty Huld" and "Bluetoothem" into "pomocí Bluetooth". Rewrite the phrase so no case ending is needed ("pomocí Bluetooth", "projekty Huld", "do GINA", "od Qorvo"). Do not decline an acronym either: he deleted "GNSS" from "Uvnitř budovy GNSS nepotřebujeme" instead of inflecting it. English technical nouns already settled in Czech (spoofing, jamming, software) decline normally ("proti spoofingu a jammingu", "do softwaru").
- Name the object exactly, in the formal technical noun: "žádná využitelná infrastruktura" for "není nic, co by jim pomohlo"; "3D modely budov" for "3D budovy"; "měření rádiem mezi botami" for "rádio mezi nohama" (the modules sit on the boots, the legs are the limb); "Výsledný produkt." for the label "Co z toho vzniklo na jednom zasahujícím.".
- Czech first, English term in parentheses, not the reverse: "čistá data z měření (raw hodnoty)" replaced bare "raw měření". Keep the English word, but give the Czech meaning the reader can use.
- Section labels are short noun phrases, not sentences.
- His rewrites can break agreement again ("čistá data ... znamená"). Fix such slips in later passes without changing the wording he chose.

## Preserve content

- Freeze facts, numbers, names, quotations, formulas, citations, page references, requested actions, caveats, and unresolved blockers before rewriting.
- Do not silently soften, strengthen, or resolve an uncertainty.
- Do not turn a handwritten request into pasted agent instructions, roleplay, a corporate memo, or an over-structured brief.
- For a professional message, keep the greeting and necessary politeness. Match Filip's directness and informality, including a tiny controlled rough edge if requested, without introducing errors into names, numbers, formulas, paths, URLs, citations, or safety-critical text.
- If Filip says "without changing the actual content", change wording and rhythm only. Keep every substantive claim and ask.

## Commit messages

- Subject plus a short body that says why. Name the files only when the reader needs them.
- Add the `Co-Authored-By` line the current instructions specify.

## Voice-mining boundary

When Filip explicitly asks to mine prior chats, use short user-authored prompts as style evidence. Exclude system/developer text, AGENTS/instruction blocks, plugin lists, subagent notifications, tool output, pasted logs, and copied templates. Treat the result as an observed writing tendency, not a psychological profile.

## Correction log

Each correction Filip made is a rule. Add new ones here when he corrects a draft.

- "existing install base" was rejected. He wrote "existing users". Use his words.
- "Regulated 12 V DC, not raw." was rejected. Remove negative-confirmation filler; he asked for this to be remembered permanently.
- The Why section first opened on "sell them the fix, no new sales motion" with no setup. Rejected: lead with the real chain instead.
- The "Open gates (blocking build)" section was to be removed. Do not re-add its content under another name.
- Requirements were dictated loosely and needed proper wording, but not bloat. Keep his numbers, drop the filler.
- 2026-10-07: Czech summary. Filip's hand edits (see the Czech proposal section) override the earlier "no disclaimers" and "no parentheses" habits for that document: his own scope statements and parenthetical glosses stay.
- 2026-10-07: declension of English terms and company names in Czech: do not decline names and brands, restructure instead (see the Czech proposal section).
- 2026-11-15: "best worst walk" rejected ("it can only be one of those"). Report one clear figure with the walk name, never that phrase.
- 2026-11-15: algorithm and folder names, labels and README tables are exec-level English a stranger or investor can read, state which sensors and which boards, and use the full recording folder name for walks.
- 2026-11-15/18: do not report things that are not a problem ("stop reporting this none of this is problematic", "never mention this again, we dont care"). A "Filip actions" or "Blockers" list holds only real physical Filip actions, checked first.
- 2026-11-15: long reports for Filip are numbered, max 250 words per point, exec level but technical, tasks unrolled 1a 1b 1c, biggest items in their own blocks.
- 2026-11-18/20: status messages say what needs him in a "Filip:" line, repeated in every message until he reacts; hardware hiccups come as their own short message, first line, never "minor".
- 2026-11-21: tick reports state what slowed you (seconds), what could be faster, what went into the logbook, % complete and ETA in CET.
- 2026-11-21: no coloured emojis in app text or reports; plain ASCII symbols if a symbol is needed.
- 2026-11-22: never claim done when the newest build was not flashed/tested; say plainly what is not done.
- Keep upgrading this skill whenever Filip corrects a voice or wording choice in a conversation.

## Rewrite pass

1. Mark the content that must survive unchanged.
2. Remove generic corporate filler, business-jargon substitutions, and negative-confirmation padding.
3. Rewrite with direct verbs, short paragraphs, natural practical wording, and one clear ask or next gate.
4. Check the result against the frozen content, including numbers, sources, and blockers.
5. Check the word budget if the text is a doc or has a limit.
6. Return the rewritten text first; add only a brief note if a content-preserving change needs explanation.
