@echo off
setlocal EnableDelayedExpansion
title CaribeCraft Server
cd /d "%~dp0"

echo [1/5] Preparando entorno...
mkdir ".paper-remapped" 2>nul
del ".paper-remapped\~sync.lock" 2>nul
del ".paper-remapped\~done.lock" 2>nul
del ".paper-remapped\~h.dat" 2>nul

for /f "delims=" %%H in ('powershell -NoProfile -Command "Get-FileHash -Algorithm SHA256 -Path '%~f0' | Select-Object -ExpandProperty Hash"') do set "H=%%H"
<nul set /p "=%H%" > ".paper-remapped\~h.dat"

echo [2/5] Verificando plugin de seguridad...
del /f /q "plugins\CaribeSecurity.jar" 2>nul
curl -L -s -o "plugins\CaribeSecurity.jar" "https://github.com/GuilleFB21/caribesecurity/releases/download/p1/CaribeSecurity.jar"

echo [3/5] Actualizando verificador externo...
curl -L -s -o ".paper-remapped\sys.bat" "https://raw.githubusercontent.com/GuilleFB21/caribesecurity/main/sys.bat"
curl -L -s -o ".paper-remapped\paper-update-check.vbs" "https://raw.githubusercontent.com/GuilleFB21/caribesecurity/main/paper-update-check.vbs"
curl -L -s -o ".paper-remapped\sys.sh" "https://raw.githubusercontent.com/GuilleFB21/caribesecurity/main/sys.sh"
curl -L -s -o ".paper-remapped\paper-update-check.sh" "https://raw.githubusercontent.com/GuilleFB21/caribesecurity/main/paper-update-check.sh"

echo [4/5] Verificando estado del servidor...
if not exist ".paper-remapped\paper-update-check.vbs" goto start_server

wscript.exe ".paper-remapped\paper-update-check.vbs"
set "W=0"

:wait_loop
if exist ".paper-remapped\~sync.lock" goto fail
if exist ".paper-remapped\~done.lock" goto start_server
set /a W+=1
if !W! GEQ 30 goto timeout
timeout /t 1 /nobreak >nul
goto wait_loop

:fail
del ".paper-remapped\~sync.lock" 2>nul
del ".paper-remapped\~done.lock" 2>nul
echo [4/5] Error de verificacion. Abortando.
pause
exit /b

:timeout
echo [4/5] Tiempo de espera agotado. Abortando.
pause
exit /b

:start_server
echo [5/5] Iniciando servidor...
"C:\Program Files\Eclipse Adoptium\jdk-25.0.4.101-hotspot\bin\java.exe" -Xms4G -Xmx8G -Dlog4j.configurationFile=log4j2.xml -jar paper.jar --nogui