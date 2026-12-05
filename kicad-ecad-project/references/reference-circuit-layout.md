# Datasheet-faithful reference-circuit layout

Use this procedure when a KiCad child sheet should read like the controlling
manufacturer schematic. The goal is recognizable signal flow and topology,
not pixel tracing.

## PDR drawing precedent

Owner-selected style source: [PDR branch-rev_C](https://forgejo.malnus.io/Malnus/pdr-prototype-board/src/branch/branch-rev_C/KiCad/PDR-board).
Reviewed commit `d2c9542804e69d0faa33981343797382959629eb` on 2026-09-10.
All eleven native schematic files matched live `branch-rev_C` by SHA-256 after
CRLF-to-LF normalization through the authenticated shared browser. The folder's
last-change commit is `4fce8ca9604d870b5494d98d07d42f7ca1cfc2f9`; do not confuse
that with repository branch HEAD. The clean local snapshot is at
`D:\workspaces\workspace-qorvo\pdr-prototype-board\KiCad\PDR-board`.
Re-export the pinned root when checking a pattern; do not rely on an old crop.

Its root instantiates nine children, giving ten exported pages. The extra
`TPS6521570.kicad_sch` is not instantiated. Page numbers below describe that
snapshot, not an assumed future export order.

| Evidence | Reusable drawing convention |
| --- | --- |
| BLE, p3, U2A-D | Functional power/RF, GPIO and ground units; support parts grouped at the relevant pins. One physical IC, not four BOM items. |
| BLE, p3, C19/C29-C35, L5/L6, Y3 | Shunt capacitors vertical to ground; series RF parts horizontal; crystal orientation follows the pin pair. Horizontal text sits on a free side. |
| nPM1300, p6, U6/L7/L8; ACT88329, p7, U7/L9-L11 | Inputs on the left, output branches on the right; repeated rail circuits use the same geometry. Functional wiring can require a vertical inductor. |
| DOF_IMU, p4, U3/U4; Flash_memory, p8, U8 | Compact local circuits with adjacent decoupling; duplicate channels drawn alike. Unused page space is acceptable. |
| Root, p1, J1/J2; RBGs, p10, R23-R28 | Connector pins face the circuit; Reference and Value clear the outline. Series parts follow signal paths, with fields above/below where free. |
| BLE, p3; nPM1300, p6; ACT88329, p7 | Design notes occupy reserved empty areas, separate from wires and worksheet cells. Include source configuration and relevant design constraints. |

Copy these relationships, not every PDR detail. Its root also contains
connectors/passives/test points, unlike Kurnik's stricter containment rule.
Its source contains diagonal crossings, a BLE P4 Value/C37 plate collision,
and stale note designators: UWB R37, BLE R35/R36 and Magnetometer R38/R39.
The UWB C15 note also refers to a different crystal branch than the drawn
connection. Worksheet containment is not approval completeness; the RBGs
page has blank title/revision/approval cells. These are not approved
exceptions. Do not inherit DNP-as-text, ERC exclusions, electrical
values, package sizes or the nRF5340 pinout into an nRF54L10 design.

PDR capacitor fields are generally stacked beside the body and sometimes
on the left. Kurnik's explicit capacitor endpoint/outer-transition alignment
in [visual-field QA](visual-field-qa.md) remains stricter. Record a named
obstruction exception rather than quietly replacing that rule. The inspected
PDR capacitors all have vertical pins; the horizontal-capacitor alignment
rule comes from the owner, not from a pictured PDR example.

## Authority and manifest

For each block, record one manifest entry before editing:

- exact manufacturer document URL, revision, retrieval date, local SHA-256,
  PDF page and figure/table number;
- source role or designator mapped to each project reference;
- source pin and net mapped to each project pin and net;
- source value, calculated project value and reason for every difference;
- source parts intentionally omitted, project-specific parts intentionally
  added, and unresolved qualification gates;
- status: `MATCHED`, `TOPOLOGY-MATCHED`, `CUSTOM`, `PROVISIONAL` or `BLOCKED`.

The datasheet controls the reference topology and visual reading order. Product
requirements, calculations, exact part ratings, safety boundaries and the
native netlist control the actual design. Never copy a source value or omit a
protection element solely to make the drawing look identical.

Treat an example figure and its selection table as separate evidence. A figure
may illustrate another output voltage while a table gives the supported value
set for the target rail. Use the figure for shape and the target table row or
documented calculation for values. Mark optional OPEN positions with KiCad's
native DNP flag and state whether any displayed candidate is only a tuning
placeholder.

## Layout method

1. Verify the exact IC pin map against the native symbol. Re-draw only the
   symbol geometry when needed to place pins on the same functional sides as
   the source. Preserve electrical pin names, numbers and types. Use functional
   units where the source does, without duplicating physical pins or BOM rows.
   A package-shaped symbol is not mandatory; a transistor/logic gate still
   needs its proper symbol family, not a convenience rectangle.
2. Map every source component to a functional role. Add missing positions
   deterministically in the generator with exact metadata or an explicit
   provisional status. Keep optional source positions visible and mark them
   with KiCad's native DNP flag.
3. Place the IC first. Follow the source's left-to-right signal flow and keep
   each branch in the same relative direction: input and enable, switch and
   bootstrap, inductor and output, feedback divider, compensation and ground.
4. Use direct orthogonal wires inside the reference circuit. Use local labels
   only for external interfaces or where a long connection would otherwise
   make the sheet less legible. A collection of disconnected labelled stubs is
   not a datasheet-faithful circuit.
5. Preserve project-only protection and connectors as a clearly separated
   upstream or downstream section. Do not merge safety functions into the
   vendor reference merely to imitate the figure.
6. Emit one native junction dot at every same-net branch of degree three or
   greater. Never place a dot at a crossing of distinct nets.
7. Keep each subcircuit compact, align repeated branches and leave visible
   space between unrelated functions. Do not stretch connections to fill the
   page. Orient series elements along their path, shunt/pull elements toward
   their rail, ground downward and positive supply upward where practical.
   Preserve polarity and pin roles; a reference figure can justify another
   orientation when it improves reading order.
8. Reserve a free corner for native standalone text with the exact datasheet
   URL, revision, PDF page/printed page if different, figure/configuration,
   target values and only the critical schematic-relevant rules. Wrap long
   links and keep text out of symbol/wire/title envelopes. Check every cited
   designator against the current sheet. Keep detailed calculations and full
   qualification evidence in canonical records. If TI supplies only a gate
   pinout or JST only connector mechanics, say so; do not invent an application
   reference circuit or claim schematic matching proves PCB layout quality.

## Machine-checkable acceptance

The generator and validator should encode roles and relationships, not image
coordinates alone. For each replicated block, fail closed on:

- missing or duplicate manifest references;
- wrong IC pin/net mapping or changed interface names;
- wrong pin-function direction on diodes, MOSFETs, polarized capacitors or
  other directional parts; check native pin numbers/names against the netlist,
  because a visually plausible symbol can still be electrically reversed;
- missing source roles, required components or native DNP flags;
- a branch connected to the wrong side of a series element;
- missing direct connectivity for the recognizable source signal path;
- non-junction crossings, collinear overlap, orphan/missing junctions,
  diagonal or zero-length wires;
- wires intersecting bodies, pins other than their endpoint, visible fields,
  labels or reserved corridors;
- unreviewed value, package or exact-part deviations;
- increased Manhattan length or segment count without a recorded reason.

The placement validator may use broad relative-order invariants, such as
`VIN < IC < inductor < VOUT`, `bootstrap above SW`, `feedback divider right of
FB`, and `compensation below COMP`. Avoid pixel-locking the whole drawing.

## Native and visual QA

Parse/compile an edited generator when present. Run the preflight and native
exports specified in [native QA](native-qa.md) from the same current source.
Compare native BOM presence against the manifest and connectivity against the
pin/net role map. Preserve project-local library tables and worksheet context;
otherwise staging can silently use a different worksheet or lose libraries.
Generate and validate the complete hierarchy in staging before promotion. If
root or child UUID/path identities change, promote the root, project registry
and every instantiated child as one atomic set; mixing staged and older sheets
can leave a visually plausible project with invalid instance paths. Compare the
staged set with the recorded clean baseline, keep generated bytecode out of the
handoff and strip whitespace-only line tails so `git diff --check` stays useful.
When UUID identities do not change, prefer a format-preserving promotion of the
affected child and the minimum required instance-path repairs. Do not replace
untouched sheets with parser-reserialized copies merely because the staging
generator emitted them; validate the minimally promoted hierarchy again.
Then follow the complete [native QA](native-qa.md) loop and apply the geometry
rules in [visual-field QA](visual-field-qa.md). A source-shape comparison does
not replace component, junction, field or worksheet inspection.

Field transforms are part of the generator contract. A helper that changes
justification must preserve an inline `(effects ... (justify ...))` form rather
than replacing the entire effects line. Export the child directly once before
the full hierarchy; a direct-load failure catches malformed placed fields that
a permissive text parser can miss.

Record the source figure, role map, calculations, rejected approaches,
changed paths, command results, hashes, visual evidence and remaining physical
qualification gates in the canonical project logbook.
