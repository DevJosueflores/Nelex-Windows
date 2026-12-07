<#
.SYNOPSIS
    Nelex Windows — otimizacao pos-instalacao para Windows 10 (22H2).
.DESCRIPTION
    Rode como ADMINISTRADOR, dentro do Windows 10.
    Safe (padrao): remove AppX de bloatware, desliga telemetria e sugestoes,
    aplica o tema escuro Orion (nativo no 10). Mantem Windows Update, Defender
    e Microsoft Store por padrao.
    Suporte do Win10 acabou em 14/10/2025 (ESU pago ate 13/10/2026).
    Para construir a ISO do Win10, use o mesmo fluxo DISM do Windows 11
    (docs/build-guide.md, trocando a ISO) ou rode so este script.
.EXAMPLE
    .\Optimize-NelexWin10.ps1 -Tier Safe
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
    Write-Warning 'AGRESSIVO remove Microsoft Store, Edge e DEFENDER. Seu PC ficara sem antivirus e sem atualizacoes de apps.'
    $confirm = Read-Host "Digite EXATAMENTE 'EU ENTENDO O RISCO' para continuar"
    if ($confirm -ne 'EU ENTENDO O RISCO') { throw 'Cancelado pelo usuario.' }
}

Write-Host "Nelex Windows — Otimizacao do Windows 10 (Tier: $Tier)" -ForegroundColor Cyan

$safeApps = @(
    'Microsoft.549981C3F5F10', 'Microsoft.BingNews', 'Microsoft.BingWeather',
    'Microsoft.GetHelp', 'Microsoft.Getstarted', 'Microsoft.MicrosoftSolitaireCollection',
    'Microsoft.MicrosoftOfficeHub', 'Microsoft.People', 'Microsoft.SkypeApp',
    'Microsoft.WindowsFeedbackHub', 'Microsoft.WindowsMaps', 'Microsoft.ZuneMusic',
    'Microsoft.ZuneVideo', 'Microsoft.YourPhone', 'Microsoft.Microsoft3DViewer',
    'Microsoft.WindowsCamera', 'Microsoft.WindowsSoundRecorder', 'Microsoft.MixedReality.Portal',
    'Clipchamp.Clipchamp', 'MicrosoftCorporationII.QuickAssist', 'TikTok', 'Instagram',
    'Facebook', 'Spotify', 'Disney', 'Netflix', 'PrimeVideo'
)
$optionalApps = $safeApps + @(
    'Microsoft.OneDrive', 'Microsoft.Windows.Cortana', 'Microsoft.XboxApp',
    'Microsoft.XboxGameOverlay', 'Microsoft.XboxGamingOverlay', 'Microsoft.XboxIdentityProvider',
    'Microsoft.MicrosoftJournal', 'Microsoft.Office.OneNote'
)
$aggressiveApps = $optionalApps + @(
    'Microsoft.WindowsStore', 'Microsoft.StorePurchaseApp', 'Microsoft.MicrosoftEdge'
)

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

# Telemetria e sugestoes
Set-ItemProperty -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection' -Name 'AllowTelemetry' -Value 0 -ErrorAction SilentlyContinue
New-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager' -Name 'SystemPaneSuggestionsEnabled' -Value 0 -PropertyType DWord -Force -ErrorAction SilentlyContinue | Out-Null

# Tema escuro Orion (nativo no Win10) + destaque azul-violeta
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' -Name 'AppsUseLightTheme' -Value 0 -ErrorAction SilentlyContinue
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' -Name 'SystemUsesLightTheme' -Value 0 -ErrorAction SilentlyContinue
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\DWM' -Name 'AccentColor' -Value 0xFFD65B5B -ErrorAction SilentlyContinue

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

Write-Host 'Pronto. Reinicie o Windows 10.' -ForegroundColor Green
