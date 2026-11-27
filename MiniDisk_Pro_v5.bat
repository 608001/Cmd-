@echo off
title MiniDisk CMD Pro v5.0 - Ultimate All-in-One Disk Manager
color 0B
setlocal EnableDelayedExpansion

:: 1. Auto-Elevate to Administrator
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [!] Requesting Administrator privileges...
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

:: Setup Log File in Script Directory
set "LOGFILE=%~dp0MiniDisk_Log.txt"
echo ================================================== >> "%LOGFILE%"
echo Session Started: %DATE% %TIME% >> "%LOGFILE%"
echo ================================================== >> "%LOGFILE%"

:MENU
cls
echo ========================================================================
echo         MINIDISK CMD PRO v5.0 - ALL-IN-ONE EDITION (ADMIN MODE)
echo ========================================================================
echo  [1. VISUAL MAP, HEALTH & BENCHMARK]
echo   1. Visual Partition Map (MiniTool Style Layout Bar + Details)
echo   2. Check Max Shrinkable Space (Any Drive)
echo   3. Disk Health (SMART), BitLocker & File System Scan (CHKDSK)
echo   4. Drive Speed Benchmark (Read/Write MB/s) & SSD TRIM Optimizer
echo.
echo  [2. PARTITION OPERATIONS]
echo   5. Shrink Any Drive & Create Custom Partition (NTFS / exFAT)
echo   6. Extend Any Volume (Merge Right-Side Unallocated Space)
echo   7. Change, Add or Hide Drive Letter
echo   8. Format a Volume (C: Protected)
echo   9. Delete a Volume (C: / Boot / System Protected)
echo.
echo  [3. DEEP CLEAN, BACKUP & CONVERTERS]
echo  10. Backup Partition Map / Layout (Disaster Recovery Safety)
echo  11. Deep Clean C: Drive (WinSxS Old Updates + Temp Files)
echo  12. Unlock Unmovable Files (Disable Hibernate/Pagefile/Shadows)
echo  13. Restore System Settings + Create Restore Point
echo  14. MBR to GPT Converter (For Windows 11 - No Data Loss)
echo  15. USB / Secondary Disk Deep Clean (Disk 0 Strictly Blocked)
echo  16. Reboot to Windows Recovery (Offline Partition Resize)
echo  17. Convert FAT32 Drive to NTFS (Without Losing Data)
echo.
echo  [4. PRO SUITE: BOOTABLE USB, VHDX & BITLOCKER]
echo  18. Bootable Windows USB Maker (From ISO File - Rufus Alternative)
echo  19. Virtual Drive (VHDX) Manager (Create / Mount / Hide Secret Drive)
echo  20. BitLocker Manager (Lock / Unlock Drive & Backup Recovery Key)
echo  21. Add/Remove "MiniDisk Pro" in Windows Desktop Right-Click Menu
echo   0. Exit (View Log Option)
echo ========================================================================
set "choice="
set /p "choice=Select an option [0-21]: "

if "%choice%"=="1" goto VISUAL_MAP
if "%choice%"=="2" goto CHECK_MAX
if "%choice%"=="3" goto HEALTH_CHECK
if "%choice%"=="4" goto SPEED_TRIM
if "%choice%"=="5" goto SHRINK_CREATE
if "%choice%"=="6" goto EXTEND_VOL
if "%choice%"=="7" goto LETTER_MGR
if "%choice%"=="8" goto FORMAT_VOL
if "%choice%"=="9" goto DELETE_VOL
if "%choice%"=="10" goto BACKUP_LAYOUT
if "%choice%"=="11" goto CLEAN_WINSXS
if "%choice%"=="12" goto UNLOCK_FILES
if "%choice%"=="13" goto RESTORE_SYS
if "%choice%"=="14" goto MBR_TO_GPT
if "%choice%"=="15" goto CLEAN_USB
if "%choice%"=="16" goto OFFLINE_REBOOT
if "%choice%"=="17" goto CONV_NTFS
if "%choice%"=="18" goto BOOTABLE_USB
if "%choice%"=="19" goto VHDX_MGR
if "%choice%"=="20" goto BITLOCKER_MGR
if "%choice%"=="21" goto CONTEXT_MENU
if "%choice%"=="0" goto EXIT_APP

echo.
echo [X] Invalid choice! Please enter a number between 0 and 21.
timeout /t 2 >nul
goto MENU

:: -------------------------------------------------------------------
:VISUAL_MAP
cls
echo ========================================================================
echo   VISUAL DISK & PARTITION LAYOUT MAP (MINITOOL STYLE)
echo ========================================================================
echo [LOG] Viewed Visual Partition Map at %TIME% >> "%LOGFILE%"

