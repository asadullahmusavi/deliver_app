# Start the hosted-API app for testing on a trusted private network.
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Net.IPAddress]$Address,
    [ValidateRange(1, 65535)]
    [int]$Port = 8080
)

$ErrorActionPreference = 'Stop'
$ip = $Address.IPAddressToString
if ($Address.AddressFamily -ne [System.Net.Sockets.AddressFamily]::InterNetwork -or
    $ip -notmatch '^(10\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[01])\.)') {
    throw 'Specify a private IPv4 address from ipconfig.'
}

$local = Get-NetIPAddress -AddressFamily IPv4 -AddressState Preferred
if ($ip -notin $local.IPAddress) {
    throw "This PC does not have $ip. Check ipconfig and pass your current Wi-Fi or Ethernet address."
}

$listeners = [System.Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners()
if ($listeners | Where-Object { $_.Port -eq $Port -and $_.Address.ToString() -in @($ip, '0.0.0.0', '::') }) {
    throw "Port $Port is busy. Stop your previous server with Ctrl+C or specify another -Port."
}

Push-Location -LiteralPath (Split-Path -Parent $PSScriptRoot)
try {
    Write-Host "Once Flutter is ready, open http://${ip}:$Port on this network. Press Ctrl+C to stop."
    flutter run -d web-server "--web-hostname=$ip" "--web-port=$Port" '--dart-define=MASAR_AI_URL=https://masar-shipping-ai.devpro0313.workers.dev'
    if ($LASTEXITCODE -ne 0) { throw "Flutter exited with code $LASTEXITCODE." }
} finally {
    Pop-Location
}
