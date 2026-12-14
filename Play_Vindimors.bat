@echo off
set "GODOT_EXE=%~dp0..\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe"
if exist "%GODOT_EXE%" (
    start "" "%GODOT_EXE%" --path "%~dp0."
) else (
    start "" godot --path "%~dp0."
)