powershell -NoProfile -Command ^
"$disks = Get-Disk | Sort-Object Number; ^
foreach ($d in $disks) { ^
    $totalGB = [math]::Round($d.Size / 1GB, 1); ^
    Write-Host ''; ^
    Write-Host ('DISK ' + $d.Number + ': ' + $d.FriendlyName + ' [' + $totalGB + ' GB | ' + $d.PartitionStyle + ' | ' + $d.HealthStatus + ']') -ForegroundColor Cyan; ^
    Write-Host ('------------------------------------------------------------------------') -ForegroundColor DarkGray; ^
    $parts = Get-Partition -DiskNumber $d.Number -ErrorAction SilentlyContinue | Sort-Object Offset; ^
    $cursor = 0; ^
    $bar = ''; ^
    $legend = @(); ^
    foreach ($p in $parts) { ^
        if ($p.Offset -gt ($cursor + 10MB)) { ^
            $unallocGB = [math]::Round(($p.Offset - $cursor) / 1GB, 1); ^
            if ($unallocGB -gt 0) { ^
                $blocks = [math]::Max(2, [math]::Min(18, [math]::Round(($unallocGB / [math]::Max(1,$totalGB)) * 55))); ^
                $bar += '[..' + (' ' * $blocks) + 'UNALLOC (' + $unallocGB + 'G)..]'; ^
                $legend += '  * [UNALLOCATED SPACE] : ' + $unallocGB + ' GB (Can be merged to left partition)'; ^
            } ^
        } ^
        $pGB = [math]::Round($p.Size / 1GB, 1); ^
        $lbl = if ($p.DriveLetter) { $p.DriveLetter + ':' } else { $p.Type }; ^
        if ($lbl.Length -gt 8) { $lbl = $lbl.Substring(0,8) }; ^
        $blocks = [math]::Max(3, [math]::Min(25, [math]::Round(($pGB / [math]::Max(1,$totalGB)) * 55))); ^
        $fill = [char]0x2588; ^
        $bar += '[' + ($fill.ToString() * $blocks) + ' ' + $lbl + ' (' + $pGB + 'G)]'; ^
        $vol = Get-Volume -Partition $p -ErrorAction SilentlyContinue; ^
        $vname = if ($vol -and $vol.FileSystemLabel) { $vol.FileSystemLabel } else { '-' }; ^
        $vfs = if ($vol -and $vol.FileSystem) { $vol.FileSystem } else { $p.Type }; ^
        $freeGB = if ($vol) { [math]::Round($vol.SizeRemaining / 1GB, 1) } else { 0 }; ^
        $legend += ('  * Part ' + $p.PartitionNumber + ' | ' + $lbl.PadRight(8) + ' | ' + $vname.PadRight(12) + ' | ' + $vfs.PadRight(6) + ' | Total: ' + ($pGB.ToString() + ' GB').PadRight(9) + ' | Free: ' + $freeGB + ' GB'); ^
        $cursor = $p.Offset + $p.Size; ^
    } ^
    if ($d.Size -gt ($cursor + 10MB)) { ^
        $tailGB = [math]::Round(($d.Size - $cursor) / 1GB, 1); ^
        if ($tailGB -gt 0) { ^
            $blocks = [math]::Max(2, [math]::Min(18, [math]::Round(($tailGB / [math]::Max(1,$totalGB)) * 55))); ^
            $bar += '[..' + (' ' * $blocks) + 'UNALLOC (' + $tailGB + 'G)..]'; ^
            $legend += '  * [UNALLOCATED SPACE] : ' + $tailGB + ' GB (At end of disk)'; ^
        } ^
    } ^
    Write-Host $bar -ForegroundColor Yellow; ^
    Write-Host ''; ^
    foreach ($line in $legend) { Write-Host $line -ForegroundColor White } ^
}"

echo.
echo ========================================================================
echo  TIP: Unallocated space can only be extended into the partition to its LEFT.
echo ========================================================================
pause
goto MENU

:: -------------------------------------------------------------------
:CHECK_MAX
cls
set "drv="
set /p "drv=Enter Drive Letter to check (e.g., C or D): "
set "drv=%drv:~0,1%"
if "%drv%"=="" goto MENU

echo.
echo [*] Checking maximum shrinkable space for %drv%: ...
(
echo select volume %drv%
echo shrink querymax
) > "%TEMP%\dp_max.txt"
diskpart /s "%TEMP%\dp_max.txt"
del "%TEMP%\dp_max.txt" >nul 2>&1
echo [LOG] Checked shrink querymax for %drv%: at %TIME% >> "%LOGFILE%"
echo.
pause
goto MENU

