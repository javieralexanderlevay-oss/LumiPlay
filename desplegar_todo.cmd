@echo off
setlocal
cd /d "%~dp0"
title CineVerse - Deploy completo LumiPlay + GitHub

echo.
echo ==========================================
echo   CineVerse - Deploy completo
echo ==========================================
echo.

set "PATH=%PATH%;%ProgramFiles%\nodejs;%APPDATA%\npm"

where firebase >nul 2>nul
if errorlevel 1 (
  echo [ERROR] Firebase CLI no encontrado. Ejecuta: npm install -g firebase-tools
  pause
  exit /b 1
)

firebase projects:list >nul 2>&1
if errorlevel 1 (
  echo [!] No hay sesion Firebase. Ejecuta primero: iniciar_sesiones.cmd
  echo     o en esta ventana: firebase login
  pause
  firebase login
)

echo.
echo [1/4] Build web...
call flutter pub get
call flutter build web --release
if errorlevel 1 goto fail

echo.
echo [2/4] Deploy Firebase Hosting + Firestore rules...
call firebase deploy --only hosting,firestore:rules --project lumi-play
if errorlevel 1 goto fail

echo.
echo [3/4] Git (si hay repo remoto)...
if exist .git (
  git add -A
  git status
  echo Si tienes remote configurado: git push origin main
) else (
  echo Repo git no inicializado. Ver PASO_GITHUB.txt
)

echo.
echo ==========================================
echo   APP EN LINEA:
echo   https://lumi-play.web.app
echo   https://lumi-play.firebaseapp.com
echo ==========================================
echo.
pause
exit /b 0

:fail
echo [ERROR] Revisa los mensajes arriba.
pause
exit /b 1
