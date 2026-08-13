@echo off
REM start-dev.bat
REM Launches the backend (npm start) and the Flutter web app
REM (flutter run -d chrome --web-port 50506) in two separate windows.
REM
REM Place this file at the repo root, i.e. C:\dev\mustteach-emr-api\
REM (same level as this project's package.json and the flutter_app\ folder),
REM based on the path seen in your build log. If your layout differs,
REM just edit the two SET lines below.

setlocal

REM --- Adjust these two if your folders are named/placed differently ---
set API_DIR=%~dp0
set FLUTTER_DIR=%~dp0flutter_app

echo Starting backend (npm start) in %API_DIR%
start "MustTeach EMR - API" cmd /k "cd /d "%API_DIR%" && npm start"

echo Starting Flutter web app (Chrome, port 50506) in %FLUTTER_DIR%
start "MustTeach EMR - Flutter Web" cmd /k "cd /d "%FLUTTER_DIR%" && flutter run -d chrome --web-port 50506"

endlocal