:: -------------------------------------------------------------------
:HEALTH_CHECK
cls
echo =========================================================
echo   DISK HEALTH (SMART), BITLOCKER & FILE SYSTEM SCAN
echo =========================================================
echo [1/3] Physical Drive SMART Health Status:
powershell -Command "Get-PhysicalDisk | Select-Object FriendlyName, MediaType, OperationalStatus, HealthStatus, @{Name='Size(GB)';Expression={[math]::Round($_.Size/1GB,2)}} | Format-Table -AutoSize"
echo.
echo [2/3] BitLocker Encryption Status (C:):
manage-bde -status C: | findstr /C:"Conversion Status" /C:"Percentage Encrypted" /C:"Protection Status"
echo.
set /p "runchk=Run Online File System Scan (chkdsk /scan) on C:? (Y/N): "
if /i "%runchk%"=="Y" (
    echo [3/3] Running CHKDSK Online Scan...
    chkdsk C: /scan
    echo [LOG] Ran CHKDSK /scan on C: at %TIME% >> "%LOGFILE%"
)
echo.
pause
goto MENU

:: -------------------------------------------------------------------
:SPEED_TRIM
cls
echo =========================================================
echo   DRIVE SPEED BENCHMARK & SSD TRIM OPTIMIZER
echo =========================================================
set "bdrv="
set /p "bdrv=Enter Drive Letter to test/optimize (default C): "
if "%bdrv%"=="" set "bdrv=C"
set "bdrv=%bdrv:~0,1%"

echo.
echo [1/2] Checking TRIM status & Optimizing %bdrv%: (Safe for SSD & HDD)...
fsutil behavior query DisableDeleteNotify
powershell -Command "Optimize-Volume -DriveLetter '%bdrv%' -ReTrim -Verbose" 2>nul
echo.
set /p "spd=Run Real-Time Read/Write Speed Benchmark on %bdrv%:? (Y/N): "
if /i "%spd%"=="Y" (
    echo [2/2] Measuring Sequential & Random Read/Write Speed (Please wait ~15 sec)...
    winsat disk -drive %bdrv%
    echo [LOG] Ran WinSAT Speed Benchmark on %bdrv%: at %TIME% >> "%LOGFILE%"
)
echo.
pause
goto MENU

:: -------------------------------------------------------------------
:SHRINK_CREATE
cls
echo =========================================================
echo   SHRINK DRIVE & CREATE CUSTOM PARTITION
echo =========================================================
(
echo list volume
) > "%TEMP%\dp_v.txt"
diskpart /s "%TEMP%\dp_v.txt"
del "%TEMP%\dp_v.txt" >nul 2>&1

echo.
set "sdrv="
set /p "sdrv=1. Enter Drive Letter to SHRINK (e.g., C): "
set "sdrv=%sdrv:~0,1%"
if "%sdrv%"=="" goto MENU

set "gb="
set /p "gb=2. Enter Size to shrink in GB (Numbers only, e.g., 50): "
echo %gb%| findstr /r "^[1-9][0-9]*$" >nul
if %errorLevel% neq 0 (
    echo [X] Error: Please enter a valid positive number for GB!
    pause
    goto MENU
)

set "vlabel="
set /p "vlabel=3. Enter Name/Label for new partition (default: Data): "
if "%vlabel%"=="" set "vlabel=Data"

set "fs="
set /p "fs=4. Choose File System [1 = NTFS (Recommended), 2 = exFAT]: "
if "%fs%"=="2" (set "fstype=exfat") else (set "fstype=ntfs")

set /a "mb=%gb%*1024"
echo.
echo [SUMMARY] Shrinking %sdrv%: by %gb% GB (%mb% MB) -> Creating "%vlabel%" (%fstype%)
set /p "conf=Type YES to confirm and proceed: "
if /i not "%conf%"=="YES" goto MENU

echo [*] Executing Diskpart... Please wait...
(
echo select volume %sdrv%
echo shrink desired=%mb% minimum=%mb%
echo create partition primary
echo format fs=%fstype% label="%vlabel%" quick
echo assign
) > "%TEMP%\dp_shrink.txt"

diskpart /s "%TEMP%\dp_shrink.txt" >> "%LOGFILE%" 2>&1
if %errorLevel% equ 0 (
    echo [SUCCESS] New partition "%vlabel%" (%fstype%) created successfully!
) else (
    echo [ERROR] Operation failed! Check MiniDisk_Log.txt or run Option 11/12 first.
)
del "%TEMP%\dp_shrink.txt" >nul 2>&1
echo.
pause
goto MENU

:: -------------------------------------------------------------------
:EXTEND_VOL
cls
echo =========================================================
echo   EXTEND VOLUME (MERGE UNALLOCATED SPACE)
echo =========================================================
echo Note: Unallocated space must be immediately to the right of the volume.
echo.
(
echo list volume
) > "%TEMP%\dp_ext_l.txt"
diskpart /s "%TEMP%\dp_ext_l.txt"
del "%TEMP%\dp_ext_l.txt" >nul 2>&1

