@echo off
setlocal EnableExtensions
chcp 65001 >nul
title Stop LiveBMKode Public AdminWEB
cd /d "%~dp0"

echo.
echo   Stopping public AdminWEB...
echo.

if exist "runtime\cloudflared.pid" (
  for /f "usebackq delims=" %%P in ("runtime\cloudflared.pid") do powershell -NoProfile -Command "$p=Get-Process -Id %%P -ErrorAction SilentlyContinue; if($p -and $p.ProcessName -eq 'cloudflared'){Stop-Process -Id %%P -Force}"
)

if exist "runtime\admin.pid" (
  for /f "usebackq delims=" %%P in ("runtime\admin.pid") do powershell -NoProfile -Command "$p=Get-Process -Id %%P -ErrorAction SilentlyContinue; if($p -and $p.ProcessName -eq 'node'){Stop-Process -Id %%P -Force}"
)

del /q "runtime\admin.pid" "runtime\cloudflared.pid" "runtime\PUBLIC-URL.txt" >nul 2>nul

echo   Public access stopped.
echo.
timeout /t 3 /nobreak >nul
exit /b 0
