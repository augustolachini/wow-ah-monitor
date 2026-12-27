@echo off
setlocal
title dgfneer
cd /d "%~dp0"
set "URL=https://ah.nerfed.net/realm/getfile?id=14&faction=2"
set "WOW=%~dp0..\..\.."
set "EU=%~f0"
echo.
echo  dgfneer: abre o WoW com os precos da Auction House atualizados.
echo.
if exist "atalho.ok" goto baixa
rem primeira vez: cria o icone na Area de Trabalho
powershell -NoProfile -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut([Environment]::GetFolderPath('Desktop')+'\Jogar com dgfneer.lnk'); $s.TargetPath=$env:EU; $s.WorkingDirectory=(Split-Path $env:EU); if(Test-Path ($env:WOW+'\Wow.exe')){$s.IconLocation=(Resolve-Path ($env:WOW+'\Wow.exe')).Path}; $s.Save()" >nul 2>&1
if errorlevel 1 goto baixa
echo ok>"atalho.ok"
echo  Criei o icone "Jogar com dgfneer" na Area de Trabalho. Use ele daqui pra frente.
echo.

:baixa
call :baixar
tasklist /fi "imagename eq Wow.exe" 2>nul | find /i "Wow.exe" >nul
if not errorlevel 1 goto aberto
if not exist "%WOW%\Wow.exe" goto semwow
echo  Abrindo o WoW...
start "" /d "%WOW%" "%WOW%\Wow.exe"
goto espera
:semwow
echo  Nao achei o Wow.exe. Abra o jogo do teu jeito de sempre.
goto espera
:aberto
echo  O WoW ja esta aberto: no jogo, clique em Atualizar pelo site.

:espera
echo.
echo  Pode minimizar, mas deixe esta janela aberta: e ela que busca online
echo  quando tu clica em Atualizar pelo site.
set VIU=0
set FORA=0
set N=0
set V=0
call :pedido
set "FEITO=%PED%"
set "COPIADO=%COP%"
:volta
ping -n 3 127.0.0.1 >nul
call :pedido
if not "%COP%"=="%COPIADO%" call :copiar
if "%PED%"=="%FEITO%" goto conta
set "FEITO=%PED%"
echo  Pedido do jogo.
call :baixar
:conta
set /a N+=1
set /a V+=1
if %N% GEQ 3600 call :baixar
if %N% GEQ 3600 set N=0
if %V% LSS 20 goto volta
set V=0
tasklist /fi "imagename eq Wow.exe" 2>nul | find /i "Wow.exe" >nul
if errorlevel 1 goto fechado
set VIU=1
set FORA=0
goto volta
:fechado
set /a FORA+=1
if "%VIU%"=="1" goto fim
if %FORA% LSS 20 goto volta
:fim
call :marca 0 nil nil
exit /b 0

rem o clique em "Atualizar pelo site" deixa a hora dele no arquivo que o jogo grava ao recarregar
:pedido
set "PED="
set "COP="
for /d %%C in ("%WOW%\WTF\Account\*") do call :le "%%C\SavedVariables\dgfneer.lua"
exit /b 0
:le
if not exist "%~1" exit /b 0
for /f "tokens=2 delims==," %%L in ('findstr /l "buscar" "%~1"') do set "PED=%PED%%%L"
for /f "tokens=2 delims==," %%L in ('findstr /l "copiarEm" "%~1"') do set "COP=%COP%%%L"
exit /b 0

rem o botao "Copiar codigo" (Meu perfil) deixa o codigo no mesmo arquivo: vai para a area de transferencia
:copiar
powershell -NoProfile -Command "$f=Get-ChildItem ($env:WOW+'\WTF\Account\*\SavedVariables\dgfneer.lua') | Sort-Object LastWriteTime | Select-Object -Last 1; $t=[IO.File]::ReadAllText($f.FullName); if($t -match 'https://augustolachini\.github\.io/wow-ah-monitor/#w=[\w-]+'){Set-Clipboard $matches[0]}else{exit 1}" >nul 2>&1
if errorlevel 1 exit /b 0
set "COPIADO=%COP%"
echo  Codigo do perfil copiado: e so colar no navegador.
exit /b 0

rem conta para o addon: ajudante aberto, busca certa, busca falhou
:marca
>"Site.novo" echo local _, D = ...
>>"Site.novo" echo D.ajuda, D.siteVisto, D.siteFalhou = %1, %2, %3
move /y "Site.novo" "Site.lua" >nul
exit /b 0
:hora
set AGORA=0
for /f %%T in ('powershell -NoProfile -Command "[DateTimeOffset]::UtcNow.ToUnixTimeSeconds()"') do set AGORA=%%T
exit /b 0

:baixar
echo  Buscando os precos no ah.nerfed.net...
curl.exe -s -L --fail --max-time 180 -o "Auc-ScanData.novo" "%URL%"
if errorlevel 1 goto falhou
for %%A in ("Auc-ScanData.novo") do if %%~zA LSS 1000000 goto falhou
move /y "Auc-ScanData.novo" "Auc-ScanData.lua" >nul
if errorlevel 1 goto falhou
call :hora
call :marca %AGORA% %AGORA% nil
echo  Precos atualizados.
exit /b 0
:falhou
if exist "Auc-ScanData.novo" del "Auc-ScanData.novo"
call :hora
call :marca %AGORA% nil %AGORA%
echo  Nao consegui buscar agora. Seguem os precos que ja estavam aqui.
exit /b 0
