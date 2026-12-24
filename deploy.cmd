@echo off
rem Builds the project and deploys it to GlassFish 5.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0deploy.ps1" %*
