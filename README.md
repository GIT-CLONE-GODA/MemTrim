# MemTrim

A lightweight Windows memory optimization tool that trims working sets across all running processes and flushes the modified and standby memory lists — all triggered with a single double-click, no Admin prompt after first install.

---

## How It Works

On first run, MemTrim installs itself by:
1. Creating a PowerShell payload at `C:\ProgramData\PcBoost\BoostPayload.ps1`
2. Registering a scheduled task (`PcBoostAll`) that runs the payload as `SYSTEM`
3. Granting all users permission to trigger the task without needing Admin rights

On every subsequent run, it simply fires the already-installed task and exits — no UAC prompt, no delay.

The payload performs three operations in sequence:

| Step | API | Effect |
|------|-----|--------|
| Working set trim | `EmptyWorkingSet` (psapi.dll) | Evicts idle process memory pages to the standby list |
| Modified list flush | `NtSetSystemInformation(80, 3)` | Writes modified pages to disk, moves them to standby |
| Standby list purge | `NtSetSystemInformation(80, 4)` | Clears standby list, returning pages to free memory |

---

## Usage

**First run** — right-click and run as Administrator (one time only for installation):
```
boost.bat
```

**Every subsequent run** — just double-click. No Admin required:
```
boost.bat
```

---

## Requirements

- Windows 10 or Windows 11
- PowerShell 5.1+ (built into Windows, no install needed)
- Administrator rights once for installation

---

## Installation Details

| Item | Path |
|------|------|
| Payload script | `C:\ProgramData\PcBoost\BoostPayload.ps1` |
| Scheduled task | `PcBoostAll` (Task Scheduler root folder) |

To uninstall, delete the scheduled task and the payload folder:
```batch
schtasks /delete /tn "PcBoostAll" /f
rmdir /s /q "C:\ProgramData\PcBoost"
```

---

## License

MIT
