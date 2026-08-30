# Digital Lab IT Toolkit

A practical collection of open-source IT support and diagnostic tools for Windows PCs, home networks, small offices, and technicians.

Built and maintained by **Digital lab Australia**.

## What this project does

The toolkit provides simple PowerShell utilities for common IT support tasks such as:

- Collecting Windows system information
- Checking disk health and free space
- Testing internet and DNS connectivity
- Viewing active network adapters and IP configuration
- Checking common Windows services
- Producing a basic PC health report
- Helping technicians gather troubleshooting information quickly

The goal is to make first-line diagnostics faster, repeatable, and easy to understand.

## Tools

### 1. System Information
`scripts/Get-SystemInfo.ps1`

Displays key computer information including Windows version, CPU, RAM, BIOS, device model, and uptime.

### 2. Network Diagnostics
`scripts/Test-NetworkHealth.ps1`

Tests local gateway access, DNS resolution, and external internet connectivity.

### 3. Disk Health
`scripts/Get-DiskHealth.ps1`

Shows disk model, health status where available, capacity, and free-space information.

### 4. PC Health Report
`scripts/Get-PCHealthReport.ps1`

Runs a broader system check and exports an easy-to-read text report to the user's Desktop.

### 5. Windows Service Check
`scripts/Test-WindowsServices.ps1`

Checks the status of important Windows services commonly involved in networking and updates.

## Requirements

- Windows 10 or Windows 11
- PowerShell 5.1 or PowerShell 7+
- Some hardware health information may require PowerShell to be opened as Administrator.

## How to use

1. Download or clone this repository.
2. Open PowerShell.
3. Move into the project folder.
4. Run the script you need.

Example:

```powershell
cd .\digital-lab-it-toolkit\scripts
.\Get-SystemInfo.ps1
```

If Windows blocks locally downloaded scripts, you can allow scripts for the current PowerShell session only:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

This change lasts only until that PowerShell window is closed.

## Example workflow for technicians

A simple first-line troubleshooting workflow is:

1. Run `Get-SystemInfo.ps1`
2. Run `Test-NetworkHealth.ps1`
3. Run `Get-DiskHealth.ps1`
4. Run `Get-PCHealthReport.ps1`
5. Attach the generated report to your support ticket

## Roadmap

Planned additions include:

- Wi-Fi signal diagnostics
- Printer troubleshooting
- Windows Update diagnostics
- SMART storage reporting
- Local network device discovery
- Event Viewer summary
- Backup status checking
- Home Assistant and homelab monitoring utilities
- Cross-platform Linux diagnostic scripts

## Contributing

Contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

Please open an issue before making a large change so the approach can be discussed first.

## Security

These tools are intended for legitimate troubleshooting on computers and networks you own or are authorized to support.

Please do not submit passwords, API keys, customer information, IP addresses, or other sensitive information in public GitHub issues.

See [SECURITY.md](SECURITY.md).

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE).

## Disclaimer

These scripts are provided as-is. Review scripts before running them in production environments. Always maintain current backups before making system changes.
