<#
.SYNOPSIS
    Nelex Windows — debloat pós-instalação (3 níveis) + visual Orion.
.DESCRIPTION
    Rode como ADMINISTRADOR depois de instalar o Windows.
    Safe (padrão): remove apps pré-instalados óbvios, desliga telemetria e
    sugestões. Mantém Windows Update, Defender e Microsoft Store.
    Optional: + OneDrive, Copilot, Widgets, apps de mídia extras.
    Aggressive: + Store, Edge e Defender — QUEBRA atualizações e segurança.
    Só para VM de laboratório; exige confirmação digitada.
.EXAMPLE
    .\Debloat-Nelex.ps1 -Tier Safe
#>
[CmdletBinding()]
param(
    [ValidateSet('Safe', 'Optional', 'Aggressive')]
    [string]$Tier = 'Safe'
)

$ErrorActionPreference = 'Continue'

if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Rode este script como ADMINISTRADOR.'
}

if ($Tier -eq 'Aggressive') {
    Write-Warning 'AGRESSIVO remove Microsoft Store, Edge e DEFENDER. Seu PC ficará sem antivírus e sem atualizações de apps.'
    $confirm = Read-Host "Digite EXATAMENTE 'EU ENTENDO O RISCO' para continuar"
    if ($confirm -ne 'EU ENTENDO O RISCO') { throw 'Cancelado pelo usuário.' }
}

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptRoot

# --- Listas de apps (nomes de família AppX) ---------------------------------
$safeApps = @(
    'Microsoft.549981C3F5F10', 'Microsoft.BingNews', 'Microsoft.BingWeather',
    'Microsoft.GetHelp', 'Microsoft.Getstarted',
    'Microsoft.MicrosoftSolitaireCollection', 'Microsoft.MixedReality.Portal',
    'Microsoft.MicrosoftOfficeHub', 'Microsoft.People', 'Microsoft.SkypeApp',
    'Microsoft.Todos', 'Microsoft.WindowsFeedbackHub', 'Microsoft.WindowsMaps',
    'Microsoft.ZuneMusic', 'Microsoft.ZuneVideo', 'Microsoft.YourPhone',
    'Microsoft.Microsoft3DViewer', 'Microsoft.Print3D', 'Microsoft.WindowsCamera',
    'Microsoft.WindowsSoundRecorder', 'Clipchamp.Clipchamp',
    'MicrosoftCorporationII.QuickAssist', 'Microsoft.PowerAutomateDesktop',
    'Microsoft.MicrosoftStickyNotes', 'TikTok', 'Instagram', 'Facebook',
    'Spotify', 'Disney', 'Netflix', 'PrimeVideo'
)
$optionalApps = $safeApps + @(
    'Microsoft.OneDrive', 'Microsoft.Copilot', 'Microsoft.Windows.Ai.Copilot',
    'Microsoft.Widgets', 'Microsoft.Office.OneNote', 'Microsoft.MicrosoftJournal'
)
$aggressiveApps = $optionalApps + @(
    'Microsoft.WindowsStore', 'Microsoft.StorePurchaseApp', 'Microsoft.MicrosoftEdge'
)

$removeList = switch ($Tier) {
    'Safe'       { $safeApps }
    'Optional'   { $optionalApps }
    'Aggressive' { $aggressiveApps }
}

Write-Host "Nelex Windows — Debloat (Tier: $Tier)" -ForegroundColor Cyan
$removed = 0
foreach ($app in $removeList) {
    $pkgs = Get-AppxPackage -Name "*$app*" -AllUsers -ErrorAction SilentlyContinue
    foreach ($pkg in $pkgs) {
        Write-Host "  Removendo $($pkg.Name)..." -ForegroundColor DarkGray
        Remove-AppxPackage -Package $pkg.PackageFullName -AllUsers -ErrorAction SilentlyContinue
        $removed++
    }
    $prov = Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue |
        Where-Object { $_.DisplayName -like "*$app*" }
    foreach ($p in $prov) {
        Remove-AppxProvisionedPackage -Online -PackageName $p.PackageName -ErrorAction SilentlyContinue | Out-Null
    }
}
Write-Host "  Apps removidos: $removed" -ForegroundColor Green

