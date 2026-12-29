# Start the hosted-API app for testing on a trusted private network.
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Net.IPAddress]$Address,
    [ValidateRange(1, 65535)]
    [int]$Port = 8080,
    [switch]$Demo,
    [switch]$SkipApiCheck
)

$ErrorActionPreference = 'Stop'
$ip = $Address.IPAddressToString
if ($Address.AddressFamily -ne [System.Net.Sockets.AddressFamily]::InterNetwork -or
    $ip -notmatch '^(10\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[01])\.)') {
    throw 'Specify a private IPv4 address from ipconfig.'
}

$local = [System.Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces() |
    Where-Object { $_.OperationalStatus -eq 'Up' } |
    ForEach-Object { $_.GetIPProperties().UnicastAddresses } |
    ForEach-Object { $_.Address.IPAddressToString }
if ($ip -notin $local) {
    throw "This PC does not have $ip. Check ipconfig and pass your current Wi-Fi or Ethernet address."
}

$listeners = [System.Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners()
if ($listeners | Where-Object { $_.Port -eq $Port -and $_.Address.ToString() -in @($ip, '0.0.0.0', '::') }) {
    throw "Port $Port is busy. Stop your previous server with Ctrl+C or specify another -Port."
}

Push-Location -LiteralPath (Split-Path -Parent $PSScriptRoot)
try {
    $flags = @('--no-web-resources-cdn', '--dart-define=MASAR_AI_URL=https://masar-shipping-ai.devpro0313.workers.dev')
    if ($env:GOOGLE_MAPS_WEB_KEY) {
        $flags += "--dart-define=GOOGLE_MAPS_WEB_KEY=$env:GOOGLE_MAPS_WEB_KEY"
    }
    if ($Demo) {
        $flags += '--dart-define=MASAR_DEMO=true'
        Write-Host 'Demo mode. Only sample shipments are available.'
    } elseif (-not $SkipApiCheck) {
        $url = 'https://api.mshwaar.cloud/api/v1/masar/capabilities'
        $origin = "http://${ip}:$Port"
        try {
            $response = Invoke-WebRequest -UseBasicParsing -Uri $url -Headers @{ Origin = $origin; Accept = 'application/json' } -TimeoutSec 8 -MaximumRedirection 0
            $options = $response.Content | ConvertFrom-Json
            if ($options.registration -isnot [bool]) { throw 'Unexpected API response.' }
            if (@($response.Headers['Access-Control-Allow-Origin']) -notcontains '*' -and
                @($response.Headers['Access-Control-Allow-Origin']) -notcontains $origin) {
                Write-Warning "The API has not allowed browser requests from $origin."
            }
            Write-Host "Using hosted API at api.mshwaar.cloud. Registration enabled = $($options.registration)."
            if ($options.cash_booking -eq 'pending_review') {
                Write-Host 'Hosted checkout reports cash requests for staff review.'
            } else {
                Write-Warning 'Hosted checkout update unconfirmed. If booking is paused, deploy backend main on the API server. Updating this PC only changes local files.'
            }
        } catch {
            Write-Warning "Cannot verify $url ($($_.Exception.Message)). Starting the web app anyway. For sample data, restart with -Demo."
        }
    }
    Write-Host "Once Flutter is ready, open http://${ip}:$Port on this network. Press Ctrl+C to stop."
    flutter run -d web-server "--web-hostname=$ip" "--web-port=$Port" @flags
    if ($LASTEXITCODE -ne 0) { throw "Flutter exited with code $LASTEXITCODE." }
} finally {
    Pop-Location
}
