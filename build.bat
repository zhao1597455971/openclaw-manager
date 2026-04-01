@echo off
echo ========================================
echo OpenClaw 管理器 - Windows 构建脚本
echo ========================================

set PROJECT_DIR=%~dp0
set TEMP_DIR=C:\build_temp_openclaw_manager

echo.
echo [1/4] 清理临时目录...
if exist "%TEMP_DIR%" rd /s /q "%TEMP_DIR%"

echo [2/4] 复制项目到临时目录...
robocopy "%PROJECT_DIR%" "%TEMP_DIR%" /E /R:1 /W:1 /XD build .dart_tool .idea .git >nul

echo [3/4] 构建 Flutter 应用...
cd /d "%TEMP_DIR%"
call "D:\flutter\bin\flutter.bat" build windows --release
if errorlevel 1 (
    echo.
    echo 构建失败！请确保已安装 Flutter 并配置环境变量
    pause
    exit /b 1
)

echo [4/4] 复制构建产物到项目目录...
if not exist "%PROJECT_DIR%build" mkdir "%PROJECT_DIR%build"
if not exist "%PROJECT_DIR%build\windows\x64\runner\Release" (
    mkdir "%PROJECT_DIR%build\windows\x64\runner\Release"
)
robocopy "%TEMP_DIR%\build\windows\x64\runner\Release" "%PROJECT_DIR%build\windows\x64\runner\Release" /E /R:1 /W:1 >nul

echo.
echo 清理临时目录...
rd /s /q "%TEMP_DIR%" >nul

echo.
echo ========================================
echo 构建完成！
echo 输出目录: %PROJECT_DIR%build\windows\x64\runner\Release
echo ========================================
pause