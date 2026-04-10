#!/usr/bin/env python3
"""
远程串口闭环调试示例
作者：Seeed

演示 AI Agent 如何通过 TCP 连接远程串口，
实现自主感知-决策-执行的闭环调试。

用法：
    python serial-debug-demo.py --host <服务器IP> --port 6000
    python serial-debug-demo.py --host 192.168.1.100 --port 6000 --baudrate 115200
"""

import socket
import time
import argparse
import sys


def connect(host: str, port: int, timeout: int = 5) -> socket.socket:
    """建立 TCP 连接到远程串口"""
    sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    sock.settimeout(timeout)
    sock.connect((host, port))
    # 清空接收缓冲区
    sock.setblocking(False)
    try:
        while sock.recv(4096):
            pass
    except BlockingIOError:
        pass
    sock.setblocking(True)
    return sock


def send_command(sock: socket.socket, command: str, timeout: float = 3.0) -> str:
    """发送命令并读取输出"""
    sock.sendall((command + "\n").encode("utf-8"))

    response = ""
    start = time.time()
    last_data = time.time()

    while True:
        if time.time() - start > 15:
            break
        if time.time() - last_data > timeout:
            break

        sock.settimeout(0.5)
        try:
            chunk = sock.recv(4096).decode("utf-8", errors="ignore")
            if chunk:
                response += chunk
                last_data = time.time()
                if response.strip().endswith(("#", "$")):
                    break
        except socket.timeout:
            continue

    # 清洗回显
    lines = response.strip().splitlines()
    if lines and command in lines[0]:
        lines.pop(0)
    if lines and lines[-1].strip() in ("#", "$"):
        lines.pop()

    return "\n".join(lines).strip()


def main():
    parser = argparse.ArgumentParser(description="远程串口闭环调试示例 (Seeed)")
    parser.add_argument("--host", required=True, help="服务器 IP")
    parser.add_argument("--port", type=int, default=6000, help="TCP 端口 (默认 6000)")
    parser.add_argument("--timeout", type=float, default=3.0, help="读取超时秒数")
    args = parser.parse_args()

    print(f"连接 {args.host}:{args.port}...")
    try:
        sock = connect(args.host, args.port)
    except Exception as e:
        print(f"连接失败：{e}")
        sys.exit(1)

    print("连接成功！开始闭环调试示例...\n")

    # === AI 闭环调试示例 ===
    # 在实际使用中，这些命令由大模型自主决定

    commands = [
        # 感知阶段：收集系统信息
        "uname -a",
        "cat /proc/cpuinfo | head -5",
        "dmesg | tail -10",
        "free -m",
        "df -h",

        # 决策+执行：根据上面的输出决定下一步
        # (实际使用中 AI 会根据输出动态决定命令)
        "ls /dev/",
        "cat /proc/interrupts | head -10",
    ]

    for cmd in commands:
        print(f">>> {cmd}")
        result = send_command(sock, cmd, args.timeout)
        if result:
            print(result)
        print()
        time.sleep(0.5)

    sock.close()
    print("调试示例完成。")
    print("\n在实际 AI 闭环调试中，大模型会：")
    print("  1. 读取上面每条命令的输出")
    print("  2. 分析输出内容，判断设备状态")
    print("  3. 自主决定下一步执行什么命令")
    print("  4. 循环直到问题定位或解决")


if __name__ == "__main__":
    main()