echo.
set "edrv="
set /p "edrv=Enter Drive Letter or Volume Number to EXTEND: "
if "%edrv%"=="" goto MENU

set /p "econf=Extend Volume %edrv% using all available adjacent space? (Y/N): "
if /i not "%econf%"=="Y" goto MENU

(
echo select volume %edrv%
echo extend
) > "%TEMP%\dp_ext.txt"
diskpart /s "%TEMP%\dp_ext.txt" >> "%LOGFILE%" 2>&1
if %errorLevel% equ 0 (
    echo [SUCCESS] Volume %edrv% extended successfully!
) else (
    echo [ERROR] Could not extend volume. Ensure unallocated space is adjacent.
)
del "%TEMP%\dp_ext.txt" >nul 2>&1
echo.
pause
goto MENU

:: -------------------------------------------------------------------
:LETTER_MGR
cls
echo =========================================================
echo   CHANGE, ASSIGN OR HIDE DRIVE LETTER
echo =========================================================
(
echo list volume
) > "%TEMP%\dp_let_l.txt"
diskpart /s "%TEMP%\dp_let_l.txt"
del "%TEMP%\dp_let_l.txt" >nul 2>&1

echo.
echo  [A] Assign / Change Drive Letter
echo  [H] Hide Partition (Remove Drive Letter)
set /p "lmode=Choose Action (A/H): "

set /p "vnum=Enter Volume Number: "
echo %vnum%| findstr /r "^[0-9][0-9]*$" >nul
if %errorLevel% neq 0 (
    echo [X] Invalid Volume Number!
    pause
    goto MENU
)

if /i "%lmode%"=="H" (
    set /p "curlet=Enter current Drive Letter to remove: "
    (
    echo select volume %vnum%
    echo remove letter=!curlet:~0,1!
    ) > "%TEMP%\dp_let.txt"
) else (
    set /p "newlet=Enter New Drive Letter (e.g., E): "
    (
    echo select volume %vnum%
    echo assign letter=!newlet:~0,1!
    ) > "%TEMP%\dp_let.txt"
)

diskpart /s "%TEMP%\dp_let.txt" >> "%LOGFILE%" 2>&1
echo [DONE] Drive letter updated. Check log if any error occurred.
del "%TEMP%\dp_let.txt" >nul 2>&1
echo.
pause
goto MENU

:: -------------------------------------------------------------------
:FORMAT_VOL
cls
echo =========================================================
echo   QUICK FORMAT VOLUME (ALL DATA ON VOLUME WILL BE ERASED)
echo =========================================================
(
echo list volume
) > "%TEMP%\dp_fmt_l.txt"
diskpart /s "%TEMP%\dp_fmt_l.txt"
del "%TEMP%\dp_fmt_l.txt" >nul 2>&1

echo.
set /p "fdrv=Enter Drive Letter to Format (C: is blocked for safety): "
set "fdrv=%fdrv:~0,1%"
if /i "%fdrv%"=="C" (
    echo [BLOCKED] Formatting C: drive is blocked for system safety!
    pause
    goto MENU
)
if "%fdrv%"=="" goto MENU

set /p "flabel=Enter New Volume Label: "
if "%flabel%"=="" set "flabel=New Volume"

set /p "fconf=WARNING: All data on %fdrv%: will be wiped! Type FORMAT to continue: "
if /i not "%fconf%"=="FORMAT" goto MENU

(
echo select volume %fdrv%
echo format fs=ntfs label="%flabel%" quick
) > "%TEMP%\dp_fmt.txt"
diskpart /s "%TEMP%\dp_fmt.txt" >> "%LOGFILE%" 2>&1
echo [DONE] Format command completed for %fdrv%:.
del "%TEMP%\dp_fmt.txt" >nul 2>&1
echo.
pause
goto MENU

:: -------------------------------------------------------------------
:DELETE_VOL
cls
color 0C
echo =========================================================
echo   DANGER ZONE: DELETE PARTITION / VOLUME
echo =========================================================
(
echo list volume
) > "%TEMP%\dp_del_l.txt"
diskpart /s "%TEMP%\dp_del_l.txt"
del "%TEMP%\dp_del_l.txt" >nul 2>&1

echo.
set /p "dnum=Enter Volume Number to DELETE: "
echo %dnum%| findstr /r "^[0-9][0-9]*$" >nul
if %errorLevel% neq 0 (
    color 0B
    echo [X] Invalid Volume Number!
    pause
    goto MENU
)

(
echo select volume %dnum%
echo detail volume
) > "%TEMP%\dp_chk.txt"
diskpart /s "%TEMP%\dp_chk.txt" > "%TEMP%\dp_chk_out.txt"
del "%TEMP%\dp_chk.txt" >nul 2>&1

