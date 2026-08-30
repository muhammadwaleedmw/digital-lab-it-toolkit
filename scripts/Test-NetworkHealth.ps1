<#
.SYNOPSIS
    Performs simple read-only network health checks.
#>

$ErrorActionPreference = "SilentlyContinue"

Write-Host "=== Digital Lab IT Toolkit - Network Health ===" -ForegroundColor Cyan
Write-Host ""

$activeAdapters = Get-NetAdapter | Where-Object Status -eq "Up"

Write-Host "Active network adapters:" -ForegroundColor Yellow
$activeAdapters | Select-Object Name, InterfaceDescription, LinkSpeed | Format-Table -AutoSize

Write-Host "`nIP configuration:" -ForegroundColor Yellow
Get-NetIPConfiguration |
    Where-Object { $_.NetAdapter.Status -eq "Up" } |
    Select-Object InterfaceAlias,
                  @{N="IPv4";E={$_.IPv4Address.IPAddress}},
                  @{N="Gateway";E={$_.IPv4DefaultGateway.NextHop}},
                  @{N="DNS";E={($_.DNSServer.ServerAddresses -join ", ")}} |
    Format-Table -AutoSize

$gateway = (Get-NetIPConfiguration |
    Where-Object { $_.IPv4DefaultGateway -ne $null } |
    Select-Object -First 1).IPv4DefaultGateway.NextHop

Write-Host "`nConnectivity tests:" -ForegroundColor Yellow

if ($gateway) {
    $gatewayOk = Test-Connection -ComputerName $gateway -Count 1 -Quiet
    Write-Host ("Gateway ({0}): {1}" -f $gateway, $(if ($gatewayOk) {"PASS"} else {"FAIL"}))
} else {
    Write-Host "Gateway: NOT DETECTED"
}

$internetOk = Test-Connection -ComputerName "1.1.1.1" -Count 1 -Quiet
Write-Host ("Internet IP test (1.1.1.1): {0}" -f $(if ($internetOk) {"PASS"} else {"FAIL"}))

try {
    Resolve-DnsName "example.com" -ErrorAction Stop | Out-Null
    $dnsOk = $true
} catch {
    $dnsOk = $false
}

Write-Host ("DNS resolution (example.com): {0}" -f $(if ($dnsOk) {"PASS"} else {"FAIL"}))

Write-Host "`nInterpretation:" -ForegroundColor Yellow
if ($gatewayOk -and $internetOk -and $dnsOk) {
    Write-Host "Basic network connectivity looks healthy." -ForegroundColor Green
} elseif ($gatewayOk -and $internetOk -and -not $dnsOk) {
    Write-Host "Internet is reachable, but DNS may have a problem." -ForegroundColor Red
} elseif ($gatewayOk -and -not $internetOk) {
    Write-Host "Local network is reachable, but internet connectivity may be unavailable." -ForegroundColor Red
} else {
    Write-Host "Check the local adapter, Wi-Fi/Ethernet connection, router, and IP configuration." -ForegroundColor Red
}
