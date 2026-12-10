@echo off
setlocal
title Armour Factory

set "NODE_EXE=%~dp0..\tools-node\node-v22.14.0-win-x64\node.exe"

if not exist "%NODE_EXE%" (
  where node >nul 2>nul
  if errorlevel 1 (
    echo.
    echo ERROR: No se ha encontrado Node.js.
    echo Instala Node.js desde https://nodejs.org o restaura la carpeta tools-node.
    echo.
    pause
    exit /b 1
  )
  set "NODE_EXE=node"
)

if not defined ADMIN_PASSWORD (
  set /p "ADMIN_PASSWORD=Escribe la clave para el panel administrador: "
)

if not defined ADMIN_PASSWORD (
  echo ERROR: La clave no puede estar vacia.
  pause
  exit /b 1
)

echo.
echo Armour Factory se esta iniciando...
echo Tienda: http://localhost:3000
echo Panel:  http://localhost:3000/admin.html
echo Usuario del panel: admin
echo.
echo Mantener esta ventana abierta. Pulsa Ctrl+C para detener la web.
echo.
"%NODE_EXE%" "%~dp0server.js"

if errorlevel 1 (
  echo.
  echo El servidor se ha detenido debido a un error.
  pause
)
