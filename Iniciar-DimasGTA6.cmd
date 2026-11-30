@echo off
setlocal
title DimasGTA6 - Experimental
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\start-dimasgta6.ps1" %*
if errorlevel 1 pause
