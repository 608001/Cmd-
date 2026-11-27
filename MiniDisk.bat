@echo off
title MiniDisk CMD - Complete Built-in Partition Manager
color 0E

:: Auto-elevate to Administrator
net session >nul 2>&1
if %errorLevel% neq 0 (
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

:MENU
cls
echo ================================================================
echo         MINIDISK CMD (100%% Windows Built-in Partition Tool)
echo ================================================================
echo.
echo   [1] View All Disks & Volumes (List Partitions)
echo   [2] Check Maximum Shrinkable Space (C: Drive)
echo   [3] Unlock System Files (Disable Hibernation/Pagefile/Restore)
echo   [4] Shrink C: & Create New Partition (Live Windows)
echo   [5] Extend / Merge Unallocated Space into a Partition
echo   [6] Change or Assign Drive Letter
echo   [7] Delete a Partition (Caution: Data will be erased!)
echo   [8] Boot into Recovery Mode (Offline Mode - 100%% Unlock)
echo   [9] Restore System Settings (Re-enable Hibernation & Pagefile)
echo   [0] Exit
echo.
echo ================================================================
set /p choice="Select an option [0-9]: "

if "%choice%"=="1" goto LIST_VOL
if "%choice%"=="2" goto QUERY_MAX
if "%choice%"=="3" goto UNLOCK_FILES
if "%choice%"=="4" goto SHRINK_LIVE
if "%choice%"=="5" goto EXTEND_VOL
if "%choice%"=="6" goto CHANGE_LETTER
if "%choice%"=="7" goto DELETE_VOL
if "%choice%"=="8" goto WINRE_BOOT
if "%choice%"=="9" goto RESTORE_SYS
if "%choice%"=="0" exit /b
goto MENU

:LIST_VOL
cls
echo list volume > "%TEMP%\dp.txt"
diskpart /s "%TEMP%\dp.txt"
del "%TEMP%\dp.txt"
pause
goto MENU

:QUERY_MAX
cls
echo Analyzing C: drive for maximum shrinkable space...
(
echo select volume C
echo shrink querymax
) > "%TEMP%\dp.txt"
diskpart /s "%TEMP%\dp.txt"
del "%TEMP%\dp.txt"
pause
goto MENU

:UNLOCK_FILES
cls
echo Disabling Hibernation, Pagefile, and Shadow Copies...
powercfg /h off
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v "PagingFiles" /t REG_MULTI_SZ /d "" /f >nul
vssadmin delete shadows /all /quiet >nul 2>&1
echo.
echo [DONE] System locks cleared! Restart PC before shrinking.
set /p rb="Restart PC now? (Y/N): "
if /i "%rb%"=="Y" shutdown /r /t 0
goto MENU

:SHRINK_LIVE
cls
set /p GB="Enter New Partition Size in GB (e.g., 150): "
set /a MB=%GB%*1024
echo Optimizing SSD (TRIM)...
defrag C: /O
echo Shrinking C: by %GB% GB (%MB% MB) and creating NTFS partition...
(
echo select volume C
echo shrink desired=%MB%
echo create partition primary
echo format fs=ntfs quick label="Data"
echo assign
echo exit
) > "%TEMP%\dp.txt"
diskpart /s "%TEMP%\dp.txt"
del "%TEMP%\dp.txt"
pause
goto MENU

:EXTEND_VOL
cls
echo list volume > "%TEMP%\dp.txt"
diskpart /s "%TEMP%\dp.txt"
del "%TEMP%\dp.txt"
echo.
echo Note: Unallocated space must be directly next to the partition you want to extend.
set /p VOL="Enter Volume Number or Drive Letter to Extend (e.g., C or 1): "
(
echo select volume %VOL%
echo extend
echo exit
) > "%TEMP%\dp.txt"
diskpart /s "%TEMP%\dp.txt"
del "%TEMP%\dp.txt"
pause
goto MENU

:CHANGE_LETTER
cls
echo list volume > "%TEMP%\dp.txt"
diskpart /s "%TEMP%\dp.txt"
del "%TEMP%\dp.txt"
echo.
set /p VOL="Enter Volume Number (from the list above): "
set /p LTR="Enter New Drive Letter (e.g., D or E): "
(
echo select volume %VOL%
echo assign letter=%LTR%
echo exit
) > "%TEMP%\dp.txt"
diskpart /s "%TEMP%\dp.txt"
del "%TEMP%\dp.txt"
pause
goto MENU

:DELETE_VOL
cls
echo list volume > "%TEMP%\dp.txt"
diskpart /s "%TEMP%\dp.txt"
del "%TEMP%\dp.txt"
echo.
echo [WARNING] Do NOT select C: or System Reserved partitions!
set /p VOL="Enter Volume Number to DELETE: "
set /p CONF="Are you sure you want to wipe Volume %VOL%? (YES/NO): "
if /i not "%CONF%"=="YES" goto MENU
(
echo select volume %VOL%
echo delete volume
echo exit
) > "%TEMP%\dp.txt"
diskpart /s "%TEMP%\dp.txt"
del "%TEMP%\dp.txt"
pause
goto MENU

:WINRE_BOOT
cls
echo ================================================================
echo   OFFLINE RECOVERY MODE (Bypasses all Windows file locks)
echo ================================================================
echo   Once the Blue Screen loads:
echo   1. Go to: Troubleshoot ^> Advanced options ^> Command Prompt
echo   2. Type: diskpart
echo   3. Type: list volume  (Note your Windows volume number)
echo   4. Type: select volume X  (Replace X with volume number)
echo   5. Type: shrink desired=153600  (For 150 GB)
echo   6. Type: create partition primary
echo   7. Type: format fs=ntfs quick
echo   8. Type: assign
echo ================================================================
set /p go="Reboot into Recovery Mode now? (Y/N): "
if /i "%go%"=="Y" shutdown /r /o /f /t 0
goto MENU

:RESTORE_SYS
cls
echo Re-enabling Hibernation and Virtual Memory...
powercfg /h on
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v "PagingFiles" /t REG_MULTI_SZ /d "?:\pagefile.sys" /f >nul
echo [DONE] System settings restored to normal.
pause
goto MENU
