@echo off
title Windows Utility Enterprise - 100%% Pure CMD Edition
setlocal EnableDelayedExpansion

:: 1. Auto-Elevate to Administrator (Skipped automatically in WinPE)
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo Requesting Administrator Privileges...
    mshta "vbscript:CreateObject("Shell.Application").ShellExecute("%~f0","","","runas",1)(window.close)" >nul 2>&1
    exit /b
)

mode con: cols=110 lines=42
color 0B

:: ==================== SECURITY PIN GATE (PASS: 8001) ====================
set "TRIES=0"
:AUTH_SCREEN
cls
color 0E
echo.
echo  ==========================================================================================================
echo     WINDOWS UTILITY ENTERPRISE SUITE  ^|  100%% PURE CMD ENGINE (WIN 7 / 10 / 11 / WINPE READY)
echo  ==========================================================================================================
echo     [SECURITY LOCK ACTIVE]  Administrator Access PIN Required to Unlock Technician Console
echo  ==========================================================================================================
echo.
set "PASS_INPUT="
set /p "PASS_INPUT=  [PIN] Enter Security Passcode > "

if "%PASS_INPUT%"=="8001" goto MAIN_MENU

set /a TRIES+=1
echo.
echo  [ACCESS DENIED] Galat Password! Attempt %TRIES% of 3.
ping 127.0.0.1 -n 3 >nul
if %TRIES% geq 3 exit /b
goto AUTH_SCREEN

:: ==================== MAIN PURE CMD DASHBOARD ====================
:MAIN_MENU
cls
color 0B
echo  ==========================================================================================================
echo   WINDOWS UTILITY PRO [PURE CMD]  ^|  PC: %COMPUTERNAME%  ^|  USER: %USERNAME%  ^|  [ADMIN UNLOCKED]
echo  ==========================================================================================================
echo   [DISK ^& PARTITION WIZARD (DISKPART)]               [BACKUP, REPAIR ^& TECHNICIAN TOOLS]
echo   [1]  Live Disk ^& Volume Map (DiskPart)             [11] Backup All Drivers (DISM Export)
echo   [2]  Shrink Volume (Create Unallocated Space)      [12] Backup Windows OEM Product Key
echo   [3]  Extend Volume (Merge Unallocated Space)       [13] BitLocker Key Export ^& ON/OFF Tool
echo   [4]  Create New NTFS Partition from Unallocated    [14] Incremental Folder Backup (Robocopy)
echo   [5]  Change / Hide Drive Letter                    [15] SFC + DISM 1-Click Windows OS Auto-Heal
echo   [6]  Change Volume Label                           [16] Fix VSS Shadow Copy Backup Services
echo   [7]  Format Volume (NTFS / exFAT / FAT32)          [17] Create God Mode Folder ^& Safe Mode Toggle
echo   [8]  Delete Partition (Make Unallocated)           [18] Laptop Battery Health Report
echo   [9]  Check Disk (CHKDSK) ^& SSD TRIM Optimize       [19] Deep Clean C: Drive (Temp/Update Cache)
echo   [10] Convert MBR to GPT (No Data Loss)             [20] Install Legacy WMIC Feature (Windows 11)
echo                                                      [21] Make UEFI Bootable USB Pendrive
echo  ==========================================================================================================
echo   [L] Lock Console      [0] Exit Utility
echo  ==========================================================================================================
echo.
set "OPT="
set /p "OPT=  [COMMAND] Enter Option Number (0-21 or L) > "

if /i "%OPT%"=="0" exit /b
if /i "%OPT%"=="L" goto AUTH_SCREEN
if "%OPT%"=="1" goto CMD_1
if "%OPT%"=="2" goto CMD_2
if "%OPT%"=="3" goto CMD_3
if "%OPT%"=="4" goto CMD_4
if "%OPT%"=="5" goto CMD_5
if "%OPT%"=="6" goto CMD_6
if "%OPT%"=="7" goto CMD_7
if "%OPT%"=="8" goto CMD_8
if "%OPT%"=="9" goto CMD_9
if "%OPT%"=="10" goto CMD_10
if "%OPT%"=="11" goto CMD_11
if "%OPT%"=="12" goto CMD_12
if "%OPT%"=="13" goto CMD_13
if "%OPT%"=="14" goto CMD_14
if "%OPT%"=="15" goto CMD_15
if "%OPT%"=="16" goto CMD_16
if "%OPT%"=="17" goto CMD_17
if "%OPT%"=="18" goto CMD_18
if "%OPT%"=="19" goto CMD_19
if "%OPT%"=="20" goto CMD_20
if "%OPT%"=="21" goto CMD_21

