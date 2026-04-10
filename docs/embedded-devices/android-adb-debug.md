# ADB 闭环调试

## 概述

AI Agent 通过 ADB（Android Debug Bridge）协议与设备交互，利用 shell、logcat、文件传输、截屏等能力实现闭环调试。

ADB 是 Android/Linux 嵌入式开发板**功能最丰富**的闭环方案——不仅读日志，还能"看"屏幕。

## 架构

### 本地模式（USB 直连）

```
AI Agent
    ↓ adb 命令                    ↑ adb 输出
ADB Client
    ↓ USB                         ↑ USB
目标设备（adbd）
```

### 远程模式（网络穿透）

```
AI Agent
    ↓ adb 命令                    ↑ adb 输出
ADB Client
    ↓ TCP                         ↑ TCP
FRP 隧道 / 局域网
    ↓ TCP                         ↑ TCP
设备 adbd（TCP 模式）
```

## 闭环原理

1. **感知**：AI 通过多种 ADB 命令获取设备状态
   - `adb logcat` — 系统日志
   - `adb shell dmesg` — 内核日志
   - `adb shell cat /proc/...` — 系统状态
   - `adb shell screencap` — **截屏（AI 可以"看到"画面）**
2. **决策**：大模型综合分析日志、状态、截图
3. **执行**：AI 通过 ADB 操作设备
   - `adb shell <command>` — 执行命令
   - `adb push/pull` — 文件传输
   - `adb shell input tap x y` — 模拟触屏
4. **循环**：回到第 1 步

## AI 可用的 ADB 闭环能力

| 能力 | 命令 | 说明 |
|------|------|------|
| 执行命令 | `adb shell <cmd>` | 等同串口 |
| 内核日志 | `adb shell dmesg` | 内核 ring buffer |
| 系统日志 | `adb logcat` | Android log |
| 文件传输 | `adb push / pull` | 串口做不到 |
| 截屏 | `adb shell screencap` + `adb pull` | **AI 可视觉分析（仅 Android）** |
| 录屏 | `adb shell screenrecord` | 记录操作（仅 Android） |
| 模拟输入 | `adb shell input tap/swipe` | AI 操控 UI（仅 Android） |
| 端口转发 | `adb forward` | 访问设备服务 |
| 属性读写 | `adb shell getprop/setprop` | 系统配置 |
| 重启 | `adb reboot` | 重启设备 |
| 安装应用 | `adb install` | 安装 APK |

## 环境搭建

### 1. ADB 安装

```bash
# 方式一：使用本仓库内置
cd tools/binaries/adb/platform-tools/
export PATH=$PATH:$(pwd)

# 方式二：包管理器
# Ubuntu / Debian
sudo apt install android-tools-adb android-tools-fastboot

# Windows 下载
# https://developer.android.com/tools/releases/platform-tools

# WSL 调用 Windows adb
alias adb='/mnt/e/software/ADB/adb.exe'

# 验证
adb version
```

### 2. USB 驱动（Windows）

| 厂商 | 驱动 | 适用设备 |
|------|------|---------|
| Google | [SDK USB Driver](https://developer.android.com/studio/run/win-usb) | Pixel 等 |
| 全志 | PhoenixSuit 自带 | V853/V881 |
| 瑞芯微 | [RK USB Driver](https://www.t-firefly.com/doc/download/34.html) | RK3568/3588 |
| NXP | [NXP USB Driver](https://www.nxp.com/) | i.MX 系列 |

Linux 自带驱动（`cdc_acm` / `usbserial`），无需额外安装。

### 3. udev 规则（Linux，免 sudo）

```bash
# 一键配置
bash scripts/linux/adb-udev-rules.sh

# 或手动复制
sudo cp configs/udev/51-android.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules && sudo udevadm trigger
sudo usermod -aG plugdev $USER
```

### 4. 设备端 adbd（Linux 嵌入式板）

非 Android 设备需要在固件中编译 adbd：

```bash
# OpenWrt
make menuconfig → Utilities → adb

# Buildroot
make menuconfig → Target packages → Networking → android-tools
```

## 部署步骤

### 1. USB 直连

```bash
adb devices
# List of devices attached
# 20080411    device

adb shell echo "ADB OK"
```

### 2. 网络连接

**设备端（一次性配置）：**

```bash
adb shell
setprop service.adb.tcp.port 5555
stop adbd && start adbd
```

**跨网络加 FRP：**

```ini
# frpc.toml
[[proxies]]
name = "adb"
type = "tcp"
localIP = "127.0.0.1"
localPort = 5555
remotePort = 5555
```

**AI 端连接：**

```bash
adb connect <设备IP>:5555           # 局域网
adb connect <FRP服务器>:5555        # 跨网络
```

### 3. AI 闭环使用

```bash
# 读内核日志
adb shell dmesg | grep -i vfe

# 读系统属性
adb shell getprop | grep camera

# 传文件
adb push config.ini /etc/

# 截屏（AI 视觉分析，仅 Android）
adb shell screencap -p /tmp/s.png
adb pull /tmp/s.png ./screen.png

# 模拟触屏（仅 Android）
adb shell input tap 500 500
```

## WSL 特殊方案：调用 Windows 端 adb.exe

> 这是 WSL 环境下最实用的 ADB 闭环方案

**原理**：WSL 无法直接访问 USB 设备，但可以调用 Windows 端的 `adb.exe`，绕过 USB 限制。

```
AI Agent (Claude Code, 运行在 WSL)
    ↓ 调用 /mnt/e/.../adb.exe
Windows adb.exe
    ↓ USB（Windows 端直连）
目标设备
```

**一键配置**（使用仓库内置脚本）：

```bash
# 自动搜索 Windows 端 adb.exe 并配置 WSL 别名
bash scripts/linux/wsl-adb-setup.sh
```

**手动配置**：

```bash
# 1. 找到 Windows 端 adb.exe 路径（在 Windows PowerShell 中）
where adb

# 2. 在 WSL 的 ~/.bashrc 中添加
alias adb='/mnt/e/software/ADB/adb.exe'   # 改成你的实际路径

# 3. 生效
source ~/.bashrc

# 4. 验证
adb devices
```

**注意事项**：
- Windows 端的 adb.exe 版本可能较旧，建议从 `tools/binaries/adb/platform-tools-latest-windows.zip` 解压更新
- 路径中有空格或中文可能导致问题，尽量把 adb.exe 放在简单路径下
- 如果 `adb devices` 显示 `unauthorized`，去 Windows 端弹窗点"允许"

## 验证步骤

```bash
# 1. 检查设备连接
adb devices                  # 应列出设备

# 2. 检查 shell
adb shell echo "OK"          # 应输出 OK

# 3. 检查文件传输
adb push /tmp/test /tmp/ && adb pull /tmp/test /tmp/verify

# 4. 检查截屏
adb shell screencap -p /tmp/test.png && adb pull /tmp/test.png .

# 5. AI 闭环验证
bash examples/shell/check-adb.sh
```

## 前提条件

| 条件 | 说明 |
|------|------|
| 设备支持 ADB | Android 或 Linux + adbd |
| USB 或网络 | USB 直连或 TCP 可达 |
| ADB 工具 | 本地安装 |

## 优缺点

**优点**：
- 功能最丰富（shell + 文件 + 日志 + 截屏 + 模拟输入）
- 截屏让 AI 进入**视觉调试**维度
- 主流平台原生支持
- 本地 USB 零配置

**缺点**：
- 设备必须支持 ADB（裸机 MCU 不可用）
- 远程需配置 TCP ADB 或 FRP
- 非交互式 shell（top 等受限）
