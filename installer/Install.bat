@echo off
rem UTGP installer launcher (Undertale v1.08 gamepad + localization mod)
cd /d "%~dp0"
if not exist "%~dp0installer.ps1" (
  echo installer.ps1 not found. Please extract the whole package first.
  pause
  exit /b 1
)
start "" powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "%~dp0installer.ps1"
