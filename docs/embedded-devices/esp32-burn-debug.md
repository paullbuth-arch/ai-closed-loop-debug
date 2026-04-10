# ESP32 串口透传闭环调试

## 概述

使用 ESP32 作为串口转 WiFi 的透明网桥，AI Agent 通过 TCP 直连 ESP32，与目标 MCU 串口交互。

与 FRP + 串口本质相同，但省去 FRP 中间层。硬件成本极低（一块 ESP32 ~15 元），适合同局域网场景。

## 架构

```
AI Agent (Claude Code / Codex)
    ↓ TCP 连接                    ↑ TCP 响应
ESP32（运行串口透传固件，连 WiFi）
    ↓ UART TX                     ↑ UART RX
目标 MCU 串口
```

## 闭环原理

1. **感知**：AI 通过 TCP Socket 读取串口输出
2. **决策**：大模型分析输出内容
3. **执行**：AI 通过 TCP Socket 发送命令到串口
4. **循环**：回到第 1 步

AI 直接 TCP 连接 ESP32，不需要中间件，不需要 FRP 服务器。

## 环境搭建

### 1. ESP32 开发环境（二选一）

**Arduino IDE（推荐入门）：**

```
1. 下载 Arduino IDE：https://www.arduino.cc/en/software
2. 首选项 → 附加开发板管理器 URL：
   https://espressif.github.io/arduino-esp32/package_esp32_index.json
3. 开发板管理器 → 搜索 "esp32" → 安装
```

**ESP-IDF（专业开发）：**

```bash
# 安装依赖
sudo apt install git wget flex bison gperf python3 python3-pip \
    python3-venv cmake ninja-build ccache libffi-dev libssl-dev \
    dfu-util libusb-1.0-0

# 克隆 ESP-IDF
git clone -b v5.1.2 --recursive https://github.com/espressif/esp-idf.git
cd esp-idf && ./install.sh esp32 && . ./export.sh

# 验证
idf.py --version
```

### 2. ESP32 USB 驱动

```bash
# Linux 通常自带
ls /dev/ttyUSB*   # ESP32 开发板 → ttyUSB0

# Windows 需安装：
# CP210x: https://www.silabs.com/developers/usb-to-uart-bridge-vcp-drivers
# CH340: http://www.wch.cn/downloads/CH341SER_EXE.html
```

## 部署步骤

### 1. 烧录透传固件

```bash
# 一键烧录（自动识别端口）
bash scripts/linux/esp32-burn.sh
# Windows
scripts\windows\esp32-burn.bat

# 或用 Arduino IDE 烧录以下代码
```

透传固件源码（Arduino）：

```cpp
#include <WiFi.h>

const char* ssid = "YourWiFi";       // 改成你的 WiFi
const char* password = "YourPassword";
const int tcpPort = 6000;

WiFiServer server(tcpPort);

void setup() {
    Serial2.begin(115200, SERIAL_8N1, 16, 17);
    WiFi.begin(ssid, password);
    while (WiFi.status() != WL_CONNECTED) delay(500);
    server.begin();
    Serial.println("ESP32 Bridge Ready: " + WiFi.localIP().toString());
}

void loop() {
    WiFiClient client = server.available();
    if (client) {
        while (client.connected()) {
            while (client.available())
                Serial2.write(client.read());
            while (Serial2.available())
                client.write(Serial2.read());
        }
        client.stop();
    }
}
```

### 2. 硬件连接

```
ESP32          目标 MCU
GPIO 17 (TX) → RX
GPIO 16 (RX) ← TX
GND          ↔ GND
```

> 注意电平：ESP32 是 3.3V，目标是 5V MCU 需加电平转换。

### 3. AI 端验证

```bash
# 查看 ESP32 IP（串口监视器会打印）
# 或路由器 DHCP 页面查看

# 测试连接
socat - TCP:<ESP32的IP>:6000

# 看到目标 MCU 输出 = 成功

# Python 示例
python examples/python/serial-debug-demo.py --host <ESP32的IP> --port 6000
```

## 验证步骤

```bash
# 1. 检查 ESP32 连网
ping <ESP32的IP>

# 2. 检查 TCP 端口
nc -zv <ESP32的IP> 6000

# 3. 检查数据透传
echo "test" | socat - TCP:<ESP32的IP>:6000
# 目标 MCU 串口应收到 "test"

# 4. AI 闭环验证
# 让 AI 通过 TCP 发送命令并读取返回
```

## 进阶用法

### 多串口透传

ESP32 有 3 个 UART，可同时透传多个设备：

```cpp
Serial1.begin(115200, SERIAL_8N1, 4, 5);    // UART1: RX=4, TX=5
Serial2.begin(115200, SERIAL_8N1, 16, 17);  // UART2: RX=16, TX=17
// 不同 TCP 端口映射不同串口：6001 → Serial1, 6002 → Serial2
```

### 跨网段

AI 和 ESP32 不在同一网段时，在同网段机器上加 FRP 转发 ESP32 的 6000 端口即可。

## 前提条件

| 条件 | 说明 |
|------|------|
| ESP32 开发板 | 任意 ESP32 型号 |
| WiFi 网络 | AI 和 ESP32 同网段（或加 FRP） |
| 目标 MCU 串口 | TX/RX/GND 可访问 |
| 电平匹配 | 3.3V / 5V 兼容性 |

## 优缺点

**优点**：
- 硬件成本最低（~15 元一块 ESP32）
- 不需要 FRP 服务器（同网段）
- 无线调试，摆脱串口线
- 部署最简单

**缺点**：
- 必须同一局域网（或额外加穿透）
- WiFi 稳定性不如有线
- 只能串口级交互，不能断点调试
- 无硬件流控，高速率可能丢数据