echo  [!] Invalid Selection!
ping 127.0.0.1 -n 2 >nul
goto MAIN_MENU

:: ==================== PURE CMD SUBROUTINES ====================

:CMD_1
cls
echo  === [1] LIVE DISK & VOLUME TELEMETRY (DISKPART) ===
(
echo list disk
echo list volume
) > "%temp%\dp_list.txt"
diskpart /s "%temp%\dp_list.txt"
del "%temp%\dp_list.txt" >nul 2>&1
pause
goto MAIN_MENU

:CMD_2
cls
echo  === [2] SHRINK VOLUME (CREATE UNALLOCATED SPACE) ===
set /p "DRV=  Enter Drive Letter to Shrink (e.g. C or D): "
set /p "MB=  Enter Size in MB to Shrink (e.g. 51200 for 50GB): "
(
echo select volume %DRV%
echo shrink desired=%MB%
) > "%temp%\dp_shrink.txt"
diskpart /s "%temp%\dp_shrink.txt"
del "%temp%\dp_shrink.txt" >nul 2>&1
pause
goto MAIN_MENU

:CMD_3
cls
echo  === [3] EXTEND VOLUME (MERGE ADJACENT UNALLOCATED SPACE) ===
set /p "DRV=  Enter Drive Letter to Extend (e.g. C or D): "
(
echo select volume %DRV%
echo extend
) > "%temp%\dp_extend.txt"
diskpart /s "%temp%\dp_extend.txt"
del "%temp%\dp_extend.txt" >nul 2>&1
pause
goto MAIN_MENU

:CMD_4
cls
echo  === [4] CREATE NEW NTFS PARTITION FROM UNALLOCATED SPACE ===
(
echo list disk
) > "%temp%\dp_dsk.txt"
diskpart /s "%temp%\dp_dsk.txt"
del "%temp%\dp_dsk.txt" >nul 2>&1
echo.
set /p "DSK=  Enter Disk Number (e.g. 0): "
set /p "LBL=  Enter New Volume Label (e.g. Data): "
(
echo select disk %DSK%
echo create partition primary
echo format fs=ntfs label="%LBL%" quick
echo assign
) > "%temp%\dp_new.txt"
diskpart /s "%temp%\dp_new.txt"
del "%temp%\dp_new.txt" >nul 2>&1
pause
goto MAIN_MENU

:CMD_5
cls
echo  === [5] CHANGE OR HIDE DRIVE LETTER ===
set /p "OLD_L=  Enter Current Drive Letter (e.g. E): "
set /p "NEW_L=  Enter New Drive Letter (or type HIDE to remove): "
if /i "%NEW_L%"=="HIDE" (
    (
    echo select volume %OLD_L%
    echo remove letter=%OLD_L%
    ) > "%temp%\dp_let.txt"
) else (
    (
    echo select volume %OLD_L%
    echo assign letter=%NEW_L%
    ) > "%temp%\dp_let.txt"
)
diskpart /s "%temp%\dp_let.txt"
del "%temp%\dp_let.txt" >nul 2>&1
pause
goto MAIN_MENU

:CMD_6
cls
echo  === [6] CHANGE VOLUME LABEL ===
set /p "DRV=  Enter Drive Letter (e.g. D): "
set /p "LBL=  Enter New Label Name: "
label %DRV%: %LBL%
echo  [+] Volume Label Updated!
pause
goto MAIN_MENU

