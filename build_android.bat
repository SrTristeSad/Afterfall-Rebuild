@echo off
setlocal
cd /d "%~dp0"
call tools\find_godot.bat || exit /b 1
if not exist build mkdir build
"%GODOT_EXE%" --headless --path "%CD%" --editor --import || exit /b 1
"%GODOT_EXE%" --headless --path "%CD%" --export-debug "Android" "build/Afterfall-Rebuild.apk"
if errorlevel 1 (
  echo Falha na exportacao. Verifique templates Android, Android SDK, Java e chave de debug no Godot.
  exit /b 1
)
echo APK de teste gerado em build\Afterfall-Rebuild.apk.
