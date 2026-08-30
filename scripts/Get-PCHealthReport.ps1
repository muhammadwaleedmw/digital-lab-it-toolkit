<#
.SYNOPSIS
    Generates a basic Windows PC health report on the current user's Desktop.

.DESCRIPTION
    Read-only diagnostics. The report intentionally avoids collecting passwords,
    browser history, documents, or other user content.
#>

$ErrorActionPreference = "SilentlyContinue"

$desktop = [Environment]::GetFolderPath("Desktop")
$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$reportPath = Join-Path $desktop "DigitalLab-PC-Health-$timestamp.txt"

$computer = Get-CimInstance Win32_ComputerSystem
$os = Get-CimInstance Win32_OperatingSystem
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
$bios = Get-CimInstance Win32_BIOS
$uptime = (Get-Date) - $os.LastBootUpTime

$report = New-Object System.Collections.Generic.List[string]

$report.Add("DIGITAL LAB IT TOOLKIT - PC HEALTH REPORT")
$report.Add("=" * 55)
$report.Add("Generated: $(Get-Date)")
$report.Add("")
$report.Add("SYSTEM")
$report.Add("-" * 55)
$report.Add("Computer Name: $env:COMPUTERNAME")
$report.Add("Manufacturer: $($computer.Manufacturer)")
$report.Add("Model: $($computer.Model)")
$report.Add("Windows: $($os.Caption)")
$report.Add("Version: $($os.Version)")
$report.Add("Build: $($os.BuildNumber)")
$report.Add("CPU: $($cpu.Name)")
$report.Add("RAM: $([math]::Round($computer.TotalPhysicalMemory / 1GB, 2)) GB")
$report.Add("BIOS: $(($bios.SMBIOSBIOSVersion -join ', '))")
$report.Add("Uptime: $($uptime.Days)d $($uptime.Hours)h $($uptime.Minutes)m")
$report.Add("")

$report.Add("DISK SPACE")
$report.Add("-" * 55)
foreach ($volume in Get-Volume | Where-Object DriveLetter) {
    $freePercent = if ($volume.Size -gt 0) {
        [math]::Round(($volume.SizeRemaining / $volume.Size) * 100, 1)
    } else { 0 }

    $report.Add(("{0}:  Size={1} GB  Free={2} GB  Free%={3}" -f
        $volume.DriveLetter,
        [math]::Round($volume.Size / 1GB, 1),
        [math]::Round($volume.SizeRemaining / 1GB, 1),
        $freePercent))
}
$report.Add("")

$report.Add("NETWORK")
$report.Add("-" * 55)
foreach ($config in Get-NetIPConfiguration | Where-Object { $_.NetAdapter.Status -eq "Up" }) {
    $report.Add("Adapter: $($config.InterfaceAlias)")
    $report.Add("IPv4: $(($config.IPv4Address.IPAddress -join ', '))")
    $report.Add("Gateway: $(($config.IPv4DefaultGateway.NextHop -join ', '))")
    $report.Add("DNS: $(($config.DNSServer.ServerAddresses -join ', '))")
    $report.Add("")
}

$report.Add("CONNECTIVITY")
$report.Add("-" * 55)

$gateway = (Get-NetIPConfiguration |
    Where-Object { $_.IPv4DefaultGateway -ne $null } |
    Select-Object -First 1).IPv4DefaultGateway.NextHop

if ($gateway) {
    $gatewayResult = Test-Connection -ComputerName $gateway -Count 1 -Quiet
    $report.Add("Gateway reachable: $gatewayResult")
} else {
    $report.Add("Gateway reachable: No gateway detected")
}

$internetResult = Test-Connection -ComputerName "1.1.1.1" -Count 1 -Quiet
$report.Add("Internet IP reachable: $internetResult")

try {
    Resolve-DnsName "example.com" -ErrorAction Stop | Out-Null
    $report.Add("DNS resolution: True")
} catch {
    $report.Add("DNS resolution: False")
}

$report.Add("")
$report.Add("IMPORTANT")
$report.Add("-" * 55)
$report.Add("This report is a first-line diagnostic summary only.")
$report.Add("Review findings before making system changes.")

$report | Set-Content -Path $reportPath -Encoding UTF8

Write-Host "Health report created:" -ForegroundColor Green
Write-Host $reportPath
