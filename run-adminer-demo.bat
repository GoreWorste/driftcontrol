@echo off
setlocal
cd /d "%~dp0"

set "DRIFT_ENV_FILE=.env.docker"
if not exist ".env.docker" (
  echo ERROR: missing .env.docker
  pause
  exit /b 1
)

echo.
echo === DriftControl: PostgreSQL + Adminer + web ===
echo.

docker info >nul 2>&1
if errorlevel 1 (
  echo Docker daemon is down. Starting Docker Desktop...
  start "" "C:\Program Files\Docker\Docker\Docker Desktop.exe"
  echo Wait 30-60 sec until Docker shows "running", then press any key...
  pause >nul
)

docker compose -f docker\docker-compose.yml up -d postgres adminer
if errorlevel 1 goto docker_error

echo Waiting for PostgreSQL...
timeout /t 4 /nobreak >nul

echo Stopping old API/site (free Prisma DLL lock)...
node scripts\kill-port.js 3001
node scripts\kill-port.js 3002
node scripts\kill-port.js 5173
timeout /t 2 /nobreak >nul

node scripts\db-run.cjs generate
if errorlevel 1 goto setup_error
node scripts\db-run.cjs migrate
if errorlevel 1 goto setup_error
node scripts\db-run.cjs seed
if errorlevel 1 goto setup_error

echo.
echo   Site:    http://localhost:5173
echo   API:     http://localhost:3001/health
echo   Adminer: http://localhost:8080
echo.
echo   Adminer: PostgreSQL, server postgres, database driftcontrol
echo   Test SQL permissions with dc_dba_login or dc_analyst_login.
echo   Individual passwords: see .env.docker.rbac.
echo   Demo users: dba, chief, driver1  password: password123
echo   Stop site: Ctrl+C. Stop containers: pnpm docker:down
echo.

call pnpm build
if errorlevel 1 goto build_error

set DRIFT_ENV_FILE=.env.docker
node scripts\start-demo.cjs --skip-setup
set "RESULT=%ERRORLEVEL%"
endlocal & exit /b %RESULT%

:docker_error
echo.
echo ERROR: Docker is not running. Start Docker Desktop and retry.
pause
endlocal & exit /b 1

:setup_error
echo.
echo ERROR: migrate or seed failed. See output above.
echo EPERM: close other run.bat windows. P2002 seed: fixed in seed-coursework - rerun this script.
pause
endlocal & exit /b 1

:build_error
echo.
echo ERROR: API build failed.
pause
endlocal & exit /b 1
