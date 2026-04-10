@echo off
REM ADB 一键安装 (Windows)
REM 作者：Seeed

echo ================================
echo  ADB 一键安装 (Windows)
echo  作者：Seeed
echo ================================
echo.

set SCRIPT_DIR=%~dp0
set REPO_ROOT=%SCRIPT_DIR%..\..
set ADB_DIR=%REPO_ROOT%\tools\binaries\adb

if exist "%ADB_DIR%\platform-tools\adb.exe" (
    echo [OK] ADB 已内置
    echo.
    echo 添加到 PATH：
    echo   set PATH=%ADB_DIR%\platform-tools;%%PATH%%
    echo.
    echo 或永久添加：
    echo   系统属性 → 高级 → 环境变量 → Path → 添加 %ADB_DIR%\platform-tools
    echo.

    set /p ADDPATH=是否自动添加到当前会话 PATH？(y/n):
    if /i "%ADDPATH%"=="y" (
        set "PATH=%ADB_DIR%\platform-tools;%PATH%"
        echo 已添加！
        adb version
    )
) else (
    echo [WARN] ADB 未内置，正在下载...
    echo.
    echo 请手动下载：
    echo   https://developer.android.com/tools/releases/platform-tools
    echo.
    echo 解压到：%ADB_DIR%
)

echo.
echo 验证设备连接：
echo   adb devices
echo.
pause
