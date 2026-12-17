@echo off
setlocal
chcp 65001 >nul
title Creando TGXDown.exe
cd /d "%~dp0"
echo Creando TGXDown.exe, espera unos minutos...
echo.
echo [1/3] Revisando Python...
python -c "import sys; raise SystemExit(0 if sys.version_info >= (3,10) else 1)" >nul 2>&1 || goto fail
echo [2/3] Instalando dependencias...
python -m pip install -q --upgrade pip >nul 2>&1
python -m pip install -q -r requirements.txt pyinstaller >nul 2>&1 || goto fail
echo [3/3] Creando el EXE...
python -m PyInstaller --noconfirm --clean --log-level ERROR --distpath "TGXDown exe" --workpath "%TEMP%\tgxdown_build" TGXDown.spec >nul 2>&1 || goto fail
if not exist "TGXDown exe\TGXDown.exe" goto fail
rmdir /s /q "%TEMP%\tgxdown_build" >nul 2>&1
copy /y "LEER.txt" "TGXDown exe\LEER.txt" >nul
echo Listo: TGXDown exe\TGXDown.exe
timeout /t 3 >nul
exit /b 0

:fail
echo.
echo No se pudo crear el EXE. Revisa Python y la conexion a Internet.
pause
exit /b 1
