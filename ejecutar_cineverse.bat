@echo off
setlocal enabledelayedexpansion
title CineVerse - Runner Portal
color 0C

:: ============================================================
:: IMPORTANTE: Cambiar al directorio donde esta este .bat
:: Esto garantiza que funcione al hacer doble clic desde cualquier lugar
:: ============================================================
cd /d "%~dp0"

:: Cinematic ASCII logo
echo.
echo  ________  ___  ________   _______  ___      ___  _______   ________  ________  _______      
echo ^|\\   ____\\^|\\  \\^|\\   ___  \\^|\\  ___ \\^|\\  \\    /  /^|\\  ___ \\^|\\   __  \\^|\\   ____\\^|\\  ___ \\     
echo \ \\  \\___^|\ \\  \\ \\  \\\\  \\  \\ \\   __/^|\\ \\  \\  /  / \\ \\   __/\\ \\  \\\\  \\  \\ \\  \\___^|\\ \\   __/^|    
echo  \\ \\  \\    \\ \\  \\ \\  \\\\  \\  \\ \\  \\_^|/_\\ \\  \\/  /   \\ \\  \\_^|/_\\ \\   _  _\\ \\_____  \\ \\  \\_^|/__  
echo   \\ \\  \\____\\ \\  \\ \\  \\\\  \\  \\ \\  \\_^|\\ \\ \\    /     \\ \\  \\_^|\\ \\ \\  \\\\  \\\\^|____^|\\  \\ \\  \\_^|\\ \\ 
echo    \\ \\_______\\ \\__\\ \\__\\\\  \\__\\ \\_______\\ \\__/       \\ \\_______\\ \\__\\\\ _\\  ____\\_\\  \\ \\_______\\
echo     \\^|_______^|\\^|__^|\\^|__^| \\^|__^|\\^|_______^|\\^|__^|        \\^|_______^|\\^|__^|\\^|__^|\\_________^|\\^|_______^|
echo                                                                           \\^|_________^|         
echo =========================================================================================
echo                  PORTAL DE EJECUCION MULTIPLATAFORMA PREMIUM
echo =========================================================================================
echo.

:: ============================================================
:: PASO 1: Detectar Flutter
:: ============================================================
if not "%~1"=="" (
    set "USER_FLUTTER_PATH=%~1"
    goto flutter_arg_provided
)

where flutter >nul 2>nul
if not errorlevel 1 goto flutter_found

color 0E
echo [!] ADVERTENCIA: Flutter no esta configurado en las variables de entorno (PATH).
echo.
echo 1. Si ya tienes instalado Flutter, por favor introduce la ruta de la carpeta "bin".
echo    (Ejemplo: C:\src\flutter\bin)
echo 2. Si no lo tienes, presiona Enter para salir y descargalo de:
echo    https://docs.flutter.dev/get-started/install/windows
echo.
set /p USER_FLUTTER_PATH="Introduce la ruta de 'flutter\bin' (o Enter para salir): "
if "!USER_FLUTTER_PATH!"=="" (
    echo.
    echo No se proporciono una ruta. Saliendo...
    echo.
    pause
    exit /b 1
)

:flutter_arg_provided
:: Limpiar comillas si el usuario las incluyo al copiar/pegar
set "USER_FLUTTER_PATH=!USER_FLUTTER_PATH:"=!"

:: Si el usuario ingreso la carpeta raiz en lugar de bin, corregir automaticamente
if exist "!USER_FLUTTER_PATH!\bin\flutter.bat" (
    set "USER_FLUTTER_PATH=!USER_FLUTTER_PATH!\bin"
)

set "PATH=!PATH!;!USER_FLUTTER_PATH!"

:flutter_found

:: ============================================================
:: PASO 2: Validar que Flutter funcione
:: ============================================================
echo [INFO] Verificando instalacion de Flutter...
call flutter --version >nul 2>nul
if errorlevel 1 (
    color 0D
    echo.
    echo [ERROR] No se pudo ejecutar Flutter. 
    echo         Asegurate de que Flutter esta instalado y en el PATH.
    echo.
    echo Ejecuta este comando manualmente para ver el error:
    echo   flutter --version
    echo.
    pause
    exit /b 1
)

color 0A
echo [OK] Flutter detectado correctamente.
echo.

