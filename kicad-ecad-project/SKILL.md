---
name: kicad-ecad-project
description: Create, source, audit and revise KiCad ECAD projects, including exact-part Mouser intake, shared symbols/footprints/3D assets, schematic changes, native QA and evidence-first handoff.
metadata:
  short-description: KiCad, Mouser and evidence-first ECAD workflow
---

# KiCad ECAD project

Use for native KiCad projects, exact-part intake, library changes, schematic
layout, BOM/hierarchy review and export. Product facts belong in the target
repository. This skill owns the reusable procedure.

## Start and scope

1. Read applicable `AGENTS.md`, the canonical project logbook and relevant
   README, architecture, requirements, task and sourcing records. For Kurnik,
   also read `logbook/AGENTS.md`; check the historical
   `C:\Users\filip\workspace\kicad-skill-logbook\AGENTS.md` when required.
   Report absence; never create new records at that legacy location.
2. Check Git branch/commit, status and diff. Preserve dirty source, recovery
   files and user locks. Before ECAD mutation or review, log scope, authority,
   source/hash, intended checks and rollback boundary. Emit `ACTIVE:`/`ROUTE:`
   only if the project contract requires them.
3. Before native work, reconcile the canonical component/interface ASCII
   diagram using [subschematic architecture](references/subschematic-architecture.md).
   For a skill-only audit, do not modify unrelated product architecture or CAD.
4. Use `rg`, existing helpers and native KiCad evidence first. Structural
   indexes or Graphify may locate evidence when available; they are not
   prerequisites or authorities. Never claim an unperformed check.

## Read the relevant complete procedure

| Task | Procedure and rule owner |
| --- | --- |
| Part selection, packages, inventory/Mouser, symbol/footprint/3D intake | [Project intake](references/project-intake.md) |
| Block ownership, canonical diagram, hierarchy and root containment | [Subschematic architecture](references/subschematic-architecture.md) |
| Manufacturer/PDR comparison, source manifest and block orientation | [Reference-circuit layout](references/reference-circuit-layout.md) |
| All visible text, symbol/pin geometry, wire routing and junctions | [Visual-field QA](references/visual-field-qa.md) |
| BOM/netlist/ERC, complete PDF/crop review, text selection and handoff | [Native QA](references/native-qa.md) |
| Fabrication outputs, only when a PCB exists and the task includes it | [PCB fabrication QA](references/pcb-fabrication-qa.md) |

For a schematic layout change, read reference-circuit layout, visual-field QA
and native QA together. Read subschematic architecture whenever hierarchy is
present. These references are mandatory for their modes, not optional detail.

## Authority and change boundaries

- Product requirements, safety and exact manufacturer pin/rating evidence
  govern the circuit. A user-selected precedent governs drawing conventions
  within those limits. Explicit user field-placement rules override a
  precedent's different spacing. Neither a pretty drawing nor ERC proves
  electrical, RF, environmental or production qualification.
- Field-only work changes displayed field positions or explicitly recorded
  label properties, not symbol centres, wires, nets, hidden metadata or pin
  mapping. Broader authorized redraws preserve electrical identity unless a
  separately documented correction is justified.
- Inspect embedded symbols as well as shared assets. Preserve exact pin
  numbers, names, types, unit identity, footprints, native DNP and instance
  paths. A functional multi-unit drawing is still one physical BOM part;
  account for every physical pin and every placed unit. Do not substitute
  package geometry or another MCU's pinout as a drawing shortcut.
- Use typed schematic symbols. A generic rectangle is not a resistor,
  capacitor, inductor, crystal, diode or switch. Audit the real rendered body
  and pin geometry. Keep exact MPN/provenance separate from display Value.
- Generator, embedded native source, BOM/netlist and sourcing records form
  one contract. Make reproducible changes, stage and validate the complete
  hierarchy, then promote only the reviewed scope. No generated-child-only
  fixes or wholesale library swaps over existing wire endpoints.
- Kurnik forbids native 0201 passives. Source real 0402 replacements and
  requalify affected ratings/parasitics. Never relabel a 0201 MPN with a 0402
  footprint. Run the package scan before native acceptance.
- Kurnik's root is a containment boundary: instantiated sheets/interfaces,
  no support components or local block wiring. PDR's mixed root does not
  waive this stricter project rule.
- Keep generated PDFs, rasters, reports, downloads and caches outside source
  repositories unless project policy says otherwise. Do not delete recovery
  state or rewrite unrelated files during layout polishing.
- No mandatory API, router framework or upstream CAD migration. Use native
  tools and existing helpers. If Atopile or another generator is selected,
  establish source-of-truth and round-trip ownership before integration.

## Acceptance and handoff

Run fail-closed ownership/package/geometry/routing checks before native QA.
Check BOM, explicit-format netlist and ERC from the same current root after
meaningful symbol/topology changes. Keep excluded ERC checks and physical
gates visible in the result.

For every schematic visual review, follow the single full loop in
[native QA](references/native-qa.md): fresh all-instantiated-pages PDF,
page-by-page text and raster checks, every component and worksheet inspected,
independent complete-crop review, exact PDF launch and matching image/link
handoff. User or reviewer FAIL supersedes earlier PASS. Extractable text is
not proof of successful mouse selection or clipboard copying.

Record paths, source commit, tools/commands, results, hashes, exceptions and
open gates in the canonical logbook. Label handoff `COMPLETE`, `DRAFT`,
`BLOCKED` or `AWAITING REVIEW`; link the logbook and end with `TOOLS:`,
`EVIDENCE:`, `VERIFY:` and `BLOCKERS:`. A skill-only edit does not establish a
schematic PASS or complete an unfinished hardware task.

## Maintain the skill

Keep each detailed rule in its owning reference. When feedback exposes a
miss, correct the narrowest rule and its generator/validator implementation;
do not add a second generic checklist or universal coordinates for one part.
Validate skill structure and links after edits. If the bundled validator
lacks a dependency, report that and use a stated static fallback.
