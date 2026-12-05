# Exact component and KiCad project intake

Use this route when creating a project, adding a part, reconciling a BOM or importing vendor ECAD assets.

## Evidence order

1. Product requirement, electrical role and package constraints.
2. Manufacturer datasheet or authoritative reference design.
3. Dated Part-DB/inventory snapshot and existing shared-library precedents.
4. Exact Mouser product page or API evidence for procurement, when required.
5. Mouser ECAD page, SamacSys/Library Loader archive or manufacturer-native asset for symbol, footprint and 3D acquisition.
6. Native KiCad inspection and project-level connectivity/visual checks.

Separate facts, decisions, issues and tasks. Do not turn a speech-to-text value, dynamic price, stock count or candidate MPN into a confirmed fact without dated authoritative evidence.

For a private Forgejo/reference repository, failed Git/API credentials do not
prove the shared browser lacks access. Try its normal authenticated UI before
requesting credentials. If login is needed, open the page for the owner to
log in. Do not read/copy browser cookies or request secrets in chat. Verify a
cached snapshot against live raw-file hashes, accounting for line endings,
before describing it as current; a folder's last-change commit is not HEAD.

## Package policy

For Kurnik, 0201 is prohibited. Replace every reference-design 0201 passive with a sourced 0402/1005 metric part before native import. Verify that the MPN package matches the footprint and recheck value, dielectric/material, voltage, tolerance, current/Q, ESR/DCR, self-resonance and DC-bias/RF parasitics. A footprint-only change or an exact-MPN claim after a package change is a failed intake.

## Intake record

Record, outside secrets:

- manufacturer and exact MPN/order code;
- package, temperature/grade and relevant ratings;
- datasheet URL and retrieval date;
- Part-DB/inventory source, snapshot date and quantity if relevant;
- Mouser product/ECAD URL, retrieval date and candidate status;
- original archive filename, SHA-256 and staging path;
- native symbol name, pin count/numbers/types and pin-1 orientation;
- footprint name, pad count/numbers, courtyard and package dimensions;
- 3D model path, origin, orientation, pin-1 alignment and SHA-256;
- rejected substitutions and unresolved gates.

The public Mouser Search API can support procurement enrichment. It cannot replace ECAD-model acquisition or prove symbol geometry. Do not put API keys or credentials in a manifest, schematic, library or logbook.

Public manufacturer/Mouser pages and dated inventory are enough when they
resolve the question. Request live API access only when needed; ask the owner
to set `BOM_MANAGER_MOUSER_API_KEY` or `BOM_MANAGER_PARTDB_API_TOKEN` in the
process environment, never to paste a secret into chat or source.

Every purchased component needs hidden native manufacturer/distributor
identifiers. A custom PCB feature or external contact needs explicit `N/A` or
interface status, not a fabricated MPN. Missing reference-design positions
must receive unique project references, hidden source designators, native
footprints and exact or explicitly provisional metadata. Generate them
deterministically from audited templates when absent from the source input;
verify presence in the native BOM, not just a Python component count.

## Shared-library promotion

Stage downloaded assets outside the repository. Inspect the native archive before conversion. Promote one exact part at a time into the shared KiCad library on its intended branch. Use stable library nicknames, repository-relative 3D paths and project-local `sym-lib-table`/`fp-lib-table`. Keep vendor input recoverable. In the consuming schematic, verify embedded library identity, pin/net mapping, footprint link and hidden provenance fields.

Every native footprint must resolve through the declared project/shared
library tables to an existing file. Read back its header, pad names/count,
dimensions/courtyard and 3D reference; a plausible string or machine-global
library resolution is insufficient. Label mechanically compatible generic
assets as such, not as exact vendor models. Before native acceptance, scan
every instantiated schematic's native Footprint fields for forbidden 0201
tokens and verify the selected MPN package. Source notes may record an
original 0201 part and its deliberate replacement.

For product work, link the change to the canonical task id. If package, pin map, model, stock or price remains uncertain, mark the result `DRAFT` and keep the gate open.
