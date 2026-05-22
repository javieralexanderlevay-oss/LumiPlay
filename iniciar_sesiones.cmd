@echo off
title CineVerse - Iniciar sesion Firebase y GitHub
color 0B
echo.
echo ============================================
echo   PASO 1: Firebase (abrira el navegador)
echo ============================================
echo.
echo Inicia sesion con la cuenta de Google de LumiPlay.
echo.
pause
firebase login
if errorlevel 1 goto error

echo.
echo ============================================
echo   PASO 2: GitHub (abrira el navegador)
echo ============================================
echo.
echo Elige: GitHub.com - HTTPS - Login con navegador
echo.
pause
gh auth login
if errorlevel 1 goto error

echo.
echo ============================================
echo   LISTO - Cierra esta ventana y avisa al agente
echo ============================================
pause
exit /b 0

:error
echo.
echo Hubo un error. Vuelve a ejecutar este archivo.
pause
exit /b 1
