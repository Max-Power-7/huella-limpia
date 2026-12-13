@echo off
setlocal
chcp 65001 >nul
rem REAPER convencional en Windows. Se copian solo los dos archivos de este efecto.
set "destino=%APPDATA%\REAPER"
if not exist "%destino%\reaper.ini" (
    echo No se encontró el perfil de REAPER. Consulta la instalación manual en README.md.
    exit /b 1
)
if not exist "%destino%\Effects\JPL" mkdir "%destino%\Effects\JPL"
if not exist "%destino%\Scripts\JPL" mkdir "%destino%\Scripts\JPL"
copy /Y "%~dp0HuellaLimpia.jsfx" "%destino%\Effects\JPL\HuellaLimpia.jsfx" >nul
if errorlevel 1 exit /b 1
copy /Y "%~dp0Capturar impresion de ruido.lua" "%destino%\Scripts\JPL\Capturar impresion de ruido.lua" >nul
if errorlevel 1 exit /b 1
echo Efecto instalado en Effects\JPL. Actualiza la lista de FX de REAPER.
echo Para la captura por selección, carga el archivo de Scripts\JPL desde Acciones.
