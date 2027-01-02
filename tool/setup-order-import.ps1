# Optional Windows setup for the local Masar server. Use Windows PowerShell 5.1+.
param([Parameter(Mandatory = $true)][string]$Backend)
$ErrorActionPreference = 'Stop'
if (!(Test-Path -LiteralPath (Join-Path $Backend 'app\Utils\MasarOrderReader.py'))) {
    throw 'Update the Masar backend on main before setting up order import.'
}
$reader = Join-Path $Backend 'storage\app\masar-reader'
$runtime = Join-Path $reader 'Scripts\python.exe'

function Install-MasarReaderDependency([string]$PackageId, [switch]$UserOnly) {
    if (!(Get-Command winget.exe -ErrorAction SilentlyContinue)) {
        throw "Install $PackageId or Windows App Installer and run setup again."
    }
    $options = @('install', '--id', $PackageId, '--exact', '--source', 'winget')
    if ($UserOnly) { $options += @('--scope', 'user') }
    & winget.exe @options
    if ($LASTEXITCODE -ne 0) { throw "Installation of $PackageId failed." }
}

function Find-MasarReaderPython {
    $candidates = @("$env:LOCALAPPDATA\Programs\Python\Python312\python.exe", "$env:ProgramFiles\Python312\python.exe")
    if (Get-Command py.exe -ErrorAction SilentlyContinue) {
        try {
            $path = & py.exe -3.12 -I -c 'import sys;print(sys.executable)' 2>$null
            if ($LASTEXITCODE -eq 0 -and $path) { $candidates += $path }
        } catch {
            Write-Verbose 'No Python 3.12 installation found through py.exe.'
        }
    }
    $candidates += @(Get-Command python.exe -All -ErrorAction SilentlyContinue |
        Where-Object { $_.Source -notlike '*\WindowsApps\*' } | Select-Object -ExpandProperty Source)
    foreach ($candidate in $candidates) {
        if (!(Test-Path -LiteralPath $candidate -PathType Leaf)) { continue }
        & $candidate -I -c 'import sys;sys.exit(0 if (3,11)<=sys.version_info[:2]<=(3,13) else 1)'
        if ($LASTEXITCODE -eq 0) { return $candidate }
    }
}

if (!(Test-Path -LiteralPath $runtime -PathType Leaf)) {
    $python = Find-MasarReaderPython
    if (!$python) {
        Install-MasarReaderDependency 'Python.Python.3.12' -UserOnly
        $python = Find-MasarReaderPython
    }
    if (!$python) { throw 'Could not locate Python 3.12. Close and reopen PowerShell after installing it.' }
    & $python -I -m venv $reader
    if ($LASTEXITCODE -ne 0) { throw 'Cannot create the Masar document environment.' }
}
& $runtime -I -m pip install --disable-pip-version-check --only-binary=:all: 'python-calamine==0.12.0' 'pdfplumber==0.11.9' 'pypdfium2==5.13.0' 'Pillow==13.0.0'
if ($LASTEXITCODE -ne 0) { throw 'The spreadsheet and PDF libraries could not be installed.' }
& $runtime -I -c 'import python_calamine, pdfplumber, pypdfium2, PIL'
if ($LASTEXITCODE -ne 0) { throw 'The document reader could not start.' }
Write-Host 'Masar spreadsheet and text PDF reading is ready.'

function Find-MasarReaderOcr {
    $command = Get-Command tesseract.exe -ErrorAction SilentlyContinue
    if ($command) { return $command.Source }
    foreach ($path in @("$env:ProgramFiles\Tesseract-OCR\tesseract.exe", "$env:LOCALAPPDATA\Programs\Tesseract-OCR\tesseract.exe")) {
        if (Test-Path -LiteralPath $path -PathType Leaf) { return $path }
    }
}

try {
    $exe = Find-MasarReaderOcr
    if (!$exe) {
        Install-MasarReaderDependency 'UB-Mannheim.TesseractOCR'
        $exe = Find-MasarReaderOcr
    }
    if (!$exe) { throw 'Could not locate tesseract.exe. Install Tesseract OCR and retry setup.' }
    $models = Join-Path $reader 'tessdata'
    New-Item -ItemType Directory -Force -Path $models | Out-Null
    $expected = @{
        eng = '7d4322bd2a7749724879683fc3912cb542f19906c83bcc1a52132556427170b2'
        ara = 'e3206d3dc87fd50c24a0fb9f01838615911d25168f4e64415244b67d2bb3e729'
    }
    foreach ($lang in $expected.Keys) {
        $target = Join-Path $models "$lang.traineddata"
        if ((Test-Path -LiteralPath $target) -and (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash -eq $expected[$lang]) { continue }
        $temp = Join-Path $models ([System.IO.Path]::GetRandomFileName())
        try {
            Invoke-WebRequest -UseBasicParsing -Uri "https://raw.githubusercontent.com/tesseract-ocr/tessdata_fast/main/$lang.traineddata" -OutFile $temp
            if ((Get-FileHash -LiteralPath $temp -Algorithm SHA256).Hash -ne $expected[$lang]) {
                throw "Unexpected $lang OCR data. Check the download before retrying."
            }
            Move-Item -LiteralPath $temp -Destination $target -Force
        } finally {
            if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp }
        }
    }
    $env:MASAR_TESSERACT = $exe
    $langs = & $exe --tessdata-dir $models --list-langs
    if ($LASTEXITCODE -ne 0 -or $langs -notcontains 'eng' -or $langs -notcontains 'ara') {
        throw 'Tesseract language verification failed.'
    }
    Write-Host 'English and Arabic scanned PDF reading is ready.'
} catch {
    Write-Warning "Scanned PDFs may be unavailable. $($_.Exception.Message)"
}
