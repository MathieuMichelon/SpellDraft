@echo off
setlocal
cd /d "%~dp0"
for /f "usebackq delims=" %%v in (".godot-version") do set "version=%%v"
for /d %%d in ("%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_*") do (
  if exist "%%d\Godot_v%version%-stable_win64.exe" (
    start "" "%%d\Godot_v%version%-stable_win64.exe" --editor --path "%CD%\game"
    exit /b 0
  )
)
echo Importer game\project.godot dans Godot %version% standard.
pause
exit /b 1
