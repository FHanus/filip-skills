---
name: document-evidence-anydoc
description: Convert and audit office documents with AnyDoc, evidence-preserving OOXML checks, and Windows DOCX visual QA. Use for document transcription, answer extraction, document comparison, and layout verification.
---

# Document evidence with AnyDoc

Use this skill when a source office document must become readable Markdown, when answers must be extracted without losing provenance, or when a DOCX deliverable needs both text and visual verification.

## Operating contract

- Preserve the original file. Work from a copied input and keep generated Markdown, PDFs, images, hashes, and JSON evidence outside the source workspace unless the project explicitly requires an artifact there.
- Record the input path, output path, SHA-256, tool and version, exact command, exit code, result, evidence path, and next step in the project canonical logbook.
- Treat converter output as a lead and cross-check it against the source document structure. Do not silently repair, invent, or upgrade claims.
- Keep a clean questionnaire/template separate from any derivative containing extracted answers. Label unknown, missing, author-claimed, independently verified, and inferred information.
- For application work, map each answer to its question number or heading, preserve the author's wording, identify contradictions, state the working decision, list required attachments, and define the next gate.

## AnyDoc conversion

AnyDoc is the requested primary conversion path. Check the CLI and convert to an external output directory:

    npx --yes @firecrawl/anydoc --version
    npx --yes @firecrawl/anydoc <input-file> -o <external-output>.md

The official project is https://github.com/firecrawl/anydoc. AnyDoc supports DOCX and other common document formats. Exit code 0 means conversion succeeded, 1 means conversion failed, and 2 means usage failed. AnyDoc does not OCR scanned or image-only PDF content; use an OCR-capable tool only when that case is actually present.

AnyDoc may escape Markdown punctuation. That is a conversion-format detail, not automatically a source error. Use it for content and completeness checking, then produce a human-readable derivative with deliberate formatting.

## Reusable helper

For Windows DOCX evidence runs, use:

    pwsh -NoProfile -ExecutionPolicy Bypass -File C:\Users\filip\.codex\skills\document-evidence-anydoc\scripts\document_evidence.ps1 -InputPath <input.docx> -OutputDir <external-output-dir> -Render -Compare

The helper converts with AnyDoc, hashes the input and output, compares normalized non-empty OOXML paragraphs with the AnyDoc text, exports a read-only DOCX through Word COM when requested, renders the PDF with Poppler, and writes a JSON summary. Inspect every rendered page with the image viewer when visual acceptance matters.

## DOCX and visual QA fallback

When a packaged renderer is unavailable, use Microsoft Word COM on Windows from PowerShell 7. Open the document read-only with a hidden Word instance, set alerts off, export to PDF, close the document, quit that Word instance, and release its COM objects. The helper auto-relaunches under pwsh when called from Windows PowerShell 5.1 because this Word export path can hang in the Desktop host. Never kill all Word processes because an unrelated user document may be open.

Use Poppler pdfinfo for page count and pdftoppm for PNG rendering. If Word or Poppler is missing, report visual QA as unavailable; do not present text extraction as layout proof. Check for clipping, overlap, missing glyphs, broken page furniture, unexpected blank pages, and literal source markers.

## Completion report

Report:

- source and derivative paths plus hashes;
- AnyDoc version, command, exit code, and conversion result;
- paragraph comparison counts and missing samples;
- PDF/page/PNG evidence and visual result;
- files changed in the project logbook or application package;
- unresolved blockers, evidence requests, and the next decision gate.

Read references/anydoc-workflow.md for the tested workflow and limitations.
