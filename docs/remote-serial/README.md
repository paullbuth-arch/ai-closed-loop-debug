# 远程串口闭环调试 — 快速部署

> 5 分钟完成部署，让 AI 通过 FRP 隧道远程操控设备串口

## 你需要准备

- [x] 一台公网服务器（运行 FRP Server）
- [x] 设备端有一台 Linux 机器连接串口（树莓派/旧笔记本都行）
- [x] AI 端（你的开发机）

## 三步部署

### 第 1 步：公网服务器启动 FRP Server

```bash
# 使用本仓库内置的二进制（从仓库根目录运行）
tools/binaries/frp/frp_0.67.0_linux_amd64/frps -c configs/frp/frps.toml
```

### 第 2 步：设备端启动串口转 TCP + FRP Client

```bash
# 安装串口转 TCP
sudo apt install ser2net
# 串口转 TCP（根据 ser2net 版本选择配置）
# v4.x（Ubuntu 22.04+）
sudo cp configs/ser2net/ser2net-v4.yaml /etc/ser2net.yaml
# v3.x（Ubuntu 20.04 及更早）
# sudo cp configs/ser2net/ser2net-v3.conf /etc/ser2net.conf
sudo systemctl restart ser2net

# 启动 FRP Client（修改 configs/frp/frpc.toml 中的 serverAddr）
tools/binaries/frp/frp_0.67.0_linux_amd64/frpc -c configs/frp/frpc.toml
```

### 第 3 步：AI 端验证连接

```bash
# 用 socat 测试
socat - TCP:你的服务器IP:6000

# 看到 MCU/Linux 启动日志 = 成功
# AI Agent 现在可以通过 TCP 连接自主发送命令了
```

## 详细文档

完整的架构说明、原理分析、多种部署方式 → [frp-serial-bridge.md](frp-serial-bridge.md)

## 一键脚本

不想手动操作？双击运行：

- Windows: `scripts/windows/install-frps.bat`
- Linux/WSL: `scripts/linux/install-frps.sh`
