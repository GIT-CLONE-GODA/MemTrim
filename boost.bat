@echo off
setlocal

:: Configuration
set "TASK_NAME=PcBoostAll"
set "INSTALL_DIR=C:\ProgramData\PcBoost"
set "PAYLOAD_PATH=%INSTALL_DIR%\BoostPayload.ps1"

:: 1. Try to run the task without Admin
schtasks /run /tn "%TASK_NAME%" >nul 2>&1
if %errorlevel% equ 0 (
    echo [+] Memory boost triggered successfully.
    exit /b 0
)

echo [*] Task not found or access denied. Requesting Admin to install...

:: 2. Check for Admin rights
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:: 3. Installation Logic (Runs as Admin)
if not exist "%INSTALL_DIR%" mkdir "%INSTALL_DIR%"

:: 4. Write the BoostPayload content to the system folder
echo [*] Deploying embedded payload...
(
echo #Requires -RunAsAdministrator
echo Add-Type -TypeDefinition @"
echo using System;
echo using System.Diagnostics;
echo using System.Runtime.InteropServices;
echo public class PcBoost {
echo     [DllImport("kernel32.dll", SetLastError = true^)] public static extern IntPtr OpenProcess(uint dwAccess, bool bInherit, int dwPid^);
echo     [DllImport("kernel32.dll", SetLastError = true^)] public static extern bool CloseHandle(IntPtr hObject^);
echo     [DllImport("psapi.dll", SetLastError = true^)] public static extern bool EmptyWorkingSet(IntPtr hProcess^);
echo     [DllImport("ntdll.dll"^)] public static extern uint NtSetSystemInformation(int SystemInformationClass, IntPtr SystemInformation, int SystemInformationLength^);
echo     const uint PROCESS_QUERY_INFORMATION = 0x0400; const uint PROCESS_SET_QUOTA = 0x0100;
echo     const int SystemMemoryListInformation = 80; const int MemoryFlushModifiedList = 3; const int MemoryPurgeStandbyList = 4;
echo     public static int TrimAllWorkingSets(^) {
echo         int trimmed = 0; foreach (Process proc in Process.GetProcesses(^)^) {
echo             try { IntPtr hProc = OpenProcess(PROCESS_QUERY_INFORMATION ^| PROCESS_SET_QUOTA, false, proc.Id^); if (hProc != IntPtr.Zero^) { if (EmptyWorkingSet(hProc^)^) trimmed++; CloseHandle(hProc^); } } catch {}
echo         } return trimmed;
echo     }
echo     public static void FlushMemoryLists(^) { FlushCommand(MemoryFlushModifiedList^); FlushCommand(MemoryPurgeStandbyList^); }
echo     private static void FlushCommand(int command^) { IntPtr buf = Marshal.AllocHGlobal(sizeof(int^)^); try { Marshal.WriteInt32(buf, command^); NtSetSystemInformation(SystemMemoryListInformation, buf, sizeof(int^)^); } finally { Marshal.FreeHGlobal(buf^); } }
echo }
echo "@ -ErrorAction Stop
echo $sw = [System.Diagnostics.Stopwatch]::StartNew(^)
echo Write-Host '[*] Trimming working sets...'; $count = [PcBoost]::TrimAllWorkingSets(^)
echo Write-Host "[+] Trimmed $count processes."
echo Write-Host '[*] Flushing memory lists...'; [PcBoost]::FlushMemoryLists(^)
echo Write-Host "[+] Done in $($sw.ElapsedMilliseconds^) ms."
) > "%PAYLOAD_PATH%"

:: 5. Register the task as SYSTEM, then set the security descriptor via COM
::    so any non-admin user can trigger it with schtasks /run
echo [*] Registering scheduled task...
powershell -NoProfile -Command "Unregister-ScheduledTask -TaskName '%TASK_NAME%' -Confirm:$false -ErrorAction SilentlyContinue; $action=New-ScheduledTaskAction -Execute 'powershell.exe' -Argument '-NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File \"%PAYLOAD_PATH%\"'; $settings=New-ScheduledTaskSettingsSet -ExecutionTimeLimit (New-TimeSpan -Minutes 2) -Priority 4; $principal=New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest; Register-ScheduledTask -TaskName '%TASK_NAME%' -Action $action -Settings $settings -Principal $principal -Force; $svc=New-Object -ComObject Schedule.Service; $svc.Connect(); $svc.GetFolder('\').GetTask('%TASK_NAME%').SetSecurityDescriptor('D:(A;;0x1200a9;;;WD)(A;;FA;;;BA)(A;;FA;;;SY)', 0)"

echo [+] Installation complete. Any user can now run this file without Admin rights.
echo [+] Triggering first boost...
schtasks /run /tn "%TASK_NAME%" >nul


:: Uncomment the line below if you want to see the output of the installation process
::pause
