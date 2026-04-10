#!/bin/bash
# ADB udev 规则一键配置 (Linux)
# 作者：Seeed

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
RULES_SRC="$SCRIPT_DIR/../../configs/udev/51-android.rules"
RULES_DST="/etc/udev/rules.d/51-android.rules"

echo "================================"
echo " ADB udev 规则配置"
echo " 作者：Seeed"
echo "================================"

if [ ! -f "$RULES_SRC" ]; then
    echo "错误：找不到 $RULES_SRC"
    exit 1
fi

echo "[1/3] 复制 udev 规则..."
sudo cp "$RULES_SRC" "$RULES_DST"

echo "[2/3] 重新加载 udev 规则..."
sudo udevadm control --reload-rules
sudo udevadm trigger

echo "[3/3] 添加当前用户到 plugdev 组..."
sudo usermod -aG plugdev "$USER" 2>/dev/null || true

echo ""
echo "完成！请重新插拔 USB 设备。"
echo "如果仍需 sudo，注销并重新登录使组权限生效。"
echo ""
echo "验证："
echo "  adb devices"