:CMD_7
cls
color 0C
echo  === [7] FORMAT VOLUME (NTFS / exFAT / FAT32) ===
set /p "DRV=  Enter Drive Letter to Format (C: is BLOCKED): "
if /i "%DRV%"=="C" (echo  [!] ERROR: Formatting C: is blocked! & pause & goto MAIN_MENU)
set /p "FS=  Enter File System (NTFS / exFAT / FAT32): "
set /p "LBL=  Enter Volume Label: "
set /p "CFM=  Type YES to format %DRV%: > "
if /i "%CFM%"=="YES" format %DRV%: /FS:%FS% /V:%LBL% /Q /Y
pause
goto MAIN_MENU

:CMD_8
cls
color 0C
echo  === [8] DELETE VOLUME (CONVERT TO UNALLOCATED) ===
set /p "DRV=  Enter Drive Letter to DELETE (C: is BLOCKED): "
if /i "%DRV%"=="C" (echo  [!] ERROR: Deleting C: is blocked! & pause & goto MAIN_MENU)
set /p "CFM=  ALL DATA WILL BE LOST! Type DELETE to confirm > "
if /i "%CFM%"=="DELETE" (
    (
    echo select volume %DRV%
    echo delete partition override
    ) > "%temp%\dp_del.txt"
    diskpart /s "%temp%\dp_del.txt"
    del "%temp%\dp_del.txt" >nul 2>&1
)
pause
goto MAIN_MENU

:CMD_9
cls
echo  === [9] CHECK DISK (CHKDSK) & SSD TRIM OPTIMIZER ===
set /p "DRV=  Enter Drive Letter (e.g. C or D): "
chkdsk %DRV%: /scan
defrag %DRV%: /O
pause
goto MAIN_MENU

:CMD_10
cls
echo  === [10] CONVERT MBR DISK TO GPT WITHOUT DATA LOSS ===
set /p "DSK=  Enter Disk Number (e.g. 0): "
mbr2gpt /validate /disk:%DSK% /allowFullOS
set /p "CFM=  If validation passed, type CONVERT > "
if /i "%CFM%"=="CONVERT" mbr2gpt /convert /disk:%DSK% /allowFullOS
pause
goto MAIN_MENU

:CMD_11
cls
echo  === [11] BACKUP ALL DRIVERS (DISM EXPORT) ===
set "DRV_DIR=%USERPROFILE%\Desktop\WinUtility_Backup\Drivers"
if not exist "%DRV_DIR%" mkdir "%DRV_DIR%"
dism /online /export-driver /destination:"%DRV_DIR%"
echo  [+] Drivers saved to: %DRV_DIR%
pause
goto MAIN_MENU

:CMD_12
cls
echo  === [12] BACKUP WINDOWS OEM KEY & LICENSE STATUS ===
set "OUT_DIR=%USERPROFILE%\Desktop\WinUtility_Backup"
if not exist "%OUT_DIR%" mkdir "%OUT_DIR%"
reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SoftwareProtectionPlatform" /v BackupProductKeyDefault > "%OUT_DIR%\OEM_Key_Backup.txt" 2>&1
cscript //nologo %windir%\system32\slmgr.vbs /dli >> "%OUT_DIR%\OEM_Key_Backup.txt"
type "%OUT_DIR%\OEM_Key_Backup.txt"
echo.
echo  [+] Saved to: %OUT_DIR%\OEM_Key_Backup.txt
pause
goto MAIN_MENU

:CMD_13
cls
echo  === [13] BITLOCKER KEY EXPORT & ON/OFF TOOL ===
set "OUT_DIR=%USERPROFILE%\Desktop\WinUtility_Backup"
if not exist "%OUT_DIR%" mkdir "%OUT_DIR%"
manage-bde -status > "%OUT_DIR%\BitLocker_Keys.txt"
manage-bde -protectors -get C: >> "%OUT_DIR%\BitLocker_Keys.txt" 2>nul
type "%OUT_DIR%\BitLocker_Keys.txt"
echo.
echo  [1] Turn OFF BitLocker (C:)   [2] Turn ON BitLocker (C:)   [0] Back
set /p "BOPT=  Choice: "
if "%BOPT%"=="1" manage-bde -off C:
if "%BOPT%"=="2" manage-bde -on C: -RecoveryPassword
pause
goto MAIN_MENU

