# 远程串口闭环调试 — FRP + 串口透传

## 概述

通过 FRP（Fast Reverse Proxy）做内网穿透，将设备串口以 TCP 服务暴露到公网，AI Agent 通过 TCP 连接与设备交互，形成自主调试闭环。

这是最通用的方案——只要设备有串口就能用，不限 MCU 还是 Linux 板。

## 架构

```
AI Agent (Claude Code / Codex)
    ↓ 发送命令（TCP）             ↑ 读取输出（TCP）
FRP Server（公网）
    ↓ TCP 转发                    ↑ TCP 转发
FRP Client（设备端局域网机器）
    ↓ TCP                         ↑ TCP
串口转 TCP 程序（ser2net / socat）
    ↓ 串口发送                    ↑ 串口接收
目标设备 UART
```

## 闭环原理

1. **感知**：AI 通过 TCP 读取串口输出（日志、打印、命令回显）
2. **决策**：大模型分析输出内容，判断设备状态，决定下一步操作
3. **执行**：AI 通过 TCP 向串口发送命令（如 `dmesg`、`cat /proc/...`）
4. **循环**：回到第 1 步，直到问题定位或解决

AI 可自主完成：
- 开机日志分析：读取启动日志，定位卡死阶段
- 驱动调试：`dmesg | grep xxx`，检查驱动加载状态
- 系统诊断：读 `/proc`、`/sys`，检查硬件状态
- 配置修改：通过串口 U-Boot env 修改启动参数

## 环境搭建

### 1. USB 转串口驱动

| 芯片 | Linux 驱动 | Windows 驱动下载 |
|------|-----------|-----------------|
| CP210x | 内核自带 (`cp210x`) | [Silicon Labs 官网](https://www.silabs.com/developers/usb-to-uart-bridge-vcp-drivers) |
| CH340/CH341 | 内核自带 (`ch341`) | [南京沁恒官网](http://www.wch.cn/downloads/CH341SER_EXE.html) |
| FT232 | 内核自带 (`ftdi_sio`) | [FTDI 官网](https://ftdichip.com/drivers/vcp-drivers/) |
| PL2303 | 内核自带 (`pl2303`) | [Prolific 官网](https://www.prolific.com.tw/US/ShowProduct.aspx?p_id=225&pcid=41) |

```bash
# Linux 验证
ls /dev/ttyUSB*   # USB 转串口 → ttyUSB0
ls /dev/ttyACM*   # 虚拟串口 → ttyACM0

# 如果没出现
sudo modprobe cp210x   # 或 ch341 / ftdi_sio
sudo udevadm control --reload-rules && sudo udevadm trigger
```

### 2. FRP 安装

```bash
# 使用本仓库内置二进制（推荐，仅含 linux_amd64）
cd tools/binaries/frp/
# Linux (x86_64)
tar xzf frp_0.67.0_linux_amd64.tar.gz
# Windows
# 解压 frp_0.67.0_windows_amd64.zip

# 或自行下载最新版
# https://github.com/fatedier/frp/releases
# 注意：ARM 设备（树莓派、ARM 云服务器）需下载对应的 linux_arm64 版本
```

### 3. 串口转 TCP 工具

```bash
# ser2net（推荐，稳定可靠）
sudo apt install ser2net

# socat（轻量，适合临时调试）
sudo apt install socat
```

## 部署步骤

### 1. 公网服务器：启动 FRP Server

```bash
# 使用仓库配置（从仓库根目录运行）
tools/binaries/frp/frp_0.67.0_linux_amd64/frps -c configs/frp/frps.toml

# 默认配置：绑定端口 7000（控制通道）+ 6000（串口映射）
```

### 2. 设备端：串口转 TCP + FRP Client

```bash
# 串口转 TCP
# ser2net 配置（根据版本选择）
ser2net --version  # 检查版本
# v4.x（Ubuntu 22.04+）用 YAML 格式：
sudo cp configs/ser2net/ser2net-v4.yaml /etc/ser2net.yaml
# v3.x（Ubuntu 20.04 及更早）用旧格式：
# sudo cp configs/ser2net/ser2net-v3.conf /etc/ser2net.conf
sudo systemctl restart ser2net

# 修改 FRP 客户端配置（改 serverAddr 为你的服务器）
# configs/frp/frpc.toml
tools/binaries/frp/frp_0.67.0_linux_amd64/frpc -c configs/frp/frpc.toml
```

### 3. AI 端：验证连接

```bash
# 测试连通性
socat - TCP:<服务器IP>:6000

# 或用 Python 示例
python examples/python/serial-debug-demo.py --host <服务器IP> --port 6000

# 看到设备输出 = 成功，AI 可以开始闭环调试
```

### 一键部署

```bash
# Linux/WSL
bash scripts/linux/install-frps.sh

# Windows
scripts\windows\install-frps.bat
```

## 验证步骤

```bash
# 1. 检查 FRP 隧道
# Server 端应显示新连接
# Client 端应显示 proxy started

# 2. 检查串口数据
echo "hello" | socat - TCP:<服务器IP>:6000
# 设备端串口应收到 "hello"

# 3. AI 闭环验证
# 让 AI Agent 发送命令并读取返回，确认双向通信正常
```

## 前提条件

| 条件 | 说明 |
|------|------|
| 设备有串口 | UART TX/RX 可访问 |
| 串口波特率已知 | 常见 115200 |
| 公网服务器 | 运行 FRP Server |
| USB 转串口驱动 | CP210x / CH340 / FTDI |

## 优缺点

**优点**：
- 通用性最强，只要有串口就能用
- FRP 解决 NAT 穿透，跨网络可用
- 不依赖设备端特殊能力（不需要 SSH/ADB）

**缺点**：
- 只能做串口级别交互（文本命令和日志）
- 无法断点调试、读寄存器
- FRP 增加一层延迟和依赖
