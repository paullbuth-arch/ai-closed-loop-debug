@echo off
REM AI 闭环调试环境自检脚本 (Windows)
REM 作者：Seeed

echo ==============================
echo  AI 闭环调试环境自检 (Windows)
echo  作者：Seeed
echo ==============================
echo.

set PASS=0
set FAIL=0

echo --- 基础工具 ---
where ssh >nul 2>&1 && (echo   [OK] ssh 客户端 && set /a PASS+=1) || (echo   [FAIL] ssh 客户端 && set /a FAIL+=1)
where scp >nul 2>&1 && (echo   [OK] scp 文件传输 && set /a PASS+=1) || (echo   [FAIL] scp 文件传输 && set /a FAIL+=1)
where python >nul 2>&1 && (echo   [OK] Python && set /a PASS+=1) || (echo   [FAIL] Python && set /a FAIL+=1)
where wget >nul 2>&1 && (echo   [OK] wget && set /a PASS+=1) || (echo   [FAIL] wget && set /a FAIL+=1)
echo.

echo --- ADB ---
where adb >nul 2>&1 && (echo   [OK] adb 工具 && set /a PASS+=1) || (echo   [FAIL] adb 工具 && set /a FAIL+=1)
where adb >nul 2>&1 && adb devices 2>nul
echo.

echo --- 串口设备 ---
mode COM1 >nul 2>&1 && (echo   [OK] COM1 可用 && set /a PASS+=1) || (echo   [FAIL] COM1 不可用 && set /a FAIL+=1)
echo.

echo --- FRP ---
if exist "tools\binaries\frp\frp_0.67.0_windows_amd64\frps.exe" (
    echo   [OK] FRP 二进制已内置
    set /a PASS+=1
) else (
    echo   [WARN] FRP 二进制未找到
)
echo.

echo --- 网络 ---
ping -n 1 -w 2000 8.8.8.8 >nul 2>&1 && (echo   [OK] 网络连接正常 && set /a PASS+=1) || (echo   [FAIL] 网络不可达 && set /a FAIL+=1)
echo.

echo ==============================
echo  结果：%PASS% 通过，%FAIL% 未通过
echo ==============================
pause
