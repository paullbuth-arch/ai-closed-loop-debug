#!/bin/bash
# AI 闭环调试环境自检脚本
# 作者：Seeed
# 用法：bash docs/common/env-check.sh

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

pass=0
fail=0

check() {
    local desc="$1"
    local cmd="$2"
    if eval "$cmd" &>/dev/null; then
        echo -e "  [${GREEN}OK${NC}] $desc"
        ((pass++))
    else
        echo -e "  [${RED}FAIL${NC}] $desc"
        ((fail++))
    fi
}

echo "=============================="
echo " AI 闭环调试环境自检"
echo " 作者：Seeed"
echo "=============================="
echo ""

echo "--- 基础工具 ---"
check "ssh 客户端"   "which ssh"
check "scp 文件传输"  "which scp"
check "socat 工具"    "which socat"
check "Python3"      "which python3"
check "wget 下载工具" "which wget"
echo ""

echo "--- 串口相关 ---"
check "USB 串口设备" "ls /dev/ttyUSB* 2>/dev/null || ls /dev/ttyACM* 2>/dev/null"
check "ser2net 服务" "which ser2net"
check "dialout 组权限" "groups | grep dialout"
echo ""

echo "--- ADB 相关 ---"
check "adb 工具" "which adb"
if command -v adb &>/dev/null; then
    adb devices 2>/dev/null | grep -v "List\|^$" | while read line; do
        echo -e "  [${GREEN}DEVICE${NC}] $line"
    done
fi
echo ""

echo "--- USBIP 相关 ---"
check "usbip 工具"       "which usbip"
check "vhci-hcd 内核模块" "lsmod | grep vhci_hcd"
check "usbip-host 内核模块" "lsmod | grep usbip_host"
echo ""

echo "--- GDB / OpenOCD ---"
check "arm-none-eabi-gdb" "which arm-none-eabi-gdb"
check "gdb-multiarch"     "which gdb-multiarch"
check "openocd"           "which openocd"
echo ""

echo "--- FRP ---"
if find "$REPO_ROOT/tools/binaries/frp/" -name "frps" -type f 2>/dev/null | grep -q .; then
    echo -e "  [${GREEN}OK${NC}] FRP 二进制已内置"
    ((pass++))
else
    echo -e "  [${YELLOW}WARN${NC}] FRP 二进制未找到（运行 scripts/linux/install-frps.sh 安装）"
fi
echo ""

echo "--- 网络 ---"
check "网络连接" "ping -c1 -W2 8.8.8.8"
echo ""

echo "=============================="
echo -e " 结果：${GREEN}${pass} 通过${NC}，${RED}${fail} 未通过${NC}"
echo "=============================="
