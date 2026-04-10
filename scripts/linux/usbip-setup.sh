#!/bin/bash
# USBIP 一键安装部署脚本 (Linux)
# 作者：Seeed
# 用法：bash scripts/linux/usbip-setup.sh [server|client <远程IP> <busid>]

set -e

echo "================================"
echo " USBIP 一键部署"
echo " 作者：Seeed"
echo "================================"

# 安装 usbip
echo "[1/3] 安装 USBIP..."
if ! command -v usbip &>/dev/null; then
    sudo apt install -y linux-tools-generic linux-tools-$(uname -r) 2>/dev/null || \
    sudo apt install -y usbip
fi

# 加载内核模块
echo "[2/3] 加载内核模块..."
sudo modprobe usbip-core 2>/dev/null || true
sudo modprobe usbip-host 2>/dev/null || true
sudo modprobe vhci-hcd  2>/dev/null || true

# 开机自动加载
echo -e "usbip-core\nusbip-host\nvhci-hcd" | sudo tee /etc/modules-load.d/usbip.conf 2>/dev/null || true

MODE="${1:-ask}"

if [ "$MODE" = "server" ]; then
    echo "[3/3] 启动 USBIP Server..."
    sudo usbipd -D
    echo ""
    echo "可共享的 USB 设备："
    usbip list -l
    echo ""
    echo "使用以下命令共享调试器："
    echo "  sudo usbip bind -b <busid>"
elif [ "$MODE" = "client" ]; then
    REMOTE_IP="${2:?用法: usbip-setup.sh client <远程IP> <busid>}"
    BUSID="${3:?用法: usbip-setup.sh client <远程IP> <busid>}"

    echo "[3/3] 连接远程 USB 设备..."
    echo "远程设备列表："
    usbip list -r "$REMOTE_IP"
    echo ""
    sudo usbip attach -r "$REMOTE_IP" -b "$BUSID"
    echo ""
    echo "已挂载的远程设备："
    lsusb
else
    echo "[3/3] 完成"
    echo ""
    echo "用法："
    echo "  bash $0 server                        # 启动服务端（共享 USB 设备）"
    echo "  bash $0 client <远程IP> <busid>        # 连接远程设备"
    echo ""
    echo "服务端操作流程："
    echo "  1. bash $0 server"
    echo "  2. usbip list -l           # 找到调试器 busid"
    echo "  3. sudo usbip bind -b <busid>"
    echo ""
    echo "客户端操作流程："
    echo "  1. bash $0 client <IP> <busid>"
    echo "  2. lsusb                   # 验证设备出现"
fi
