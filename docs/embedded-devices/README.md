# 嵌入式设备调试 — 快速部署

> ESP32 烧录透传固件 + ADB 远程调试安卓/Linux 开发板

## 两种方案

### ESP32 串口透传

用 ESP32 把目标 MCU 的串口转 WiFi，AI 通过 TCP 直连。

**部署步骤：**

1. ESP32 烧录透传固件（一键脚本）：
   ```bash
   # Linux/WSL
   bash scripts/linux/esp32-burn.sh
   # Windows
   scripts\windows\esp32-burn.bat
   ```

2. ESP32 连接目标 MCU 串口（TX→RX, RX→TX, GND↔GND）

3. AI 端连接：
   ```bash
   socat - TCP:<ESP32的IP>:6000
   ```

### ADB 远程调试

AI 通过 ADB 协议操控开发板，支持 Shell、文件传输、截屏。

**部署步骤：**

1. 安装 ADB（一键脚本）：
   ```bash
   # Linux/WSL
   bash scripts/linux/adb-udev-rules.sh
   # Windows
   scripts\windows\adb-install.bat
   ```

2. 连接设备：
   ```bash
   adb devices                    # USB 直连
   adb connect <IP>:5555          # 网络连接
   ```

3. AI 端验证：
   ```bash
   adb shell echo "ADB OK"
   adb shell screencap -p /tmp/s.png && adb pull /tmp/s.png .
   ```

## 详细文档

- [ESP32 串口透传调试](esp32-burn-debug.md)
- [ADB 闭环调试](android-adb-debug.md)
