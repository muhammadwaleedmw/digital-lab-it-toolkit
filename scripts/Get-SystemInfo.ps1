<#
.SYNOPSIS
    Displays useful Windows system information.

.DESCRIPTION
    Collects basic read-only hardware and operating system information
    commonly needed during first-line IT support.
#>

$ErrorActionPreference = "SilentlyContinue"

Write-Host "=== Digital Lab IT Toolkit - System Information ===" -ForegroundColor Cyan
Write-Host ""

$computer = Get-CimInstance Win32_ComputerSystem
$os = Get-CimInstance Win32_OperatingSystem
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
$bios = Get-CimInstance Win32_BIOS

$uptime = (Get-Date) - $os.LastBootUpTime
$ramGB = [math]::Round($computer.TotalPhysicalMemory / 1GB, 2)

[PSCustomObject]@{
    ComputerName = $env:COMPUTERNAME
    Manufacturer = $computer.Manufacturer
    Model        = $computer.Model
    Windows      = $os.Caption
    Version      = $os.Version
    Build        = $os.BuildNumber
    Architecture = $os.OSArchitecture
    CPU          = $cpu.Name
    RAM_GB       = $ramGB
    BIOSVersion  = ($bios.SMBIOSBIOSVersion -join ", ")
    LastBoot     = $os.LastBootUpTime
    Uptime       = "{0}d {1}h {2}m" -f $uptime.Days, $uptime.Hours, $uptime.Minutes
} | Format-List
