[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$InputPath,

    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$OutputDir,

    [switch]$Render,
    [switch]$Compare
)

if ($PSEdition -eq 'Desktop' -and -not $env:DOCUMENT_EVIDENCE_ANYDOC_CORE_HOST) {
    $pwshCommand = Get-Command pwsh -ErrorAction SilentlyContinue
    if ($null -ne $pwshCommand) {
        $pwshPath = if ($pwshCommand.Path) { $pwshCommand.Path } else { $pwshCommand.Source }
        $forwardArgs = @(
            '-NoProfile',
            '-ExecutionPolicy',
            'Bypass',
            '-File',
            $PSCommandPath,
            '-InputPath',
            $InputPath,
            '-OutputDir',
            $OutputDir
        )
        if ($Render) {
            $forwardArgs += '-Render'
        }
        if ($Compare) {
            $forwardArgs += '-Compare'
        }
        $env:DOCUMENT_EVIDENCE_ANYDOC_CORE_HOST = '1'
        & $pwshPath @forwardArgs
        exit $LASTEXITCODE
    }
}

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-ExecutablePath {
    param([string]$Name)
    $command = Get-Command $Name -ErrorAction SilentlyContinue
    if ($null -eq $command) {
        return $null
    }
    if ($command.Path) {
        return $command.Path
    }
    return $command.Source
}

function Get-Sha256 {
    param([string]$Path)
    return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
}

function Normalize-Text {
    param([AllowNull()][string]$Text)
    if ($null -eq $Text) {
        return ''
    }
    $value = $Text
    $value = $value -replace '\\', ''
    $value = $value -replace '\*', ''
    $value = $value -replace '^\s*#{1,6}\s*', ''
    $value = $value -replace '^\s*[-+]\s+', ''
    $value = $value -replace '\s+', ' '
    return $value.Trim()
}

function Get-DocxParagraphs {
    param([string]$Path)
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $zip = [System.IO.Compression.ZipFile]::OpenRead($Path)
    try {
        $entry = $zip.GetEntry('word/document.xml')
        if ($null -eq $entry) {
            throw 'DOCX package has no word/document.xml entry.'
        }
        $stream = $entry.Open()
        try {
            $xml = New-Object System.Xml.XmlDocument
            $xml.PreserveWhitespace = $true
            $xml.Load($stream)
        }
        finally {
            $stream.Dispose()
        }
        $namespace = New-Object System.Xml.XmlNamespaceManager($xml.NameTable)
        $namespace.AddNamespace('w', 'http://schemas.openxmlformats.org/wordprocessingml/2006/main')
        $lines = New-Object System.Collections.Generic.List[string]
        foreach ($paragraph in @($xml.SelectNodes('//w:body/w:p', $namespace))) {
            $parts = New-Object System.Collections.Generic.List[string]
            foreach ($item in @($paragraph.SelectNodes('.//w:t | .//w:tab | .//w:br | .//w:cr', $namespace))) {
                if ($item.LocalName -eq 't') {
                    [void]$parts.Add($item.InnerText)
                }
                else {
                    [void]$parts.Add(' ')
                }
            }
            $line = $parts.ToArray() -join ''
            if ($line.Trim().Length -gt 0) {
                [void]$lines.Add($line)
            }
        }
        return $lines.ToArray()
    }
    finally {
        $zip.Dispose()
    }
}

function Write-Summary {
    param(
        [object]$Summary,
        [string]$Path
    )
    $json = $Summary | ConvertTo-Json -Depth 12
    Set-Content -LiteralPath $Path -Value $json -Encoding UTF8
    Write-Output $json
}

$resolvedInput = (Resolve-Path -LiteralPath $InputPath -ErrorAction Stop).Path
if (-not [System.IO.File]::Exists($resolvedInput)) {
    throw "Input file does not exist: $resolvedInput"
}
New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
$resolvedOutput = (Resolve-Path -LiteralPath $OutputDir).Path
$stem = [System.IO.Path]::GetFileNameWithoutExtension($resolvedInput)
$anyDocOutput = Join-Path $resolvedOutput ($stem + '.anydoc.md')
$versionStdout = Join-Path $resolvedOutput ($stem + '.anydoc-version.txt')
$versionStderr = Join-Path $resolvedOutput ($stem + '.anydoc-version.err.txt')
$conversionStdout = Join-Path $resolvedOutput ($stem + '.anydoc.stdout.txt')
$conversionStderr = Join-Path $resolvedOutput ($stem + '.anydoc.stderr.txt')
$summaryPath = Join-Path $resolvedOutput ($stem + '.document-evidence.json')

$summary = [ordered]@{
    schema = 'document-evidence-anydoc/1'
    timestamp = (Get-Date).ToString('o')
    input = [ordered]@{
        path = $resolvedInput
        sha256 = Get-Sha256 $resolvedInput
        bytes = (Get-Item -LiteralPath $resolvedInput).Length
    }
    conversion = $null
    comparison = $null
    render = $null
}

$npxPath = Get-ExecutablePath 'npx'
if ($null -eq $npxPath) {
    $summary.conversion = [ordered]@{
        status = 'blocked'
        reason = 'npx not found on PATH'
        exit_code = $null
    }
    Write-Summary $summary $summaryPath
    exit 1
}

& $npxPath --yes @firecrawl/anydoc --version 1> $versionStdout 2> $versionStderr
$versionExit = $LASTEXITCODE
$anyDocVersion = (Get-Content -LiteralPath $versionStdout -Raw -ErrorAction SilentlyContinue).Trim()
if (-not $anyDocVersion) {
    $anyDocVersion = 'unknown'
}

