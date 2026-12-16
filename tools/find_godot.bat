@echo off
rem Called by the root scripts. Preserve the caller's environment.
if defined GODOT_EXE if exist "%GODOT_EXE%" exit /b 0
set "GODOT_EXE="
for /f "delims=" %%G in ('where godot.exe 2^>nul') do if not defined GODOT_EXE set "GODOT_EXE=%%G"
for /f "delims=" %%G in ('where godot4.exe 2^>nul') do if not defined GODOT_EXE set "GODOT_EXE=%%G"
if not defined GODOT_EXE for %%G in ("%~dp0Godot_v*.exe") do if exist "%%~fG" set "GODOT_EXE=%%~fG"
if not defined GODOT_EXE for %%G in ("%~dp0..\Godot_v*.exe") do if exist "%%~fG" set "GODOT_EXE=%%~fG"
if defined GODOT_EXE exit /b 0
echo Godot nao encontrado. Instale Godot 4.8 ou defina GODOT_EXE com o caminho completo.
exit /b 1
