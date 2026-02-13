@echo off
chcp 65001 >nul
title WiFi 自动重连监控程序

echo ==================================
echo WiFi 自动重连监控程序
echo ==================================
echo 目标网络: HKUSTGZ
echo 检测间隔: 60秒
echo 断开阈值: 10分钟
echo ==================================

powershell -ExecutionPolicy Bypass -File "%~dp0wifi_auto_reconnect.ps1"

pause