& $npxPath --yes @firecrawl/anydoc $resolvedInput -o $anyDocOutput 1> $conversionStdout 2> $conversionStderr
$conversionExit = $LASTEXITCODE
$summary.conversion = [ordered]@{
    status = if ($conversionExit -eq 0) { 'success' } else { 'failed' }
    package = '@firecrawl/anydoc'
    version = $anyDocVersion
    version_exit_code = $versionExit
    version_command = 'npx --yes @firecrawl/anydoc --version'
    command = 'npx --yes @firecrawl/anydoc "' + $resolvedInput + '" -o "' + $anyDocOutput + '"'
    exit_code = $conversionExit
    output_path = $anyDocOutput
    output_sha256 = if (Test-Path -LiteralPath $anyDocOutput) { Get-Sha256 $anyDocOutput } else { $null }
    stderr_path = $conversionStderr
}

if ($conversionExit -ne 0 -or -not (Test-Path -LiteralPath $anyDocOutput)) {
    Write-Summary $summary $summaryPath
    exit 1
}

if ($Compare) {
    $sourceParagraphs = @(Get-DocxParagraphs $resolvedInput)
    $normalizedSource = @(
        $sourceParagraphs |
            ForEach-Object { Normalize-Text $_ } |
            Where-Object { $_.Length -gt 0 }
    )
    $anyDocText = Get-Content -LiteralPath $anyDocOutput -Raw
    $normalizedAnyDoc = Normalize-Text $anyDocText
    $missing = @(
        $normalizedSource |
            Where-Object { -not $normalizedAnyDoc.Contains($_) } |
            Select-Object -Unique -First 20
    )
    $summary.comparison = [ordered]@{
        status = if ($missing.Count -eq 0) { 'complete' } else { 'missing-source-text' }
        source_non_empty_paragraphs = $normalizedSource.Count
        missing_count = $missing.Count
        missing_samples = $missing
        anydoc_output_bytes = (Get-Item -LiteralPath $anyDocOutput).Length
    }
}
else {
    $summary.comparison = [ordered]@{
        status = 'not-run'
    }
}

if ($Render) {
    $renderSummary = [ordered]@{
        status = 'not-run'
        pdf_path = $null
        pdf_sha256 = $null
        page_count = $null
        pages_dir = $null
        png_count = $null
        error = $null
    }
    $word = $null
    $document = $null
    try {
        $pdfPath = Join-Path $resolvedOutput ($stem + '.wordcom.pdf')
        $word = New-Object -ComObject Word.Application
        $word.Visible = $false
        $word.DisplayAlerts = 0
        $document = $word.Documents.Open($resolvedInput, $false, $true, $false)
        $document.ExportAsFixedFormat($pdfPath, 17)
        if (-not (Test-Path -LiteralPath $pdfPath)) {
            throw 'Word COM did not create the expected PDF.'
        }
        $renderSummary.pdf_path = $pdfPath
        $renderSummary.pdf_sha256 = Get-Sha256 $pdfPath
        $pdfinfoPath = Get-ExecutablePath 'pdfinfo'
        $pdftoppmPath = Get-ExecutablePath 'pdftoppm'
        if ($null -eq $pdfinfoPath -or $null -eq $pdftoppmPath) {
            $renderSummary.status = 'pdf-exported-no-poppler'
            $renderSummary.error = 'pdfinfo and/or pdftoppm not found on PATH.'
        }
        else {
            $pdfInfoText = (& $pdfinfoPath $pdfPath 2>&1 | Out-String)
            if ($pdfInfoText -match '(?m)^Pages:\s+(\d+)') {
                $renderSummary.page_count = [int]$Matches[1]
            }
            $pagesDir = Join-Path $resolvedOutput 'pages'
            New-Item -ItemType Directory -Path $pagesDir -Force | Out-Null
            $pagePrefix = Join-Path $pagesDir 'page'
            & $pdftoppmPath -png -r 150 $pdfPath $pagePrefix 1> (Join-Path $resolvedOutput ($stem + '.pdftoppm.stdout.txt')) 2> (Join-Path $resolvedOutput ($stem + '.pdftoppm.stderr.txt'))
            $renderSummary.pages_dir = $pagesDir
            $pngs = @(Get-ChildItem -LiteralPath $pagesDir -Filter '*.png' -File | Sort-Object Name)
            $renderSummary.png_count = $pngs.Count
            $renderSummary.status = if ($renderSummary.page_count -and $renderSummary.page_count -eq $renderSummary.png_count) { 'rendered' } else { 'rendered-count-mismatch' }
        }
    }
    catch {
        $renderSummary.status = 'failed'
        $renderSummary.error = $_.Exception.Message
    }
    finally {
        if ($null -ne $document) {
            try { $document.Close(0) } catch {}
            try { [void][System.Runtime.InteropServices.Marshal]::ReleaseComObject($document) } catch {}
        }
        if ($null -ne $word) {
            try { $word.Quit(0) } catch {}
            try { [void][System.Runtime.InteropServices.Marshal]::ReleaseComObject($word) } catch {}
        }
        [System.GC]::Collect()
        [System.GC]::WaitForPendingFinalizers()
    }
    $summary.render = $renderSummary
}
else {
    $summary.render = [ordered]@{
        status = 'not-run'
    }
}

Write-Summary $summary $summaryPath
