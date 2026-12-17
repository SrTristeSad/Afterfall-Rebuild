@echo off
setlocal
cd /d "%~dp0"
call tools\find_godot.bat || exit /b 1
"%GODOT_EXE%" --headless --path "%CD%" --editor --import || exit /b 1
"%GODOT_EXE%" --headless --path "%CD%" -s tests/run_tests.gd || exit /b 1
"%GODOT_EXE%" --headless --path "%CD%" -s tests/legacy_reintegration.gd || exit /b 1
"%GODOT_EXE%" --headless --path "%CD%" -s tests/physical_hands.gd || exit /b 1
"%GODOT_EXE%" --headless --path "%CD%" -s tests/vehicle_interface.gd || exit /b 1
"%GODOT_EXE%" --headless --path "%CD%" -s tests/modular_vehicles.gd || exit /b 1
"%GODOT_EXE%" --headless --path "%CD%" --fixed-fps 60 -s tests/playthrough.gd
exit /b %errorlevel%
