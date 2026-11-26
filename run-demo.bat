@echo off
cd /d "%~dp0"
node scripts\start-demo.cjs
if errorlevel 1 pause
