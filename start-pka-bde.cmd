@echo off
setlocal
echo pKa / BDE tutorial - Ubuntu WSL
where wsl.exe >nul 2>nul
if errorlevel 1 (echo Install Ubuntu WSL first: wsl --install -d Ubuntu & exit /b 2)
wsl.exe -d Ubuntu --exec true >nul 2>nul
if errorlevel 1 (echo Ubuntu WSL could not start. & pause & exit /b 2)
set "LESSON_DIR=%CD%"
if not "%~1"=="" (
    set "LESSON_DIR=%~1"
) else (
    echo Enter an existing lesson folder, or press Enter for the current folder.
    set /p "LESSON_DIR=Lesson folder [%CD%]: "
)
if not exist "%LESSON_DIR%\." (echo Existing folder required: "%LESSON_DIR%" & pause & exit /b 2)
wsl.exe -d Ubuntu --cd "%LESSON_DIR%" --exec bash -c "set -euo pipefail; command -v curl >/dev/null || { echo 'Ubuntu curl is required.' >&2; exit 2; }; curl -fsSL --retry 3 https://raw.githubusercontent.com/Skylark51/dft-tutorial-tddft-nto-wsl/d4fc553189f63e0e75a98175d30de7686bdad401/start-pka-bde.sh | bash"
set "LESSON_STATUS=%errorlevel%"
if not "%LESSON_STATUS%"=="0" (echo Lesson stopped with error %LESSON_STATUS%. & pause)
exit /b %LESSON_STATUS%
