@echo off
REM ==========================================================================
REM  Nelex Windows — Compatibilidade para Windows XP SP3 / x64 SP2
REM  Rode DENTRO do XP, como Administrador, DEPOIS de Optimize-NelexXP.cmd.
REM
REM  O que faz:
REM    1. Verifica SP3 e arquitetura (32 ou 64 bits).
REM    2. Orienta a instalacao dos runtimes (VC++ e .NET 4.0).
REM    3. Orienta a instalacao do One-Core-API (camada de compatibilidade).
REM
REM  HONESTIDADE: o One-Core-API NAO e instalado automaticamente por este
REM  script — ele mexe em DLLs do sistema e a propria documentacao do projeto
REM  avisa que pode causar instabilidade e corromper o sistema. O script
REM  verifica os pre-requisitos, abre a pagina oficial e instala o pacote
REM  SOMENTE se voce ja tiver baixado os instaladores para .\packages e
REM  confirmar digitando SIM. Teste em VM primeiro. Backup antes.
REM  One-Core-API: https://github.com/Skulltrail192/One-Core-API
REM ==========================================================================
setlocal

net session >nul 2>&1
if errorlevel 1 (
    echo [ERRO] Rode este script como Administrador.
    pause
    exit /b 1
)

echo Nelex Windows — Compatibilidade do Windows XP
echo ==============================================
echo.

REM --- 1. Pre-requisitos ------------------------------------------------------
echo [1/3] Verificando pre-requisitos...
ver | find "5.1" >nul
if errorlevel 1 (
    echo [AVISO] Este script e para Windows XP (versao 5.1). Versao detectada:
    ver
)
reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion" /v CSDVersion 2>nul | find "Service Pack 3" >nul
if errorlevel 1 (
    echo [ERRO] One-Core-API exige Windows XP SP3 (ou XP x64 SP2).
    echo Instale o SP3 antes de continuar.
    pause
    exit /b 1
)
echo   - Windows XP SP3 detectado. OK.
if "%PROCESSOR_ARCHITECTURE%"=="AMD64" (
    echo   - Arquitetura: 64 bits (XP x64). Use os pacotes x64 do One-Core-API.
) else (
    echo   - Arquitetura: 32 bits (x86). Use os pacotes x86 do One-Core-API.
)

REM --- 2. Runtimes ------------------------------------------------------------
echo.
echo [2/3] Runtimes (instale nesta ordem, se ainda nao tiver):
echo   1. DirectX 9.0c (junho 2010)
echo   2. Visual C++ 2005, 2008, 2010, 2012, 2013 e 2015-2022 (x86)
echo   3. .NET Framework 4.0 (ultimo .NET do XP — o 4.5+ NAO instala no XP)
echo   Sem esses runtimes, muitos programas dao erro de DLL e nem abrem.
echo   (Este script nao baixa runtimes — instale a partir dos instaladores
echo    oficiais da Microsoft que voce ja tiver.)
pause

REM --- 3. One-Core-API (somente com confirmacao) ------------------------------
echo.
echo [3/3] One-Core-API — camada de compatibilidade (OPCIONAL, COM RISCO)
echo   Ordem de instalacao dos pacotes: Base -^> Additional Dlls -^> Branding
echo   -^> D3d -^> Driver Update -^> App Compat.
echo   Se aparecer o aviso do Windows File Protection, clique em Cancelar.
echo.
set /p CONFIRM="Voce ja baixou os pacotes para .\packages e quer instalar? (digite SIM para continuar): "
if /i not "%CONFIRM%"=="SIM" (
    echo Cancelado. Baixe os pacotes em:
    echo   https://github.com/Skulltrail192/One-Core-API
    echo Depois rode este script de novo.
    pause
    exit /b 0
)
if not exist "%~dp0packages" (
    echo [ERRO] Pasta .\packages nao encontrada. Coloque os instaladores nela.
    pause
    exit /b 1
)
echo Instalando pacotes de .\packages (ordem: Base, AdditionalDlls, Branding, D3d, DriverUpdate, AppCompat)...
for %%P in (Base AdditionalDlls Branding D3d DriverUpdate AppCompat) do (
    for %%F in ("%~dp0packages\*%%P*.exe" "%~dp0packages\*%%P*.msi") do (
        if exist "%%~F" (
            echo   - Instalando %%~nxF ...
            start /wait "" "%%~F" /quiet /norestart
        )
    )
)
echo.
echo One-Core-API instalado (se os pacotes estavam na pasta). Reinicie o XP.
echo Depois, no programa que nao abre: botao direito -^> Propriedades -^>
echo Compatibilidade -^> escolha Vista, 7, 8 ou 10 e teste.
echo Se o sistema ficar instavel, restaure o backup — nao ha garantia.
pause
endlocal
