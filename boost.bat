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

:: 3. Create install directory
if not exist "%INSTALL_DIR%" mkdir "%INSTALL_DIR%"

:: 4. Write BoostPayload.ps1 by decoding a base64 blob (no CMD escaping issues)
echo [*] Deploying embedded payload...
powershell -NoProfile -Command "[IO.File]::WriteAllText('%PAYLOAD_PATH%', [System.Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('I1JlcXVpcmVzIC1SdW5Bc0FkbWluaXN0cmF0b3IKQWRkLVR5cGUgLVR5cGVEZWZpbml0aW9uIEAiCnVzaW5nIFN5c3RlbTsKdXNpbmcgU3lzdGVtLkRpYWdub3N0aWNzOwp1c2luZyBTeXN0ZW0uUnVudGltZS5JbnRlcm9wU2VydmljZXM7CnB1YmxpYyBjbGFzcyBQY0Jvb3N0IHsKICAgIFtEbGxJbXBvcnQoImtlcm5lbDMyLmRsbCIsIFNldExhc3RFcnJvciA9IHRydWUpXSBwdWJsaWMgc3RhdGljIGV4dGVybiBJbnRQdHIgT3BlblByb2Nlc3ModWludCBkd0FjY2VzcywgYm9vbCBiSW5oZXJpdCwgaW50IGR3UGlkKTsKICAgIFtEbGxJbXBvcnQoImtlcm5lbDMyLmRsbCIsIFNldExhc3RFcnJvciA9IHRydWUpXSBwdWJsaWMgc3RhdGljIGV4dGVybiBib29sIENsb3NlSGFuZGxlKEludFB0ciBoT2JqZWN0KTsKICAgIFtEbGxJbXBvcnQoInBzYXBpLmRsbCIsIFNldExhc3RFcnJvciA9IHRydWUpXSBwdWJsaWMgc3RhdGljIGV4dGVybiBib29sIEVtcHR5V29ya2luZ1NldChJbnRQdHIgaFByb2Nlc3MpOwogICAgW0RsbEltcG9ydCgibnRkbGwuZGxsIildIHB1YmxpYyBzdGF0aWMgZXh0ZXJuIHVpbnQgTnRTZXRTeXN0ZW1JbmZvcm1hdGlvbihpbnQgU3lzdGVtSW5mb3JtYXRpb25DbGFzcywgSW50UHRyIFN5c3RlbUluZm9ybWF0aW9uLCBpbnQgU3lzdGVtSW5mb3JtYXRpb25MZW5ndGgpOwogICAgY29uc3QgdWludCBQUk9DRVNTX1FVRVJZX0lORk9STUFUSU9OID0gMHgwNDAwOyBjb25zdCB1aW50IFBST0NFU1NfU0VUX1FVT1RBID0gMHgwMTAwOwogICAgY29uc3QgaW50IFN5c3RlbU1lbW9yeUxpc3RJbmZvcm1hdGlvbiA9IDgwOyBjb25zdCBpbnQgTWVtb3J5Rmx1c2hNb2RpZmllZExpc3QgPSAzOyBjb25zdCBpbnQgTWVtb3J5UHVyZ2VTdGFuZGJ5TGlzdCA9IDQ7CiAgICBwdWJsaWMgc3RhdGljIGludCBUcmltQWxsV29ya2luZ1NldHMoKSB7CiAgICAgICAgaW50IHRyaW1tZWQgPSAwOyBmb3JlYWNoIChQcm9jZXNzIHByb2MgaW4gUHJvY2Vzcy5HZXRQcm9jZXNzZXMoKSkgewogICAgICAgICAgICB0cnkgeyBJbnRQdHIgaFByb2MgPSBPcGVuUHJvY2VzcyhQUk9DRVNTX1FVRVJZX0lORk9STUFUSU9OIHwgUFJPQ0VTU19TRVRfUVVPVEEsIGZhbHNlLCBwcm9jLklkKTsgaWYgKGhQcm9jICE9IEludFB0ci5aZXJvKSB7IGlmIChFbXB0eVdvcmtpbmdTZXQoaFByb2MpKSB0cmltbWVkKys7IENsb3NlSGFuZGxlKGhQcm9jKTsgfSB9IGNhdGNoIHt9CiAgICAgICAgfSByZXR1cm4gdHJpbW1lZDsKICAgIH0KICAgIHB1YmxpYyBzdGF0aWMgdm9pZCBGbHVzaE1lbW9yeUxpc3RzKCkgeyBGbHVzaENvbW1hbmQoTWVtb3J5Rmx1c2hNb2RpZmllZExpc3QpOyBGbHVzaENvbW1hbmQoTWVtb3J5UHVyZ2VTdGFuZGJ5TGlzdCk7IH0KICAgIHByaXZhdGUgc3RhdGljIHZvaWQgRmx1c2hDb21tYW5kKGludCBjb21tYW5kKSB7IEludFB0ciBidWYgPSBNYXJzaGFsLkFsbG9jSEdsb2JhbChzaXplb2YoaW50KSk7IHRyeSB7IE1hcnNoYWwuV3JpdGVJbnQzMihidWYsIGNvbW1hbmQpOyBOdFNldFN5c3RlbUluZm9ybWF0aW9uKFN5c3RlbU1lbW9yeUxpc3RJbmZvcm1hdGlvbiwgYnVmLCBzaXplb2YoaW50KSk7IH0gZmluYWxseSB7IE1hcnNoYWwuRnJlZUhHbG9iYWwoYnVmKTsgfSB9Cn0KIkAgLUVycm9yQWN0aW9uIFN0b3AKJHN3ID0gW1N5c3RlbS5EaWFnbm9zdGljcy5TdG9wd2F0Y2hdOjpTdGFydE5ldygpCldyaXRlLUhvc3QgJ1sqXSBUcmltbWluZyB3b3JraW5nIHNldHMuLi4nOyAkY291bnQgPSBbUGNCb29zdF06OlRyaW1BbGxXb3JraW5nU2V0cygpCldyaXRlLUhvc3QgIlsrXSBUcmltbWVkICRjb3VudCBwcm9jZXNzZXMuIgpXcml0ZS1Ib3N0ICdbKl0gRmx1c2hpbmcgbWVtb3J5IGxpc3RzLi4uJzsgW1BjQm9vc3RdOjpGbHVzaE1lbW9yeUxpc3RzKCkKV3JpdGUtSG9zdCAiWytdIERvbmUgaW4gJCgkc3cuRWxhcHNlZE1pbGxpc2Vjb25kcykgbXMuIgo=')), [System.Text.Encoding]::UTF8)"

:: 5. Register the task as SYSTEM with open security descriptor for any user
echo [*] Registering scheduled task...
powershell -NoProfile -Command "Unregister-ScheduledTask -TaskName '%TASK_NAME%' -Confirm:$false -ErrorAction SilentlyContinue; $action=New-ScheduledTaskAction -Execute 'powershell.exe' -Argument '-NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File ""%PAYLOAD_PATH%""'; $settings=New-ScheduledTaskSettingsSet -ExecutionTimeLimit (New-TimeSpan -Minutes 2) -Priority 4; $principal=New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest; Register-ScheduledTask -TaskName '%TASK_NAME%' -Action $action -Settings $settings -Principal $principal -Force; $svc=New-Object -ComObject Schedule.Service; $svc.Connect(); $svc.GetFolder('\').GetTask('%TASK_NAME%').SetSecurityDescriptor('D:(A;;0x1200a9;;;WD)(A;;FA;;;BA)(A;;FA;;;SY)', 0)"

echo [+] Installation complete. Any user can now run this file without Admin rights.
echo [+] Triggering first boost...
schtasks /run /tn "%TASK_NAME%" >nul

:: Uncomment the line below if you want to see the output of the installation process
::pause
