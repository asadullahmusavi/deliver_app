@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "MASAR_HOST=%~1"
if not defined MASAR_HOST set "MASAR_HOST=127.0.0.1"
if not defined MASAR_BACKEND_DIR set "MASAR_BACKEND_DIR=D:\Delivery_system_backend_fork"
set "APP_DEBUG=false"
rem Usage: run-local.cmd [private-ip] [api-port] [web-port] [api-only].
rem In api-only mode the PowerShell launcher manages both Flutter clients.
set "MASAR_RATE_OPTION="
if /i "%~4"=="api-only" set "MASAR_RATE_OPTION=--allow-empty"
set "MASAR_API_PORT=%~2"
if not defined MASAR_API_PORT set "MASAR_API_PORT=8000"
set "MASAR_WEB_PORT=%~3"
if not defined MASAR_WEB_PORT if "%MASAR_API_PORT%"=="8080" set "MASAR_WEB_PORT=8081"
if not defined MASAR_WEB_PORT set "MASAR_WEB_PORT=8080"

rem Check the address before binding either service. Never use another running API.
powershell.exe -NoProfile -NonInteractive -Command ^
  "$ErrorActionPreference='Stop'; $ip=$env:MASAR_HOST;" ^
  "if ($env:MASAR_API_PORT -notmatch '^[1-9][0-9]{0,4}$' -or [int]$env:MASAR_API_PORT -gt 65535) { throw 'Use an API port between 1 and 65535.' };" ^
  "if ($env:MASAR_WEB_PORT -notmatch '^[1-9][0-9]{0,4}$' -or [int]$env:MASAR_WEB_PORT -gt 65535 -or $env:MASAR_WEB_PORT -eq $env:MASAR_API_PORT) { throw 'Choose a different web port between 1 and 65535.' };" ^
  "if ($ip -ne '127.0.0.1' -and $ip -notmatch '^(10\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[01])\.)') { throw 'Use loopback or a private LAN IPv4 address.' };" ^
  "$local=[Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces() | Where-Object OperationalStatus -eq 'Up' | ForEach-Object { $_.GetIPProperties().UnicastAddresses.Address.IPAddressToString };" ^
  "if ($ip -notin $local) { throw 'Use an address assigned to this PC. Check ipconfig.' };" ^
  "$ports=[Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners();" ^
  "foreach ($entry in $ports) { if (($entry.Port -eq [int]$env:MASAR_API_PORT -or $entry.Port -eq [int]$env:MASAR_WEB_PORT) -and $entry.Address.ToString() -in $ip,'0.0.0.0','::') { throw ('Port '+$entry.Port+' is busy. Stop the previous server with Ctrl+C first.') } }"
if errorlevel 1 exit /b 1

where.exe php.exe >nul 2>&1
if errorlevel 1 if exist "C:\xampp\php\php.exe" set "PATH=C:\xampp\php;%PATH%"
where.exe php.exe >nul 2>&1 || (echo PHP is required. Add php.exe to PATH. & exit /b 1)
where.exe flutter.bat >nul 2>&1 || (echo Add Flutter to PATH. & exit /b 1)
if not exist "%MASAR_BACKEND_DIR%\artisan" (
  echo Laravel missing. Set MASAR_BACKEND_DIR to the backend folder.
  exit /b 1
)
pushd "%MASAR_BACKEND_DIR%" || exit /b 1
rem Only the preflight and Laravel inherit these settings. Laravel resolves
rem relative cache paths from its project root, including on Windows.
setlocal
set "CACHE_DRIVER=file"
set "PHP_INI_SCAN_DIR=%PHP_INI_SCAN_DIR%;%~dp0masar-php"
set "APP_ROUTES_CACHE=bootstrap/cache/masar-local-routes-%RANDOM%-%RANDOM%.php"
set "APP_CONFIG_CACHE=bootstrap/cache/masar-local-%RANDOM%-%RANDOM%.php"
if exist "%APP_CONFIG_CACHE%" (
  echo Local configuration path already exists. Run the launcher again.
  popd
  exit /b 1
)
php.exe "%~dp0check-local-rates.php" --check-cache %MASAR_RATE_OPTION%
if errorlevel 1 (
  popd
  exit /b 1
)
echo Starting local Laravel on http://%MASAR_HOST%:%MASAR_API_PORT%. Use test accounts only.
start "Masar local API" php.exe artisan serve --no-reload --host=%MASAR_HOST% --port=%MASAR_API_PORT%
endlocal
popd
set "MASAR_API=http://%MASAR_HOST%:%MASAR_API_PORT%/api/v1/masar"
set "MASAR_WEB=http://%MASAR_HOST%:%MASAR_WEB_PORT%"
powershell.exe -NoProfile -NonInteractive -Command ^
  "$ErrorActionPreference='Stop'; $headers=@{Origin=$env:MASAR_WEB; Accept='application/json'};" ^
  "for ($i=0; $i -lt 12; $i++) { try { $r=Invoke-WebRequest -UseBasicParsing -Uri ($env:MASAR_API+'/capabilities') -Headers $headers -TimeoutSec 2 -MaximumRedirection 0 } catch { Start-Sleep -Milliseconds 500; continue };" ^
  "$options=$r.Content | ConvertFrom-Json; if ($options.registration -isnot [bool]) { throw 'Unexpected response from the local Masar API.' };" ^
  "Write-Host 'Local testing uses the delivery_system database on this PC.';" ^
  "if ($options.cash_booking -ne 'pending_review') { throw 'Local checkout is unverified. Stop the Laravel window, update Delivery_system_backend_fork from Mosavi87 main and retry.' };" ^
  "Write-Host ('Verified local cash checkout (pending_review) at '+$env:MASAR_API);" ^
  "if ($r.Headers['Access-Control-Allow-Origin'] -notin '*',$env:MASAR_WEB) { throw 'Laravel CORS must allow the local app origin.' }; exit 0 }; throw 'Local API did not start. Check the Laravel window.'"
if errorlevel 1 exit /b 1

if /i "%~4"=="api-only" exit /b 0
pushd "%~dp0.." || exit /b 1
echo Open %MASAR_WEB% when Flutter is ready. Press Ctrl+C in each window to stop.
call flutter.bat run -d web-server --web-hostname=%MASAR_HOST% --web-port=%MASAR_WEB_PORT% --no-web-resources-cdn "--dart-define=GOOGLE_MAPS_WEB_KEY=%GOOGLE_MAPS_WEB_KEY%" "--dart-define=API_BASE_URL=%MASAR_API%" --dart-define=REGISTRATION_PATH=/register --dart-define=MASAR_AI_URL=https://masar-shipping-ai.devpro0313.workers.dev
set "result=%ERRORLEVEL%"
popd
exit /b %result%
