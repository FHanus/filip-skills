# KiCad reusable subschematic architecture

Use this reference when a flat schematic is being split into reusable functional blocks.

## Pre-KiCad document curation

Before opening or changing native KiCad artifacts, locate the product's canonical architecture document (normally its product dossier or `docs/ARCHITECTURE.md`). Reuse an existing ASCII architecture diagram when present; otherwise add one there, not in a duplicate handoff file. The diagram must show each functional block, its major references and its named interfaces, with safety and power boundaries explicit. In that same diagram block, draw interface/wiring edges or branches between the block nodes; a detached prose/table-only interface map is not sufficient. Reconcile it against the current native BOM, hierarchy generator/source and requirements. Validate ASCII-only content, closed box/tree structure and exact interface tokens. For a chat-facing code block, enforce a strict maximum of 72 columns, simulate the exact code-block payload at the limit and target UI width, and reject any wrap or broken border/arrow before rendering that same payload in a monospaced raster. Inspect the raster for alignment, clipping, ambiguous arrows and accidental crossings. A stale or visually unclear architecture record is a pre-KiCad documentation failure, not something to defer until PDF review.

Follow the scope/logbook contract in [the skill entrypoint](../SKILL.md).
Use the PDR observations in [reference-circuit layout](reference-circuit-layout.md)
as a drawing precedent, not permission to copy its mixed root into Kurnik.

## Evidence order

1. Export the current native BOM from the root schematic. Treat the schematic/netlist as the electrical authority and the BOM as the inventory map.
2. Read product requirements, business boundary, safety notes and open tasks. A block must support a real product function, not merely group nearby symbols.
3. Inspect one reviewed project precedent. Record whether its child sheets are true hierarchical sheets, orphan files, or visual-only pages.
4. Build a reference-to-block table. Every placed component gets exactly one owner block; optional parts are marked optional rather than silently duplicated.
5. Define sheet interfaces before moving symbols: power, ground, signal, safety and RF names; direction; voltage/current boundary; and whether the interface is reusable.

## Block sizing rule

Prefer the smallest number of blocks that each have a coherent main component and a testable boundary. A useful block normally contains one controller, sensor, power stage or interface plus its local support passives and protection. Do not create a one-resistor sheet, and do not merge unrelated safety or RF behavior merely to reduce page count.

Keep independent product boundaries independent. Reuse a block only when its electrical interface, sourcing, service and compliance assumptions remain valid in the destination product. A shared nRF block is not permission to create a universal power, bus or safety dependency.

## Native hierarchy gate

Create child `.kicad_sch` files only after the reference map and interfaces are recorded. Preserve UUID/reference identity, nets, pin mapping, footprints, hidden fields and BOM/DNP state. Root sheet symbols must point to the child files with explicit hierarchical labels or pins. Export the instantiated root project, not a directory of orphan sheets.

The sheet boundary is also a visual containment boundary. The root must contain sheet instances, interface pins/wires and intentional block-level annotations; it must not contain placed support symbols or local component wiring that can overlap a child block. Every support component, wire, local label and displayed field belongs to exactly one child. A free-side field exception cannot justify leaving a support part in another block's visual envelope. Child files present in the directory but absent from the root `(sheet)` instances and project sheet registry are orphan evidence, not project hierarchy.

Keep the pin-bearing edge anchored. Derive root-sheet height from the first/last side-pin envelope plus the same documented offset on both ends; when no horizontal pins exist, use one fixed minimal width for every root sheet. Derive width from horizontal pins if they are added. These are visual containers, not copies of the child-page canvas: oversized rectangles, rectangles outside the drawing frame, rectangles crossing one another, or rectangles intersecting the worksheet/title block are structural failures. Center each root `Sheetname` on its rectangle and treat the full rendered title as an obstacle; it must not touch/collide with any root rectangle, interface pin/name/label or another title, and interface label envelopes must be pairwise clear.

Add a fail-closed structural preflight before promotion. It must verify: root has no placed symbols; every root sheet has a unique UUID, valid Sheetname/Sheetfile, page and existing child; every child reference has exactly one owner and every BOM reference has an owner; symbol instance paths include the root and sheet UUID; child hierarchical labels match root pins; project registry matches instantiated sheets; root interface label anchors use the frame-safe stub geometry; conservative visible Sheetname and pin-label envelopes have no collisions or touching; worksheet/title-block comments stay within their fixed cells; and no extra `.kicad_sch` is silently exported. Keep this validator beside the target project or invoke the project's canonical validator before ERC/PDF.

## QA gate

Run structural preflight, then the complete [native QA](native-qa.md) loop.
A block is reusable only after its native file, interfaces, BOM ownership and
visual page are evidenced. A field-only pass cannot replace hierarchy checks;
text extraction alone cannot establish viewer copyability.
