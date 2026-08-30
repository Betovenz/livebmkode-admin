@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul
title LiveBMKode Public AdminWEB
cd /d "%~dp0"

echo.
echo   ==========================================
echo      LiveBMKode PUBLIC AdminWEB
echo   ==========================================
echo.

where node >nul 2>nul
if errorlevel 1 goto NO_NODE

node scripts\check-public-config.js
if errorlevel 1 goto CONFIG_BLOCKED

where cloudflared >nul 2>nul
if errorlevel 1 goto INSTALL_CLOUDFLARED
:CLOUDFLARED_READY

netstat -ano | findstr /r /c:":4140 .*LISTENING" >nul
if not errorlevel 1 goto PORT_BUSY

if not exist "node_modules" goto INSTALL_DEPS
:DEPS_READY

if not exist "runtime" mkdir "runtime"
del /q "runtime\admin.pid" "runtime\cloudflared.pid" "runtime\PUBLIC-URL.txt" "runtime\cloudflared.out.log" "runtime\cloudflared.err.log" >nul 2>nul

echo   Starting AdminWEB in the background...
set "ADMIN_OPEN=0"
for /f %%P in ('powershell -NoProfile -Command "$p=Start-Process -FilePath 'node' -ArgumentList 'admin-server.js' -WorkingDirectory '%CD%' -WindowStyle Hidden -PassThru; $p.Id"') do set "ADMIN_PID=%%P"
if not defined ADMIN_PID goto SERVER_FAIL
>"runtime\admin.pid" echo !ADMIN_PID!

timeout /t 4 /nobreak >nul
curl.exe --silent --max-time 5 http://localhost:4140/api/admin/session >nul 2>nul
if errorlevel 1 goto SERVER_FAIL

echo   Starting Cloudflare Tunnel in the background...
for /f %%P in ('powershell -NoProfile -Command "$p=Start-Process -FilePath 'cloudflared' -ArgumentList @('tunnel','--url','http://localhost:4140','--no-autoupdate') -WorkingDirectory '%CD%' -WindowStyle Hidden -RedirectStandardOutput '%CD%\runtime\cloudflared.out.log' -RedirectStandardError '%CD%\runtime\cloudflared.err.log' -PassThru; $p.Id"') do set "CLOUDFLARED_PID=%%P"
if not defined CLOUDFLARED_PID goto TUNNEL_FAIL
>"runtime\cloudflared.pid" echo !CLOUDFLARED_PID!

echo   Waiting for the public HTTPS link...
for /l %%I in (1,1,25) do (
  timeout /t 1 /nobreak >nul
  for /f "delims=" %%U in ('powershell -NoProfile -Command "$text=(Get-Content -LiteralPath 'runtime\cloudflared.out.log','runtime\cloudflared.err.log' -Raw -ErrorAction SilentlyContinue) -join [Environment]::NewLine; $m=[regex]::Match($text,'https://[a-z0-9-]+\.trycloudflare\.com'); if($m.Success){$m.Value}"') do set "PUBLIC_URL=%%U"
  if defined PUBLIC_URL goto PUBLIC_READY
)
goto TUNNEL_FAIL

:PUBLIC_READY
>"runtime\PUBLIC-URL.txt" echo !PUBLIC_URL!
echo.
echo   ==========================================
echo      PUBLIC ADMINWEB IS READY
echo   ==========================================
echo.
echo   !PUBLIC_URL!
echo.
echo   Anyone on any network can open this HTTPS link.
echo   The link was saved to runtime\PUBLIC-URL.txt
echo   Use STOP-PUBLIC-ADMIN.bat to stop public access.
echo.
start "" "!PUBLIC_URL!"
timeout /t 10 /nobreak >nul
exit /b 0

:INSTALL_CLOUDFLARED
where winget >nul 2>nul
if errorlevel 1 goto NO_CLOUDFLARED
echo   Installing cloudflared with Windows Package Manager...
echo.
winget install --id Cloudflare.cloudflared --exact --accept-package-agreements --accept-source-agreements
if errorlevel 1 goto INSTALL_CLOUDFLARED_FAIL
set "PATH=%LOCALAPPDATA%\Microsoft\WinGet\Links;%PATH%"
where cloudflared >nul 2>nul
if errorlevel 1 goto REOPEN_AFTER_INSTALL
goto CLOUDFLARED_READY

:INSTALL_DEPS
echo   Installing Node.js packages...
call npm install
if errorlevel 1 goto INSTALL_DEPS_FAIL
goto DEPS_READY

:PORT_BUSY
echo   [ERROR] Port 4140 is already in use.
echo   Close the existing START-ADMIN window or run STOP-PUBLIC-ADMIN.bat,
echo   then run this file again.
echo.
pause
exit /b 1

:SERVER_FAIL
echo   [ERROR] AdminWEB did not start correctly.
goto CLEANUP_ERROR

:TUNNEL_FAIL
echo   [ERROR] Cloudflare did not return a public URL.
echo   Check runtime\cloudflared.err.log for details.
goto CLEANUP_ERROR

:CONFIG_BLOCKED
pause
exit /b 1

:NO_NODE
echo   [ERROR] Node.js is not installed.
echo.
pause
exit /b 1

:NO_CLOUDFLARED
echo   [ERROR] cloudflared is not installed and winget is unavailable.
echo.
pause
exit /b 1

:INSTALL_CLOUDFLARED_FAIL
echo   [ERROR] cloudflared installation failed.
echo.
pause
exit /b 1

:REOPEN_AFTER_INSTALL
echo.
echo   cloudflared was installed successfully.
echo   Close this window and run START-PUBLIC-ADMIN.bat again.
echo.
pause
exit /b 0

:INSTALL_DEPS_FAIL
echo   [ERROR] npm install failed.
goto CLEANUP_ERROR

:CLEANUP_ERROR
if defined CLOUDFLARED_PID taskkill /PID !CLOUDFLARED_PID! /T /F >nul 2>nul
if defined ADMIN_PID taskkill /PID !ADMIN_PID! /T /F >nul 2>nul
del /q "runtime\admin.pid" "runtime\cloudflared.pid" >nul 2>nul
pause
exit /b 1
