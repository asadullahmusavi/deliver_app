# Run from Windows PowerShell 5.1 with the ID shown by flutter devices.
param([Parameter(Mandatory=$true)][string]$Device)
$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '..')
$forwarded = $false
try {
    $ollama = (Get-Command ollama.exe -ErrorAction SilentlyContinue).Source
    if (-not $ollama) {
        $ollama = Join-Path $env:LOCALAPPDATA 'Programs\Ollama\ollama.exe'
        if (-not (Test-Path $ollama)) {
            throw 'Install Ollama for Windows from https://ollama.com/download/windows and run this again.'
        }
    }
    function Get-MasarModels {
        try {
            return Invoke-RestMethod -Uri 'http://127.0.0.1:11434/api/tags' -TimeoutSec 3
        } catch { return $null }
    }
    $server = Get-MasarModels
    if (-not $server) {
        Start-Process -FilePath $ollama -ArgumentList 'serve' -WindowStyle Hidden
        for ($i=0; $i -lt 20 -and -not $server; $i++) {
            Start-Sleep -Seconds 1
            $server = Get-MasarModels
        }
        if (-not $server) { throw 'Ollama did not start. Open Ollama on your PC and retry.' }
    }
    if ($server.models.name -notcontains 'qwen3:4b-instruct-2507-q4_K_M') {
        Write-Host 'First run downloads Qwen3 4B (about 2.5 GB).'
        Invoke-RestMethod -Method Post -Uri 'http://127.0.0.1:11434/api/pull' -ContentType 'application/json' -Body '{"model":"qwen3:4b-instruct-2507-q4_K_M","stream":false}' -TimeoutSec 7200 | Out-Null
        if ((Get-MasarModels).models.name -notcontains 'qwen3:4b-instruct-2507-q4_K_M') { throw 'Model download failed.' }
    }
    flutter pub get
    if ($LASTEXITCODE) { throw 'Flutter package setup failed.' }
    if ($Device -eq 'chrome') {
        flutter run -d chrome --web-hostname=127.0.0.1
    } else {
        $adb = (Get-Command adb.exe -ErrorAction SilentlyContinue).Source
        if (-not $adb) {
            $roots = @($env:ANDROID_HOME, $env:ANDROID_SDK_ROOT, (Join-Path $env:LOCALAPPDATA 'Android\Sdk'))
            foreach ($root in $roots) {
                if ($root -and (Test-Path "$root\platform-tools\adb.exe")) {
                    $adb = "$root\platform-tools\adb.exe"
                    break
                }
            }
        }
        if (-not $adb) { throw 'Set ANDROID_HOME to your Android SDK directory.' }
        # Do not replace an existing USB tunnel owned by another process.
        $rules = & $adb -s $Device reverse --list
        if ($LASTEXITCODE) { throw 'Check USB debugging and the Android device ID.' }
        if (-not ($rules -match '\s+tcp:11434\s+tcp:11434\s*$')) {
            & $adb -s $Device reverse --no-rebind tcp:11434 tcp:11434
            if ($LASTEXITCODE) { throw 'Cannot forward the local Ollama port.' }
            $forwarded = $true
        }
        flutter run -d $Device
    }
    if ($LASTEXITCODE) { throw 'Flutter could not launch Masar.' }
} finally {
    if ($forwarded) { & $adb -s $Device reverse --remove tcp:11434 }
    Pop-Location
}
