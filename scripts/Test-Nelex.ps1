<#
.SYNOPSIS
    Nelex Windows — checklist de verificação pós-instalação.
.DESCRIPTION
    Mede e mostra: versão do Windows, RAM em idle, disco usado, Windows
    Update, Defender, virtualização, tema Orion e Android. Não altera nada.
.EXAMPLE
    .\Test-Nelex.ps1
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Continue'
$results = @()

function Add-Check($name, $value, $ok, $detail) {
    $script:results += [PSCustomObject]@{
        Check = $name; Value = $value; Status = if ($ok) { 'OK' } else { 'ATENÇÃO' }; Detail = $detail
    }
}

# --- Versão do Windows -------------------------------------------------------
$os = Get-CimInstance Win32_OperatingSystem
$ver = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').DisplayVersion
$build = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').CurrentBuildNumber
Add-Check 'Versão do Windows' "Windows 11 $ver (build $build)" ($build -ge 26300) 'Alvo: 26H2 (build 26300+)'

# --- RAM em idle --------------------------------------------------------------
$mem = Get-CimInstance Win32_OperatingSystem
$usedGB = [math]::Round(($mem.TotalVisibleMemorySize - $mem.FreePhysicalMemory) / 1MB, 2)
$totalGB = [math]::Round($mem.TotalVisibleMemorySize / 1MB, 2)
Add-Check 'RAM em uso (idle)' "$usedGB GB de $totalGB GB" ($usedGB -le 2.5) 'Alvo Nelex (Safe): até 2,5 GB em idle'

# --- Disco --------------------------------------------------------------------
$disk = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
$usedDisk = [math]::Round(($disk.Size - $disk.FreeSpace) / 1GB, 1)
Add-Check 'Disco C: usado' "$usedDisk GB" ($usedDisk -le 16) 'Alvo Nelex (Safe): até 16 GB após instalar'

# --- Windows Update -----------------------------------------------------------
$wu = Get-Service -Name wuauserv -ErrorAction SilentlyContinue
Add-Check 'Windows Update' $wu.Status ($wu -and $wu.Status -ne 'Disabled') 'Deve estar funcionando (nunca desligado no PC principal)'

# --- Defender ------------------------------------------------------------------
try {
    $mp = Get-MpComputerStatus -ErrorAction Stop
    Add-Check 'Microsoft Defender' $(if ($mp.RealTimeProtectionEnabled) { 'Ativo' } else { 'Desligado' }) $mp.RealTimeProtectionEnabled 'Deve estar ativo no PC principal'
} catch {
    Add-Check 'Microsoft Defender' 'Não foi possível verificar' $false 'Verifique em Segurança do Windows'
}

# --- Virtualização -------------------------------------------------------------
$virt = (Get-CimInstance Win32_Processor).VirtualizationFirmwareEnabled
Add-Check 'Virtualização (BIOS)' $(if ($virt) { 'Ligada' } else { 'Desligada' }) $virt 'Necessária para rodar apps Android'

# --- Tema Orion -----------------------------------------------------------------
$dark = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' -ErrorAction SilentlyContinue).AppsUseLightTheme
Add-Check 'Tema escuro (Orion)' $(if ($dark -eq 0) { 'Ativo' } else { 'Claro' }) ($dark -eq 0) 'AppsUseLightTheme deve ser 0'

# --- Android --------------------------------------------------------------------
$bs = Get-Command 'C:\Program Files\BlueStacks_nxt\HD-Player.exe' -ErrorAction SilentlyContinue
$wsa = Get-AppxPackage -Name 'MicrosoftCorporationII.WindowsSubsystemForAndroid' -ErrorAction SilentlyContinue
$adb = Get-Command adb -ErrorAction SilentlyContinue
$androidStatus = if ($bs) { 'BlueStacks instalado' } elseif ($wsa) { 'WSA antigo (sem suporte)' } else { 'Nenhum runtime Android' }
Add-Check 'Android' $androidStatus ($null -ne $bs -or $null -ne $wsa) 'Alvo: BlueStacks instalado; adb no PATH para instalar APKs'
Add-Check 'ADB no PATH' $(if ($adb) { $adb.Source } else { 'não encontrado' }) ($null -ne $adb) 'Necessário para o atalho "Instalar APK (Nelex)"'

# --- Saída -----------------------------------------------------------------------
Write-Host ''
Write-Host 'Nelex Windows — Verificação' -ForegroundColor Cyan
$results | Format-Table -AutoSize
$bad = ($results | Where-Object { $_.Status -eq 'ATENÇÃO' }).Count
if ($bad -eq 0) {
    Write-Host 'Tudo OK. 🎉' -ForegroundColor Green
} else {
    Write-Host "$bad item(ns) com ATENÇÃO — veja a coluna Detail." -ForegroundColor Yellow
}
