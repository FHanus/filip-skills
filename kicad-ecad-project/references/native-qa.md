# Native KiCad export and handoff QA

This reference owns the export/review loop. Use the installed CLI help;
options vary by KiCad version. Keep all evidence in a new explicit external
directory. Do not overwrite a repository PDF or reuse an old review export.

## Before export

Run the relevant project preflight from
[subschematic architecture](subschematic-architecture.md),
[project intake](project-intake.md) and
[visual-field QA](visual-field-qa.md): ownership, registry/instance paths,
root containment, package/footprint resolution, every visible geometry class,
routing, junctions and worksheet bounds. Do not accept a field-only check as
a complete geometry pass.

After meaningful symbol/topology changes, export BOM, explicit-format netlist
and ERC from the same current root. Check physical reference/pin coverage,
native DNP, manifest values and connectivity. Use `--format kicadxml` for XML
or `--format kicadsexpr` for S-expressions; file extensions do not select the
format. Record exact exit statuses, ERC errors/warnings and excluded checks.
Require zero native ERC errors before accepting an edited schematic PDF.
Missing libraries or accepted exclusions are not a clean release.

Stage complete project/library-table/worksheet context when exporting from a
disposable directory. Parse and inspect the affected child directly when
editing embedded symbol/field syntax, then validate the entire hierarchy.
A read-only precedent-style review can export a pinned source without fixing
that source's pre-existing violations. State that exception, its unverified
gates and that the reference is not receiving electrical/release acceptance.

## Fresh PDF and text

Use selection-oriented `--exclude-pdf-property-popups` and
`--exclude-pdf-hierarchical-links` when supported. Property/link rectangles
can cover component text. These options remove popup/navigation overlays,
not schematic connectivity; export an interactive copy only if requested.
Do not change fonts or add OCR before inspecting annotations and text geometry.

Example for the existing Windows/Kurnik environment. Choose a new versioned
evidence directory for each iteration; adapt the absolute source path:

```powershell
$ecadQa = 'C:\Users\filip\AppData\Local\Temp\kicad-ecad-qa-v1'
$ecadSource = 'D:\workspaces\workspace-malnus\kurnik\hardware\water-heater\kurnik-water-heater.kicad_sch'
$ecadCli = 'C:\Program Files\KiCad\10.0\bin\kicad-cli.exe'
New-Item -ItemType Directory -Path $ecadQa -ErrorAction Stop | Out-Null
$ecadPdf = Join-Path $ecadQa 'schematic.pdf'
& $ecadCli sch export pdf --exclude-pdf-property-popups --exclude-pdf-hierarchical-links --output $ecadPdf $ecadSource
if ($LASTEXITCODE -ne 0) { throw 'KiCad PDF export failed' }
pdfinfo $ecadPdf
if ($LASTEXITCODE -ne 0) { throw 'PDF inspection failed' }
pdftotext -layout $ecadPdf (Join-Path $ecadQa 'schematic.txt')
if ($LASTEXITCODE -ne 0) { throw 'Text extraction failed' }
pdftoppm -png -r 250 $ecadPdf (Join-Path $ecadQa 'page')
if ($LASTEXITCODE -ne 0) { throw 'Raster export failed' }
```

Omit both `--pages` and raster `-singlefile` for the whole hierarchy. Check
that page count and page identities match root plus every instantiated child,
not every file in the directory. Check PDF existence, encryption, PDF/raster
SHA-256, non-empty text and expected references/values on each page. Reject
unwanted visible `Reference:`/`Value:` prefixes.

Successful extraction proves extractability only. Check a visible target MPN
by bounded extraction and verify annotation coverage. Where viewer access
permits, check mouse selection and exact clipboard readback in the handed-off
viewer. Report these separately; say when GUI copy remains untested. Do not
repeat uncontrolled desktop-input automation. After changing export options
alone, compare all full-page rasters for unintended drawing changes.

KiCad 10.0.5 can repeat Type3 text at identical coordinates. Compare bounded
extraction, not only word presence. Kurnik's documented `prepare_review_pdf.py`
workaround preserves native paint operations and gives repeated spans whitespace
ActualText. Keep the untouched native PDF; accept the prepared copy only after
all-page pixel equality and bounded viewer-engine extraction. Empty ActualText
may be ignored, and plain pypdf extraction may ignore ActualText entirely.

## Complete visual loop

1. Export the fresh all-page PDF after native/preflight checks. Render every
   page from that exact file at readable resolution.
2. Inspect every full page and worksheet, then tiled/focused coverage of all
   displayed components, internal pin glyphs, wires, labels and notes.
3. For each affected target, create and inspect a complete focused crop:
   full Reference/Value strings, body, every relevant pin and both connected
   trace sides. A clipped crop is failed evidence, not a passed component.
4. After the main pass, spawn independent read-only reviewers for the affected
   symbol classes. They must create and inspect their own complete crops from
   the newest raster and report PASS/FAIL with paths and observed collisions.
   Do not claim independent acceptance if that review is unavailable.
5. Any user crop, collision, edge-alignment failure or reviewer FAIL reopens
   patch -> new versioned PDF -> focused/full-page review. Preserve the failed
   evidence. An unchanged baseline image is not proof the baseline was clean.
6. Verify the exact PDF path, then launch that artifact for the user and link
   it with its matching raster(s), even when the user did not repeat the popup
   request. Launch is handoff, not visual acceptance.

```powershell
if (-not (Test-Path -LiteralPath $ecadPdf -PathType Leaf)) { throw 'PDF missing' }
Start-Process -FilePath $ecadPdf
```

The launch may be visible because the user needs to inspect it. Do not use an
old PDF, an unrelated desktop capture, an anchor assertion or an ERC pass as
substitute visual evidence.

## Evidence record

Append the source commit, environment/tool versions, changed paths,
commands/exit statuses, exact artifacts/hashes, source/figure comparisons,
text/GUI results, full-page/crop/reviewer observations and unresolved gates to
the canonical logbook. Keep the user handoff concise and link that record.
State `COMPLETE`, `DRAFT`, `BLOCKED` or `AWAITING REVIEW`; end with
`TOOLS:`, `EVIDENCE:`, `VERIFY:` and `BLOCKERS:`.
