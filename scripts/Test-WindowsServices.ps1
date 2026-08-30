<#
.SYNOPSIS
    Checks several Windows services commonly involved in IT support.
#>

$servicesToCheck = @(
    "Dhcp",
    "Dnscache",
    "WlanSvc",
    "BITS",
    "wuauserv",
    "Winmgmt",
    "EventLog"
)

Write-Host "=== Digital Lab IT Toolkit - Windows Service Check ===" -ForegroundColor Cyan
Write-Host ""

$results = foreach ($serviceName in $servicesToCheck) {
    $service = Get-Service -Name $serviceName -ErrorAction SilentlyContinue

    if ($service) {
        [PSCustomObject]@{
            Service = $service.Name
            DisplayName = $service.DisplayName
            Status = $service.Status
            StartType = $service.StartType
        }
    } else {
        [PSCustomObject]@{
            Service = $serviceName
            DisplayName = "Not found"
            Status = "Unknown"
            StartType = "Unknown"
        }
    }
}

$results | Format-Table -AutoSize

Write-Host "`nNote: A stopped service is not automatically a fault." -ForegroundColor Yellow
Write-Host "Some Windows services start only when required."
