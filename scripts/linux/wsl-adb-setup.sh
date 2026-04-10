#!/bin/bash
# ============================================================
# WSL ADB 一键配置脚本
# 作者：Seeed
#
# 功能：将 Windows 端的 adb.exe 配置为 WSL 可用
# 原理：WSL 调用 Windows 端的 adb.exe，绕过 WSL USB 限制
#
# 适用场景：
#   - Claude Code 等 AI Agent 运行在 WSL 中
#   - 开发板通过 USB 连接到 Windows 端
#   - AI Agent 需要通过 ADB 与板子交互（闭环调试）
#
# 使用前：
#   1. 确保 Windows 端已安装 adb
#   2. 如果 adb 不在下方 ADB_PATHS 列表中，请手动添加
#   3. 确保板子已通过 USB 连接到 Windows
#
# 使用：bash scripts/linux/wsl-adb-setup.sh
# ============================================================

# 检测是否在 WSL 中运行
if ! grep -qi "microsoft" /proc/version 2>/dev/null; then
    echo "[WARN] 当前不在 WSL 环境中"
    echo "  此脚本专为 WSL 设计（调用 Windows 端 adb.exe）"
    echo "  原生 Linux 请直接使用：tools/binaries/adb/platform-tools/adb"
    echo ""
    read -p "是否继续？(y/n) " -n 1 -r
    echo
    [[ ! $REPLY =~ ^[Yy]$ ]] && exit 0
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

echo "================================"
echo " WSL ADB 一键配置"
echo " 作者：Seeed"
echo "================================"
echo ""

# ============================================================
# ★★★ 在这里添加你的 adb.exe 路径（按优先级排序）★★★
# 换电脑后请修改此列表！
# ============================================================
ADB_PATHS=(
  "/mnt/e/software/ADB/adb.exe"                                          # 常用路径
  "/mnt/d/Android/Sdk/platform-tools/adb.exe"                            # Android Studio 默认
  "/mnt/c/Platform-tools/adb.exe"                                        # C 盘手动安装
  "/mnt/c/Users/$USER/AppData/Local/Android/Sdk/platform-tools/adb.exe"  # 用户目录
  "${REPO_ROOT}/tools/binaries/adb/platform-tools/adb.exe"               # 仓库内置（需解压 Windows 版）
)

# 1. 检测 adb 路径
echo "[1/4] 检测 adb.exe..."
ADB_PATH=""
for path in "${ADB_PATHS[@]}"; do
    if [ -f "$path" ]; then
        ADB_PATH="$path"
        echo "  [OK] 找到: $path"
        break
    fi
done

if [ -z "$ADB_PATH" ]; then
    echo "  [FAIL] 未找到 adb.exe"
    echo ""
    echo "  解决方案："
    echo "  1. 解压仓库内置的 Windows 版 ADB："
    echo "     unzip ${REPO_ROOT}/tools/binaries/adb/platform-tools-latest-windows.zip -d ${REPO_ROOT}/tools/binaries/adb/"
    echo "  2. 或手动下载：https://developer.android.com/tools/releases/platform-tools"
    echo "  3. 然后编辑本脚本，将路径添加到 ADB_PATHS 数组中"
    exit 1
fi

# 2. 检查版本
echo ""
echo "[2/4] ADB 版本："
"$ADB_PATH" version 2>/dev/null | head -2

# 3. 配置别名到 ~/.bashrc
echo ""
echo "[3/4] 配置 adb 别名到 ~/.bashrc..."

ADB_DIR=$(dirname "$ADB_PATH")

# 移除旧配置（兼容多种旧格式）
sed -i '/# WSL adb alias/,+2d' ~/.bashrc 2>/dev/null
sed -i '/# Windows adb alias/,+2d' ~/.bashrc 2>/dev/null

# 添加新配置
cat >> ~/.bashrc << EOF

# WSL adb alias
export PATH="$ADB_DIR:\$PATH"
alias adb="$ADB_PATH"
EOF

echo "  [OK] 已添加到 ~/.bashrc"

# 立即生效
export PATH="$ADB_DIR:$PATH"
alias adb="$ADB_PATH"

# 4. 测试连接
echo ""
echo "[4/4] 测试 ADB 连接..."
ADB_DEVICES=$("$ADB_PATH" devices 2>/dev/null | grep -w "device")
if [ -n "$ADB_DEVICES" ]; then
    echo "  [OK] ADB 连接成功！"
    echo ""
    "$ADB_PATH" devices
else
    echo "  [WARN] 未检测到设备"
    echo "  请确认："
    echo "  1. 板子已通过 USB 连接到 Windows"
    echo "  2. Windows 端能识别设备（PowerShell 运行 adb devices 验证）"
    echo "  3. 板子屏幕上点击"允许 USB 调试""
fi

echo ""
echo "================================"
echo " 配置完成"
echo "================================"
echo ""
echo "新终端运行 source ~/.bashrc 生效"
echo ""
echo "AI 闭环调试常用命令："
echo "  adb shell                # 进入板子"
echo "  adb shell dmesg          # 内核日志"
echo "  adb logcat               # 系统日志"
echo "  adb push <file> /tmp/    # 传文件"
echo "  adb pull /tmp/file .     # 取文件"
echo "  adb shell screencap -p /tmp/s.png && adb pull /tmp/s.png .  # 截屏"
