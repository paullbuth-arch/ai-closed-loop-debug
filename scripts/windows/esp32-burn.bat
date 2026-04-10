@echo off
REM ESP32 串口透传固件烧录 (Windows)
REM 作者：Seeed

echo ================================
echo  ESP32 透传固件烧录 (Windows)
echo  作者：Seeed
echo ================================
echo.

set PORT=COM3
set /p PORT=请输入 ESP32 串口号 (默认 COM3):

echo.
echo 使用串口：%PORT%
echo.

REM 检查 esptool
where esptool.py >nul 2>&1 || (
    where python >nul 2>&1 || (
        echo 错误：未找到 Python
        echo 请先安装 Python 3：https://www.python.org/downloads/
        pause
        exit /b 1
    )
    echo 安装 esptool...
    pip install esptool
)

set SCRIPT_DIR=%~dp0
set REPO_ROOT=%SCRIPT_DIR%..\..
set FIRMWARE=%REPO_ROOT%\tools\binaries\esp32-serial-bridge.bin

if not exist "%FIRMWARE%" (
    echo 错误：透传固件未找到
    echo 请将固件放到：%FIRMWARE%
    echo.
    echo 或使用 Arduino IDE 烧录（见文档中的源码）
    pause
    exit /b 1
)

echo 开始烧录...
esptool.py --chip esp32 -p %PORT% -b 460800 --before default_reset --after hard_reset write_flash -z 0x1000 "%FIRMWARE%"

echo.
echo 烧录完成！
echo 打开串口监视器查看 ESP32 IP（波特率 115200）
echo.
pause
