@echo off
setlocal
cd /d "%~dp0"
call tools\find_godot.bat || exit /b 1
if not exist build mkdir build
"%GODOT_EXE%" --headless --path "%CD%" --editor --import || exit /b 1
"%GODOT_EXE%" --headless --path "%CD%" --export-debug "Windows Desktop" "build/Afterfall-Rebuild.exe"
if errorlevel 1 (
  echo Falha na exportacao. Verifique os templates de exportacao da mesma versao do Godot.
  exit /b 1
)
echo Build gerada em build\Afterfall-Rebuild.exe.
