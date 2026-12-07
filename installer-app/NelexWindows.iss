; Nelex Windows — instalador profissional (Inno Setup 6)
;
; Fluxo padrão de instalação do Windows, sem anúncios e sem programas
; embutidos (nada de "ofertas", toolbars ou junkware):
;   Boas-vindas → Contrato de licença → Pasta de instalação →
;   Atalhos → Instalar → Concluir (com opção de abrir o programa)
;
; O instalador instala apenas:
;   - NelexWindows.exe  (a interface gráfica, tema Orion)
;   - scripts/*.ps1      (Build/Debloat/Android/Test, executados pelo app)
;   - docs/ e README     (guias do kit)
;   - ícone e desinstalador próprio (Painel de Controle > Programas)
;
; O instalador NÃO baixa, NÃO distribui e NÃO inclui nenhuma cópia do
; Windows. A ISO oficial é fornecida pelo usuário, dentro do programa.
; A ativação do Windows usa a chave do próprio usuário.
;
; Compilado no GitHub Actions (runner Windows) — ver
; .github/workflows/build-installer.yml. Para compilar localmente:
;   1. Instale o Inno Setup 6 (jrsoftware.org/isinfo.php)
;   2. Compile o .exe primeiro:  pyinstaller nelex_windows.spec
;   3. Compile o instalador:     ISCC.exe NelexWindows.iss

#define MyAppName "Nelex Windows"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "DevJosueflores"
#define MyAppURL "https://github.com/DevJosueflores/Nelex-Windows"
#define MyAppExeName "NelexWindows.exe"

[Setup]
AppId={{8F3A2C1E-4B7D-4E9A-9C2F-1A5D6B8E0C3F}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
AppUpdatesURL={#MyAppURL}
DefaultDirName={autopf}\Nelex Windows
DefaultGroupName=Nelex Windows
DisableProgramGroupPage=yes
LicenseFile=..\LICENSE
OutputDir=Output
OutputBaseFilename=NelexWindows-Setup
SetupIconFile=icon.ico
WizardImageFile=wizard-image.bmp
WizardSmallImageFile=wizard-small-image.bmp
WizardStyle=modern
Compression=lzma2
SolidCompression=yes
PrivilegesRequired=admin
PrivilegesRequiredOverridesAllowed=dialog
MinVersion=10.0
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
UninstallDisplayIcon={app}\{#MyAppExeName}
UninstallDisplayName={#MyAppName}
; Sem anúncios, sem ofertas, sem programas de terceiros:
DisableWelcomePage=no
DisableDirPage=no
DisableReadyPage=no

[Languages]
Name: "brazilianportuguese"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked
Name: "quicklaunchicon"; Description: "{cm:CreateQuickLaunchIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked; OnlyBelowVersion: 0,6.1

[Files]
Source: "dist\{#MyAppExeName}"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\scripts\*.ps1"; DestDir: "{app}\scripts"; Flags: ignoreversion
Source: "..\theme\orion-theme.reg"; DestDir: "{app}\theme"; Flags: ignoreversion
Source: "..\theme\orion-wallpaper.png"; DestDir: "{app}\theme"; Flags: ignoreversion
Source: "..\autounattend.xml"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\docs\*.md"; DestDir: "{app}\docs"; Flags: ignoreversion
Source: "..\README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\LICENSE"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\Nelex Windows"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\{cm:UninstallProgram,Nelex Windows}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\Nelex Windows"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,Nelex Windows}"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
Type: filesandordirs; Name: "{app}\scripts"
Type: filesandordirs; Name: "{app}\theme"
Type: filesandordirs; Name: "{app}\docs"
