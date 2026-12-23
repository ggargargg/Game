@echo off
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0Download.ps1"
set "result=%errorlevel%"
pause
exit /b %result%
