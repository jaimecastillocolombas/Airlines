@echo off
setlocal
chcp 65001 >nul
title Cefiro Airlines - Asistente de vuelos
cd /d "%~dp0"
set "PYTHONIOENCODING=utf-8"
set "ABRIR_NAVEGADOR=1"
set "VENV=%LOCALAPPDATA%\CefiroAirlines\venv"
set "PY=%VENV%\Scripts\python.exe"

echo.
echo   CEFIRO AIRLINES
echo   La primera preparacion puede tardar unos minutos.
echo   No cierres esta ventana mientras uses la web.
echo.

rem Si la aplicacion ya esta levantada, reutilizarla en vez de lanzar otro servidor.
powershell -NoProfile -Command "try { $r=Invoke-WebRequest -UseBasicParsing -Uri 'http://127.0.0.1:8001/' -TimeoutSec 2; if ($r.StatusCode -eq 200) { exit 0 } } catch {}; exit 1" >nul 2>nul
if not errorlevel 1 (
  echo   La web ya estaba en marcha. Abriendo la portada existente...
  start "" "http://127.0.0.1:8001/"
  exit /b 0
)

if not exist "%PY%" goto crear_entorno
goto revisar_entorno

:crear_entorno
echo   Creando un entorno Python independiente en tu perfil de Windows...
if not exist "%LOCALAPPDATA%\CefiroAirlines" mkdir "%LOCALAPPDATA%\CefiroAirlines"
set "PYBASE="
where py >nul 2>nul
if not errorlevel 1 (
  py -3.12 -c "import sys" >nul 2>nul
  if not errorlevel 1 set "PYBASE=py -3.12"
  if not defined PYBASE (
    py -3 -c "import sys" >nul 2>nul
    if not errorlevel 1 set "PYBASE=py -3"
  )
)
if not defined PYBASE for /d %%D in ("%APPDATA%\uv\python\cpython-3.12-*") do if exist "%%~D\python.exe" set "PYBASE=%%~D\python.exe"
if not defined PYBASE (
  python -c "import sys; raise SystemExit(0 if sys.version_info >= (3,10) else 1)" >nul 2>nul
  if not errorlevel 1 set "PYBASE=python"
)
if not defined PYBASE goto falta_python
%PYBASE% -m venv "%VENV%"
if errorlevel 1 goto error_entorno
if not exist "%PY%" goto error_entorno

:revisar_entorno
"%PY%" -c "import sys; raise SystemExit(0 if sys.version_info >= (3,10) else 1)"
if errorlevel 1 goto python_antiguo
"%PY%" -c "import fastapi, langsmith._models, langchain, fastembed" >nul 2>nul
if errorlevel 1 goto instalar_dependencias
if not exist "%VENV%\dependencias.ok" goto instalar_dependencias
goto preparar_datos

:instalar_dependencias
echo   Instalando las dependencias del proyecto...
"%PY%" -m pip install --disable-pip-version-check --upgrade pip
if errorlevel 1 goto error_pip
"%PY%" -m pip install --disable-pip-version-check -r "%~dp0requirements.txt"
if errorlevel 1 goto error_pip
echo ok>"%VENV%\dependencias.ok"

:preparar_datos
if not exist ".env" (
  copy ".env.example" ".env" >nul
  echo   Se ha creado .env. Necesitas una clave gratuita de Groq.
  echo   Obtenla en https://console.groq.com/keys y pegala en GROQ_API_KEY= dentro del fichero.
  notepad ".env"
  echo   Guarda el fichero y vuelve a ejecutar arrancar.bat.
  pause
  exit /b 0
)
"%PY%" -c "from dotenv import dotenv_values; import sys; k=dotenv_values('.env').get('GROQ_API_KEY',''); sys.exit(0 if k.startswith('gsk_') and k != 'gsk_tu_clave' else 1)"
if errorlevel 1 (
  echo   Escribe una clave valida de Groq en GROQ_API_KEY= dentro de .env.
  start "" notepad ".env"
  pause
  exit /b 1
)
if not exist "chroma_db\chroma.sqlite3" (
  echo   Creando la base de conocimiento; la primera vez se descarga el modelo de embeddings.
  "%PY%" -m app.ingesta
  if errorlevel 1 goto error_ingesta
)

echo   Iniciando Cefiro Airlines en http://127.0.0.1:8001
echo   Para detener el servidor, cierra esta ventana.
echo.
"%PY%" server.py
if errorlevel 1 echo   El servidor se detuvo con un error. Revisa los mensajes y el README.md.
pause
exit /b 0

:falta_python
echo   No encuentro Python 3.10 o superior.
echo   Instala Python 3.12 desde https://www.python.org/downloads/windows/ y vuelve a ejecutar este archivo.
pause
exit /b 1

:error_entorno
echo   No se pudo crear el entorno Python. Comprueba que Python 3.10 o superior esta instalado.
pause
exit /b 1

:python_antiguo
echo   Se necesita Python 3.10 o superior. Instala Python 3.12 y vuelve a intentarlo.
pause
exit /b 1

:error_pip
echo   No se pudieron instalar las dependencias. Comprueba la conexion a Internet y vuelve a ejecutar arrancar.bat.
pause
exit /b 1

:error_ingesta
echo   No se pudo crear la base de conocimiento. Comprueba Internet y el espacio disponible.
pause
exit /b 1
