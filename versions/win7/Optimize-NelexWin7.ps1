<#
.SYNOPSIS
    Nelex Windows — otimizacao pos-instalacao para Windows 7 SP1.
.DESCRIPTION
    Rode como ADMINISTRADOR, dentro do Windows 7 SP1.
    Safe (padrao): desabilita recursos (Media Center, jogos), desliga servicos
    e telemetria, aplica o visual Orion (papel de parede + cores — o Win7 nao
    tem modo escuro nativo, o escuro total so existe no 10/11).
    Mantem Windows Update e Defender por padrao.
    Aggressive: remove Defender/Update — QUEBRA seguranca. So em VM de lab;
    exige confirmacao digitada.
    Suporte do Win7 acabou em 14/01/2020 (ESU ate 10/01/2023). Use offline ou
    em VM isolada para coisas sensiveis. Debloat nao cria APIs: apps que exigem
    Win10+ nao vao rodar — veja docs/compatibility.md.
.EXAMPLE
    .\Optimize-NelexWin7.ps1 -Tier Safe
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
if ($os.Version -notlike '6.1*') {
    Write-Warning "Este script e para Windows 7 (6.1). Versao detectada: $($os.Caption) $($os.Version). Continuando por sua conta e risco."
}

if ($Tier -eq 'Aggressive') {
    Write-Warning 'AGRESSIVO remove o DEFENDER e o Windows Update. Seu PC ficara sem antivirus e sem atualizacoes.'
    $confirm = Read-Host "Digite EXATAMENTE 'EU ENTENDO O RISCO' para continuar"
    if ($confirm -ne 'EU ENTENDO O RISCO') { throw 'Cancelado pelo usuario.' }
}

Write-Host 'Nelex Windows — Otimizacao do Windows 7 (Tier: ' -NoNewline -ForegroundColor Cyan
Write-Host "$Tier)" -ForegroundColor Cyan

# --- 1. Recursos do Windows (DISM) -------------------------------------------
$featuresSafe = @('MediaCenter', 'Games', 'XPS-Viewer', 'Printing-XPSServices-Features')
$featuresOptional = $featuresSafe + @('TabletPCOC', 'WindowsGadgetPlatform', 'FaxServicesClientPackage')
$features = switch ($Tier) {
    'Safe'       { $featuresSafe }
    'Optional'   { $featuresOptional }
    'Aggressive' { $featuresOptional }
}
foreach ($f in $features) {
    Write-Host "  Desabilitando recurso $f..." -ForegroundColor DarkGray
    dism /Online /Disable-Feature /FeatureName:$f /NoRestart 2>$null | Out-Null
}

# --- 2. Servicos ---------------------------------------------------------------
$services = @('WerSvc', 'wercplsupport', 'TabletInputService', 'Fax', 'Spooler')
if ($Tier -ne 'Safe') { $services += @('WSearch', 'HomeGroupListener', 'HomeGroupProvider') }
foreach ($s in $services) {
    $svc = Get-Service -Name $s -ErrorAction SilentlyContinue
    if ($svc) {
        Set-Service -Name $s -StartupType Disabled -ErrorAction SilentlyContinue
        Stop-Service -Name $s -Force -ErrorAction SilentlyContinue
        Write-Host "  Servico $s desligado." -ForegroundColor DarkGray
    }
}

# --- 3. Telemetria / relatorio de erros ---------------------------------------
Set-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting' -Name 'Disabled' -Value 1 -ErrorAction SilentlyContinue
Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name 'Start_ShowSearch' -Value 0 -ErrorAction SilentlyContinue

# --- 4. Visual Orion (papel de parede + cor de destaque) -----------------------
$wallpaper = "$env:SystemRoot\Web\Wallpaper\Nelex\orion-wallpaper.png"
if (Test-Path $wallpaper) {
    Set-ItemProperty -Path 'HKCU:\Control Panel\Desktop' -Name 'Wallpaper' -Value $wallpaper
    rundll32.exe user32.dll, UpdatePerUserSystemParameters
    Write-Host '  Papel de parede Orion aplicado.' -ForegroundColor Green
} else {
    Write-Warning "Papel de parede nao encontrado em $wallpaper — copie theme/orion-wallpaper.png para la e rode de novo."
}
# Cor de destaque azul-violeta (aproximacao no Win7: cor da janela ativa)
Set-ItemProperty -Path 'HKCU:\Control Panel\Colors' -Name 'ActiveTitle' -Value '91 91 214' -ErrorAction SilentlyContinue

# --- 5. Aggressive: Defender / Update ------------------------------------------
if ($Tier -eq 'Aggressive') {
    Set-Service -Name 'WinDefend' -StartupType Disabled -ErrorAction SilentlyContinue
    Stop-Service -Name 'WinDefend' -Force -ErrorAction SilentlyContinue
    Set-Service -Name 'wuauserv' -StartupType Disabled -ErrorAction SilentlyContinue
    Stop-Service -Name 'wuauserv' -Force -ErrorAction SilentlyContinue
    Write-Warning 'Defender e Windows Update desligados (Aggressive).'
}

Write-Host 'Pronto. Reinicie o Windows 7.' -ForegroundColor Green
Write-Host 'Compatibilidade: instale VC++ 2015-2022 e .NET 4.8. Para apps Win8/10, veja VxKex-NEXT em docs/compatibility.md (VM primeiro).'
