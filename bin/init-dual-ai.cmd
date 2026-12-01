@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%USERPROFILE%\.local\bin\init-dual-ai-impl.ps1" %*
exit /b %ERRORLEVEL%
