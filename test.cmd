@echo off
rem Run this in a second terminal while the server is running.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0test.ps1"
pause
