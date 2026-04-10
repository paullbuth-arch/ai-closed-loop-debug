#!/bin/bash
# SSH 免密登录一键配置 (Linux)
# 作者：Seeed
# 用法：bash scripts/linux/ssh-passwordless.sh root@<设备IP>

set -e

TARGET="${1:?用法: ssh-passwordless.sh root@<设备IP>}"

echo "================================"
echo " SSH 免密登录配置"
echo " 作者：Seeed"
echo "================================"
echo ""
echo "目标：$TARGET"
echo ""

# 生成密钥（如果不存在）
if [ ! -f ~/.ssh/id_ed25519 ]; then
    echo "[1/3] 生成 SSH 密钥..."
    ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519 -N ""
else
    echo "[1/3] SSH 密钥已存在，跳过"
fi

# 推送公钥
echo "[2/3] 推送公钥到 $TARGET..."
ssh-copy-id "$TARGET" 2>/dev/null || {
    echo "ssh-copy-id 失败，尝试手动推送..."
    PUB_KEY=$(cat ~/.ssh/id_ed25519.pub)
    # 尝试标准路径和 Dropbear 路径
    ssh "$TARGET" "mkdir -p ~/.ssh && echo '$PUB_KEY' >> ~/.ssh/authorized_keys && chmod 700 ~/.ssh && chmod 600 ~/.ssh/authorized_keys" 2>/dev/null || \
    ssh "$TARGET" "mkdir -p /etc/dropbear && echo '$PUB_KEY' >> /etc/dropbear/authorized_keys && chmod 600 /etc/dropbear/authorized_keys" 2>/dev/null || \
    { echo "推送失败，请手动配置"; exit 1; }
}

# 验证
echo "[3/3] 验证免密登录..."
if ssh -o BatchMode=yes -o ConnectTimeout=5 "$TARGET" 'echo OK' 2>/dev/null; then
    echo ""
    echo "免密登录配置成功！"
    echo ""
    echo "AI Agent 可通过以下命令闭环调试："
    echo "  ssh $TARGET 'dmesg'"
    echo "  ssh $TARGET 'cat /proc/cpuinfo'"
    echo "  scp file $TARGET:/tmp/"
else
    echo ""
    echo "验证失败——可能仍需要密码。请检查："
    echo "  1. 目标设备 sshd 是否运行"
    echo "  2. 网络是否可达"
    echo "  3. 手动尝试：ssh $TARGET"
fi
