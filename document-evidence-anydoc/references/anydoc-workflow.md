# Tested AnyDoc document-evidence workflow

## Primary converter

Official repository: https://github.com/firecrawl/anydoc

Tested CLI:

    npx --yes @firecrawl/anydoc --version
    npx --yes @firecrawl/anydoc <input-file> -o <external-output>.md

The Tribonix test used the @firecrawl/anydoc package at version 0.1.9. The DOCX conversion produced a 10,171-byte Markdown file. Normalized comparison against the source OOXML found 136 non-empty paragraphs and 0 missing paragraphs; all 39 clarification-answer markers were retained. The generated Markdown escaped some punctuation with backslashes, so it was retained as a cross-check and not used as the final human-facing questionnaire.

## DOCX source cross-check

For a DOCX, read word/document.xml from the ZIP package and extract ordered body paragraphs and text runs. Compare normalized non-empty paragraph text against the converter output. Normalization may remove converter escape characters and formatting markers, collapse whitespace, and trim; it must not rewrite the source answer text used in the final derivative.

## Windows visual fallback

If the packaged renderer cannot run, export through Word COM:

    pwsh -NoProfile
    Word.Application
    Visible = false
    DisplayAlerts = 0
    Documents.Open(input, ConfirmConversions=false, ReadOnly=true, AddToRecentFiles=false)
    Document.ExportAsFixedFormat(output.pdf, 17)

Close only the opened document, quit only the created Word instance, and release COM objects. Then inspect:

    pdfinfo <output.pdf>
    pdftoppm -png -r 150 <output.pdf> <output-directory>/page

The Tribonix visual test produced a 6-page A4 PDF and 6 PNGs. All pages were inspected and showed no clipping, overlap, missing glyphs, or broken page furniture. Markdown markers visible in the source were literal DOCX content, not a renderer defect. In this environment, the same export call hung under Windows PowerShell 5.1, so the helper prefers PowerShell 7 and auto-relaunches there when needed.

## Failure handling

- AnyDoc exit 1: preserve stderr, do not use a partial output as complete, and try the structural DOCX fallback.
- AnyDoc exit 2: correct the command or input arguments, then rerun.
- Word COM unavailable: report that visual QA is unavailable and continue only with text/structure evidence.
- Poppler unavailable: retain the exported PDF and report that page-image inspection is unavailable.
- Scanned or image-only PDF: AnyDoc does not OCR it; route to an OCR-capable workflow and label OCR uncertainty.
