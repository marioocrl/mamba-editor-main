@echo off
title Mamba Editor
rem Sin argumentos se abre la ventana. Con ellos (-Port, -Exe, -Idioma...) o con "consola", se instala desde aqui.
if not "%~1"=="" goto consola
if not exist "%~dp0instalador\ventana.ps1" goto falta
start "" powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0instalador\ventana.ps1"
exit /b 0

:falta
echo Descomprime la carpeta completa antes de instalar.
echo Extract the whole folder before installing.
pause
exit /b 1

:consola
if /i "%~1"=="consola" goto preguntar
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0instalador\instalar.ps1" %*
goto fin
:preguntar
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0instalador\instalar.ps1"
:fin
set "R=%ERRORLEVEL%"
if not defined SIN_PAUSA pause
exit /b %R%
