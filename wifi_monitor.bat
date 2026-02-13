@echo off
chcp 65001 >nul
title WiFi Auto Reconnect Monitor

echo ==================================
echo WiFi Auto Reconnect Monitor
echo ==================================
echo Target Network: HKUSTGZ
echo Check Interval: 60 seconds
echo Disconnect Threshold: 10 minutes
echo ==================================

powershell -ExecutionPolicy Bypass -File "%~dp0wifi_auto_reconnect.ps1"

pause