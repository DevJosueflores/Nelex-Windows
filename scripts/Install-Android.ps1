<#
.SYNOPSIS
    Nelex Windows — instala o suporte a Android (APK) no Windows 11.
.DESCRIPTION
    O WSA (Windows Subsystem for Android) foi encerrado pela Microsoft em
    05/03/2025 e NÃO tem instalação oficial. Este script, portanto, instala o
    melhor caminho mantido em 2026 e deixa claro o que cada método faz.

    Métodos:
      BlueStacks   (padrão) Emulador mantido, Play Store, instala APK.
      PlayGames    Google Play Games para PC — só jogos, sem APK.
      AndroidStudio Emulador oficial do Google — para desenvolvedores.
      WSABuilds    (NÃO recomendado) WSA antigo da comunidade, sem suporte.
                   Exige -AllowUnofficial e só roda numa VM, por sua conta e risco.

    Depois de instalar, cria o atalho de botão direito "Instalar APK (Nelex)"
    para arquivos .apk (via adb).
.EXAMPLE
    .\Install-Android.ps1 -Method BlueStacks
    .\Install-Android.ps1 -Method AndroidStudio
#>
[CmdletBinding()]
param(
    [ValidateSet('BlueStacks', 'PlayGames', 'AndroidStudio', 'WSABuilds')]
    [string]$Method = 'BlueStacks',

    [switch]$AllowUnofficial
)

$ErrorActionPreference = 'Stop'

if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Rode este script como ADMINISTRADOR.'
}

# --- Pré-checagem: virtualização ligada? -------------------------------------
Write-Host 'Verificando virtualização...' -ForegroundColor Cyan
$virt = (Get-CimInstance Win32_Processor).VirtualizationFirmwareEnabled
if (-not $virt) {
    throw 'Virtualização DESLIGADA na BIOS/UEFI. Ative (VT-x / AMD-V) antes de instalar qualquer runtime Android.'
}
Write-Host '  Virtualização: LIGADA' -ForegroundColor Green

# --- WSA: existe alguma instalação antiga? -----------------------------------
$wsa = Get-AppxPackage -Name 'MicrosoftCorporationII.WindowsSubsystemForAndroid' -ErrorAction SilentlyContinue
if ($wsa) {
    Write-Warning 'WSA antigo detectado (instalação anterior a mar/2025). Ele pode abrir, mas NÃO tem suporte nem atualizações de segurança.'
    Write-Warning 'O Nelex Windows vai instalar o método escolhido ao lado dele; não dependa do WSA.'
} else {
    Write-Host '  WSA: não instalado (esperado — Microsoft encerrou em 05/03/2025).' -ForegroundColor DarkGray
}

$tempDir = Join-Path $env:TEMP 'NelexAndroid'
New-Item -ItemType Directory -Force -Path $tempDir | Out-Null

switch ($Method) {
    'BlueStacks' {
        Write-Host 'Instalando BlueStacks 5 (site oficial)...' -ForegroundColor Cyan
        Write-Host '  Baixe o instalador em https://www.bluestacks.com/download.html' -ForegroundColor Yellow
        Write-Host '  (o download é feito pelo navegador por segurança — o instalador muda com frequência)' -ForegroundColor Yellow
        $installer = Join-Path $tempDir 'BlueStacksInstaller.exe'
        if (-not (Test-Path $installer)) {
            Write-Host '  Aguardando você baixar o instalador para:' -ForegroundColor Yellow
            Write-Host "    $installer" -ForegroundColor Yellow
            Write-Host '  Depois rode o script de novo — ele detecta o instalador e continua.' -ForegroundColor Yellow
            Start-Process 'https://www.bluestacks.com/download.html'
            return
        }
        Start-Process $installer -Wait
        Write-Host '  BlueStacks instalado.' -ForegroundColor Green
    }

    'PlayGames' {
        Write-Host 'Instalando Google Play Games para PC...' -ForegroundColor Cyan
        Write-Host '  Requisitos: 4 núcleos, 8 GB RAM, SSD com 10 GB livres, virtualização ligada.' -ForegroundColor Yellow
        Start-Process 'https://play.google.com/googleplaygames'
        Write-Host '  Abra o site e clique em "Download no PC". O instalador oficial guia o resto.' -ForegroundColor Green
        Write-Host '  Lembrete: Play Games NÃO instala APKs — só jogos do catálogo Play.' -ForegroundColor Yellow
        return
    }

    'AndroidStudio' {
        Write-Host 'Instalando Android Studio (emulador oficial do Google)...' -ForegroundColor Cyan
        $winget = Get-Command winget -ErrorAction SilentlyContinue
        if ($winget) {
            winget install --id Google.AndroidStudio -e --accept-source-agreements --accept-package-agreements
        } else {
            Start-Process 'https://developer.android.com/studio'
            Write-Host '  winget não encontrado; baixe o Android Studio no site oficial.' -ForegroundColor Yellow
            return
        }
        Write-Host '  Android Studio instalado. Crie um dispositivo virtual em Device Manager.' -ForegroundColor Green
    }

    'WSABuilds' {
        if (-not $AllowUnofficial) {
            throw 'WSABuilds é NÃO OFICIAL, sem suporte e sem atualizações de segurança. Para prosseguir, rode com -AllowUnofficial e, de preferência, numa VM.'
        }
        Write-Warning 'Você escolheu o WSA da comunidade. Baixe SOMENTE da página oficial de releases do projeto (MustardChef/WSABuilds no GitHub).'
        Write-Warning 'Nunca baixe WSA de sites de download aleatórios — podem vir modificados.'
        Start-Process 'https://github.com/MustardChef/WSABuilds/releases'
        Write-Host '  Siga o README do projeto para instalar. Depois, ative o modo desenvolvedor no WSA e use o ADB (abaixo) para instalar APKs.' -ForegroundColor Yellow
    }
}

