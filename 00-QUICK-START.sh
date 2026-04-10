#!/bin/bash
# AI 闭环调试工具箱 - 一键启动入口
# 作者：Seeed
# 用法：bash 00-QUICK-START.sh 或双击运行

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

echo ""
echo "╔══════════════════════════════════════╗"
echo "║   AI 闭环调试工具箱 - Quick Start   ║"
echo "║   作者：Seeed                        ║"
echo "╚══════════════════════════════════════╝"
echo ""
echo "请选择调试方案："
echo ""
echo "  1) FRP + 串口  远程闭环调试"
echo "  2) USBIP + GDB 远程硬件调试"
echo "  3) ESP32       串口透传闭环"
echo "  4) ADB         闭环调试"
echo "  5) SSH         远程终端闭环"
echo ""
echo "  0) 环境自检"
echo "  h) 查看帮助文档"
echo "  q) 退出"
echo ""
read -p "请输入选项 [1-5/0/h/q]: " choice

case "$choice" in
    1)
        echo ""
        echo "→ FRP + 串口远程闭环调试"
        echo ""
        read -p "启动 服务端(s) 还是 客户端(c)？[s/c]: " frp_mode
        bash scripts/linux/install-frps.sh "${frp_mode}"
        ;;
    2)
        echo ""
        echo "→ USBIP 远程硬件调试"
        echo ""
        read -p "启动 服务端(s) 还是 客户端(c)？[s/c]: " usbip_mode
        if [ "$usbip_mode" = "c" ]; then
            read -p "远程 IP: " remote_ip
            read -p "设备 busid: " busid
            bash scripts/linux/usbip-setup.sh client "$remote_ip" "$busid"
        else
            bash scripts/linux/usbip-setup.sh server
        fi
        ;;
    3)
        echo ""
        echo "→ ESP32 串口透传"
        echo ""
        read -p "串口设备 [/dev/ttyUSB0]: " esp_port
        esp_port="${esp_port:-/dev/ttyUSB0}"
        read -p "WiFi 名称: " wifi_ssid
        read -p "WiFi 密码: " wifi_pass
        bash scripts/linux/esp32-burn.sh "$esp_port" "$wifi_ssid" "$wifi_pass"
        ;;
    4)
        echo ""
        echo "→ ADB 闭环调试"
        echo ""
        echo "配置 udev 规则..."
        bash scripts/linux/adb-udev-rules.sh
        echo ""
        echo "常用 ADB 命令："
        echo "  adb devices                    # 查看设备"
        echo "  adb shell dmesg                # 内核日志"
        echo "  adb shell screencap -p /tmp/s.png && adb pull /tmp/s.png ."
        echo "  adb connect <IP>:5555          # 网络连接"
        ;;
    5)
        echo ""
        echo "→ SSH 远程终端闭环"
        echo ""
        read -p "目标地址 (如 root@192.168.1.1): " ssh_target
        bash scripts/linux/ssh-passwordless.sh "$ssh_target"
        ;;
    0)
        bash docs/common/env-check.sh
        ;;
    h|H)
        echo ""
        echo "文档目录："
        echo "  docs/index.md                     # 文档导航"
        echo "  docs/remote-serial/                # FRP+串口方案"
        echo "  docs/remote-debugger/              # USBIP+GDB方案"
        echo "  docs/embedded-devices/             # ESP32+ADB方案"
        echo "  docs/remote-ssh/                   # SSH方案"
        echo "  docs/common/drivers.md             # 驱动安装"
        echo "  docs/common/troubleshooting.md     # 故障排查"
        echo ""
        ;;
    q|Q)
        echo "退出"
        exit 0
        ;;
    *)
        echo "无效选项"
        ;;
esac
