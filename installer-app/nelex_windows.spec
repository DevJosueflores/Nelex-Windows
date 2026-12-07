# -*- mode: python ; coding: utf-8 -*-
# PyInstaller spec — Nelex Windows (interface gráfica)
#
# Gera um único NelexWindows.exe (onefile, janela, sem console) que pede
# elevação de administrador (UAC) ao abrir, porque os scripts PowerShell
# exigem admin. Os scripts .ps1 e o tema Orion são embutidos no .exe.
#
# Compilar no Windows:  pyinstaller nelex_windows.spec
# (Não é possível gerar um .exe do Windows a partir do Linux.)

block_cipher = None

a = Analysis(
    ['nelex_app.py'],
    pathex=[],
    binaries=[],
    datas=[
        ('..\\scripts\\*.ps1', 'scripts'),
        ('..\\theme\\orion-theme.reg', 'theme'),
        ('..\\theme\\orion-wallpaper.png', 'theme'),
        ('icon.ico', '.'),
    ],
    hiddenimports=[],
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=[],
    win_no_prefer_redirects=False,
    win_private_assemblies=False,
    cipher=block_cipher,
    noarchive=False,
)

pyz = PYZ(a.pure, a.zipped_data, cipher=block_cipher)

exe = EXE(
    pyz,
    a.scripts,
    a.binaries,
    a.zipfiles,
    a.datas,
    [],
    name='NelexWindows',
    debug=False,
    bootloader_ignore_signals=False,
    strip=False,
    upx=True,
    upx_exclude=[],
    runtime_tmpdir=None,
    console=False,          # app com janela (GUI), sem console
    disable_windowed_traceback=False,
    argv_emulation=False,
    target_arch=None,
    codesign_identity=None,
    entitlements_file=None,
    icon='icon.ico',
    uac_admin=True,         # pede elevação de administrador ao abrir
)
