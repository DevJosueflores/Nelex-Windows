<#
.SYNOPSIS
    Nelex Windows — otimizacao pos-instalacao para Windows 8 / 8.1.
.DESCRIPTION
    Rode como ADMINISTRADOR, dentro do Windows 8/8.1.
    Safe (padrao): remove AppX de bloatware, desliga telemetria, aplica o
    visual Orion. Mantem Windows Update e Defender por padrao.
    O 8.1 ja e NT 6.3 — o ganho de compatibilidade com shim e pequeno; o limite
    real e o fim dos navegadores e do .NET novo. Suporte do 8.1 acabou em
    10/01/2023. Veja docs/compatibility.md.
.EXAMPLE
    .\Optimize-NelexWin8.ps1 -Tier Safe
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

$os = Get-WmiObject Win32_OperatingSystem
if ($os.Version -notlike '6.2*' -and $os.Version -notlike '6.3*') {
    Write-Warning "Este script e para Windows 8/8.1 (6.2/6.3). Versao detectada: $($os.Caption) $($os.Version)."
}

if ($Tier -eq 'Aggressive') {
    Write-Warning 'AGRESSIVO remove a Store e o DEFENDER. Seu PC ficara sem antivirus.'
    $confirm = Read-Host "Digite EXATAMENTE 'EU ENTENDO O RISCO' para continuar"
    if ($confirm -ne 'EU ENTENDO O RISCO') { throw 'Cancelado pelo usuario.' }
}

Write-Host "Nelex Windows — Otimizacao do Windows 8/8.1 (Tier: $Tier)" -ForegroundColor Cyan

$safeApps = @(
    'Microsoft.BingNews', 'Microsoft.BingWeather', 'Microsoft.BingFinance',
    'Microsoft.BingSports', 'Microsoft.BingTravel', 'Microsoft.BingFoodAndDrink',
    'Microsoft.BingHealthAndFitness', 'Microsoft.WindowsReadingList',
    'Microsoft.ZuneMusic', 'Microsoft.ZuneVideo', 'Microsoft.SkypeApp',
    'Microsoft.HelpAndTips', 'Microsoft.WindowsAlarms', 'Microsoft.WindowsCalculator'
)
$optionalApps = $safeApps + @('Microsoft.OneDrive', 'Microsoft.XboxApp', 'Microsoft.Office.OneNote')
$aggressiveApps = $optionalApps + @('Microsoft.WindowsStore', 'Microsoft.MicrosoftEdge')

$removeList = switch ($Tier) {
    'Safe'       { $safeApps }
    'Optional'   { $optionalApps }
    'Aggressive' { $aggressiveApps }
}

$removed = 0
foreach ($app in $removeList) {
    $pkgs = Get-AppxPackage -Name "*$app*" -AllUsers -ErrorAction SilentlyContinue
    foreach ($pkg in $pkgs) {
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

# Telemetria
Set-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting' -Name 'Disabled' -Value 1 -ErrorAction SilentlyContinue

# Visual Orion
$wallpaper = "$env:SystemRoot\Web\Wallpaper\Nelex\orion-wallpaper.png"
if (Test-Path $wallpaper) {
    Set-ItemProperty -Path 'HKCU:\Control Panel\Desktop' -Name 'Wallpaper' -Value $wallpaper
    rundll32.exe user32.dll, UpdatePerUserSystemParameters
    Write-Host '  Papel de parede Orion aplicado.' -ForegroundColor Green
} else {
    Write-Warning "Papel de parede nao encontrado em $wallpaper — copie theme/orion-wallpaper.png para la."
}

if ($Tier -eq 'Aggressive') {
    Set-Service -Name 'WinDefend' -StartupType Disabled -ErrorAction SilentlyContinue
    Stop-Service -Name 'WinDefend' -Force -ErrorAction SilentlyContinue
    Write-Warning 'Defender desligado (Aggressive).'
}

Write-Host 'Pronto. Reinicie o Windows 8/8.1.' -ForegroundColor Green