# --- Telemetria e sugestões (políticas reversíveis) --------------------------
Write-Host 'Desligando telemetria e sugestões...' -ForegroundColor Cyan
$policies = @(
    @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection', 'AllowTelemetry', 0),
    @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection', 'AllowTelemetry', 0),
    @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent', 'DisableWindowsConsumerFeatures', 1),
    @('HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager', 'SubscribedContent-338388Enabled', 0),
    @('HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager', 'SubscribedContent-353694Enabled', 0),
    @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced', 'Start_IrisRecommendations', 0)
)
foreach ($p in $policies) {
    if (-not (Test-Path $p[0])) { New-Item -Path $p[0] -Force | Out-Null }
    Set-ItemProperty -Path $p[0] -Name $p[1] -Value $p[2] -Type DWord -Force -ErrorAction SilentlyContinue
}

# --- Serviços que não fazem falta no dia a dia (Manual, não Desativado) ------
Write-Host 'Ajustando serviços para Manual...' -ForegroundColor Cyan
$servicesToManual = @(
    'DiagTrack',        # Telemetria (Connected User Experiences)
    'dmwappushservice', # Telemetria WAP
    'MapsBroker',       # Mapas baixados
    'Fax',              # Fax (ninguém usa)
    'RetailDemo',       # Demonstração de loja
    'XblGameSave',      # Save de jogos Xbox na nuvem (só se não joga)
    'XboxGipSvc'        # Acessório Xbox
)
foreach ($svc in $servicesToManual) {
    $s = Get-Service -Name $svc -ErrorAction SilentlyContinue
    if ($s -and $s.StartType -ne 'Manual') {
        Set-Service -Name $svc -StartupType Manual -ErrorAction SilentlyContinue
        Write-Host "  $svc -> Manual" -ForegroundColor DarkGray
    }
}

# --- Defender / Update: NUNCA desligar no Safe e Optional -------------------
if ($Tier -eq 'Aggressive') {
    Write-Warning 'Tier Aggressive: removendo o Defender (SEM ANTIVÍRUS a partir daqui).'
    try {
        Set-MpPreference -DisableRealtimeMonitoring $true -ErrorAction Stop
        Write-Warning 'Defender em tempo real DESLIGADO.'
    } catch {
        Write-Warning 'Não foi possível desligar o Defender por aqui (Tamper Protection ligada). Desligue manualmente em Segurança do Windows.'
    }
    Write-Warning 'Windows Update NÃO é desligado nem no Aggressive — pause-o em Configurações > Windows Update, se quiser.'
} else {
    Write-Host 'Defender e Windows Update mantidos ATIVOS (recomendado).' -ForegroundColor Green
}

# --- Visual Orion -------------------------------------------------------------
Write-Host 'Aplicando visual Orion...' -ForegroundColor Cyan
$themeReg = Join-Path $projectRoot 'theme\orion-theme.reg'
if (Test-Path $themeReg) {
    reg import $themeReg | Out-Null
    Write-Host '  Tema escuro + destaque aplicados (reinicie para ver tudo).' -ForegroundColor Green
}
$wallpaper = Join-Path $projectRoot 'theme\orion-wallpaper.png'
if (Test-Path $wallpaper) {
    $wpDest = "$env:USERPROFILE\Pictures\Nelex\orion-wallpaper.png"
    New-Item -ItemType Directory -Force -Path (Split-Path $wpDest) | Out-Null
    Copy-Item $wallpaper $wpDest -Force
    # Define como papel de parede (SystemParametersInfo via rundll32 não é confiável; usa API via Add-Type)
    Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public class Wallpaper {
    [DllImport("user32.dll", CharSet = CharSet.Auto)]
    public static extern int SystemParametersInfo(int uAction, int uParam, string lpvParam, int fuWinIni);
}
'@
    [Wallpaper]::SystemParametersInfo(20, 0, $wpDest, 3) | Out-Null
    Write-Host '  Papel de parede Orion aplicado.' -ForegroundColor Green
}

# Barra de tarefas centralizada + sem widgets na barra + sem busca destacada
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name 'TaskbarAl' -Value 1 -Type DWord -Force
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name 'TaskbarDa' -Value 0 -Type DWord -Force
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search' -Name 'SearchboxTaskbarMode' -Value 1 -Type DWord -Force

Write-Host ''
Write-Host 'Debloat concluído. Reinicie o PC para aplicar tudo.' -ForegroundColor Green
Write-Host 'Para verificar: .\scripts\Test-Nelex.ps1' -ForegroundColor Green
