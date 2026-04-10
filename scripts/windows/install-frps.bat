@echo off
REM FRP 一键安装部署 (Windows)
REM 作者：Seeed

echo ================================
echo  FRP 一键安装部署 (Windows)
echo  作者：Seeed
echo ================================
echo.

set FRP_VER=0.67.0
set SCRIPT_DIR=%~dp0
set REPO_ROOT=%SCRIPT_DIR%..\..
set FRP_DIR=%REPO_ROOT%\tools\binaries\frp

:MENU
echo 请选择操作：
echo   1. 启动 FRP 服务端
echo   2. 启动 FRP 客户端
echo   3. 退出
echo.
set /p CHOICE=请输入 (1/2/3):

if "%CHOICE%"=="1" goto SERVER
if "%CHOICE%"=="2" goto CLIENT
if "%CHOICE%"=="3" exit /b 0
goto MENU

:SERVER
echo.
echo 启动 FRP Server...
if exist "%FRP_DIR%\frp_%FRP_VER%_windows_amd64\frps.exe" (
    "%FRP_DIR%\frp_%FRP_VER%_windows_amd64\frps.exe" -c "%REPO_ROOT%\configs\frp\frps.toml"
) else (
    echo 错误：FRP 服务端未找到
    echo 请先解压 %FRP_DIR%\frp_%FRP_VER%_windows_amd64.zip
)
pause
goto MENU

:CLIENT
echo.
echo 请先修改 configs\frp\frpc.toml 中的 serverAddr
echo.
set /p START=现在启动客户端？(y/n):
if /i "%START%"=="y" (
    if exist "%FRP_DIR%\frp_%FRP_VER%_windows_amd64\frpc.exe" (
        "%FRP_DIR%\frp_%FRP_VER%_windows_amd64\frpc.exe" -c "%REPO_ROOT%\configs\frp\frpc.toml"
    ) else (
        echo 错误：FRP 客户端未找到
        echo 请先解压 %FRP_DIR%\frp_%FRP_VER%_windows_amd64.zip
    )
)
pause
goto MENU
