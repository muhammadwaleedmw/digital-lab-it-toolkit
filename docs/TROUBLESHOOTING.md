# Basic Troubleshooting Workflow

This guide describes a simple first-line workflow for Windows support.

## 1. Identify the problem

Ask:

- What is not working?
- When did it last work normally?
- What changed recently?
- Is the issue affecting one device or several?
- Is the problem constant or intermittent?

## 2. Gather system information

Run:

```powershell
.\scripts\Get-SystemInfo.ps1
```

Check the Windows version, hardware model, memory, and uptime.

## 3. Check storage

Run:

```powershell
.\scripts\Get-DiskHealth.ps1
```

Very low free space can cause updates, applications, and Windows itself to behave poorly.

## 4. Check networking

Run:

```powershell
.\scripts\Test-NetworkHealth.ps1
```

The results can help distinguish between:

- Local adapter problems
- Router/gateway problems
- ISP/internet problems
- DNS problems

## 5. Check Windows services

Run:

```powershell
.\scripts\Test-WindowsServices.ps1
```

Do not automatically start or modify services without understanding why they are stopped.

## 6. Generate a report

Run:

```powershell
.\scripts\Get-PCHealthReport.ps1
```

Review the generated report before sharing it. Remove any information you do not want to disclose publicly.

## Good support practice

- Change one thing at a time.
- Record what you changed.
- Keep backups.
- Avoid destructive commands unless necessary.
- Get authorization before working on someone else's system.
