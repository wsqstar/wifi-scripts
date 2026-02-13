@echo off
title Simple WiFi Monitor

echo ==================================
echo Simple WiFi Auto Reconnect Monitor
echo ==================================
echo Network: HKUSTGZ
echo Ping Test: baidu.com
echo Check Interval: 60 seconds
echo Disconnect Threshold: 10 minutes
echo ==================================

powershell -ExecutionPolicy Bypass -File "%~dp0wifi_simple_monitor.ps1"

pause