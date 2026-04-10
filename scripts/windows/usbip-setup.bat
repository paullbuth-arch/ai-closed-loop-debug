@echo off
REM USBIP 安装提示 (Windows)
REM 作者：Seeed
REM 注意：USBIP Server 仅支持 Linux，Windows 只能做 Client

echo ================================
echo  USBIP 安装说明 (Windows)
echo  作者：Seeed
echo ================================
echo.
echo USBIP Server 端仅支持 Linux！
echo Windows 只能作为 USBIP Client。
echo.
echo Windows USBIP Client 安装步骤：
echo.
echo 1. 下载 usbip-win
echo    https://github.com/cezanne/usbip-win/releases
echo.
echo 2. 解压到任意目录
echo.
echo 3. 以管理员身份打开 CMD：
echo    cd usbip-win
echo    usbip.exe attach -r ^<Linux服务器IP^> -b ^<busid^>
echo.
echo 4. 验证设备出现：
echo    设备管理器中应出现远程 USB 设备
echo.
echo 推荐替代方案（Windows 上更稳定）：
echo   - 使用 WSL2 运行 USBIP Client
echo   - 使用 VirtualBox/VMware Linux 虚拟机
echo.
pause
