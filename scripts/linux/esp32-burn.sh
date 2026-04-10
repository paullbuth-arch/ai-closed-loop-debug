#!/bin/bash
# ESP32 串口透传固件一键烧录 (Linux)
# 作者：Seeed
# 用法：bash scripts/linux/esp32-burn.sh [串口设备] [WiFi名] [WiFi密码]

set -e

PORT="${1:-/dev/ttyUSB0}"
WIFI_SSID="${2:-YourWiFi}"
WIFI_PASS="${3:-YourPassword}"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
FIRMWARE="$REPO_ROOT/tools/binaries/esp32-serial-bridge.bin"

echo "================================"
echo " ESP32 串口透传固件烧录"
echo " 作者：Seeed"
echo "================================"
echo ""
echo "串口设备：$PORT"
echo "WiFi：$WIFI_SSID"
echo ""

# 检查 esptool
if ! command -v esptool.py &>/dev/null; then
    echo "安装 esptool..."
    pip3 install esptool
fi

# 检查端口
if [ ! -e "$PORT" ]; then
    echo "错误：$PORT 不存在"
    echo "可用的串口设备："
    ls /dev/ttyUSB* /dev/ttyACM* 2>/dev/null || echo "  (无)"
    echo ""
    echo "用法：bash $0 <串口设备> [WiFi名] [WiFi密码]"
    exit 1
fi

# 检查固件
if [ ! -f "$FIRMWARE" ]; then
    echo "错误：透传固件未找到"
    echo "请将编译好的固件放到：$FIRMWARE"
    echo ""
    echo "或使用 Arduino IDE 烧录以下代码："
    echo "  见 docs/embedded-devices/esp32-burn-debug.md 中的透传固件源码"
    exit 1
fi

echo "开始烧录..."
esptool.py --chip esp32 -p "$PORT" -b 460800 \
    --before default_reset --after hard_reset \
    write_flash -z 0x1000 "$FIRMWARE"

echo ""
echo "烧录完成！"
echo "打开串口监视器查看 ESP32 IP："
echo "  minicom -D $PORT -b 115200"
echo "  或 screen $PORT 115200"
echo ""
echo "ESP32 会打印：ESP32 Bridge Ready: 192.168.x.x"
echo "然后用 socat 连接："
echo "  socat - TCP:<ESP32的IP>:6000"
