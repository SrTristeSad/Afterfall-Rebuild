@echo off
setlocal
cd /d "%~dp0"
echo === Afterfall: Rebuild - diagnostico ===
where git
git status --short --branch
call tools\find_godot.bat || exit /b 1
echo Godot: %GODOT_EXE%
"%GODOT_EXE%" --version
echo Android SDK: %ANDROID_HOME%
echo Java:
where java
echo Nenhum arquivo pessoal foi modificado.