findstr /i /C:"Boot" /C:"System" /C:"C   " "%TEMP%\dp_chk_out.txt" >nul
if %errorLevel% equ 0 (
    echo.
    echo [CRITICAL BLOCK] Volume %dnum% is a System, Boot, or C: Drive!
    echo Deletion has been automatically blocked to prevent Windows crash.
    del "%TEMP%\dp_chk_out.txt" >nul 2>&1
    pause
    color 0B
    goto MENU
)
del "%TEMP%\dp_chk_out.txt" >nul 2>&1

echo.
set /p "dconf=Are you 100%% sure? Type DELETE to erase Volume %dnum%: "
if /i not "%dconf%"=="DELETE" (
    color 0B
    goto MENU
)

(
echo select volume %dnum%
echo delete volume
) > "%TEMP%\dp_del.txt"
diskpart /s "%TEMP%\dp_del.txt" >> "%LOGFILE%" 2>&1
echo [DONE] Volume %dnum% deleted. Space is now Unallocated.
del "%TEMP%\dp_del.txt" >nul 2>&1
color 0B
echo.
pause
goto MENU

:: -------------------------------------------------------------------
:BACKUP_LAYOUT
cls
echo =========================================================
echo   BACKUP PARTITION MAP & SECTOR LAYOUT
echo =========================================================
set "MAPFILE=%~dp0Partition_Map_Backup.txt"
echo [*] Saving exact Disk & Partition Sector Map to:
echo     "%MAPFILE%"
echo.
echo ==== PARTITION LAYOUT BACKUP (%DATE% %TIME%) ==== > "%MAPFILE%"
powershell -Command "Get-Disk | Format-List Number, FriendlyName, PartitionStyle, Size, SectorSize" >> "%MAPFILE%"
powershell -Command "Get-Partition | Select-Object DiskNumber, PartitionNumber, DriveLetter, Type, Offset, Size | Format-Table -AutoSize" >> "%MAPFILE%"
powershell -Command "Get-Volume | Select-Object DriveLetter, FileSystemLabel, FileSystem, SizeRemaining, Size | Format-Table -AutoSize" >> "%MAPFILE%"

echo [SUCCESS] Partition Map saved! Keep this file safe on a USB or Cloud.
echo [LOG] Backed up Partition Layout at %TIME% >> "%LOGFILE%"
echo.
set /p "vmap=Open Partition_Map_Backup.txt now? (Y/N): "
if /i "%vmap%"=="Y" start notepad "%MAPFILE%"
goto MENU

:: -------------------------------------------------------------------
:CLEAN_WINSXS
cls
echo =========================================================
echo   DEEP CLEAN C: DRIVE (WINSXS UPDATES & TEMP FILES)
echo =========================================================
echo This safely removes superseded Windows Update files (WinSxS)
echo and system temporary files to free up GBs before shrinking.
echo.
set /p "cconf=Start Deep Space Cleanup on C:? (Y/N): "
if /i not "%cconf%"=="Y" goto MENU

echo [*] Cleaning Windows Temp folders...
del /s /f /q "%TEMP%\*.*" >nul 2>&1
del /s /f /q "C:\Windows\Temp\*.*" >nul 2>&1

echo [*] Running DISM Component Store Cleanup (May take 2-5 minutes)...
Dism.exe /online /Cleanup-Image /StartComponentCleanup
echo [LOG] Ran WinSxS Deep Cleanup at %TIME% >> "%LOGFILE%"
echo.
echo [SUCCESS] Deep cleanup finished! Check C: free space now.
pause
goto MENU

:: -------------------------------------------------------------------
:UNLOCK_FILES
cls
echo =========================================================
echo   UNLOCK UNMOVABLE SYSTEM FILES (FOR MAX SHRINK)
echo =========================================================
echo This will temporarily:
echo  1. Disable Hibernation (deletes hiberfil.sys)
echo  2. Disable Virtual Memory / Pagefile (requires reboot to clear)
echo  3. Delete Volume Shadow Copies (System Restore Points)
echo  4. Optimize / Defragment C: Drive
echo.
set /p "uconf=Do you want to proceed? (Y/N): "
if /i not "%uconf%"=="Y" goto MENU

echo [*] Disabling Hibernation...
powercfg /h off
echo [*] Clearing Pagefile setting...
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v "PagingFiles" /t REG_MULTI_SZ /d "" /f >nul
echo [*] Deleting Shadow Copies...
vssadmin delete shadows /all /quiet
echo [*] Optimizing C: Drive...
defrag C: /O
echo [LOG] Unlocked unmovable system files at %TIME% >> "%LOGFILE%"
echo.
echo [SUCCESS] Done! Restart your PC once before shrinking for best results.
pause
goto MENU

