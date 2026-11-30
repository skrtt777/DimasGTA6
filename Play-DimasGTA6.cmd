@echo off
setlocal EnableExtensions DisableDelayedExpansion
if not "%~1"=="" if /i not "%~1"=="pareto-residency" (
  echo Usage: Play-DimasGTA6.cmd pareto-residency 1>&2
  exit /b 2
)
if not defined DIMASGTA6_GAME_DIR set "DIMASGTA6_GAME_DIR=%~dp0..\GTA6.Xbox.v1.0.2.1"
if not exist "%DIMASGTA6_GAME_DIR%\game_scarlett_master.exe" (
  echo Set DIMASGTA6_GAME_DIR to your own dump folder containing game_scarlett_master.exe. 1>&2
  exit /b 2
)
set "runner=%~dp0dimasgta6-3d-rtx-pareto-residency.exe"
if not exist "%runner%" set "runner=%~dp0target\release\dimasgta6.exe"
if not exist "%runner%" (
  echo Extract the Windows release or run cargo build --release --locked -p dimasgta6. 1>&2
  exit /b 2
)
if not defined DIMASGTA6_AMBIENT_AIR set "DIMASGTA6_AMBIENT_AIR=1.5"
if not defined DIMASGTA6_CACHE_DIR if defined DIMASGTA6_HOME set "DIMASGTA6_CACHE_DIR=%DIMASGTA6_HOME%\cache-pareto"
if not defined DIMASGTA6_CACHE_DIR set "DIMASGTA6_CACHE_DIR=%LOCALAPPDATA%\DimasGTA6\cache-pareto"
if not defined DIMASGTA6_TEXTURE_NO_WAIT set "DIMASGTA6_TEXTURE_NO_WAIT=1"
if not defined DIMASGTA6_RELAY set "DIMASGTA6_RELAY=2"
if not defined DIMASGTA6_WIDE_BACK set "DIMASGTA6_WIDE_BACK=1"
if not defined DIMASGTA6_CARD_REHASH_RUNS set "DIMASGTA6_CARD_REHASH_RUNS=1"
if not defined DIMASGTA6_JOIN_COPIES set "DIMASGTA6_JOIN_COPIES=1"
if not defined DIMASGTA6_INDIRECT_WINDOW set "DIMASGTA6_INDIRECT_WINDOW=1"
if not defined DIMASGTA6_RELAY_COPY set "DIMASGTA6_RELAY_COPY=1"
if not defined DIMASGTA6_CARD_STEPS set "DIMASGTA6_CARD_STEPS=2"
if not defined DIMASGTA6_INDIRECT_BATCH set "DIMASGTA6_INDIRECT_BATCH=2"
if not defined DIMASGTA6_MAP_THREADS set "DIMASGTA6_MAP_THREADS=1"
if not defined DIMASGTA6_CARD_AWAKE set "DIMASGTA6_CARD_AWAKE=0"
if not defined DIMASGTA6_SHOW_AFTER set "DIMASGTA6_SHOW_AFTER=1"
if not defined DIMASGTA6_AMBIENT set "DIMASGTA6_AMBIENT=0.8"
if not defined DIMASGTA6_THIN set "DIMASGTA6_THIN=1"
if not defined DIMASGTA6_JOIN_PARTS set "DIMASGTA6_JOIN_PARTS=8"
if not defined DIMASGTA6_UPLOAD_AHEAD set "DIMASGTA6_UPLOAD_AHEAD=1"
if not defined DIMASGTA6_LEVELS_ON_DEMAND set "DIMASGTA6_LEVELS_ON_DEMAND=1"
if not defined DIMASGTA6_CARD_BUFFERS_MIN_KB set "DIMASGTA6_CARD_BUFFERS_MIN_KB=64"
if not defined DIMASGTA6_LOG if not defined RUST_LOG set "DIMASGTA6_LOG=warn"
"%runner%" run "%DIMASGTA6_GAME_DIR%\game_scarlett_master.exe" --console series-s --execute
exit /b %errorlevel%
