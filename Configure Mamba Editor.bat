@echo off
title Mamba Editor
rem Settings of the editor. Without arguments the window opens. With them (-Port, -Videos, -Language...) or with "console", from here.
if not "%~1"=="" goto console
if not exist "%~dp0installer\window.ps1" goto missing
start "" powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0installer\window.ps1" -Configure
exit /b 0

:missing
echo Extract the whole folder before configuring.
echo Descomprime la carpeta completa antes de configurar.
pause
exit /b 1

:console
if /i "%~1"=="console" goto ask
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0installer\configure.ps1" %*
goto end
:ask
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0installer\configure.ps1"
:end
set "R=%ERRORLEVEL%"
if not defined NO_PAUSE pause
exit /b %R%
