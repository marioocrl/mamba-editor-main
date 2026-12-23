@echo off
title Mamba Editor
rem Without arguments the window opens. With them (-Port, -Exe, -Language...) or with "console", it installs from here.
if not "%~1"=="" goto console
if not exist "%~dp0installer\window.ps1" goto missing
start "" powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0installer\window.ps1"
exit /b 0

:missing
echo Extract the whole folder before installing.
echo Descomprime la carpeta completa antes de instalar.
pause
exit /b 1

:console
if /i "%~1"=="console" goto ask
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0installer\install.ps1" %*
goto end
:ask
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0installer\install.ps1"
:end
set "R=%ERRORLEVEL%"
if not defined NO_PAUSE pause
exit /b %R%
