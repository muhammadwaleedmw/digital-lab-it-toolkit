<#
.SYNOPSIS
    Performs read-only Wi-Fi and network diagnostics on Windows.

.DESCRIPTION
    Displays Wi-Fi adapter status, connection information, IPv4 configuration,
    DNS servers, gateway reachability, internet reachability, and DNS resolution.

    This script does not read or display saved Wi-Fi passwords.

.NOTES
    Part of Digital Lab IT Toolkit.
#>

$ErrorActionPreference = "SilentlyContinue"

function Write-Status {
    param(
        [string]$Label,
        [bool]$Success
    )

    if ($Success) {
        Write-Host ("{0}: PASS" -f $Label) -ForegroundColor Green
    }
    else {
        Write-Host ("{0}: FAIL" -f $Label) -ForegroundColor Red
    }
}

function Get-WlanValue {
    param(
        [string[]]$Lines,
        [string]$Key
    )

    $match = $Lines | Where-Object {
        $_ -match "^\s*$([regex]::Escape($Key))\s*:\s*(.+)$"
    } | Select-Object -First 1

    if ($match -and $match -match ":\s*(.+)$") {
        return $Matches[1].Trim()
    }

    return $null
}

Write-Host "=== Digital Lab IT Toolkit - Wi-Fi Health ===" -ForegroundColor Cyan
Write-Host ""

$wifiAdapters = Get-NetAdapter | Where-Object {
    $_.InterfaceDescription -match "Wireless|Wi-Fi|802\.11|WLAN" -or
    $_.Name -match "Wi-Fi|Wireless|WLAN"
}

if (-not $wifiAdapters) {
    Write-Host "No Wi-Fi adapter was detected." -ForegroundColor Red
    Write-Host "Check Device Manager to confirm that the wireless adapter is installed and enabled."
    exit 1
}

Write-Host "Wi-Fi adapters:" -ForegroundColor Yellow
$wifiAdapters |
    Select-Object Name, InterfaceDescription, Status, LinkSpeed, MacAddress |
    Format-Table -AutoSize

$activeWifi = $wifiAdapters |
    Where-Object Status -eq "Up" |
    Select-Object -First 1

if (-not $activeWifi) {
    Write-Host "`nA Wi-Fi adapter exists, but none are currently connected." -ForegroundColor Yellow
    Write-Host "Connect to a wireless network and run the script again for full diagnostics."
    exit 0
}

$wlanLines = netsh wlan show interfaces 2>$null

Write-Host "`nWireless connection:" -ForegroundColor Yellow

$ssid = Get-WlanValue -Lines $wlanLines -Key "SSID"
$bssid = Get-WlanValue -Lines $wlanLines -Key "BSSID"
$signal = Get-WlanValue -Lines $wlanLines -Key "Signal"
$radioType = Get-WlanValue -Lines $wlanLines -Key "Radio type"
$channel = Get-WlanValue -Lines $wlanLines -Key "Channel"
$receiveRate = Get-WlanValue -Lines $wlanLines -Key "Receive rate (Mbps)"
$transmitRate = Get-WlanValue -Lines $wlanLines -Key "Transmit rate (Mbps)"
$state = Get-WlanValue -Lines $wlanLines -Key "State"

[PSCustomObject]@{
    Adapter       = $activeWifi.Name
    State         = if ($state) { $state } else { $activeWifi.Status }
    SSID          = if ($ssid) { $ssid } else { "Unavailable" }
    BSSID         = if ($bssid) { $bssid } else { "Unavailable" }
    Signal        = if ($signal) { $signal } else { "Unavailable" }
    RadioType     = if ($radioType) { $radioType } else { "Unavailable" }
    Channel       = if ($channel) { $channel } else { "Unavailable" }
    ReceiveMbps   = if ($receiveRate) { $receiveRate } else { "Unavailable" }
    TransmitMbps  = if ($transmitRate) { $transmitRate } else { "Unavailable" }
} | Format-List

$config = Get-NetIPConfiguration -InterfaceIndex $activeWifi.ifIndex

Write-Host "IP configuration:" -ForegroundColor Yellow

$ipv4 = ($config.IPv4Address.IPAddress -join ", ")
$gateway = ($config.IPv4DefaultGateway.NextHop -join ", ")
$dnsServers = ($config.DNSServer.ServerAddresses -join ", ")

[PSCustomObject]@{
    IPv4Address = if ($ipv4) { $ipv4 } else { "Unavailable" }
    Gateway     = if ($gateway) { $gateway } else { "Unavailable" }
    DNSServers  = if ($dnsServers) { $dnsServers } else { "Unavailable" }
} | Format-List

Write-Host "Connectivity tests:" -ForegroundColor Yellow

$gatewayAddress = $config.IPv4DefaultGateway.NextHop | Select-Object -First 1

$gatewayOk = $false
if ($gatewayAddress) {
    $gatewayOk = Test-Connection -ComputerName $gatewayAddress -Count 1 -Quiet
    Write-Status -Label "Gateway ($gatewayAddress)" -Success $gatewayOk
}
else {
    Write-Host "Gateway: NOT DETECTED" -ForegroundColor Red
}

$internetOk = Test-Connection -ComputerName "1.1.1.1" -Count 1 -Quiet
Write-Status -Label "Internet IP (1.1.1.1)" -Success $internetOk

$dnsOk = $false
try {
    Resolve-DnsName "example.com" -ErrorAction Stop | Out-Null
    $dnsOk = $true
}
catch {
    $dnsOk = $false
}

Write-Status -Label "DNS resolution" -Success $dnsOk

Write-Host "`nInterpretation:" -ForegroundColor Yellow

if ($gatewayOk -and $internetOk -and $dnsOk) {
    Write-Host "Basic Wi-Fi and internet connectivity look healthy." -ForegroundColor Green
}
elseif ($gatewayOk -and $internetOk -and -not $dnsOk) {
    Write-Host "Wi-Fi and internet connectivity are working, but DNS resolution may have a problem." -ForegroundColor Red
}
elseif ($gatewayOk -and -not $internetOk) {
    Write-Host "The device can reach the local gateway, but external internet connectivity may be unavailable." -ForegroundColor Red
}
elseif (-not $gatewayOk) {
    Write-Host "The device may have a local Wi-Fi, IP configuration, or router connectivity problem." -ForegroundColor Red
}

Write-Host "`nSecurity note:" -ForegroundColor Yellow
Write-Host "This script does not display or collect saved Wi-Fi passwords."
