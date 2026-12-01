@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%USERPROFILE%\.local\bin\claude-shim.ps1" %*
exit /b %ERRORLEVEL%
