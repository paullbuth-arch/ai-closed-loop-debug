# SSH 远程终端闭环 — 快速部署

> 最简单的方案，设备有 Linux + 网络，AI 直接 SSH 连上就能闭环

## 两步部署

### 第 1 步：设备端启用 SSH

```bash
# OpenWrt
opkg update && opkg install dropbear
/etc/init.d/dropbear enable && /etc/init.d/dropbear start

# 其他 Linux
sudo apt install openssh-server    # 或 dropbear
```

### 第 2 步：AI 端配置免密登录

```bash
# 一键配置
bash scripts/linux/ssh-passwordless.sh root@<设备IP>

# 或手动
ssh-keygen -t ed25519
ssh-copy-id root@<设备IP>
ssh root@<设备IP> 'echo OK'       # 不要求密码 = 成功
```

AI 现在可以自主执行 `ssh root@IP 'command'` 完成闭环调试。

## 详细文档

完整的部署方式、跨网络穿透、Buildroot/OpenWrt 配置 → [ssh-direct.md](ssh-direct.md)
