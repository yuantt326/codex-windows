@echo off
setlocal
title Codex Anime Theme - Windows Version

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Start-Codex-Anime-Theme-Windows.ps1"
set "RESULT=%ERRORLEVEL%"

if not "%RESULT%"=="0" (
    echo.
    echo The Windows theme launcher failed.
    echo Please read README-WINDOWS for troubleshooting details.
    pause
)

endlocal & exit /b %RESULT%
