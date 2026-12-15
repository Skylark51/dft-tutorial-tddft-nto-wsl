@echo off
setlocal DisableDelayedExpansion
where wsl.exe >nul 2>nul
if errorlevel 1 (echo Ubuntu WSL is required. & pause & exit /b 2)
curl -fsSL --retry 3 https://raw.githubusercontent.com/Skylark51/dft-tutorial-tddft-nto-wsl/0a52e47e85d468afb1ce41b431fb1fc59f540c1e/start-pka-bde.ps1 -o "%TEMP%\dft-pka-bde.ps1"
if errorlevel 1 (echo Could not download the lesson launcher. & pause & exit /b 2)
if "%~1"=="" goto ASK_FOLDER
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%TEMP%\dft-pka-bde.ps1" -LessonFolder "%~1"
exit /b %errorlevel%
:ASK_FOLDER
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%TEMP%\dft-pka-bde.ps1"
exit /b %errorlevel%