:: -------------------------------------------------------------------
:RESTORE_SYS
cls
echo =========================================================
echo   RESTORE SYSTEM SETTINGS & CREATE RESTORE POINT
echo =========================================================
echo [*] Re-enabling Hibernation...
powercfg /h on
echo [*] Restoring Automatic Pagefile Management...
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v "PagingFiles" /t REG_MULTI_SZ /d "?:\\pagefile.sys" /f >nul

set /p "rpconf=Create a fresh System Restore Point now? (Y/N): "
if /i "%rpconf%"=="Y" (
    echo [*] Creating Restore Point via PowerShell...
    powershell -Command "Enable-ComputerRestore -Drive 'C:\'; Checkpoint-Computer -Description 'MiniDisk_Pro_Backup' -RestorePointType 'MODIFY_SETTINGS'" 2>nul
)
echo [LOG] Restored system settings at %TIME% >> "%LOGFILE%"
echo.
echo [SUCCESS] Hibernation and Pagefile restored! Please restart your PC.
pause
goto MENU

:: -------------------------------------------------------------------
:MBR_TO_GPT
cls
echo =========================================================
echo   MBR TO GPT DISK CONVERTER (WINDOWS 11 READY)
echo =========================================================
echo Converts Disk 0 from MBR to GPT without deleting data.
echo Requirement: Maximum 3 primary partitions on Disk 0.
echo.
echo  [1] Validate Disk 0 (Safe Test - Makes no changes)
echo  [2] Convert Disk 0 from MBR to GPT (AllowFullOS)
echo  [0] Back to Menu
set /p "mopt=Choose [0-2]: "

if "%mopt%"=="1" (
    mbr2gpt /validate /disk:0 /allowFullOS
    echo [LOG] Ran MBR2GPT validate at %TIME% >> "%LOGFILE%"
    pause
)
if "%mopt%"=="2" (
    set /p "mconf=Ensure BIOS supports UEFI before converting! Type CONVERT to proceed: "
    if /i "!mconf!"=="CONVERT" (
        mbr2gpt /convert /disk:0 /allowFullOS
        echo [LOG] Ran MBR2GPT convert at %TIME% >> "%LOGFILE%"
        echo [IMPORTANT] Switch BIOS from Legacy/CSM to UEFI after reboot!
        pause
    )
)
goto MENU

:: -------------------------------------------------------------------
:CLEAN_USB
cls
color 0E
echo =========================================================
echo   USB / SECONDARY DISK DEEP WIPE (DISK 0 PROTECTED)
echo =========================================================
echo Use this to fix corrupted USB drives or prepare a clean disk.
echo.
(
echo list disk
) > "%TEMP%\dp_dsk.txt"
diskpart /s "%TEMP%\dp_dsk.txt"
del "%TEMP%\dp_dsk.txt" >nul 2>&1

echo.
set /p "dsknum=Enter Disk Number to Wipe (Disk 0 is strictly blocked): "
echo %dsknum%| findstr /r "^[1-9][0-9]*$" >nul
if %errorLevel% neq 0 (
    color 0B
    echo [BLOCKED/INVALID] Disk 0 or invalid number is not allowed!
    pause
    goto MENU
)

set /p "wconf=WARNING: ALL partitions on Disk %dsknum% will be erased! Type WIPE to proceed: "
if /i not "%wconf%"=="WIPE" (
    color 0B
    goto MENU
)

(
echo select disk %dsknum%
echo clean
echo create partition primary
echo format fs=ntfs quick
echo assign
) > "%TEMP%\dp_wipe.txt"
diskpart /s "%TEMP%\dp_wipe.txt" >> "%LOGFILE%" 2>&1
echo [SUCCESS] Disk %dsknum% cleaned and formatted as a fresh single volume!
del "%TEMP%\dp_wipe.txt" >nul 2>&1
color 0B
echo.
pause
goto MENU

:: -------------------------------------------------------------------
:OFFLINE_REBOOT
cls
echo =========================================================
echo   REBOOT TO WINDOWS RECOVERY (OFFLINE RESIZE)
echo =========================================================
echo When Windows Recovery loads:
echo  1. Go to Troubleshoot ^> Advanced Options ^> Command Prompt
echo  2. Type: diskpart
echo  3. Type: list volume
echo  4. Type: select volume C  (Check actual letter in WinRE!)
echo  5. Type: shrink desired=51200  (Example for 50GB)
echo  6. Type: exit, then close CMD and continue to Windows.
echo.
set /p "rconf=Reboot PC into Recovery Mode right now? (Y/N): "
if /i "%rconf%"=="Y" (
    echo [LOG] Rebooted into WinRE at %TIME% >> "%LOGFILE%"
    shutdown /r /o /f /t 0
)
goto MENU

