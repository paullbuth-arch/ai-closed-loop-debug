# SSH 远程终端闭环调试

## 概述

目标设备运行 Linux 并有网络时，AI Agent 直接通过 SSH 连接设备。最简单的闭环方案——不需要中间件，AI 执行 `ssh` 命令即可。

## 架构

```
AI Agent (Claude Code / Codex)
    ↓ ssh root@IP 'command'      ↑ 命令输出
SSH Client（本地）
    ↓ TCP                         ↑ TCP
SSH Daemon（设备端 sshd / dropbear）
```

## 闭环原理

1. **感知**：AI 执行 SSH 命令读取设备状态
   - `ssh root@IP 'dmesg'` — 内核日志
   - `ssh root@IP 'cat /proc/cpuinfo'` — 系统信息
   - `ssh root@IP 'ps aux'` — 进程列表
2. **决策**：大模型分析输出
3. **执行**：AI 通过 SSH 执行命令、传输文件
   - `ssh root@IP 'command'` — 执行任意命令
   - `scp file root@IP:/tmp/` — 传输文件
4. **循环**：回到第 1 步

## 环境搭建

### 1. SSH Client（AI 端）

```bash
# Linux / macOS / WSL 通常自带
ssh -V

# Windows 10+ 自带 OpenSSH
# 或用 Git Bash
```

### 2. SSH Server（设备端）

**Dropbear（推荐嵌入式，占用极小）：**

```bash
# OpenWrt
opkg update && opkg install dropbear
/etc/init.d/dropbear enable && /etc/init.d/dropbear start

# Buildroot
# make menuconfig → Target packages → Networking → dropbear

# Yocto
# IMAGE_INSTALL:append = " dropbear"
```

**OpenSSH（功能完整）：**

```bash
# OpenWrt
opkg install openssh-server

# Buildroot
# make menuconfig → Target packages → Networking → openssh
```

### 3. 免密登录配置

```bash
# 一键脚本
bash scripts/linux/ssh-passwordless.sh root@<设备IP>

# 或手动
ssh-keygen -t ed25519 -N ""
ssh-copy-id root@<设备IP>

# Dropbear 设备（ssh-copy-id 可能不可用）
cat ~/.ssh/id_ed25519.pub | ssh root@<设备IP> \
    'mkdir -p /etc/dropbear && cat >> /etc/dropbear/authorized_keys'

# 验证（不应要求密码）
ssh root@<设备IP> 'echo OK'
```

> 免密登录对 AI 闭环**至关重要**——AI 不能在密码提示处卡住。

## 部署步骤

### 1. 局域网直连

```bash
# 确认设备 IP
nmap -sn 192.168.1.0/24       # 扫描局域网

# 免密登录
bash scripts/linux/ssh-passwordless.sh root@192.168.1.1

# 验证
ssh root@192.168.1.1 'echo OK'
```

### 2. 跨网络（FRP 转发 SSH）

```ini
# frpc.toml（设备端或同网段机器上运行）
[[proxies]]
name = "ssh"
type = "tcp"
localIP = "127.0.0.1"
localPort = 22
remotePort = 6022
```

```bash
# AI 端连接
ssh -p 6022 root@<FRP服务器>

# 或配置 SSH config
echo "Host remote-board
    HostName <FRP服务器>
    Port 6022
    User root" >> ~/.ssh/config

ssh remote-board 'dmesg'
```

### 3. AI 闭环使用

```bash
# 单条命令
ssh root@IP 'dmesg | grep error'

# 多条命令
ssh root@IP 'dmesg | tail -50 && free -h && df -h'

# 传输文件
scp debug_tool root@IP:/tmp/
ssh root@IP 'chmod +x /tmp/debug_tool && /tmp/debug_tool'

# 后台运行长时间任务
ssh root@IP 'nohup tcpdump -i eth0 -w /tmp/capture.pcap &'
scp root@IP:/tmp/capture.pcap .
```

## 验证步骤

```bash
# 1. 检查连通性
ping <设备IP>

# 2. 检查 SSH 服务
nc -zv <设备IP> 22

# 3. 检查免密登录
ssh root@<设备IP> 'echo OK'      # 不要求密码

# 4. 检查文件传输
scp /tmp/test root@<设备IP>:/tmp/ && echo "传输OK"

# 5. 一键验证脚本
bash examples/shell/check-ssh.sh root@<设备IP>
```

## 前提条件

| 条件 | 说明 |
|------|------|
| 设备运行 Linux | 需要 sshd 可运行 |
| 网络连接 | 设备有 IP，AI 端可达 |
| SSH 服务 | dropbear 或 openssh-server |
| 免密登录 | AI 不能卡在密码提示 |

## 优缺点

**优点**：
- 最简单，不需要额外中间件
- shell 全功能（管道、重定向、交互）
- scp 文件传输开箱即用
- 加密传输，安全性好
- 几乎所有 Linux 嵌入式板都支持

**缺点**：
- 仅适用于运行 Linux 的设备（MCU 不可用）
- 需要网络接口（WiFi / 以太网）
- 跨网络需 FRP / VPN
- 没有截屏等 ADB 特有能力