:: ============================================================
:: PASO 3: Verificar carpeta web
:: ============================================================
if not exist "web" (
    echo [INFO] Carpeta 'web' no detectada. Generando plataforma web...
    call flutter create . --platforms=web
    echo.
)

:: ============================================================
:: PASO 4: Dependencias (solo si es necesario)
:: ============================================================
if not exist ".dart_tool" (
    echo [INFO] Obteniendo dependencias del proyecto...
    call flutter pub get
    if errorlevel 1 (
        color 0C
        echo.
        echo [ERROR] Error al descargar dependencias.
        echo.
        pause
        exit /b 1
    )
    echo.
) else (
    echo [INFO] Dependencias ya descargadas. Arranque rapido activado.
    echo       ^(Usa la opcion 6 del menu para forzar la descarga^)
    echo.
)

:: ============================================================
:: MENU PRINCIPAL
:: ============================================================
:menu
echo.
echo =========================================================================================
echo                  CineVerse - Portal de Ejecucion
echo =========================================================================================
echo.
echo  Seleccione el modo de ejecucion:
echo.
echo   [1] Ejecutar en Google Chrome        (RECOMENDADO)
echo   [2] Ejecutar en Microsoft Edge
echo   [3] Ejecutar en Windows Desktop      (Requiere Visual Studio C++)
echo   [4] Ejecutar en Android              (Requiere Android SDK)
echo   [5] Listar dispositivos conectados
echo   [6] Descargar/Actualizar dependencias (flutter pub get)
echo   [7] Limpiar cache del proyecto        (flutter clean)
echo   [8] Ejecutar pruebas automaticas      (flutter test)
echo   [9] Salir
echo.
set "OPTION="
set /p OPTION="Elija una opcion (1-9): "

if "!OPTION!"=="1" goto opt_chrome
if "!OPTION!"=="2" goto opt_edge
if "!OPTION!"=="3" goto opt_windows
if "!OPTION!"=="4" goto opt_android
if "!OPTION!"=="5" goto opt_devices
if "!OPTION!"=="6" goto opt_pubget
if "!OPTION!"=="7" goto opt_clean
if "!OPTION!"=="8" goto opt_test
if "!OPTION!"=="9" goto opt_exit

echo.
echo [!] Opcion no valida. Intente de nuevo.
pause
goto menu

:: ============================================================
:: OPCIONES DE EJECUCION
:: ============================================================

:opt_chrome
echo.
echo =========================================================
echo  Iniciando CineVerse en Google Chrome...
echo  (Esto puede tardar 30-60 segundos la primera vez)
echo =========================================================
echo.
call flutter run -d chrome
echo.
echo =========================================================
echo  CineVerse se ha detenido.
echo =========================================================
echo.
pause
goto menu

:opt_edge
echo.
echo =========================================================
echo  Iniciando CineVerse en Microsoft Edge...
echo  (Esto puede tardar 30-60 segundos la primera vez)
echo =========================================================
echo.
call flutter run -d edge
echo.
echo =========================================================
echo  CineVerse se ha detenido.
echo =========================================================
echo.
pause
goto menu

:opt_windows
echo.
echo [!] NOTA: Esta opcion requiere Visual Studio con C++ Build Tools instalado.
echo.
call flutter run -d windows
echo.
pause
goto menu

:opt_android
echo.
echo [!] NOTA: Esta opcion requiere Android SDK y un dispositivo/emulador conectado.
echo.
call flutter run -d android
echo.
pause
goto menu

:opt_devices
echo.
echo =================== DISPOSITIVOS CONECTADOS ====================
call flutter devices
echo =================================================================
echo.
pause
goto menu

:opt_pubget
echo.
echo =============== DESCARGANDO DEPENDENCIAS ===============
call flutter pub get
echo =========================================================
echo.
pause
goto menu

:opt_clean
echo.
echo =============== LIMPIANDO CACHE ===============
call flutter clean
echo ================================================
echo.
echo [INFO] Cache limpiado. Ejecuta la opcion 6 para volver a descargar dependencias.
echo.
pause
goto menu

:opt_test
echo.
echo =============== EJECUTANDO PRUEBAS ===============
call flutter test
echo =================================================
echo.
pause
goto menu

:opt_exit
echo.
echo Gracias por usar CineVerse. Hasta pronto!
echo.
pause
exit /b 0
