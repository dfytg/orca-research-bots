@echo off
chcp 65001 >nul
title Orca 科研多智能体一键安装器 (v3)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1"
echo.
pause
