@echo off
chcp 65001 >nul 2>&1
REM AI 闭环调试工具箱 - 一键启动入口 (Windows)
REM 作者：Seeed

echo.
echo ╔══════════════════════════════════════╗
echo ║   AI 闭环调试工具箱 - Quick Start   ║
echo ║   作者：Seeed                        ║
echo ╚══════════════════════════════════════╝
echo.
echo 请选择调试方案：
echo.
echo   1) FRP + 串口  远程闭环调试
echo   2) USBIP + GDB 远程硬件调试
echo   3) ESP32       串口透传闭环
echo   4) ADB         闭环调试
echo   5) SSH         远程终端闭环
echo.
echo   0) 环境自检
echo   h) 查看帮助文档
echo   q) 退出
echo.
set /p CHOICE=请输入选项 [1-5/0/h/q]:

if "%CHOICE%"=="1" goto FRP
if "%CHOICE%"=="2" goto USBIP
if "%CHOICE%"=="3" goto ESP32
if "%CHOICE%"=="4" goto ADB
if "%CHOICE%"=="5" goto SSH
if "%CHOICE%"=="0" goto CHECK
if /i "%CHOICE%"=="h" goto HELP
if /i "%CHOICE%"=="q" exit /b 0
echo 无效选项
pause
exit /b 1

:FRP
call scripts\windows\install-frps.bat
goto END

:USBIP
call scripts\windows\usbip-setup.bat
goto END

:ESP32
call scripts\windows\esp32-burn.bat
goto END

:ADB
call scripts\windows\adb-install.bat
goto END

:SSH
call scripts\windows\ssh-setup.bat
goto END

:CHECK
call docs\common\env-check.bat
goto END

:HELP
echo.
echo 文档目录：
echo   docs\index.md                     # 文档导航
echo   docs\remote-serial\                # FRP+串口方案
echo   docs\remote-debugger\              # USBIP+GDB方案
echo   docs\embedded-devices\             # ESP32+ADB方案
echo   docs\remote-ssh\                   # SSH方案
echo   docs\common\drivers.md             # 驱动安装
echo   docs\common\troubleshooting.md     # 故障排查
echo.
pause
goto END

:END
