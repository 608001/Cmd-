@echo off
title Windows Utility Enterprise v5.1 (WMIC-Free Pro)
setlocal EnableDelayedExpansion

:: 1. Auto-Elevate to Administrator
net session >nul 2>&1
if %errorLevel% neq 0 (
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

:: 2. Set Console Dimensions & UTF-8 Support
mode con: cols=160 lines=55
chcp 65001 >nul 2>&1

:: ==================== SECURITY AUTHENTICATION (PASS: 8001) ====================
set "TRIES=0"
:AUTH_SCREEN
cls
echo.
echo.
powershell -NoProfile -Command ^
"$e=[char]27; $c=\"$e[96m\"; $y=\"$e[93m\"; $r=\"$e[91m\"; $w=\"$e[97m\"; $g=\"$e[92m\"; $rst=\"$e[0m\";" ^
"Write-Host \"                                        $c╔══════════════════════════════════════════════════════════════════════╗$rst\";" ^
"Write-Host \"                                        $c║$rst  $y★ WINDOWS UTILITY - ENTERPRISE DISK & SYSTEM SUITE v5.1 ★$rst          $c║$rst\";" ^
"Write-Host \"                                        $c║$rst  $w Partition Wizard + Macrium X + Debloater + Auto-Heal Engine$rst       $c║$rst\";" ^
"Write-Host \"                                        $c╠══════════════════════════════════════════════════════════════════════╣$rst\";" ^
"Write-Host \"                                        $c║$rst  $r[SECURITY LOCK ACTIVE]$rst Administrator Access PIN Required              $c║$rst\";" ^
"Write-Host \"                                        $c╚══════════════════════════════════════════════════════════════════════╝$rst\";"

echo.
set "PASS_INPUT="
set /p "PASS_INPUT=                                        [PIN] Enter Security Passcode to Unlock > "

if "%PASS_INPUT%"=="8001" goto AUTH_OK

set /a TRIES+=1
echo.
echo                                         [ACCESS DENIED] Galat Password! Attempt %TRIES% of 3.
timeout /t 2 >nul
if %TRIES% geq 3 exit /b
goto AUTH_SCREEN

:AUTH_OK
title Windows Utility Enterprise v5.1 [Administrator]

:: ==================== MAIN SPLIT-SCREEN DASHBOARD ====================
:MAIN_MASTER_UI
cls
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
"$ESC = [char]27;" ^
"$rst = \"$ESC[0m\"; $hdr = \"$ESC[48;5;17;97m\"; $cyn = \"$ESC[96m\"; $blu = \"$ESC[44;97m\"; $red = \"$ESC[41;97m\"; $pur = \"$ESC[45;97m\"; $gld = \"$ESC[43;30m\";" ^
"$grn = \"$ESC[92m\"; $ylw = \"$ESC[93m\"; $wht = \"$ESC[97m\"; $gry = \"$ESC[90m\"; $bBlu = \"$ESC[44;97m\"; $bGrn = \"$ESC[42;30m\"; $bYlw = \"$ESC[43;30m\"; $bRed = \"$ESC[41;97m\"; $bPur = \"$ESC[45;97m\"; $bCyn = \"$ESC[46;30m\";" ^
"" ^
"$osObj = Get-CimInstance Win32_OperatingSystem;" ^
"$os = ($osObj.Caption -replace 'Microsoft ', '').Trim();" ^
"$ram = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 1);" ^
"$cpu = (Get-CimInstance Win32_Processor | Select-Object -First 1).Name.Trim();" ^
"if ($cpu.Length -gt 28) { $cpu = $cpu.Substring(0,28) };" ^
"$up = (Get-Date) - $osObj.LastBootUpTime;" ^
"$upStr = '{0}d {1}h {2}m' -f $up.Days, $up.Hours, $up.Minutes;" ^
"$banner = \"  ★ WINDOWS UTILITY v5.1  |  HOST: $env:COMPUTERNAME  |  $os  |  RAM: ${ram}GB  |  UPTIME: $upStr  |  [ADMIN UNLOCKED]  \";" ^
"Write-Host ($hdr + $banner.PadRight(158) + $rst);" ^
"" ^
"$L = @(" ^
"  ($gld + ' ★ TECHNICIAN 1-CLICK & KEY TOOLS     ' + $rst)," ^
"  (' ' + $ylw + '[Q]' + $rst + ' Aiken 1-Click Auto-Partition+Tweaks')," ^
"  (' ' + $grn + '[K]' + $rst + ' Windows OEM Key & Activation Backup ')," ^
"  (' ' + $grn + '[D]' + $rst + ' Full Driver Backup & Restore Engine ')," ^
"  (' ' + $grn + '[B]' + $rst + ' BitLocker Key Export & ON/OFF Tool  ')," ^
"  '══════════════════════════════════════'," ^
"  ($blu + ' ◆ PARTITION WIZARD PRO ENGINE        ' + $rst)," ^
"  (' ' + $grn + '[1]' + $rst + ' Move/Resize & Split Volume          ')," ^
"  (' ' + $grn + '[2]' + $rst + ' Extend Volume (Merge Unallocated)   ')," ^
"  (' ' + $grn + '[3]' + $rst + ' Change / Hide Drive Letter          ')," ^
"  (' ' + $grn + '[4]' + $rst + ' Change Volume Label                 ')," ^
"  (' ' + $grn + '[5]' + $rst + ' Format Volume (NTFS/exFAT/FAT32)    ')," ^
"  (' ' + $grn + '[6]' + $rst + ' Delete Volume (Make Unallocated)    ')," ^
"  (' ' + $grn + '[7]' + $rst + ' Check FS (CHKDSK) & SSD TRIM        ')," ^
"  (' ' + $grn + '[8]' + $rst + ' Space Analyzer & SMART Health       ')," ^
"  '══════════════════════════════════════'," ^
"  ($red + ' ◆ MACRIUM REFLECT X SERVER SUITE     ' + $rst)," ^
"  (' ' + $ylw + '[9]' + $rst + '  Image Disk/Partition (VHDX)        ')," ^
"  (' ' + $ylw + '[10]' + $rst + ' Folder Incremental Backup (Robocopy)')," ^
"  (' ' + $ylw + '[11]' + $rst + ' Mount & Explore VHDX Backup Image   ')," ^
"  (' ' + $ylw + '[12]' + $rst + ' Image Guardian (Ransomware Lock)    ')," ^
"  (' ' + $ylw + '[13]' + $rst + ' Schedule Daily Auto-Backup Task     ')," ^
"  (' ' + $ylw + '[14]' + $rst + ' Fix VSS Shadow Copy Services        ')," ^
"  '══════════════════════════════════════'," ^
"  ($pur + ' ◆ AIKEN, WINRE & DEBLOAT/REPAIR SUITE' + $rst)," ^
"  (' ' + $ylw + '[A]' + $rst + '  Aiken Custom C: Shrink Fixer        ')," ^
"  (' ' + $ylw + '[W]' + $rst + '  Move Recovery to Very End (Auto)    ')," ^
"  (' ' + $ylw + '[P]' + $rst + '  Move/Relocate Any Data Partition    ')," ^
"  (' ' + $wht + '[15]' + $rst + ' Migrate OS / Clone Disk Prep        ')," ^
"  (' ' + $wht + '[16]' + $rst + ' Deleted File & Partition Scanner    ')," ^
"  (' ' + $grn + '[17]' + $rst + ' Pagefile Transfer: C: -> D:          ')," ^
"  (' ' + $grn + '[18]' + $rst + ' Pagefile Transfer: D: -> C:          ')," ^
"  (' ' + $wht + '[19]' + $rst + ' Unlock Unmovable Files (Shrink Prep) ')," ^
"  (' ' + $wht + '[20]' + $rst + ' Bootable USB Maker & Deep Clean C:  ')," ^
"  (' ' + $cyn + '[21]' + $rst + ' Windows Bloatware & Ads Cleaner     ')," ^
"  (' ' + $cyn + '[22]' + $rst + ' SFC + DISM 1-Click OS Auto-Heal     ')," ^
"  (' ' + $cyn + '[23]' + $rst + ' God Mode & Safe Mode Controller     ')," ^
"  (' ' + $cyn + '[24]' + $rst + ' Battery Health & Cycle Report       ')," ^
"  (' ' + $cyn + '[25]' + $rst + ' 1-Click App Installer (Winget)      ')," ^
"  (' ' + $cyn + '[26]' + $rst + ' Install Legacy WMIC Feature (Win11) ')," ^
"  (' ' + $wht + '[M]' + $rst + '  MBR to GPT   ' + $wht + '[F]' + $rst + ' FAT32->NTFS         ')," ^
"  '══════════════════════════════════════'," ^
"  (' ' + $grn + '[R]' + $rst + ' Refresh   ' + $ylw + '[L]' + $rst + ' Lock   ' + $red + '[0]' + $rst + ' Exit         ')" ^
");" ^
"" ^
"$R = @();" ^
"$bat = Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue;" ^
"$batTxt = if ($bat) { \"$($bat.EstimatedChargeRemaining)%% (Charging/Active)\" } else { 'AC Desktop Power' };" ^
"$wmicStat = if (Get-Command wmic.exe -ErrorAction SilentlyContinue) { 'Installed' } else { 'CIM-Native' };" ^
"$R += ($cyn + \" ◆ HARDWARE: $wht$cpu $cyn| POWER: $grn$batTxt $cyn| ENGINE: $ylw$wmicStat\" + $rst);" ^
"$R += ($ylw + ' ◆ LIVE STORAGE & PARTITION TELEMETRY' + $rst);" ^
"$R += ($cyn + '──────┬──────┬───────┬──────────────────┬──────────┬───────────┬───────────┬────────────────────────────────' + $rst);" ^
"$R += ($wht + ' Disk │ Part │ Drive │ Label            │ FS       │ Total(GB) │ Free(GB)  │ Capacity Usage Bar             ' + $rst);" ^
"$R += ($cyn + '──────┼──────┼───────┼──────────────────┼──────────┼───────────┼───────────┼────────────────────────────────' + $rst);" ^
"" ^
"$disks = Get-Disk | Sort-Object Number;" ^
"foreach ($d in $disks) {" ^
"  $parts = Get-Partition -DiskNumber $d.Number -ErrorAction SilentlyContinue | Sort-Object Offset;" ^
"  foreach ($p in $parts) {" ^
"    $vol = Get-Volume -Partition $p -ErrorAction SilentlyContinue;" ^
"    $drv = if ($p.DriveLetter) { \"$($p.DriveLetter):\" } else { '*' };" ^
"    $lbl = if ($vol -and $vol.FileSystemLabel) { $vol.FileSystemLabel } else { if ($p.DriveLetter) { 'Local Disk' } else { $p.Type } };" ^
"    if ($lbl.Length -gt 16) { $lbl = $lbl.Substring(0,16) };" ^
"    $fs  = if ($vol -and $vol.FileSystem) { $vol.FileSystem } else { 'System' };" ^
"    $tot = [math]::Round($p.Size / 1GB, 1);" ^
"    $fre = if ($vol) { [math]::Round($vol.SizeRemaining / 1GB, 1) } else { 0 };" ^
"    $use = [math]::Max(0, $tot - $fre);" ^
"    $pct = if ($tot -gt 0 -and $drv -ne '*') { [math]::Round(($use / $tot) * 100) } else { 0 };" ^
"    $fill = [int][math]::Round(($pct / 100) * 18);" ^
"    $bCol = if ($pct -gt 85) { $red } elseif ($drv -eq 'C:') { $ylw } else { $grn };" ^
"    $bar = $bCol + ('▰' * $fill) + $gry + ('▱' * (18 - $fill)) + $rst + (' {0,3}%%' -f $pct);" ^
"    $R += (' Dsk{0,-1} │ {1,-4} │ {2,-5} │ {3,-16} │ {4,-8} │ {5,9:N1} │ {6,9:N1} │ {7}' -f $d.Number, $p.PartitionNumber, $drv, $lbl, $fs, $tot, $fre, $bar);" ^
"  }" ^
"}" ^
"" ^
"$R += ($cyn + '════════════════════════════════════════════════════════════════════════════════════════════════════════════════' + $rst);" ^
"$R += ($ylw + ' ◆ GRAPHICAL DISK ARCHITECTURE MAP (COLOR-CODED PARTITIONS & UNALLOCATED SPACE)' + $rst);" ^
"$R += ($cyn + '────────────────────────────────────────────────────────────────────────────────────────────────────────────────' + $rst);" ^
"" ^
"foreach ($d in $disks) {" ^
"  $totGB = [math]::Round($d.Size / 1GB, 1);" ^
"  $allocGB = [math]::Round((($d | Get-Partition -ErrorAction SilentlyContinue | Measure-Object Size -Sum).Sum) / 1GB, 1);" ^
"  $unallocGB = [math]::Max(0, [math]::Round($totGB - $allocGB, 1));" ^
"  $hCol = if ($d.HealthStatus -eq 'Healthy') { $grn } else { $red };" ^
"  $R += ($cyn + \" ▣ DISK $($d.Number): $wht$($d.FriendlyName) $cyn| $totGB GB | $($d.PartitionStyle) | $hCol$($d.HealthStatus)$rst\");" ^
"  $parts = Get-Partition -DiskNumber $d.Number -ErrorAction SilentlyContinue | Sort-Object Offset;" ^
"  $blkLine = '   ';" ^
"  foreach ($p in $parts) {" ^
"    $sz = [math]::Round($p.Size / 1GB, 1);" ^
"    $let = if ($p.DriveLetter) { \"$($p.DriveLetter):\" } elseif ($p.Type -eq 'Recovery') { 'WinRE' } elseif ($p.Type -eq 'System') { 'EFI' } else { 'SYS' };" ^
"    $bg = if ($p.DriveLetter -eq 'C') { $bYlw } elseif ($p.DriveLetter) { $bGrn } elseif ($p.Type -eq 'Recovery') { $bPur } else { $bBlu };" ^
"    $blkLine += \"$bg [ $let ${sz}GB ] $rst \";" ^
"  }" ^
"  if ($unallocGB -gt 0.2) {" ^
"    $blkLine += \"$bRed [ UNALLOCATED ${unallocGB}GB ] $rst\";" ^
"  }" ^
"  $R += $blkLine;" ^
"  $R += '';" ^
"}" ^
"" ^
"$R += ($cyn + '════════════════════════════════════════════════════════════════════════════════════════════════════════════════' + $rst);" ^
"$R += ($gry + ' LEGEND: ' + $bYlw + ' OS (C:) ' + $rst + ' ' + $bGrn + ' Data Drive ' + $rst + ' ' + $bBlu + ' EFI/System ' + $rst + ' ' + $bPur + ' WinRE Recovery ' + $rst + ' ' + $bRed + ' Unallocated Space ' + $rst);" ^
"" ^
"$maxRows = [math]::Max($L.Count, $R.Count);" ^
"for ($i = 0; $i -lt $maxRows; $i++) {" ^
"  $leftTxt  = if ($i -lt $L.Count) { $L[$i] } else { ' ' * 38 };" ^
"  $rightTxt = if ($i -lt $R.Count) { $R[$i] } else { '' };" ^
"  Write-Host (\"$leftTxt $cyn║$rst $rightTxt\");" ^
"}" ^
"Write-Host ($cyn + ('═' * 158) + $rst);"

set "CHOICE="
set /p "CHOICE= [ENTER COMMAND] Select Option (Q, K, D, B, 1-26, A, W, P, M, F, R, L, 0) > "

:: ==================== MENU ROUTING ====================
if /i "%CHOICE%"=="0" exit /b
if /i "%CHOICE%"=="R" goto MAIN_MASTER_UI
if /i "%CHOICE%"=="L" goto AUTH_SCREEN
if /i "%CHOICE%"=="Q" goto OPT_Q
if /i "%CHOICE%"=="K" goto OPT_K
if /i "%CHOICE%"=="D" goto OPT_D
if /i "%CHOICE%"=="B" goto OPT_B
if "%CHOICE%"=="1" goto OPT_1
if "%CHOICE%"=="2" goto OPT_2
if "%CHOICE%"=="3" goto OPT_3
if "%CHOICE%"=="4" goto OPT_4
if "%CHOICE%"=="5" goto OPT_5
if "%CHOICE%"=="6" goto OPT_6
if "%CHOICE%"=="7" goto OPT_7
if "%CHOICE%"=="8" goto OPT_8
if "%CHOICE%"=="9" goto OPT_9
if "%CHOICE%"=="10" goto OPT_10
if "%CHOICE%"=="11" goto OPT_11
if "%CHOICE%"=="12" goto OPT_12
if "%CHOICE%"=="13" goto OPT_13
if "%CHOICE%"=="14" goto OPT_14
if /i "%CHOICE%"=="A" goto OPT_A
if /i "%CHOICE%"=="W" goto OPT_W
if /i "%CHOICE%"=="P" goto OPT_P
if "%CHOICE%"=="15" goto OPT_15
if "%CHOICE%"=="16" goto OPT_16
if "%CHOICE%"=="17" goto OPT_17
if "%CHOICE%"=="18" goto OPT_18
if "%CHOICE%"=="19" goto OPT_19
if "%CHOICE%"=="20" goto OPT_20
if "%CHOICE%"=="21" goto OPT_21
if "%CHOICE%"=="22" goto OPT_22
if "%CHOICE%"=="23" goto OPT_23
if "%CHOICE%"=="24" goto OPT_24
if "%CHOICE%"=="25" goto OPT_25
if "%CHOICE%"=="26" goto OPT_26
if /i "%CHOICE%"=="M" goto OPT_M
if /i "%CHOICE%"=="F" goto OPT_F

echo [!] Invalid Selection!
timeout /t 1 >nul
goto MAIN_MASTER_UI

:: ==================== OPTION IMPLEMENTATIONS ====================

:OPT_Q
cls
echo ==============================================================================
echo  [Q] AIKEN 1-CLICK AUTO-PARTITION + ENTERPRISE PERFORMANCE TWEAKS
echo ==============================================================================
set /p "CFM=Run Aiken 1-Click Technician Optimization? (Y/N): "
if /i not "%CFM%"=="Y" goto MAIN_MASTER_UI
powershell -NoProfile -Command ^
"powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 | Out-Null;" ^
"powercfg /setactive e9a42b02-d5df-448d-aa00-03f14749eb61;" ^
"Write-Host '[+] Ultimate Performance Power Plan Activated!' -ForegroundColor Green;" ^
"reg add 'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters' /v EnablePrefetcher /t REG_DWORD /d 3 /f | Out-Null;" ^
"Write-Host '[+] Memory Prefetcher & SSD Caching Tuned!' -ForegroundColor Green;" ^
"$sup = Get-PartitionSupportedSize -DriveLetter C;" ^
"$maxShrinkGB = [math]::Round((($sup.SizeMax - $sup.SizeMin) / 1GB), 1);" ^
"Write-Host \"[i] C: Drive se maximum $maxShrinkGB GB shrink kiya ja sakta hai.\" -ForegroundColor Cyan;"
pause
goto MAIN_MASTER_UI

:OPT_K
cls
echo ==============================================================================
echo  [K] WINDOWS OEM KEY & DIGITAL ACTIVATION BACKUP
echo ==============================================================================
set "OUT_DIR=%USERPROFILE%\Desktop\WinUtility_Backup"
if not exist "%OUT_DIR%" mkdir "%OUT_DIR%"
powershell -NoProfile -Command ^
"$oa3 = (Get-CimInstance -Query 'select * from SoftwareLicensingService').OA3xOriginalProductKey;" ^
"$status = Get-CimInstance SoftwareLicensingProduct -Filter \"Name like 'Windows%%' and LicenseStatus = 1\" | Select-Object -First 1;" ^
"$report = @(" ^
"  '=== WINDOWS ACTIVATION & OEM KEY REPORT ==='," ^
"  \"Date: $(Get-Date)\"," ^
"  \"Computer Name: $env:COMPUTERNAME\"," ^
"  \"Edition: $($status.Name)\"," ^
"  \"BIOS Embedded OEM Key: $(if($oa3){$oa3}else{'Not Found / Digital License'})\"," ^
"  \"Partial Product Key: $($status.PartialProductKey)\"," ^
"  \"License Status: $(if($status.LicenseStatus -eq 1){'Licensed / Activated'}else{'Unlicensed'})\"" ^
");" ^
"$report | Tee-Object -FilePath '%OUT_DIR%\Windows_OEM_Key_Backup.txt';" ^
"Write-Host \"`n[+] Report saved to: %OUT_DIR%\Windows_OEM_Key_Backup.txt\" -ForegroundColor Green;"
pause
goto MAIN_MASTER_UI

:OPT_D
cls
echo ==============================================================================
echo  [D] FULL DRIVER BACKUP & RESTORE ENGINE (DISM)
echo ==============================================================================
echo  [1] Export All Third-Party Drivers to Desktop\WinUtility_Backup\Drivers
echo  [2] Restore Drivers from Folder
set /p "DMODE=Select Mode (1 or 2): "
set "DRV_DIR=%USERPROFILE%\Desktop\WinUtility_Backup\Drivers"
if "%DMODE%"=="1" (
    if not exist "%DRV_DIR%" mkdir "%DRV_DIR%"
    dism /online /export-driver /destination:"%DRV_DIR%"
    echo [+] All Drivers Exported to %DRV_DIR%
)
if "%DMODE%"=="2" (
    set /p "SRC_DRV=Enter Driver Backup Folder Path: "
    pnputil /add-driver "!SRC_DRV!\*.inf" /subdirs /install
)
pause
goto MAIN_MASTER_UI

:OPT_B
cls
echo ==============================================================================
echo  [B] BITLOCKER KEY EXPORT & MANAGEMENT TOOL
echo ==============================================================================
set "OUT_DIR=%USERPROFILE%\Desktop\WinUtility_Backup"
if not exist "%OUT_DIR%" mkdir "%OUT_DIR%"
manage-bde -status > "%OUT_DIR%\BitLocker_Status_And_Keys.txt"
manage-bde -protectors -get C: >> "%OUT_DIR%\BitLocker_Status_And_Keys.txt" 2>nul
type "%OUT_DIR%\BitLocker_Status_And_Keys.txt"
echo.
echo [+] Saved to %OUT_DIR%\BitLocker_Status_And_Keys.txt
echo [1] Suspend/Disable BitLocker on C:   [2] Enable BitLocker on C:   [0] Back
set /p "BOPT=Choice: "
if "%BOPT%"=="1" manage-bde -off C:
if "%BOPT%"=="2" manage-bde -on C: -RecoveryPassword
pause
goto MAIN_MASTER_UI

:OPT_1
cls
echo ==============================================================================
echo  [1] SHRINK / SPLIT VOLUME (CREATE NEW PARTITION)
echo ==============================================================================
set /p "S_DRV=Enter Drive Letter to Shrink (e.g. C or D): "
set /p "S_MB=Enter Size in MB to Shrink (e.g. 51200 for 50GB): "
powershell -NoProfile -Command ^
"$drv = '%S_DRV%'.Trim(':');" ^
"$p = Get-Partition -DriveLetter $drv;" ^
"$newSize = $p.Size - (%S_MB% * 1MB);" ^
"Resize-Partition -DriveLetter $drv -Size $newSize;" ^
"Write-Host '[+] Partition Shrunk Successfully!' -ForegroundColor Green;" ^
"$fmt = Read-Host 'Format unallocated space as new NTFS volume now? (Y/N)';" ^
"if ($fmt -eq 'Y') {" ^
"  $np = New-Partition -DiskNumber $p.DiskNumber -UseMaximumSize -AssignDriveLetter;" ^
"  Format-Volume -Partition $np -FileSystem NTFS -NewFileSystemLabel 'New Volume' -Confirm:$false;" ^
"  Write-Host \"[+] New Drive $($np.DriveLetter): Created and Formatted!\" -ForegroundColor Green;" ^
"}"
pause
goto MAIN_MASTER_UI

:OPT_2
cls
echo ==============================================================================
echo  [2] EXTEND VOLUME (MERGE ADJACENT UNALLOCATED SPACE)
echo ==============================================================================
set /p "E_DRV=Enter Drive Letter to Extend (e.g. C or D): "
powershell -NoProfile -Command ^
"$drv = '%E_DRV%'.Trim(':');" ^
"$sup = Get-PartitionSupportedSize -DriveLetter $drv;" ^
"Resize-Partition -DriveLetter $drv -Size $sup.SizeMax;" ^
"Write-Host \"[+] Drive ${drv}: Extended to Maximum Available Space!\" -ForegroundColor Green;"
pause
goto MAIN_MASTER_UI

:OPT_3
cls
echo ==============================================================================
echo  [3] CHANGE OR HIDE DRIVE LETTER
echo ==============================================================================
set /p "OLD_L=Enter Current Drive Letter (e.g. E): "
set /p "NEW_L=Enter New Drive Letter (or type HIDE to remove letter): "
if /i "%NEW_L%"=="HIDE" (
    powershell -Command "Remove-PartitionAccessPath -DriveLetter '%OLD_L%' -AccessPath '%OLD_L%:\'"
    echo [+] Drive %OLD_L%: Hidden!
) else (
    powershell -Command "Set-Partition -DriveLetter '%OLD_L%' -NewDriveLetter '%NEW_L%'"
    echo [+] Drive Letter Changed to %NEW_L%:!
)
pause
goto MAIN_MASTER_UI

:OPT_4
cls
echo ==============================================================================
echo  [4] CHANGE VOLUME LABEL
echo ==============================================================================
set /p "L_DRV=Enter Drive Letter (e.g. D): "
set /p "L_NAM=Enter New Label Name: "
label %L_DRV%: %L_NAM%
echo [+] Label Updated!
pause
goto MAIN_MASTER_UI

:OPT_5
cls
echo ==============================================================================
echo  [5] FORMAT VOLUME (NTFS / exFAT / FAT32)
echo ==============================================================================
set /p "F_DRV=Enter Drive Letter to Format (C: is BLOCKED for safety): "
if /i "%F_DRV%"=="C" (echo [!] ERROR: Formatting C: drive is blocked! & pause & goto MAIN_MASTER_UI)
set /p "F_SYS=Enter File System (NTFS / exFAT): "
set /p "F_LBL=Enter Volume Label: "
set /p "F_CFM=Type YES to confirm formatting %F_DRV%: > "
if /i "%F_CFM%"=="YES" (
    powershell -Command "Format-Volume -DriveLetter '%F_DRV%' -FileSystem '%F_SYS%' -NewFileSystemLabel '%F_LBL%' -Confirm:$false"
    echo [+] Format Complete!
)
pause
goto MAIN_MASTER_UI

:OPT_6
cls
echo ==============================================================================
echo  [6] DELETE VOLUME (CONVERT TO UNALLOCATED SPACE)
echo ==============================================================================
set /p "DEL_DRV=Enter Drive Letter to DELETE (C: is BLOCKED): "
if /i "%DEL_DRV%"=="C" (echo [!] ERROR: Deleting C: drive is blocked! & pause & goto MAIN_MASTER_UI)
set /p "DEL_CFM=ALL DATA WILL BE LOST! Type DELETE to confirm > "
if /i "%DEL_CFM%"=="DELETE" (
    powershell -Command "Remove-Partition -DriveLetter '%DEL_DRV%' -Confirm:$false"
    echo [+] Partition Deleted!
)
pause
goto MAIN_MASTER_UI

:OPT_7
cls
echo ==============================================================================
echo  [7] CHECK FILE SYSTEM (CHKDSK) & SSD TRIM OPTIMIZER
echo ==============================================================================
set /p "CHK_DRV=Enter Drive Letter (e.g. C or D): "
chkdsk %CHK_DRV%: /scan
defrag %CHK_DRV%: /O
pause
goto MAIN_MASTER_UI

:OPT_8
cls
echo ==============================================================================
echo  [8] STORAGE SMART HEALTH & LARGE FOLDER ANALYZER
echo ==============================================================================
powershell -NoProfile -Command ^
"Write-Host '--- PHYSICAL DISK SMART & WEAR LEVEL ---' -ForegroundColor Yellow;" ^
"Get-PhysicalDisk | Get-StorageReliabilityCounter | Select-Object DeviceId, Temperature, Wear, ReadErrorsTotal, WriteErrorsTotal | Format-Table -AutoSize;" ^
"Write-Host '--- TOP 10 LARGEST FOLDERS ON C:\ ---' -ForegroundColor Yellow;" ^
"Get-ChildItem C:\ -Directory -ErrorAction SilentlyContinue | ForEach-Object {" ^
"  $sz = (Get-ChildItem $_.FullName -Recurse -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum / 1GB;" ^
"  [PSCustomObject]@{ Folder = $_.FullName; SizeGB = [math]::Round($sz, 2) }" ^
"} | Sort-Object SizeGB -Descending | Select-Object -First 10 | Format-Table -AutoSize;"
pause
goto MAIN_MASTER_UI

:OPT_9
cls
echo ==============================================================================
echo  [9] MACRIUM-STYLE DISK/VOLUME IMAGE BACKUP (VHDX)
echo ==============================================================================
set /p "IMG_SRC=Enter Drive Letter to Image (e.g. D or E): "
set /p "IMG_DST=Enter Destination Path for VHDX (e.g. E:\Backup\DriveBackup.vhdx): "
powershell -NoProfile -Command ^
"$dir = Split-Path '%IMG_DST%' -Parent; if (!(Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null };" ^
"$vol = Get-Volume -DriveLetter '%IMG_SRC%';" ^
"$sz = [uint64](($vol.Size - $vol.SizeRemaining) + 2GB);" ^
"Write-Host '[*] Creating Dynamic VHDX Container...' -ForegroundColor Cyan;" ^
"$vhd = New-VHD -Path '%IMG_DST%' -SizeBytes $sz -Dynamic | Mount-VHD -Passthru;" ^
"$disk = Initialize-Disk -Number $vhd.Number -PartitionStyle GPT -PassThru;" ^
"$part = New-Partition -DiskNumber $disk.Number -UseMaximumSize -AssignDriveLetter;" ^
"Format-Volume -Partition $part -FileSystem NTFS -NewFileSystemLabel 'VHDX_Backup' -Confirm:$false | Out-Null;" ^
"$dstLet = $part.DriveLetter;" ^
"robocopy '%IMG_SRC%:\' \"${dstLet}:\" /E /COPYALL /R:1 /W:1 /XD 'System Volume Information' '$RECYCLE.BIN' /NP;" ^
"Dismount-VHD -Path '%IMG_DST%';" ^
"Write-Host '[+] VHDX Image Backup Created & Sealed Successfully!' -ForegroundColor Green;"
pause
goto MAIN_MASTER_UI

:OPT_10
cls
echo ==============================================================================
echo  [10] INCREMENTAL FOLDER BACKUP (ROBOCOPY MIRROR ENGINE)
echo ==============================================================================
set /p "F_SRC=Enter Source Folder (e.g. C:\Users\%USERNAME%\Documents): "
set /p "F_DST=Enter Backup Folder (e.g. D:\Backups\Docs): "
robocopy "%F_SRC%" "%F_DST%" /E /XO /R:2 /W:2 /MT:16 /ETA
echo [+] Incremental Backup Completed!
pause
goto MAIN_MASTER_UI

:OPT_11
cls
echo ==============================================================================
echo  [11] MOUNT OR UNMOUNT VHDX BACKUP IMAGE
echo ==============================================================================
echo  [1] Mount VHDX Image    [2] Unmount VHDX Image
set /p "M_ACT=Choice: "
set /p "V_PTH=Enter Full Path to .vhdx File: "
if "%M_ACT%"=="1" powershell -Command "Mount-VHD -Path '%V_PTH%'; Write-Host '[+] VHDX Mounted in File Explorer!' -ForegroundColor Green"
if "%M_ACT%"=="2" powershell -Command "Dismount-VHD -Path '%V_PTH%'; Write-Host '[+] VHDX Safely Ejected!' -ForegroundColor Green"
pause
goto MAIN_MASTER_UI

:OPT_12
cls
echo ==============================================================================
echo  [12] IMAGE GUARDIAN (ANTI-RANSOMWARE FOLDER LOCK)
echo ==============================================================================
set /p "G_DIR=Enter Backup Folder Path to Lock against Deletion/Ransomware: "
echo  [1] LOCK Folder (Deny Delete/Modify)   [2] UNLOCK Folder
set /p "G_ACT=Choice: "
if "%G_ACT%"=="1" (icacls "%G_DIR%" /deny Everyone:(DE,DC,WD,AD) /T /C & echo [+] Image Guardian ACTIVE!)
if "%G_ACT%"=="2" (icacls "%G_DIR%" /remove:d Everyone /T /C & echo [+] Image Guardian UNLOCKED!)
pause
goto MAIN_MASTER_UI

:OPT_13
cls
echo ==============================================================================
echo  [13] SCHEDULE DAILY AUTO-BACKUP TASK
echo ==============================================================================
set /p "T_SRC=Source Folder to Auto-Backup: "
set /p "T_DST=Destination Backup Folder: "
set /p "T_TIM=Daily Time (24h format, e.g. 21:00): "
schtasks /create /tn "WinUtility_Daily_Backup" /tr "robocopy \"%T_SRC%\" \"%T_DST%\" /E /XO /R:1 /W:1" /sc daily /st %T_TIM% /f
echo [+] Daily Scheduled Task Created!
pause
goto MAIN_MASTER_UI

:OPT_14
cls
echo ==============================================================================
echo  [14] FIX VSS (VOLUME SHADOW COPY) BACKUP SERVICES
echo ==============================================================================
net stop vss >nul 2>&1
net stop swprv >nul 2>&1
sc config vss start= demand
sc config swprv start= demand
net start vss
net start swprv
vssadmin list writers
echo [+] VSS Services Reset & Verified!
pause
goto MAIN_MASTER_UI

:OPT_A
cls
echo ==============================================================================
echo  [A] AIKEN CUSTOM C: SHRINK FIXER (WMIC-FREE POWER-CIM ENGINE)
echo ==============================================================================
set /p "A_CFM=Temporarily disable Hibernation/Pagefile/Restore to maximize C: shrink? (Y/N): "
if /i not "%A_CFM%"=="Y" goto MAIN_MASTER_UI
powercfg -h off
powershell -NoProfile -Command ^
"Disable-ComputerRestore -Drive 'C:\' -ErrorAction SilentlyContinue;" ^
"$cs = Get-CimInstance Win32_ComputerSystem;" ^
"if ($cs.AutomaticManagedPagefile) { Set-CimInstance -InputObject $cs -Property @{AutomaticManagedPagefile=$false} };" ^
"Get-CimInstance Win32_PageFileSetting -ErrorAction SilentlyContinue | Remove-CimInstance -ErrorAction SilentlyContinue;" ^
"Write-Host '[+] Hibernation, System Restore & Pagefile Cleared via CIM!' -ForegroundColor Green;"
echo [i] Restart PC, then shrink C: via Option [1].
pause
goto MAIN_MASTER_UI

:OPT_W
cls
echo ==============================================================================
echo  [W] MOVE WINRE RECOVERY PARTITION TO VERY END OF DISK (AUTO ENGINE)
echo ==============================================================================
set /p "W_CFM=Type YES to safely relocate WinRE to the end of Disk 0 > "
if /i not "%W_CFM%"=="YES" goto MAIN_MASTER_UI
powershell -NoProfile -Command ^
"reagentc /disable;" ^
"$rec = Get-Partition -DiskNumber 0 | Where-Object { $_.Type -eq 'Recovery' };" ^
"if ($rec) { Remove-Partition -DiskNumber 0 -PartitionNumber $rec.PartitionNumber -Confirm:$false; Write-Host '[+] Old Recovery Partition Removed.' -ForegroundColor Yellow };" ^
"$disk = Get-Disk -Number 0;" ^
"if ($disk.LargestFreeExtent -gt 1GB) {" ^
"  $newRec = New-Partition -DiskNumber 0 -Size 1024MB -GptType '{de94bba4-06d1-4d40-a16a-bfd50179d6ac}';" ^
"  Format-Volume -Partition $newRec -FileSystem NTFS -NewFileSystemLabel 'Recovery' -Confirm:$false | Out-Null;" ^
"  reagentc /enable;" ^
"  Write-Host '[+] WinRE Recovery Partition Recreated at End & Re-enabled!' -ForegroundColor Green;" ^
"} else { Write-Host '[!] Need 1GB+ unallocated space at end of disk.' -ForegroundColor Red }"
pause
goto MAIN_MASTER_UI

:OPT_P
cls
echo ==============================================================================
echo  [P] MOVE / RELOCATE DATA PARTITION SAFELY
echo ==============================================================================
set /p "P_DRV=Enter Data Drive Letter to Relocate (e.g. E): "
set /p "P_TMP=Enter Temp Backup Folder on another drive (e.g. D:\TempMove): "
if /i "%P_DRV%"=="C" (echo [!] Cannot relocate C: here. Use Option 15. & pause & goto MAIN_MASTER_UI)
mkdir "%P_TMP%" 2>nul
robocopy "%P_DRV%:\" "%P_TMP%" /E /COPYALL /R:1 /W:1
echo [+] Data backed up to %P_TMP%. Now delete/recreate partition via [6] & [1], then restore!
pause
goto MAIN_MASTER_UI

:OPT_15
cls
echo ==============================================================================
echo  [15] MIGRATE OS / CLONE SYSTEM PREP
echo ==============================================================================
powershell -Command "Get-Disk | Select-Object Number, FriendlyName, @{N='SizeGB';E={[math]::Round($_.Size/1GB,1)}}, PartitionStyle | Format-Table -AutoSize"
start sdclt.exe
pause
goto MAIN_MASTER_UI

:OPT_16
cls
echo ==============================================================================
echo  [16] RECYCLE BIN & SHADOW COPY FILE RECOVERY SCANNER
echo ==============================================================================
vssadmin list shadows
pause
goto MAIN_MASTER_UI

:OPT_17
cls
echo ==============================================================================
echo  [17] PAGEFILE TRANSFER: C: -> D: (WMIC-FREE POWER-CIM ENGINE)
echo ==============================================================================
if not exist D:\ (echo [!] D: Drive does not exist! & pause & goto MAIN_MASTER_UI)
powershell -NoProfile -Command ^
"$cs = Get-CimInstance Win32_ComputerSystem;" ^
"if ($cs.AutomaticManagedPagefile) { Set-CimInstance -InputObject $cs -Property @{AutomaticManagedPagefile=$false} };" ^
"Get-CimInstance Win32_PageFileSetting -Filter \"Name='C:\\\\pagefile.sys'\" -ErrorAction SilentlyContinue | Remove-CimInstance -ErrorAction SilentlyContinue;" ^
"New-CimInstance -ClassName Win32_PageFileSetting -Property @{Name='D:\pagefile.sys'; InitialSize=4096; MaximumSize=8192} -ErrorAction SilentlyContinue | Out-Null;" ^
"Write-Host '[+] Pagefile Moved to D:\pagefile.sys (4GB - 8GB) via CIM!' -ForegroundColor Green;"
echo [i] Restart PC to apply changes!
pause
goto MAIN_MASTER_UI

:OPT_18
cls
echo ==============================================================================
echo  [18] PAGEFILE TRANSFER: D: -> C: (WMIC-FREE POWER-CIM ENGINE)
echo ==============================================================================
powershell -NoProfile -Command ^
"Get-CimInstance Win32_PageFileSetting -Filter \"Name='D:\\\\pagefile.sys'\" -ErrorAction SilentlyContinue | Remove-CimInstance -ErrorAction SilentlyContinue;" ^
"$cs = Get-CimInstance Win32_ComputerSystem;" ^
"Set-CimInstance -InputObject $cs -Property @{AutomaticManagedPagefile=$true};" ^
"Write-Host '[+] System Managed Pagefile Restored on C: via CIM!' -ForegroundColor Green;"
echo [i] Restart PC to apply changes!
pause
goto MAIN_MASTER_UI

:OPT_19
cls
echo ==============================================================================
echo  [19] UNLOCK UNMOVABLE FILES & CLEAN SYSTEM CACHE
echo ==============================================================================
dism /online /Cleanup-Image /StartComponentCleanup
echo [+] WinSxS Component Store Cleaned!
pause
goto MAIN_MASTER_UI

:OPT_20
cls
echo ==============================================================================
echo  [20] BOOTABLE USB MAKER & DEEP CLEAN C:
echo ==============================================================================
echo  [1] Deep Clean C: (Temp, Prefetch, Windows Update Cache)
echo  [2] Format USB Drive as Bootable GPT/FAT32 (UEFI Ready)
set /p "U_OPT=Choice: "
if "%U_OPT%"=="1" (
    net stop wuauserv >nul 2>&1
    del /f /s /q "%temp%\*.*" >nul 2>&1
    del /f /s /q "C:\Windows\Temp\*.*" >nul 2>&1
    del /f /s /q "C:\Windows\SoftwareDistribution\Download\*.*" >nul 2>&1
    net start wuauserv >nul 2>&1
    echo [+] Deep Clean Complete!
)
if "%U_OPT%"=="2" (
    powershell -Command "Get-Disk | Where-Object BusType -eq 'USB' | Format-Table Number, FriendlyName, @{N='GB';E={[math]::Round($_.Size/1GB,1)}}"
    set /p "USB_NUM=Enter USB Disk Number: "
    set /p "USB_CFM=ALL USB DATA WILL BE WIPED! Type YES > "
    if /i "!USB_CFM!"=="YES" (
        powershell -Command "Clear-Disk -Number !USB_NUM! -RemoveData -Confirm:$false; Initialize-Disk -Number !USB_NUM! -PartitionStyle GPT; $p = New-Partition -DiskNumber !USB_NUM! -UseMaximumSize -AssignDriveLetter; Format-Volume -Partition $p -FileSystem FAT32 -NewFileSystemLabel 'BOOT_USB' -Confirm:$false"
        echo [+] UEFI Bootable USB Prepared!
    )
)
pause
goto MAIN_MASTER_UI

:OPT_21
cls
echo ==============================================================================
echo  [21] WINDOWS BLOATWARE, TELEMETRY & ADS CLEANER
echo ==============================================================================
set /p "DB_CFM=Start Windows Debloater? (Y/N): "
if /i not "%DB_CFM%"=="Y" goto MAIN_MASTER_UI
powershell -NoProfile -Command ^
"$apps = @('*Xbox*', '*BingNews*', '*BingWeather*', '*Solitaire*', '*ZuneMusic*', '*ZuneVideo*', '*GetHelp*', '*Getstarted*', '*3DViewer*', '*MixedReality*');" ^
"foreach ($app in $apps) {" ^
"  Write-Host \"[*] Removing $app...\" -ForegroundColor Yellow;" ^
"  Get-AppxPackage -Name $app -AllUsers | Remove-AppxPackage -ErrorAction SilentlyContinue;" ^
"  Get-AppxProvisionedPackage -Online | Where-Object DisplayName -like $app | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Out-Null;" ^
"}" ^
"reg add 'HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection' /v AllowTelemetry /t REG_DWORD /d 0 /f | Out-Null;" ^
"reg add 'HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager' /v SubscribedContent-338388Enabled /t REG_DWORD /d 0 /f | Out-Null;" ^
"Write-Host '[+] Bloatware Removed & Telemetry/Start Menu Ads Disabled!' -ForegroundColor Green;"
pause
goto MAIN_MASTER_UI

:OPT_22
cls
echo ==============================================================================
echo  [22] SFC + DISM 1-CLICK WINDOWS OS AUTO-HEAL ENGINE
echo ==============================================================================
echo  [1/3] Checking Windows Image Health (DISM ScanHealth)...
DISM /Online /Cleanup-Image /ScanHealth
echo.
echo  [2/3] Repairing Corrupted Image Components (DISM RestoreHealth)...
DISM /Online /Cleanup-Image /RestoreHealth
echo.
echo  [3/3] Scanning & Fixing Protected System Files (SFC /SCANNOW)...
sfc /scannow
echo.
echo [+] Windows OS Auto-Heal Complete!
pause
goto MAIN_MASTER_UI

:OPT_23
cls
echo ==============================================================================
echo  [23] GOD MODE & SAFE MODE BOOT CONTROLLER
echo ==============================================================================
echo  [1] Create 'God Mode' Master Control Panel Folder on Desktop
echo  [2] Enable Safe Mode Boot (Minimal) for Troubleshooting
echo  [3] Disable Safe Mode (Return to Normal Boot)
echo.
set /p "GM_OPT=Choice: "
if "%GM_OPT%"=="1" (
    mkdir "%USERPROFILE%\Desktop\GodMode.{ED7BA470-8E54-465E-825C-99712043E01C}" 2>nul
    echo [+] God Mode Folder Created on Desktop!
)
if "%GM_OPT%"=="2" (
    bcdedit /set {current} safeboot minimal
    echo [+] Safe Mode Enabled! Next restart will boot into Safe Mode.
)
if "%GM_OPT%"=="3" (
    bcdedit /deletevalue {current} safeboot
    echo [+] Normal Boot Restored!
)
pause
goto MAIN_MASTER_UI

:OPT_24
cls
echo ==============================================================================
echo  [24] LAPTOP BATTERY HEALTH, WEAR LEVEL & CYCLE COUNT REPORT
echo ==============================================================================
set "BAT_RPT=%USERPROFILE%\Desktop\WinUtility_Backup\Battery_Health_Report.html"
if not exist "%USERPROFILE%\Desktop\WinUtility_Backup" mkdir "%USERPROFILE%\Desktop\WinUtility_Backup"
powercfg /batteryreport /output "%BAT_RPT%"
if exist "%BAT_RPT%" (
    echo [+] Battery Health Report Generated: %BAT_RPT%
    start "" "%BAT_RPT%"
) else (
    echo [!] No Battery Detected (Desktop PC) or PowerCfg Error.
)
pause
goto MAIN_MASTER_UI

:OPT_25
cls
echo ==============================================================================
echo  [25] 1-CLICK ESSENTIAL SOFTWARE INSTALLER (WINGET SILENT ENGINE)
echo ==============================================================================
echo  [1] Google Chrome           [4] AnyDesk Remote
echo  [2] VLC Media Player        [5] Adobe Acrobat Reader DC
echo  [3] WinRAR Archiver         [6] INSTALL ALL 5 APPS (1-CLICK SUITE)
echo.
set /p "APP_OPT=Select Software to Install (1-6): "
if "%APP_OPT%"=="1" winget install -e --id Google.Chrome --silent --accept-package-agreements --accept-source-agreements
if "%APP_OPT%"=="2" winget install -e --id VideoLAN.VLC --silent --accept-package-agreements --accept-source-agreements
if "%APP_OPT%"=="3" winget install -e --id RARLab.WinRAR --silent --accept-package-agreements --accept-source-agreements
if "%APP_OPT%"=="4" winget install -e --id AnyDesk.AnyDesk --silent --accept-package-agreements --accept-source-agreements
if "%APP_OPT%"=="5" winget install -e --id Adobe.Acrobat.Reader.64-bit --silent --accept-package-agreements --accept-source-agreements
if "%APP_OPT%"=="6" (
    winget install -e --id Google.Chrome --silent --accept-package-agreements --accept-source-agreements
    winget install -e --id VideoLAN.VLC --silent --accept-package-agreements --accept-source-agreements
    winget install -e --id RARLab.WinRAR --silent --accept-package-agreements --accept-source-agreements
    winget install -e --id AnyDesk.AnyDesk --silent --accept-package-agreements --accept-source-agreements
    winget install -e --id Adobe.Acrobat.Reader.64-bit --silent --accept-package-agreements --accept-source-agreements
    echo [+] All 5 Essential Technician Apps Installed!
)
pause
goto MAIN_MASTER_UI

:OPT_26
cls
echo ==============================================================================
echo  [26] INSTALL LEGACY WMIC FEATURE ON WINDOWS 11 (DISM CAPABILITY)
echo ==============================================================================
echo  Checking & Installing WMIC~~~~ Optional Feature...
DISM /Online /Add-Capability /CapabilityName:WMIC~~~~
echo [+] WMIC Installation Process Finished!
pause
goto MAIN_MASTER_UI

:OPT_M
cls
echo ==============================================================================
echo  [M] CONVERT MBR DISK TO GPT WITHOUT DATA LOSS (MBR2GPT)
echo ==============================================================================
set /p "M_DSK=Enter Disk Number to Convert (e.g. 0): "
mbr2gpt /validate /disk:%M_DSK% /allowFullOS
set /p "M_RUN=If validation passed, type CONVERT to execute > "
if /i "%M_RUN%"=="CONVERT" mbr2gpt /convert /disk:%M_DSK% /allowFullOS
pause
goto MAIN_MASTER_UI

:OPT_F
cls
echo ==============================================================================
echo  [F] CONVERT FAT32 DRIVE TO NTFS WITHOUT DATA LOSS
echo ==============================================================================
set /p "F2N_DRV=Enter FAT32 Drive Letter (e.g. E): "
convert %F2N_DRV%: /fs:ntfs
pause
goto MAIN_MASTER_UI
