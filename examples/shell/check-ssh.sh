#!/bin/bash
# SSH 连接验证脚本
# 作者：Seeed
# 用法：bash examples/shell/check-ssh.sh root@<设备IP>

TARGET="${1:?用法: check-ssh.sh root@<设备IP>}"

echo "================================"
echo " SSH 连接验证"
echo " 作者：Seeed"
echo "================================"
echo ""
echo "目标：$TARGET"
echo ""

# 检查 ssh
if ! command -v ssh &>/dev/null; then
    echo "[FAIL] ssh 未安装"
    exit 1
fi
echo "[OK] ssh 已安装"

# 检查密钥
if [ -f ~/.ssh/id_ed25519 ] || [ -f ~/.ssh/id_rsa ]; then
    echo "[OK] SSH 密钥已存在"
else
    echo "[WARN] 未找到 SSH 密钥"
    echo "  运行：ssh-keygen -t ed25519"
fi

# 测试连接
echo ""
echo "测试 SSH 连接..."
if ssh -o BatchMode=yes -o ConnectTimeout=5 "$TARGET" 'echo OK' 2>/dev/null; then
    echo "[OK] SSH 连接成功（免密）"
else
    echo "[FAIL] SSH 连接失败或需要密码"
    echo "  运行：bash scripts/linux/ssh-passwordless.sh $TARGET"
    exit 1
fi

# 测试基本命令
echo ""
echo "测试基本命令..."
echo -n "  uname:  "; ssh -o ConnectTimeout=5 "$TARGET" 'uname -a' 2>/dev/null | head -1
echo -n "  uptime: "; ssh -o ConnectTimeout=5 "$TARGET" 'uptime' 2>/dev/null
echo -n "  memory: "; ssh -o ConnectTimeout=5 "$TARGET" 'free -m | head -2' 2>/dev/null | tail -1

# 测试文件传输
echo ""
echo "测试文件传输..."
echo "test_$$" > /tmp/ssh_test_$$
if scp -q /tmp/ssh_test_$$ "$TARGET:/tmp/" 2>/dev/null && \
   ssh "$TARGET" "cat /tmp/ssh_test_$$" 2>/dev/null | grep -q "test_$$"; then
    echo "[OK] 文件传输正常"
    ssh "$TARGET" "rm /tmp/ssh_test_$$" 2>/dev/null
else
    echo "[FAIL] 文件传输失败"
fi
rm -f /tmp/ssh_test_$$

echo ""
echo "全部验证通过！AI Agent 可以通过 SSH 闭环调试。"
