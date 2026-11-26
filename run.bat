@echo off
setlocal
cd /d "%~dp0"

echo.
echo DriftControl - start menu
echo   [1] Docker + Adminer + site  (recommended for demo)
echo   [2] Local demo without Docker
echo.
set "mode="
set /p mode=Enter 1 or 2, then Enter [default 1]: 
if not defined mode set "mode=1"
if "%mode%"=="1" (
  call "%~dp0run-adminer-demo.bat"
  exit /b %ERRORLEVEL%
)
if "%mode%"=="2" (
  call "%~dp0run-demo.bat"
  exit /b %ERRORLEVEL%
)
echo Invalid choice.
pause
exit /b 1
