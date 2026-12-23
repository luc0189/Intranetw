@echo off
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\Actualizar-DesdeGit.ps1" %*
echo.
pause
