# 远程硬件调试 — 快速部署

> 通过 USBIP 共享调试器，AI 用 GDB 远程断点调试 MCU

## 你需要准备

- [x] 物理调试器（ST-Link / J-Link / DAPLink）
- [x] 远程端 Linux 机器（USBIP Server，连接调试器）
- [x] AI 端 Linux 机器（USBIP Client）

## 三步部署

### 第 1 步：远程端共享调试器

```bash
# 运行一键脚本
bash scripts/linux/usbip-setup.sh server

# 或手动操作
sudo modprobe usbip-core usbip-host
sudo usbipd -D
usbip list -l                    # 找到调试器的 busid
sudo usbip bind -b <busid>       # 共享
```

### 第 2 步：AI 端挂载远程调试器

```bash
# 运行一键脚本
bash scripts/linux/usbip-setup.sh client <远程IP> <busid>

# 或手动操作
sudo modprobe vhci-hcd
sudo usbip attach -r <远程IP> -b <busid>
lsusb                            # 验证调试器出现
```

### 第 3 步：启动 OpenOCD + GDB

```bash
# 启动 OpenOCD（使用仓库内置配置）
openocd -f configs/openocd/openocd.cfg

# 另一终端启动 GDB
arm-none-eabi-gdb build/firmware.elf
(gdb) target remote :3333
(gdb) load
(gdb) break main
(gdb) continue
# AI 现在可以通过 GDB MI 接口自主调试了
```

## 详细文档

完整的架构说明、GDB 闭环原理、多调试器适配 → [usbip-hardware-debug.md](usbip-hardware-debug.md)
