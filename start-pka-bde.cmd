@echo off
setlocal DisableDelayedExpansion
set "LESSON_DIR=%CD%"
if not "%~1"=="" set "LESSON_DIR=%~1"
if not exist "%LESSON_DIR%\." (echo Existing folder required. & exit /b 2)
wsl.exe -d Ubuntu --cd "%LESSON_DIR%" --exec bash -c "set -euo pipefail; curl -fsSL --retry 3 https://raw.githubusercontent.com/Skylark51/dft-tutorial-tddft-nto-wsl/a81fe4d12a70e159bad78dd71390fba98546984c/start-pka-bde.sh | bash"
exit /b %errorlevel%
