@echo off
echo Testing WiFi Monitor Script
echo =============================
echo This should work without encoding issues
powershell -ExecutionPolicy Bypass -File "%~dp0wifi_auto_reconnect.ps1" -CheckInterval 10 -DisconnectThreshold 30
pause