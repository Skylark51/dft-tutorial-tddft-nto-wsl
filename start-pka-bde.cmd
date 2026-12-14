@echo off
setlocal
echo pKa / BDE tutorial - Ubuntu WSL
set "LESSON_DIR=%CD%"
if not "%~1"=="" set "LESSON_DIR=%~1"
if not exist "%LESSON_DIR%\." exit /b 2
where wsl.exe >nul 2>nul || (echo Install Ubuntu WSL first: wsl --install -d Ubuntu & exit /b 2)
curl.exe -fL --retry 2 https://raw.githubusercontent.com/Skylark51/dft-tutorial-tddft-nto-wsl/b7eda1a42d5bdf5f36593bcc16e2cc67dbb2127a/start-pka-bde.sh -o "%LESSON_DIR%\start-pka-bde.sh"
if errorlevel 1 exit /b 1
wsl.exe -d Ubuntu --cd "%LESSON_DIR%" --exec bash ./start-pka-bde.sh
exit /b %errorlevel%
