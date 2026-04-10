# 远程硬件调试 — USBIP + OpenOCD + GDB

## 概述

通过 USBIP（USB over IP）将物理调试器（ST-Link / J-Link / DAPLink）共享到网络，AI Agent 通过 GDB / OpenOCD 命令实现硬件级远程调试。

这是唯一能实现**断点调试、寄存器读写、内存窥探**的闭环方案。

## 架构

```
AI Agent (Claude Code / Codex)
    ↓ GDB MI 命令                ↑ GDB MI 响应
arm-none-eabi-gdb
    ↓ GDB Remote Protocol        ↑
OpenOCD（本地）
    ↓ USB 调用                    ↑ USB 响应
USBIP Client（本地）
    ↓ TCP                         ↑ TCP
USBIP Server（远程，连接调试器的机器）
    ↓ USB                         ↑ USB
ST-Link / J-Link / DAPLink
    ↓ SWD / JTAG                  ↑ SWD / JTAG
目标 MCU（STM32 / RISC-V / ...）
```

## 闭环原理

1. **感知**：AI 通过 GDB 读取寄存器、内存、断点状态
   - `info registers` — 读全部寄存器
   - `x/16x 0x20000000` — 读内存
   - `backtrace` — 读调用栈
2. **决策**：大模型分析寄存器/内存值，判断程序状态和 crash 原因
3. **执行**：AI 发送 GDB 命令
   - `break HardFault_Handler` — 设断点
   - `stepi` / `nexti` — 单步
   - `set {int}0x20000000 = 0x01` — 写内存
   - `load` — 烧录固件
4. **循环**：回到第 1 步

AI 可自主完成：
- 自动分析 crash（读 PC/LR 寄存器，查调用栈，定位源码行）
- 遍历外设寄存器，诊断硬件配置问题
- 自动化单步跟踪，定位死循环或异常跳转
- 远程烧录固件后自动验证

## 环境搭建

### 1. USBIP 安装

```bash
# Ubuntu / Debian
sudo apt install linux-tools-generic linux-tools-$(uname -r) usbip

# CentOS / RHEL
sudo yum install usbip

# 验证
usbip version

# 加载内核模块
# Server 端
sudo modprobe usbip-core usbip-host
# Client 端
sudo modprobe vhci-hcd

# 开机自动加载
echo -e "usbip-core\nusbip-host\nvhci-hcd" | sudo tee /etc/modules-load.d/usbip.conf
```

### 2. OpenOCD 安装

```bash
# Ubuntu / Debian（包管理器）
sudo apt install openocd

# 或从源码编译（支持更多调试器）
git clone https://github.com/openocd-org/openocd.git
cd openocd && ./bootstrap
./configure --enable-stlink --enable-jlink --enable-cmsis-dap
make -j$(nproc) && sudo make install

# 验证
openocd --version
```

### 3. 交叉编译 GDB

```bash
# ARM Cortex-M
sudo apt install gcc-arm-none-eabi
# 包含 arm-none-eabi-gdb

# RISC-V
# 从 Xuantie SDK 获取，或：
sudo apt install gdb-multiarch

# 验证
arm-none-eabi-gdb --version
```

### 4. 调试器驱动

| 调试器 | Linux 驱动 | udev 规则 |
|--------|-----------|----------|
| ST-Link v2/v3 | 内核自带 (`cdc_acm`) | 需要 udev 规则（见下） |
| J-Link | [SEGGER 官网](https://www.segger.com/downloads/jlink/) | 安装 J-Link Software Pack |
| DAPLink / CMSIS-DAP | 内核自带 (`hid-generic`) | 免驱 |

```bash
# ST-Link udev 规则（避免 sudo）
sudo cp configs/udev/49-stlinkv2.rules /etc/udev/rules.d/ 2>/dev/null || true
wget -O /tmp/49-stlinkv2.rules https://raw.githubusercontent.com/stlink-org/stlink/master/config/udev/rules.d/49-stlinkv2.rules
sudo cp /tmp/49-stlinkv2.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules && sudo udevadm trigger

# 验证调试器
lsusb | grep -iE "stlink|j-link|daplink"
```

## 部署步骤

### 1. 远程端：USBIP Server

```bash
# 一键脚本
bash scripts/linux/usbip-setup.sh server

# 或手动
sudo usbipd -D
usbip list -l                    # 找到调试器 busid（如 1-2）
sudo usbip bind -b 1-2           # 共享调试器
```

### 2. AI 端：USBIP Client

```bash
# 一键脚本
bash scripts/linux/usbip-setup.sh client <远程IP> <busid>

# 或手动
sudo usbip attach -r <远程IP> -b <busid>
lsusb                            # 应看到调试器设备
```

### 3. AI 端：OpenOCD + GDB

```bash
# 启动 OpenOCD（使用仓库配置模板）
openocd -f configs/openocd/openocd.cfg

# 启动 GDB（另一终端）
arm-none-eabi-gdb build/firmware.elf
(gdb) target remote :3333
(gdb) load
(gdb) break main
(gdb) continue
```

### 4. AI 闭环调试

```bash
# GDB MI（机器接口），适合 AI 程序化调用
echo "-target-select remote :3333
-load
-break-insert HardFault_Handler
-exec-continue
-info-registers
" | arm-none-eabi-gdb --interpreter=mi build/firmware.elf
```

## 验证步骤

```bash
# 1. 检查 USBIP 挂载
lsusb | grep -i "stlink"    # 应出现调试器

# 2. 检查 OpenOCD 连接
# OpenOCD 输出应包含：
# Info : stm32f4x.cpu: hardware has 6 breakpoints, 4 watchpoints

# 3. 检查 GDB 连接
arm-none-eabi-gdb -batch -ex "target remote :3333" -ex "info registers" build/firmware.elf
# 应输出寄存器值

# 4. AI 闭环验证
python examples/python/gdb-debug-demo.py --elf build/firmware.elf
# AI 应能自主读写寄存器
```

## 前提条件

| 条件 | 说明 |
|------|------|
| 物理调试器 | ST-Link / J-Link / DAPLink |
| SWD/JTAG 接口 | 目标板有调试引脚 |
| Linux 环境 | USBIP Server 和 Client 都需要 Linux |
| 固件 ELF | 包含调试符号的编译产物 |
| 交叉工具链 | arm-none-eabi-gdb 等 |

## 优缺点

**优点**：
- 硬件级调试：断点、单步、寄存器读写、内存访问
- 可调试无 OS 的裸机程序
- 可远程烧录固件
- AI 能做到人用 GDB 能做的一切

**缺点**：
- 部署复杂度最高（USBIP + OpenOCD + GDB 三层）
- USBIP 对网络延迟敏感
- 需要 Linux 环境（USBIP 不支持 Windows Server 端）
- 调试器必须物理连接目标板
