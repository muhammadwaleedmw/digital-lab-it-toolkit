<#
.SYNOPSIS
    Displays physical disk and volume information.
#>

$ErrorActionPreference = "SilentlyContinue"

Write-Host "=== Digital Lab IT Toolkit - Disk Health ===" -ForegroundColor Cyan
Write-Host ""

Write-Host "Physical disks:" -ForegroundColor Yellow
Get-PhysicalDisk |
    Select-Object FriendlyName,
                  MediaType,
                  HealthStatus,
                  OperationalStatus,
                  @{N="SizeGB";E={[math]::Round($_.Size / 1GB, 1)}} |
    Format-Table -AutoSize

Write-Host "`nVolumes:" -ForegroundColor Yellow
Get-Volume |
    Where-Object DriveLetter |
    Select-Object DriveLetter,
                  FileSystemLabel,
                  FileSystem,
                  HealthStatus,
                  @{N="SizeGB";E={[math]::Round($_.Size / 1GB, 1)}},
                  @{N="FreeGB";E={[math]::Round($_.SizeRemaining / 1GB, 1)}},
                  @{N="FreePercent";E={
                    if ($_.Size -gt 0) {
                        [math]::Round(($_.SizeRemaining / $_.Size) * 100, 1)
                    }
                  }} |
    Sort-Object DriveLetter |
    Format-Table -AutoSize

Write-Host "`nVolumes below 15% free space:" -ForegroundColor Yellow
$lowSpace = Get-Volume | Where-Object {
    $_.DriveLetter -and $_.Size -gt 0 -and (($_.SizeRemaining / $_.Size) * 100) -lt 15
}

if ($lowSpace) {
    $lowSpace | Select-Object DriveLetter,
        @{N="FreePercent";E={[math]::Round(($_.SizeRemaining / $_.Size) * 100, 1)}} |
        Format-Table -AutoSize
} else {
    Write-Host "None detected." -ForegroundColor Green
}
