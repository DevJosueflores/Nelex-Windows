@echo off
REM ==========================================================================
REM  Nelex Windows — Otimizacao pos-instalacao para Windows XP SP3 / x64 SP2
REM  Rode DENTRO do XP, como Administrador (conta com privilegios).
REM  O que faz: desliga servicos que nao fazem falta, aplica o visual Orion
REM  (papel de parede + cores), desliga relatorio de erros e limpa temporarios.
REM  O que NAO faz: nao instala One-Core-API (veja Optimize-NelexXP-Compat.cmd),
REM  nao cria APIs novas, nao traz atualizacao de seguranca (o suporte do XP
REM  acabou em 08/04/2014). Use o XP offline ou em VM isolada. Faca backup.
REM ==========================================================================
setlocal

net session >nul 2>&1
if errorlevel 1 (
    echo [ERRO] Rode este script como Administrador.
    pause
    exit /b 1
)

echo Nelex Windows — Otimizacao do Windows XP
echo ========================================
echo.

REM --- 1. Servicos que nao fazem falta (desligar, nao remover) ---------------
echo [1/4] Desligando servicos desnecessarios...
for %%S in (Alerter Messenger "NetMeeting Remote Desktop Sharing" "Remote Registry" "Telnet" "Indexing Service" "Error Reporting Service" "SSDP Discovery Service" "Universal Plug and Play Device Host") do (
    sc config "%%~S" start= disabled >nul 2>&1
    sc stop "%%~S" >nul 2>&1
    echo   - %%~S: desligado
)

REM --- 2. Visual Orion: efeitos e cores --------------------------------------
echo.
echo [2/4] Aplicando ajustes visuais Orion...
reg add "HKCU\Control Panel\Desktop" /v UserPreferencesMask /t REG_BINARY /d 9012038010000000 /f >nul 2>&1
reg add "HKCU\Control Panel\Desktop\WindowMetrics" /v MinAnimate /t REG_SZ /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v VisualFXSetting /t REG_DWORD /d 2 /f >nul 2>&1
REM Papel de parede Orion (copie theme\orion-wallpaper.png para C:\Windows\Web\Wallpaper\Nelex antes, se quiser)
if exist "%SystemRoot%\Web\Wallpaper\Nelex\orion-wallpaper.png" (
    reg add "HKCU\Control Panel\Desktop" /v Wallpaper /t REG_SZ /d "%SystemRoot%\Web\Wallpaper\Nelex\orion-wallpaper.png" /f >nul 2>&1
    rundll32.exe user32.dll,UpdatePerUserSystemParameters >nul 2>&1
    echo   - Papel de parede Orion aplicado.
) else (
    echo   - Papel de parede nao encontrado em %SystemRoot%\Web\Wallpaper\Nelex\ — copie o arquivo e rode de novo.
)
REM Cor de destaque azul-violeta (aproximacao no XP: cor da janela ativa)
reg add "HKCU\Control Panel\Colors" /v ActiveTitle /t REG_SZ /d "91 91 214" /f >nul 2>&1
echo   - Efeitos e cores aplicados.

REM --- 3. Telemetria / relatorio de erros -------------------------------------
echo.
echo [3/4] Desligando relatorio de erros e assistentes...
reg add "HKLM\SOFTWARE\Microsoft\PCHealth\ErrorReporting" /v DoReport /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v Start_ShowSearch /t REG_DWORD /d 0 /f >nul 2>&1
echo   - Relatorio de erros desligado.

REM --- 4. Limpeza de temporarios ----------------------------------------------
echo.
echo [4/4] Limpando arquivos temporarios...
del /f /s /q "%TEMP%\*.*" >nul 2>&1
del /f /s /q "%SystemRoot%\Temp\*.*" >nul 2>&1
del /f /s /q "%SystemRoot%\Prefetch\*.*" >nul 2>&1
echo   - Temporarios limpos.

echo.
echo Pronto. Reinicie o XP para aplicar tudo.
echo Lembre: isto NAO faz programas modernos rodarem — para compatibilidade,
echo rode Optimize-NelexXP-Compat.cmd (runtimes + One-Core-API, em VM primeiro).
pause
endlocal
