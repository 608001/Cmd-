@echo off
title Auto Partition Creator (QC-Ready)
color 0B
setlocal EnableDelayedExpansion

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

if exist "C:\ProgramData\shrink_stage2.flag" goto STAGE_2

:STAGE_1
cls
echo ============================================================================
echo        STEP 1 OF 2: REPAIRING DISK & SCHEDULING PARTITION CREATION
echo ============================================================================
echo.
set /p "gb=Enter size in GB for new D: drive (Numbers only, e.g. 50): "
echo %gb%| findstr /r "^[1-9][0-9]*$" >nul
if %errorlevel% neq 0 (
    echo [ERROR] Invalid input. Enter numbers only.
    pause
    exit /b
)

echo %gb%> "C:\ProgramData\shrink_stage2.flag"
copy /y "%~f0" "C:\ProgramData\Microsoft\Windows\Start Menu\Programs\StartUp\Auto_Partition.bat" >nul 2>&1

echo.
echo [1/3] Clearing USN Journal and unlocking system files...
fsutil usn deletejournal /d C: >nul 2>&1
net stop wsearch >nul 2>&1
powercfg /h off >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v "PagingFiles" /t REG_MULTI_SZ /d "" /f >nul 2>&1

echo [2/3] Scheduling CHKDSK /F to fix Virtual Disk Service error...
echo Y | chkdsk C: /f >nul 2>&1

echo [3/3] Restarting PC now. Script will auto-resume after login...
timeout /t 4 >nul
shutdown /r /f /t 0
exit /b

:STAGE_2
cls
color 0A
set /p gb=<"C:\ProgramData\shrink_stage2.flag"
set /a "mb=%gb%*1024"

del /f /q "C:\ProgramData\shrink_stage2.flag" >nul 2>&1
del /f /q "C:\ProgramData\Microsoft\Windows\Start Menu\Programs\StartUp\Auto_Partition.bat" >nul 2>&1

echo ============================================================================
echo        STEP 2 OF 2: CONSOLIDATING SPACE & CREATING D: DRIVE (%gb% GB)
echo ============================================================================
echo.
echo [1/3] Consolidating free space (Defrag /D /H)...
defrag C: /D /H >nul 2>&1

echo [2/3] Shrinking C: drive and creating D: partition...
(
echo select volume C
echo shrink desired=%mb%
echo create partition primary
echo format fs=ntfs quick label="Data"
echo assign letter=D
) > "C:\ProgramData\dp_final.txt"

diskpart /s "C:\ProgramData\dp_final.txt" > "C:\Shrink_Report.txt" 2>&1
del /f /q "C:\ProgramData\dp_final.txt" >nul 2>&1

echo [3/3] Restoring Search, Hibernation, and Pagefile defaults...
net start wsearch >nul 2>&1
powercfg /h on >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v "PagingFiles" /t REG_MULTI_SZ /d "?:\\pagefile.sys" /f >nul 2>&1

echo.
if exist "D:\" (
    echo [SUCCESS] D: DRIVE (%gb% GB) CREATED SUCCESSFULLY!
) else (
    color 0E
    echo [INFO] Live shrink blocked. Preparing Offline Recovery script (C:\1.bat)...
    (
    echo @echo off
    echo for %%%%D in ^(C D E F G^) do if exist "%%%%D:\Windows\System32\winload.efi" set "W=%%%%D"
    echo ^(
    echo echo select volume %%W%%
    echo echo shrink desired=%mb%
    echo echo create partition primary
    echo echo format fs=ntfs quick label="Data"
    echo echo assign letter=D
    echo ^) ^> X:\dp.txt
    echo diskpart /s X:\dp.txt
    echo del "%%W%%\1.bat" ^>nul 2^>^&1
    echo wpeutil reboot
    ) > "C:\1.bat"
    echo In Recovery Mode ^> Troubleshoot ^> Advanced Options ^> CMD, type: C:\1
    set /p "go=Reboot to Recovery Mode now? (Y/N): "
    if /i "!go!"=="Y" shutdown /r /o /f /t 0
)
pause
exit /b
