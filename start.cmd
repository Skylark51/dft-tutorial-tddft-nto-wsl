@echo off
setlocal
where wsl.exe >nul 2>nul
if errorlevel 1 (echo Ubuntu WSL is required. & exit /b 2)
wsl.exe -d Ubuntu --cd "%~dp0" --exec bash ./start.sh
set "LESSON_STATUS=%errorlevel%"
if not "%LESSON_STATUS%"=="0" (echo Lesson stopped with error %LESSON_STATUS%. & pause)
exit /b %LESSON_STATUS%
