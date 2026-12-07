<#
.SYNOPSIS
    Nelex Windows — constrói uma ISO customizada do Windows 11 Pro 26H2
    (visual Orion, debloat, tema) a partir da ISO OFICIAL da Microsoft.
.DESCRIPTION
    Usa apenas ferramentas da Microsoft (DISM + PowerShell). Não baixa, não
    distribui e não inclui nenhuma cópia do Windows: você fornece a sua ISO
    oficial e a sua chave de licença.
    Rode como ADMINISTRADOR, num PC com Windows 10/11.
.PARAMETER IsoPath
    Caminho da ISO oficial do Windows 11 (ex.: C:\NelexBuild\Win11_26H2.iso)
.PARAMETER Tier
    Safe (padrão), Optional ou Aggressive. Aggressive exige confirmação digitada.
.PARAMETER Edition
    Edição dentro da ISO. Padrão: Pro.
.PARAMETER WorkDir
    Pasta temporária de trabalho. Padrão: C:\NelexBuild\work
.EXAMPLE
    .\Build-NelexWindows.ps1 -IsoPath C:\NelexBuild\Win11_26H2.iso -Tier Safe
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$IsoPath,

    [ValidateSet('Safe', 'Optional', 'Aggressive')]
    [string]$Tier = 'Safe',

    [string]$Edition = 'Pro',

    [string]$WorkDir = 'C:\NelexBuild\work',

    [string]$OutputIso = 'C:\NelexBuild\NelexWindows.iso'
)

$ErrorActionPreference = 'Stop'

# --- 0. Pré-checagens -------------------------------------------------------
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Rode este script como ADMINISTRADOR (botão direito > Executar como administrador).'
}
if (-not (Test-Path $IsoPath)) {
    throw "ISO não encontrada: $IsoPath — baixe a ISO oficial em https://www.microsoft.com/software-download/windows11"
}
if ($Tier -eq 'Aggressive') {
    Write-Warning 'AGRESSIVO remove Microsoft Store, Edge, Defender e Windows Update. Isso quebra atualizações e segurança.'
    Write-Warning 'Use SOMENTE numa VM de laboratório, nunca no PC principal.'
    $confirm = Read-Host "Digite EXATAMENTE 'EU ENTENDO O RISCO' para continuar"
    if ($confirm -ne 'EU ENTENDO O RISCO') { throw 'Cancelado pelo usuário.' }
}

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptRoot
$mountDir = Join-Path $WorkDir 'mount'
$isoDir = Join-Path $WorkDir 'iso'
$wimPath = Join-Path $WorkDir 'install.wim'
New-Item -ItemType Directory -Force -Path $mountDir, $isoDir | Out-Null

