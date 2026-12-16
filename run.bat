@echo off
setlocal
cd /d "%~dp0"
call tools\find_godot.bat || exit /b 1
"%GODOT_EXE%" --headless --path "%CD%" --editor --import || exit /b 1
"%GODOT_EXE%" --path "%CD%"
exit /b %errorlevel%