# --- ADB (Android Debug Bridge) para instalar APKs ---------------------------
Write-Host 'Instalando Android SDK Platform-Tools (adb)...' -ForegroundColor Cyan
$winget = Get-Command winget -ErrorAction SilentlyContinue
if ($winget) {
    winget install --id Google.PlatformTools -e --accept-source-agreements --accept-package-agreements
    $adb = Get-Command adb -ErrorAction SilentlyContinue
} else {
    Write-Warning 'winget não encontrado. Baixe o Platform-Tools em https://developer.android.com/tools/adb e extraia para C:\platform-tools'
    $adb = $null
}
if ($adb) {
    Write-Host "  adb encontrado: $($adb.Source)" -ForegroundColor Green
} else {
    Write-Warning 'adb não encontrado no PATH. Adicione a pasta do Platform-Tools ao PATH e rode o script de novo para criar o atalho de APK.'
    return
}

# --- Atalho de botão direito: "Instalar APK (Nelex)" ------------------------
Write-Host 'Criando o atalho "Instalar APK (Nelex)" no botão direito do .apk...' -ForegroundColor Cyan
$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$helper = Join-Path $scriptRoot 'Install-Apk.ps1'
Set-Content -Path $helper -Value @'
param([string]$ApkPath)
# Helper do Nelex Windows: instala um APK no runtime Android via adb.
$ErrorActionPreference = 'Stop'
if (-not (Test-Path $ApkPath)) { throw "APK não encontrado: $ApkPath" }
Write-Host "Instalando $ApkPath ..." -ForegroundColor Cyan
adb devices
adb install -r $ApkPath
Write-Host 'APK instalado. Abra o app no BlueStacks / emulador.' -ForegroundColor Green
Read-Host 'Pressione Enter para fechar'
'@ -Encoding UTF8

$regPath = 'HKCU:\Software\Classes\.apk'
if (-not (Test-Path $regPath)) { New-Item -Path $regPath -Force | Out-Null }
Set-ItemProperty -Path $regPath -Name '(Default)' -Value 'NelexApk' -Force
$shellPath = 'HKCU:\Software\Classes\NelexApk\shell\InstalarAPKNelex'
New-Item -Path $shellPath -Force | Out-Null
Set-ItemProperty -Path $shellPath -Name '(Default)' -Value 'Instalar APK (Nelex)' -Force
$cmdPath = Join-Path $shellPath 'command'
New-Item -Path $cmdPath -Force | Out-Null
$cmd = "powershell.exe -ExecutionPolicy Bypass -File `"$helper`" -ApkPath `"%1`""
Set-ItemProperty -Path $cmdPath -Name '(Default)' -Value $cmd -Force

Write-Host ''
Write-Host "Android ($Method) pronto." -ForegroundColor Green
Write-Host 'Para instalar um APK: botão direito no arquivo .apk > "Instalar APK (Nelex)".' -ForegroundColor Green
Write-Host 'Lembrete honesto: nem todo APK funciona em emulador (bancos, DRM, apps com Play Integrity). Veja docs\android.md.' -ForegroundColor Yellow
