#!/bin/bash
# FRP 一键安装部署脚本 (Linux/WSL)
# 作者：Seeed
# 用法：bash scripts/linux/install-frps.sh [server|client]

set -e

FRP_VER="0.67.0"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
FRP_DIR="$REPO_ROOT/tools/binaries/frp"
FRPC_CONF="$REPO_ROOT/configs/frp/frpc.toml"
FRPS_CONF="$REPO_ROOT/configs/frp/frps.toml"

echo "================================"
echo " FRP 一键安装部署"
echo " 作者：Seeed"
echo "================================"

# 检查/下载 FRP
if [ ! -f "$FRP_DIR/frp_${FRP_VER}_linux_amd64.tar.gz" ]; then
    echo "[1/3] 下载 FRP v${FRP_VER}..."
    mkdir -p "$FRP_DIR"
    wget -q --show-progress -O "$FRP_DIR/frp_${FRP_VER}_linux_amd64.tar.gz" \
        "https://github.com/fatedier/frp/releases/download/v${FRP_VER}/frp_${FRP_VER}_linux_amd64.tar.gz"
else
    echo "[1/3] FRP 已下载，跳过"
fi

# 解压
echo "[2/3] 解压..."
cd "$FRP_DIR"
if [ ! -d "frp_${FRP_VER}_linux_amd64" ]; then
    tar xzf "frp_${FRP_VER}_linux_amd64.tar.gz"
fi
chmod +x "frp_${FRP_VER}_linux_amd64/frps" "frp_${FRP_VER}_linux_amd64/frpc"

# 安装 ser2net
echo "[3/3] 安装 ser2net..."
if ! command -v ser2net &>/dev/null; then
    if command -v apt &>/dev/null; then
        sudo apt install -y ser2net
    elif command -v yum &>/dev/null; then
        sudo yum install -y ser2net
    elif command -v dnf &>/dev/null; then
        sudo dnf install -y ser2net
    else
        echo "请手动安装 ser2net"
    fi
fi

echo ""
echo "安装完成！"
echo ""

MODE="${1:-ask}"
# 支持 s/c 缩写
[ "$MODE" = "s" ] && MODE="server"
[ "$MODE" = "c" ] && MODE="client"

if [ "$MODE" = "server" ]; then
    echo "启动 FRP Server..."
    "$FRP_DIR/frp_${FRP_VER}_linux_amd64/frps" -c "$FRPS_CONF"
elif [ "$MODE" = "client" ]; then
    echo "请先修改 $FRPC_CONF 中的 serverAddr"
    echo "然后运行："
    echo "  $FRP_DIR/frp_${FRP_VER}_linux_amd64/frpc -c $FRPC_CONF"
    echo ""
    read -p "现在启动客户端？(y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        "$FRP_DIR/frp_${FRP_VER}_linux_amd64/frpc" -c "$FRPC_CONF"
    fi
else
    echo "用法："
    echo "  bash $0 server   # 启动 FRP 服务端"
    echo "  bash $0 client   # 启动 FRP 客户端"
    echo ""
    echo "配置文件："
    echo "  服务端：$FRPS_CONF"
    echo "  客户端：$FRPC_CONF（需修改 serverAddr）"
fi
