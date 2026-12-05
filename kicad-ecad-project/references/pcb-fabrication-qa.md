# PCB fabrication QA

Use only after a native `.kicad_pcb` exists. This is a verified subset of the
useful ideas reviewed in [American-Embedded KiStack at commit
`a62a85a`](https://github.com/American-Embedded/KiStack/tree/a62a85a22f0c69568cafacba1a76c4953f2e3f4a).
Verify every command against the installed tool help because KiCad CLI syntax
changes by version.

## Native-first export set

Run the installed KiCad CLI from one current board source. Use explicit output
paths outside the repository and preserve the command log.

- DRC with schematic parity and refilled zones when supported:
  `kicad-cli pcb drc --schematic-parity --refill-zones --exit-code-violations`
- Gerbers: `kicad-cli pcb export gerbers`
- drill files: `kicad-cli pcb export drill`
- component positions: `kicad-cli pcb export pos`
- board PDF: `kicad-cli pcb export pdf`
- STEP assembly model: `kicad-cli pcb export step`
- top and bottom renders: `kicad-cli pcb render`

Confirm the exact syntax with `kicad-cli ... --help`; options change by KiCad
version. Put the commands in a deterministic project script or KiCad jobset
only after the manual sequence passes.

## Fabricator and assembler boundary

Gerber and drill geometry are native KiCad outputs. BOM and placement files are
assembler contracts, not generic CSV reshaping tasks. Before conversion,
document the chosen assembler's required columns, units, origin, X/Y centre,
side vocabulary, bottom-side mirroring and rotation convention. Validate at
least one asymmetric footprint and one bottom-side part against a rendered
board. Reject converters that silently coerce unknown sides or rotations.

Do not infer placement centres from reference text or footprint bounding boxes
without verifying the assembler's definition. Keep exact MPN metadata separate
from visible Value fields.

## Optional tools

- Gerber renderers are secondary visual evidence. Validate their released CLI
  syntax locally before use; do not copy an untested upstream command.
- KiKit panelization is an optional downstream stage. Use it only after board
  DRC passes and the fabricator or assembler supplies panel dimensions,
  rails, tabs, tooling holes, fiducials and keep-outs. Version the panel source
  and inspect both native geometry and rendered manufacturing output.
- A third-party parts MCP, EasyEDA converter or web scraper is never mandatory.
  Use the exact-part intake workflow and audited native assets first.

## Release evidence

Record KiCad version, source commit and board hash, all commands and exit codes,
DRC result, layer set, file hashes, board origin, stack-up, quantity, assembler
conventions and a rendered review of every output. Archive the exact released
manufacturing package. A successful export is not proof that the package is
fabricable or assembly-ready.