:: -------------------------------------------------------------------
:CONV_NTFS
cls
echo =========================================================
echo   CONVERT FAT32 DRIVE TO NTFS (WITHOUT DATA LOSS)
echo =========================================================
echo Useful when a USB drive or partition shows "File is too large"
echo error for files bigger than 4 GB.
echo.
set "cdrv="
set /p "cdrv=Enter FAT32 Drive Letter to convert to NTFS (e.g., E): "
set "cdrv=%cdrv:~0,1%"
if "%cdrv%"=="" goto MENU
if /i "%cdrv%"=="C" (
    echo [INFO] C: is already NTFS.
    pause
    goto MENU
)

set /p "cconf=Convert %cdrv%: from FAT32 to NTFS without formatting? (Y/N): "
if /i not "%cconf%"=="Y" goto MENU

convert %cdrv%: /fs:ntfs /v
echo [LOG] Converted %cdrv%: to NTFS at %TIME% >> "%LOGFILE%"
echo.
pause
goto MENU

:: -------------------------------------------------------------------
:BOOTABLE_USB
cls
color 0E
echo =========================================================
echo   BOOTABLE WINDOWS USB MAKER (RUFUS ALTERNATIVE)
echo =========================================================
echo Creates a bootable Windows 10/11 USB from an ISO file.
echo Note: Disk 0 is strictly blocked for safety.
echo.
(
echo list disk
) > "%TEMP%\dp_usb_l.txt"
diskpart /s "%TEMP%\dp_usb_l.txt"
del "%TEMP%\dp_usb_l.txt" >nul 2>&1

echo.
set /p "udsk=1. Enter USB Disk Number (e.g., 1 or 2): "
echo %udsk%| findstr /r "^[1-9][0-9]*$" >nul
if %errorLevel% neq 0 (
    color 0B
    echo [BLOCKED/INVALID] Invalid Disk Number or Disk 0 blocked!
    pause
    goto MENU
)

set /p "isopath=2. Drag and drop Windows ISO file here (or paste path): "
set "isopath=%isopath:"=%"
if not exist "%isopath%" (
    color 0B
    echo [X] ISO file not found at: "%isopath%"
    pause
    goto MENU
)

echo.
set /p "uconf=WARNING: All data on Disk %udsk% will be erased! Type FLASH to start: "
if /i not "%uconf%"=="FLASH" (
    color 0B
    goto MENU
)

echo [*] Formatting USB Drive (NTFS + Active)...
(
echo select disk %udsk%
echo clean
echo create partition primary
echo select partition 1
echo active
echo format fs=ntfs quick label="WIN_BOOT"
echo assign letter=U
) > "%TEMP%\dp_bootusb.txt"
diskpart /s "%TEMP%\dp_bootusb.txt" >> "%LOGFILE%" 2>&1
del "%TEMP%\dp_bootusb.txt" >nul 2>&1

echo [*] Mounting ISO and copying setup files to U:\ (Please wait 3-8 mins)...
powershell -NoProfile -Command ^
"$iso = Mount-DiskImage -ImagePath '%isopath%' -PassThru; ^
$src = ($iso | Get-Volume).DriveLetter + ':\'; ^
Write-Host ('Copying from ' + $src + ' to U:\ ...') -ForegroundColor Cyan; ^
robocopy $src 'U:\' /E /R:1 /W:1 /NP; ^
& ($src + 'boot\bootsect.exe') /nt60 U: /force /mbr; ^
Dismount-DiskImage -ImagePath '%isopath%'"

echo [LOG] Created Bootable USB on Disk %udsk% from %isopath% at %TIME% >> "%LOGFILE%"
echo.
echo [SUCCESS] Bootable Windows USB is ready on Drive U:\ !
color 0B
pause
goto MENU

:: -------------------------------------------------------------------
:VHDX_MGR
cls
echo =========================================================
echo   VIRTUAL HARD DISK (VHDX) MANAGER (SECRET / TEST DRIVE)
echo =========================================================
echo Create a virtual disk file (.vhdx) that acts like a real drive,
echo and hide/unmount it anytime with one click!
echo.
echo  [1] Create & Mount New Virtual Drive (.vhdx)
echo  [2] Mount / Attach Existing (.vhdx) File
echo  [3] Hide / Detach Virtual Drive (.vhdx)
echo  [0] Back to Menu
set /p "vopt=Choose [0-3]: "

