# Windows PowerShell 5.1+. Run after updating the Flutter checkout on main.
$ErrorActionPreference = 'Stop'
$front = Split-Path -Parent $PSScriptRoot
$back = if ($env:MASAR_BACKEND_DIR) { $env:MASAR_BACKEND_DIR } else { 'D:\Delivery_system_backend_fork' }
$sdk = @($env:ANDROID_HOME, $env:ANDROID_SDK_ROOT, 'D:\Android\Sdk', "$env:LOCALAPPDATA\Android\Sdk") |
    Where-Object { $_ -and (Test-Path -LiteralPath "$_\platform-tools\adb.exe") } |
    Select-Object -First 1
if (!$sdk) { throw 'Set ANDROID_HOME to your Android SDK folder.' }
$adb = Join-Path $sdk 'platform-tools\adb.exe'
$emulator = Join-Path $sdk 'emulator\emulator.exe'

function Assert-MasarSuccess([string]$Step) {
    if ($LASTEXITCODE -ne 0) { throw "$Step failed (exit $LASTEXITCODE)." }
}

function Get-MasarEmulator([switch]$OnlineOnly) {
    $devices = & $adb devices
    Assert-MasarSuccess 'Checking Android devices'
    # Prefer a connected emulator. Do not start a duplicate while one is booting.
    $offline = $null
    foreach ($line in $devices) {
        if ($line -match '^(emulator-\d+)\s+device\s*$') { return $Matches[1] }
        if ($line -match '^(emulator-\d+)\s+offline\s*$') { $offline = $Matches[1] }
    }
    if (!$OnlineOnly) { return $offline }
}

& $adb start-server
Assert-MasarSuccess 'Starting ADB'
$serial = Get-MasarEmulator
if ($serial) {
    Write-Host "Using existing Android emulator $serial."
} else {
    $avd = & $emulator -list-avds | Select-Object -First 1
    if (!$avd) { throw 'Create an Android virtual device in Android Studio first.' }
    Write-Host "Starting Android emulator $avd."
    Start-Process -FilePath $emulator -ArgumentList "-avd `"$avd`""
}

if (!(Test-Path -LiteralPath "$back\artisan")) {
    throw "Laravel missing at $back. Set MASAR_BACKEND_DIR to your backend checkout."
}
git -C $back switch main
Assert-MasarSuccess 'Switching Laravel to main'
git -C $back pull --ff-only https://github.com/Mosavi87/Delivery_system_backend_fork.git main
Assert-MasarSuccess 'Updating Laravel'
if (!(Test-Path -LiteralPath "$back\vendor\autoload.php")) {
    throw "Install the Laravel dependencies with composer install in $back."
}

Set-Location -LiteralPath $front
flutter.bat pub get
Assert-MasarSuccess 'Flutter dependencies'

# The emulator may reconnect with a new serial while Android finishes booting.
$deadline = (Get-Date).AddMinutes(5)
while ($true) {
    $serial = Get-MasarEmulator -OnlineOnly
    if ($serial -and ((& $adb -s $serial shell getprop sys.boot_completed) -eq '1')) { break }
    if ((Get-Date) -ge $deadline) { throw 'Android did not finish booting within five minutes.' }
    Start-Sleep -Seconds 2
}
& $adb -s $serial reverse tcp:8000 tcp:8000
Assert-MasarSuccess 'Forwarding the emulator API port'

# Only start the clients after the local DB, API response and Chrome origin are verified.
& "$PSScriptRoot\run-local.cmd" 127.0.0.1 8000 8080 api-only
Assert-MasarSuccess 'Starting the local Masar API'

$preset = '--dart-define-from-file=tool/masar-local.json'
Write-Host "Starting $serial and Chrome with http://127.0.0.1:8000/api/v1/masar"
Start-Process -FilePath powershell.exe -WorkingDirectory $front -ArgumentList (
    "-NoProfile -NoExit -Command flutter.bat run --no-pub -d $serial $preset"
)
flutter.bat run --no-pub -d chrome --web-hostname=127.0.0.1 --web-port=8080 --no-web-resources-cdn $preset "--dart-define=GOOGLE_MAPS_WEB_KEY=$env:GOOGLE_MAPS_WEB_KEY"
Assert-MasarSuccess 'Flutter Chrome'
