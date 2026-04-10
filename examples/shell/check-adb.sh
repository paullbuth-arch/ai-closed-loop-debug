#!/bin/bash
# ADB 连接验证脚本
# 作者：Seeed
# 用法：bash examples/shell/check-adb.sh

# 自动选择 adb 命令（WSL 优先用 Windows 端 adb.exe）
if grep -qi "microsoft" /proc/version 2>/dev/null; then
    # WSL 环境，尝试 Windows adb.exe
    ADB_PATHS=(
        "/mnt/e/software/ADB/adb.exe"
        "/mnt/d/Android/Sdk/platform-tools/adb.exe"
        "/mnt/c/Platform-tools/adb.exe"
    )
    ADB=""
    for p in "${ADB_PATHS[@]}"; do
        if [ -f "$p" ]; then
            ADB="$p"
            break
        fi
    done
    if [ -z "$ADB" ]; then
        # 回退到仓库内置
        SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
        REPO_ADB="$SCRIPT_DIR/../../tools/binaries/adb/platform-tools/adb"
        [ -f "$REPO_ADB" ] && ADB="$REPO_ADB"
    fi
else
    # 原生 Linux
    ADB="adb"
fi

if [ -z "$ADB" ]; then
    echo "[FAIL] 未找到 adb"
    echo "  运行 bash scripts/linux/wsl-adb-setup.sh 配置"
    exit 1
fi

echo "================================"
echo " ADB 连接验证"
echo " 作者：Seeed"
echo "================================"
echo ""
echo "ADB: $ADB"
$ADB version 2>/dev/null | head -1
echo ""

# 检查设备
echo "检查设备连接..."
DEVICES=$($ADB devices 2>/dev/null | grep -w "device")
if [ -n "$DEVICES" ]; then
    echo "[OK] 设备已连接"
    $ADB devices
else
    echo "[FAIL] 未检测到设备"
    echo ""
    echo "排查步骤："
    echo "  1. USB 线是否连接（确认是数据线，不是充电线）"
    echo "  2. Windows 端运行 adb devices 验证（WSL 环境）"
    echo "  3. 板子屏幕点"允许 USB 调试""
    echo "  4. 检查 USB 驱动是否安装"
    exit 1
fi

# 测试 shell
echo ""
echo "测试 shell..."
if $ADB shell echo "SHELL_OK" 2>/dev/null | grep -q "SHELL_OK"; then
    echo "[OK] shell 正常"
else
    echo "[FAIL] shell 无法执行"
    exit 1
fi

# 测试文件传输
echo ""
echo "测试文件传输..."
echo "adb_test_$$" > /tmp/adb_test_$$
if $ADB push /tmp/adb_test_$$ /tmp/adb_test_$$ 2>/dev/null && \
   $ADB shell cat /tmp/adb_test_$$ 2>/dev/null | grep -q "adb_test_$$"; then
    echo "[OK] 文件传输正常"
    $ADB shell rm /tmp/adb_test_$$ 2>/dev/null
else
    echo "[WARN] 文件传输失败（可能 /tmp 不可写）"
fi
rm -f /tmp/adb_test_$$

# 测试截屏
echo ""
echo "测试截屏..."
if $ADB shell screencap -p /tmp/adb_screen_test.png 2>/dev/null && \
   $ADB pull /tmp/adb_screen_test.png /tmp/adb_screen_test.png 2>/dev/null; then
    SIZE=$(stat -c%s /tmp/adb_screen_test.png 2>/dev/null)
    if [ -n "$SIZE" ] && [ "$SIZE" -gt 1000 ]; then
        echo "[OK] 截屏正常 (${SIZE} bytes)"
    else
        echo "[WARN] 截屏文件过小（可能截屏失败）"
    fi
    rm -f /tmp/adb_screen_test.png
    $ADB shell rm /tmp/adb_screen_test.png 2>/dev/null
else
    echo "[WARN] 截屏不支持（非 Android 设备可能不支持）"
fi

echo ""
echo "验证完成。AI Agent 可通过 ADB 闭环调试。"