:CMD_14
cls
echo  === [14] INCREMENTAL FOLDER BACKUP (ROBOCOPY) ===
set /p "SRC=  Source Folder (e.g. C:\Users\%USERNAME%\Documents): "
set /p "DST=  Backup Folder (e.g. D:\Backup\Docs): "
robocopy "%SRC%" "%DST%" /E /XO /R:2 /W:2 /MT:16 /ETA
pause
goto MAIN_MENU

:CMD_15
cls
echo  === [15] SFC + DISM 1-CLICK WINDOWS OS AUTO-HEAL ===
DISM /Online /Cleanup-Image /ScanHealth
DISM /Online /Cleanup-Image /RestoreHealth
sfc /scannow
pause
goto MAIN_MENU

:CMD_16
cls
echo  === [16] FIX VSS SHADOW COPY SERVICES ===
net stop vss >nul 2>&1
net stop swprv >nul 2>&1
sc config vss start= demand
sc config swprv start= demand
net start vss
net start swprv
vssadmin list writers
pause
goto MAIN_MENU

:CMD_17
cls
echo  === [17] GOD MODE & SAFE MODE BOOT CONTROLLER ===
echo  [1] Create God Mode Folder on Desktop
echo  [2] Enable Safe Mode Boot
echo  [3] Disable Safe Mode (Normal Boot)
set /p "GOPT=  Choice: "
if "%GOPT%"=="1" mkdir "%USERPROFILE%\Desktop\GodMode.{ED7BA470-8E54-465E-825C-99712043E01C}" 2>nul & echo  [+] God Mode Created!
if "%GOPT%"=="2" bcdedit /set {current} safeboot minimal
if "%GOPT%"=="3" bcdedit /deletevalue {current} safeboot
pause
goto MAIN_MENU

:CMD_18
cls
echo  === [18] LAPTOP BATTERY HEALTH REPORT ===
set "BAT_RPT=%USERPROFILE%\Desktop\Battery_Report.html"
powercfg /batteryreport /output "%BAT_RPT%"
if exist "%BAT_RPT%" start "" "%BAT_RPT%"
pause
goto MAIN_MENU

:CMD_19
cls
echo  === [19] DEEP CLEAN C: DRIVE (TEMP & UPDATE CACHE) ===
net stop wuauserv >nul 2>&1
del /f /s /q "%temp%\*.*" >nul 2>&1
del /f /s /q "C:\Windows\Temp\*.*" >nul 2>&1
del /f /s /q "C:\Windows\SoftwareDistribution\Download\*.*" >nul 2>&1
net start wuauserv >nul 2>&1
echo  [+] Deep Clean Complete!
pause
goto MAIN_MENU

:CMD_20
cls
echo  === [20] INSTALL LEGACY WMIC FEATURE (WINDOWS 11) ===
DISM /Online /Add-Capability /CapabilityName:WMIC~~~~
pause
goto MAIN_MENU

:CMD_21
cls
color 0C
echo  === [21] MAKE UEFI BOOTABLE USB PENDRIVE ===
(
echo list disk
) > "%temp%\dp_usb.txt"
diskpart /s "%temp%\dp_usb.txt"
del "%temp%\dp_usb.txt" >nul 2>&1
echo.
set /p "U_DSK=  Enter USB Disk Number (Check Size Carefully!): "
set /p "U_CFM=  ALL DATA ON DISK %U_DSK% WILL BE WIPED! Type YES > "
if /i "%U_CFM%"=="YES" (
    (
    echo select disk %U_DSK%
    echo clean
    echo convert gpt
    echo create partition primary
    echo format fs=fat32 label="BOOT_USB" quick
    echo assign
    ) > "%temp%\dp_mkusb.txt"
    diskpart /s "%temp%\dp_mkusb.txt"
    del "%temp%\dp_mkusb.txt" >nul 2>&1
    echo  [+] Bootable UEFI USB Ready! Copy Windows ISO files onto it.
)
pause
goto MAIN_MENU