try {
    # --- 1. Montar a ISO oficial (somente leitura) ---------------------------
    Write-Host '[1/6] Montando a ISO oficial...' -ForegroundColor Cyan
    $disk = Mount-DiskImage -ImagePath $IsoPath -PassThru
    $driveLetter = ($disk | Get-Volume).DriveLetter + ':'
    Write-Host "      ISO montada em $driveLetter" -ForegroundColor Green

    # --- 2. Copiar o conteúdo e localizar o install.wim/esd -----------------
    Write-Host '[2/6] Copiando arquivos da ISO...' -ForegroundColor Cyan
    Copy-Item "$driveLetter\*" $isoDir -Recurse -Force
    $sourceWim = Get-ChildItem "$isoDir\sources\install.*" |
        Where-Object { $_.Extension -in '.wim', '.esd' } |
        Select-Object -First 1 -ExpandProperty FullName
    if (-not $sourceWim) { throw 'install.wim/esd não encontrado na ISO.' }

    if ([System.IO.Path]::GetExtension($sourceWim) -eq '.esd') {
        Write-Host '      Convertendo install.esd -> install.wim (pode demorar)...' -ForegroundColor Yellow
        dism /Export-Image /SourceImageFile:$sourceWim /SourceIndex:1 /DestinationImageFile:$wimPath /Compress:max /CheckIntegrity | Out-Null
    } else {
        Copy-Item $sourceWim $wimPath -Force
    }

    # --- 3. Descobrir o índice da edição Pro --------------------------------
    $images = dism /Get-WimInfo /WimFile:$wimPath
    $index = $null
    $current = $null
    foreach ($line in $images) {
        if ($line -match 'Index :\s*(\d+)') { $current = $matches[1] }
        if ($line -match "Name :\s*Windows 11 $Edition") { $index = $current; break }
    }
    if (-not $index) { throw "Edição 'Windows 11 $Edition' não encontrada na imagem." }
    Write-Host "      Edição $Edition encontrada no índice $index" -ForegroundColor Green

    # --- 4. Montar a imagem e remover bloatware ----------------------------
    Write-Host "[4/6] Montando a imagem e removendo bloatware (Tier: $Tier)..." -ForegroundColor Cyan
    dism /Mount-Wim /WimFile:$wimPath /Index:$index /MountDir:$mountDir | Out-Null

    # Listas de AppX por tier (nomes de família; * é curinga do DISM/PowerShell)
    $safeApps = @(
        '*Microsoft.549981C3F5F10*',  # Cortana
        '*Microsoft.BingNews*',
        '*Microsoft.BingWeather*',
        '*Microsoft.GetHelp*',
        '*Microsoft.Getstarted*',
        '*Microsoft.MicrosoftSolitaireCollection*',
        '*Microsoft.MixedReality.Portal*',
        '*Microsoft.MicrosoftOfficeHub*',
        '*Microsoft.OneDriveSync*',
        '*Microsoft.People*',
        '*Microsoft.SkypeApp*',
        '*Microsoft.Todos*',
        '*Microsoft.WindowsFeedbackHub*',
        '*Microsoft.WindowsMaps*',
        '*Microsoft.ZuneMusic*',
        '*Microsoft.ZuneVideo*',
        '*Microsoft.YourPhone*',
        '*Microsoft.Microsoft3DViewer*',
        '*Microsoft.MSPaint*',        # Paint clássico sai; Paint novo fica via Store
        '*Microsoft.Print3D*',
        '*Microsoft.WindowsCamera*',
        '*Microsoft.WindowsSoundRecorder*',
        '*Clipchamp.Clipchamp*',
        '*MicrosoftCorporationII.QuickAssist*',
        '*Microsoft.PowerAutomateDesktop*',
        '*Microsoft.MicrosoftStickyNotes*',
        '*TikTok*', '*Instagram*', '*Facebook*', '*Spotify*',
        '*Disney*', '*Netflix*', '*PrimeVideo*'
    )
    $optionalApps = $safeApps + @(
        '*Microsoft.OneDrive*',
        '*Microsoft.Copilot*',
        '*Microsoft.Windows.Ai.Copilot*',
        '*Microsoft.Widgets*',
        '*Microsoft.WindowsTerminal*',
        '*Microsoft.MicrosoftEdge*',   # navegador; WebView2 é mantido
        '*Microsoft.Office.OneNote*',
        '*Microsoft.MicrosoftJournal*'
    )
    $aggressiveApps = $optionalApps + @(
        '*Microsoft.WindowsStore*',
        '*Microsoft.StorePurchaseApp*',
        '*Microsoft.WindowsNotepad*',
        '*Microsoft.Paint*'
    )

    $removeList = switch ($Tier) {
        'Safe'       { $safeApps }
        'Optional'   { $optionalApps }
        'Aggressive' { $aggressiveApps }
    }

    $provisioned = dism /Image:$mountDir /Get-ProvisionedAppxPackages | Out-String
    foreach ($pattern in $removeList) {
        $name = $pattern.Trim('*')
        if ($provisioned -match [regex]::Escape($name)) {
            $pkg = (dism /Image:$mountDir /Get-ProvisionedAppxPackages |
                Select-String -Pattern 'PackageName : (.+)' |
                ForEach-Object { $_.Matches.Groups[1].Value } |
                Where-Object { $_ -like $pattern } |
                Select-Object -First 1)
            if ($pkg) {
                Write-Host "      Removendo $pkg" -ForegroundColor DarkGray
                dism /Image:$mountDir /Remove-ProvisionedAppxPackage /PackageName:$pkg | Out-Null
            }
        }
    }

    # --- 5. Aplicar o tema Orion --------------------------------------------
    Write-Host '[5/6] Aplicando tema Orion...' -ForegroundColor Cyan
    $themeReg = Join-Path $projectRoot 'theme\orion-theme.reg'
    $wallpaper = Join-Path $projectRoot 'theme\orion-wallpaper.png'
    if (Test-Path $themeReg) {
        # Carrega o hive do usuário padrão e aplica o tema nele
        reg load 'HKLM\NelexDefault' "$mountDir\Users\Default\NTUSER.DAT" | Out-Null
        try {
            $regContent = Get-Content $themeReg -Raw
            $regContent = $regContent -replace 'HKEY_CURRENT_USER', 'HKEY_LOCAL_MACHINE\NelexDefault'
            $tmpReg = Join-Path $env:TEMP 'orion-theme-tmp.reg'
            Set-Content -Path $tmpReg -Value $regContent -Encoding Unicode
            reg import $tmpReg | Out-Null
        } finally {
            [GC]::Collect()
            reg unload 'HKLM\NelexDefault' | Out-Null
        }
    }
    if (Test-Path $wallpaper) {
        $wpDest = Join-Path $mountDir 'Windows\Web\Wallpaper\Nelex'
        New-Item -ItemType Directory -Force -Path $wpDest | Out-Null
        Copy-Item $wallpaper (Join-Path $wpDest 'orion-wallpaper.png') -Force
    }

    # Desligar telemetria básica na imagem (políticas seguras, reversíveis)
    $offlineReg = Join-Path $mountDir 'Windows\System32\config\SOFTWARE'
    reg load 'HKLM\NelexSoft' $offlineReg | Out-Null
    try {
        reg add 'HKLM\NelexSoft\Policies\Microsoft\Windows\DataCollection' /v AllowTelemetry /t REG_DWORD /d 0 /f | Out-Null
        reg add 'HKLM\NelexSoft\Microsoft\Windows\CurrentVersion\Policies\DataCollection' /v AllowTelemetry /t REG_DWORD /d 0 /f | Out-Null
    } finally {
        [GC]::Collect()
        reg unload 'HKLM\NelexSoft' | Out-Null
    }

    # --- 6. Desmontar, gerar a ISO ------------------------------------------
    Write-Host '[6/6] Desmontando e gerando a ISO...' -ForegroundColor Cyan
    dism /Unmount-Wim /MountDir:$mountDir /Commit | Out-Null

    # Troca o install.wim original pelo customizado
    $destWim = Join-Path $isoDir 'sources\install.wim'
    Remove-Item (Join-Path $isoDir 'sources\install.*') -Force
    Move-Item $wimPath $destWim -Force

    # Copia o autounattend.xml para a raiz da ISO
    $answer = Join-Path $projectRoot 'autounattend.xml'
    if (Test-Path $answer) { Copy-Item $answer (Join-Path $isoDir 'autounattend.xml') -Force }

    # Gera a ISO com oscdimg (Windows ADK) se disponível; senão, avisa
    $oscdimg = Get-Command oscdimg.exe -ErrorAction SilentlyContinue
    if ($oscdimg) {
        $bootData = '2#p0,e,b"{0}\efi\microsoft\boot\efisys.bin"#pEF,e,b"{0}\efi\microsoft\boot\efisys_noprompt.bin"' -f $isoDir
        & $oscdimg.Source -m -o -u2 -udfver102 -bootdata:$bootData $isoDir $OutputIso | Out-Null
    } else {
        Write-Warning 'oscdimg.exe não encontrado (instale o Windows ADK). Os arquivos prontos estão em:'
        Write-Warning "  $isoDir"
        Write-Warning 'Use o Rufus apontando para essa pasta, ou instale o ADK e rode o script de novo.'
        return
    }

    Write-Host ''
    Write-Host "ISO Nelex Windows pronta: $OutputIso" -ForegroundColor Green
    Write-Host 'Próximo passo: grave no pendrive com o Rufus e instale. Guia: docs\build-guide.md' -ForegroundColor Green
}
finally {
    # --- Limpeza --------------------------------------------------------------
    if ($disk) { Dismount-DiskImage -ImagePath $IsoPath -ErrorAction SilentlyContinue | Out-Null }
    $mounted = dism /Get-MountedWimInfo | Out-String
    if ($mounted -match [regex]::Escape($mountDir)) {
        dism /Unmount-Wim /MountDir:$mountDir /Discard | Out-Null
    }
}
