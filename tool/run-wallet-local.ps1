# Windows PowerShell 5.1. Run after pulling the Flutter project's main branch.
# This updates only local delivery_system. Back up first and stop all old writers.
$ErrorActionPreference = 'Stop'
$front = Split-Path -Parent $PSScriptRoot
$back = 'D:\Delivery_system_backend_fork'
$adb = 'D:\Android\Sdk\platform-tools\adb.exe'
$emulator = 'D:\Android\Sdk\emulator\emulator.exe'
$api = 'http://127.0.0.1:8000/api/v1/masar'
$web = 'http://127.0.0.1:8080'
if (Test-Path 'C:\xampp\php\php.exe') { $env:Path = "C:\xampp\php;$env:Path" }

function Get-MasarEmulator {
    # Only target an Android emulator, never a connected physical phone.
    foreach ($line in (& $adb devices)) {
        if ($line -match '^(emulator-\d+)\s+(device|offline)\s*$') { return $Matches[1] }
    }
}
function Assert-MasarSuccess([string]$step) {
    if ($LASTEXITCODE -ne 0) { throw "$step failed (exit $LASTEXITCODE)." }
}

Set-Location -LiteralPath $front
if ((git branch --show-current) -ne 'main') { throw 'Flutter must be on main.' }
Get-Command php.exe,flutter.bat,$adb -ErrorAction Stop | Out-Null
foreach ($listener in [Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners()) {
    if ($listener.Port -in 8000,8080) { throw "Stop the previous server on port $($listener.Port) first." }
}
& $adb start-server
Assert-MasarSuccess 'ADB'
$serial = Get-MasarEmulator
if (!$serial) {
    $avd = & $emulator -list-avds | Select-Object -First 1
    if (!$avd) { throw 'Create an Android virtual device first.' }
    Start-Process -FilePath $emulator -ArgumentList "-avd $avd"
}

Set-Location -LiteralPath $back
if ((git branch --show-current) -ne 'main') { throw 'Laravel must be on main.' }
# Use the confirmed backend repository even on PCs with the original fork as origin.
git pull --ff-only https://github.com/Mosavi87/Delivery_system_backend_fork.git main
Assert-MasarSuccess 'Laravel update'
if (!(Test-Path 'vendor\autoload.php')) { throw 'Install Laravel dependencies with composer install first.' }
$limit = (Get-Date).AddMinutes(5)
do {
    if (!$serial) { $serial = Get-MasarEmulator }
    if ($serial -and ((& $adb -s $serial shell getprop sys.boot_completed) -eq '1')) { break }
    if ((Get-Date) -gt $limit) { throw 'Emulator did not boot within five minutes.' }
    Start-Sleep -Seconds 2
} while ($true)
& $adb -s $serial reverse tcp:8000 tcp:8000
Assert-MasarSuccess 'Android API connection'

# Ignore cached server config without rewriting .env or deleting any shared cache.
$env:APP_CONFIG_CACHE = "bootstrap/cache/wallet-local-$PID-config.php"
$env:APP_ROUTES_CACHE = "bootstrap/cache/wallet-local-$PID-routes.php"
$env:CACHE_DRIVER = 'file'
$env:APP_DEBUG = 'false'
if ((Test-Path $env:APP_CONFIG_CACHE) -or (Test-Path $env:APP_ROUTES_CACHE)) { throw 'Unexpected cache file.' }
# Validate both configured and connected database names before running this one migration.
@'
<?php
require getcwd().'/vendor/autoload.php';
$app = require getcwd().'/bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();
$c = config('database.connections.'.config('database.default'));
if (!$app->environment('local') || $c['driver'] !== 'mysql' || $c['database'] !== 'delivery_system'
    || !in_array($c['host'], ['127.0.0.1','localhost','::1'], true)
    || !empty($c['read']) || !empty($c['write']) || !empty($c['url']) || !empty($c['unix_socket'])) {
    echo "Requires local MySQL delivery_system on this PC.\n";
    exit(1);
}
$db = $app['db']->connection();
$check = $db->selectOne('SELECT DATABASE() AS db, @@foreign_key_checks AS fk');
if ($check->db !== 'delivery_system' || !$check->fk ||
    $db->table('information_schema.tables')->where('table_schema','delivery_system')
       ->whereIn('table_name',['users','masar_merchant_applications','masar_booking_requests'])
       ->where('engine','InnoDB')->count() !== 3) {
    echo "Check database, InnoDB, foreign keys and earlier Masar migrations.\n";
    exit(1);
}
echo "LOCAL_WALLET_DB_OK\n";
'@ | php.exe | Tee-Object -Variable result
Assert-MasarSuccess 'Local database check'
if ($result -notcontains 'LOCAL_WALLET_DB_OK') { throw 'Local database was not verified.' }
php.exe artisan migrate --path=database/migrations/2026_12_30_000001_create_masar_wallets.php
Assert-MasarSuccess 'Wallet migration'

# The existing launcher checks local rates, API readiness and CORS before serving Flutter.
Set-Location -LiteralPath $front
$env:MASAR_BACKEND_DIR = $back
flutter.bat pub get
Assert-MasarSuccess 'Flutter dependencies'
$server = Start-Process -FilePath cmd.exe -WorkingDirectory $front -ArgumentList '/d /c tool\run-local.cmd 127.0.0.1 8000 8080' -PassThru
$limit = (Get-Date).AddMinutes(5)
do {
    if ($server.HasExited) { throw 'Web launcher stopped. Check tool\run-local.cmd and local rates.' }
    try {
        $response = Invoke-WebRequest -Uri $web -UseBasicParsing -TimeoutSec 3
        if ($response.StatusCode -eq 200) { break }
    } catch { Start-Sleep -Seconds 2 }
    if ((Get-Date) -gt $limit) { throw 'Web server timed out. Check the Flutter window.' }
} while ($true)
try { Start-Process chrome.exe -ArgumentList $web } catch { Start-Process $web }
Write-Host "Opening Masar on $serial and $web using $api"
flutter.bat run -d $serial "--dart-define=API_BASE_URL=$api" --dart-define=REGISTRATION_PATH=/register --dart-define=MASAR_AI_URL=https://masar-shipping-ai.devpro0313.workers.dev
Assert-MasarSuccess 'Flutter Android'
