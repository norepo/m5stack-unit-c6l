@echo off
setlocal
cd /d "%~dp0"
powershell -ExecutionPolicy Bypass -File "%~dp0flash-companion-mqtt.ps1" %*
pause
