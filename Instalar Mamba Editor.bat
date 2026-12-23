@echo off
title Mamba Editor
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0instalador\instalar.ps1" %*
set "R=%ERRORLEVEL%"
if not defined SIN_PAUSA pause
exit /b %R%
