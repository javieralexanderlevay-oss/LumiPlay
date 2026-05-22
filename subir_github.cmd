@echo off
setlocal
cd /d "%~dp0"
title Subir CineVerse a GitHub - LumiPlay

echo.
echo Repositorio: https://github.com/javieralexanderlevay-oss/LumiPlay
echo Cuenta: javieralexanderlevay@gmail.com
echo.

set "PATH=%PATH%;%ProgramFiles%\nodejs;%APPDATA%\npm;%ProgramFiles%\GitHub CLI"

where gh >nul 2>nul
if errorlevel 1 (
  echo [ERROR] GitHub CLI no encontrado.
  pause
  exit /b 1
)

gh auth status >nul 2>&1
if errorlevel 1 (
  echo [!] Iniciando sesion GitHub...
  echo     Elige: GitHub.com - HTTPS - Login con navegador
  echo     Email: javieralexanderlevay@gmail.com
  echo.
  gh auth login -h github.com -p https -w
  if errorlevel 1 goto fail
)

git add -A
git status
echo.
set /p CONFIRM=¿Hacer commit de cambios pendientes? (S/N): 
if /i "%CONFIRM%"=="S" (
  git commit -m "CineVerse 2.0 - LumiPlay streaming platform" 2>nul
)

echo.
echo Subiendo a GitHub...
git push -u origin main
if errorlevel 1 (
  echo.
  echo Si falla por autenticacion, usa Personal Access Token:
  echo https://github.com/settings/tokens
  echo Usuario: javieralexanderlevay-oss
  echo.
  git push -u origin main
)

if errorlevel 1 goto fail

echo.
echo ========================================
echo   OK: https://github.com/javieralexanderlevay-oss/LumiPlay
echo ========================================
pause
exit /b 0

:fail
echo [ERROR] No se pudo subir. Ejecuta: gh auth login
pause
exit /b 1
