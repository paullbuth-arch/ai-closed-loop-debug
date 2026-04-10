#!/bin/bash
# 远程串口连接验证脚本
# 作者：Seeed
# 用法：bash examples/shell/check-serial.sh <服务器IP> [端口]

HOST="${1:?用法: check-serial.sh <服务器IP> [端口]}"
PORT="${2:-6000}"

echo "================================"
echo " 远程串口连接验证"
echo " 作者：Seeed"
echo "================================"
echo ""

# 检查 socat
if ! command -v socat &>/dev/null; then
    echo "[FAIL] socat 未安装"
    echo "  安装：sudo apt install socat"
    exit 1
fi
echo "[OK] socat 已安装"

# 检查 TCP 连通性
echo ""
echo "测试 TCP 连接到 $HOST:$PORT ..."
if timeout 5 bash -c "echo > /dev/tcp/$HOST/$PORT" 2>/dev/null; then
    echo "[OK] TCP 连接成功"
else
    echo "[FAIL] TCP 连接失败"
    echo "  检查："
    echo "  1. FRP 服务端是否运行"
    echo "  2. FRP 客户端是否连接"
    echo "  3. ser2net 是否启动"
    echo "  4. 防火墙是否开放 $PORT"
    exit 1
fi

# 发送测试命令
echo ""
echo "发送测试命令..."
timeout 5 socat - TCP:"$HOST":"$PORT" <<EOF
echo "SERIAL_BRIDGE_OK"
EOF

echo ""
echo "如果上面输出了 SERIAL_BRIDGE_OK，说明串口双向通信正常。"
echo "AI Agent 可以开始闭环调试。"
