@echo off
setlocal
cd /d "%~dp0"
title CineVerse - Deploy LumiPlay

echo.
echo ========================================
echo   CineVerse - Deploy a Firebase LumiPlay
echo ========================================
echo.

where flutter >nul 2>nul
if errorlevel 1 (
  echo [ERROR] Flutter no esta en el PATH.
  pause
  exit /b 1
)

where firebase >nul 2>nul
if errorlevel 1 (
  echo [ERROR] Firebase CLI no instalado.
  echo Ejecuta: npm install -g firebase-tools
  echo Luego: firebase login
  pause
  exit /b 1
)

echo [1/3] Dependencias...
call flutter pub get
if errorlevel 1 goto fail

echo.
echo [2/3] Build web release...
call flutter build web --release
if errorlevel 1 goto fail

echo.
echo [3/3] Deploy hosting + reglas Firestore...
call firebase deploy --only hosting,firestore:rules
if errorlevel 1 goto fail

echo.
echo ========================================
echo   LISTO: https://lumi-play.web.app
echo ========================================
echo.
pause
exit /b 0

:fail
echo.
echo [ERROR] Deploy fallo. Revisa los mensajes arriba.
pause
exit /b 1