if "%vopt%"=="1" (
    set /p "vpath=Enter full path for new VHDX (e.g., D:\SecretVault.vhdx): "
    set "vpath=!vpath:"=!"
    set /p "vgb=Enter size in GB (e.g., 20): "
    set /a "vmb=!vgb!*1024"
    (
    echo create vdisk file="!vpath!" maximum=!vmb! type=expandable
    echo select vdisk file="!vpath!"
    echo attach vdisk
    echo create partition primary
    echo format fs=ntfs label="VirtualDrive" quick
    echo assign
    ) > "%TEMP%\dp_vhd.txt"
    diskpart /s "%TEMP%\dp_vhd.txt" >> "%LOGFILE%" 2>&1
    del "%TEMP%\dp_vhd.txt" >nul 2>&1
    echo [SUCCESS] Virtual Drive created and mounted!
    pause
)
if "%vopt%"=="2" (
    set /p "vpath=Drag & drop existing .vhdx file here: "
    set "vpath=!vpath:"=!"
    (
    echo select vdisk file="!vpath!"
    echo attach vdisk
    ) > "%TEMP%\dp_vhd_m.txt"
    diskpart /s "%TEMP%\dp_vhd_m.txt" >> "%LOGFILE%" 2>&1
    del "%TEMP%\dp_vhd_m.txt" >nul 2>&1
    echo [SUCCESS] Virtual Drive mounted!
    pause
)
if "%vopt%"=="3" (
    set /p "vpath=Drag & drop .vhdx file to hide/unmount: "
    set "vpath=!vpath:"=!"
    (
    echo select vdisk file="!vpath!"
    echo detach vdisk
    ) > "%TEMP%\dp_vhd_d.txt"
    diskpart /s "%TEMP%\dp_vhd_d.txt" >> "%LOGFILE%" 2>&1
    del "%TEMP%\dp_vhd_d.txt" >nul 2>&1
    echo [SUCCESS] Virtual Drive detached and hidden!
    pause
)
goto MENU

:: -------------------------------------------------------------------
:BITLOCKER_MGR
cls
echo =========================================================
echo   BITLOCKER DRIVE ENCRYPTION & RECOVERY KEY BACKUP
echo =========================================================
echo  [1] Check BitLocker Status (All Drives)
echo  [2] Backup Recovery Key to Text File
echo  [3] Lock a BitLocker Drive
echo  [4] Unlock a BitLocker Drive (With Password)
echo  [0] Back to Menu
set /p "blopt=Choose [0-4]: "

if "%blopt%"=="1" (
    manage-bde -status
    pause
)
if "%blopt%"=="2" (
    set /p "bldrv=Enter Drive Letter (e.g., C or D): "
    set "bldrv=!bldrv:~0,1!"
    manage-bde -protectors -get !bldrv!: > "%~dp0BitLocker_Recovery_!bldrv!.txt"
    echo [SUCCESS] Recovery key saved to BitLocker_Recovery_!bldrv!.txt
    start notepad "%~dp0BitLocker_Recovery_!bldrv!.txt"
)
if "%blopt%"=="3" (
    set /p "bldrv=Enter Drive Letter to LOCK (e.g., D): "
    manage-bde -lock !bldrv:~0,1!: -ForceDismount
    pause
)
if "%blopt%"=="4" (
    set /p "bldrv=Enter Drive Letter to UNLOCK (e.g., D): "
    manage-bde -unlock !bldrv:~0,1!: -pw
    pause
)
goto MENU

:: -------------------------------------------------------------------
:CONTEXT_MENU
cls
echo =========================================================
echo   WINDOWS DESKTOP RIGHT-CLICK MENU INTEGRATION
echo =========================================================
echo  [1] Add "Open MiniDisk Pro" to Desktop Right-Click Menu
echo  [2] Remove "Open MiniDisk Pro" from Right-Click Menu
echo  [0] Back to Menu
set /p "cmopt=Choose [0-2]: "

if "%cmopt%"=="1" (
    reg add "HKCR\Directory\Background\shell\MiniDiskPro" /ve /d "Open MiniDisk CMD Pro" /f >nul
    reg add "HKCR\Directory\Background\shell\MiniDiskPro" /v "Icon" /d "imageres.dll,-27" /f >nul
    reg add "HKCR\Directory\Background\shell\MiniDiskPro\command" /ve /d "\"%~f0\"" /f >nul
    echo [SUCCESS] Added to Desktop Right-Click Menu!
    pause
)
if "%cmopt%"=="2" (
    reg delete "HKCR\Directory\Background\shell\MiniDiskPro" /f >nul 2>&1
    echo [SUCCESS] Removed from Desktop Right-Click Menu!
    pause
)
goto MENU

:: -------------------------------------------------------------------
:EXIT_APP
echo Session Ended: %DATE% %TIME% >> "%LOGFILE%"
set /p "olog=Do you want to view MiniDisk_Log.txt before exiting? (Y/N): "
if /i "%olog%"=="Y" start notepad "%LOGFILE%"
exit /b
