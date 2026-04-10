#!/usr/bin/env python3
"""
远程 GDB 调试示例
作者：Seeed

演示 AI Agent 如何通过 GDB MI 接口实现硬件级闭环调试。
前提：OpenOCD 已在本地运行，监听 TCP 3333。

用法：
    python gdb-debug-demo.py --elf build/firmware.elf
"""

from __future__ import annotations

import subprocess
import sys
import argparse
import re


def gdb_mi_command(gdb_path: str, elf_path: str, commands: list[str]) -> list[dict]:
    """通过 GDB MI 接口执行一系列命令，返回结果"""
    cmd_list = [gdb_path, "--interpreter=mi", "--batch"]
    for cmd in commands:
        cmd_list.extend(["-ex", cmd])
    cmd_list.append(elf_path)

    try:
        result = subprocess.run(
            cmd_list,
            capture_output=True,
            text=True,
            timeout=30
        )
        return parse_mi_output(result.stdout)
    except subprocess.TimeoutExpired:
        return [{"type": "error", "data": "GDB 执行超时"}]
    except FileNotFoundError:
        return [{"type": "error", "data": f"GDB 未找到：{gdb_path}"}]


def parse_mi_output(output: str) -> list[dict]:
    """解析 GDB MI 输出"""
    results = []
    for line in output.strip().splitlines():
        if line.startswith("^"):
            # 结果记录
            results.append({"type": "result", "data": line})
        elif line.startswith("~"):
            # 控制台输出
            text = line[1:].strip('"').replace("\\n", "\n").replace("\\t", "\t")
            results.append({"type": "console", "data": text})
        elif line.startswith("*"):
            # 异步执行状态
            results.append({"type": "exec", "data": line})
        elif line.startswith("="):
            # 状态变化
            results.append({"type": "notify", "data": line})
    return results


def main():
    parser = argparse.ArgumentParser(description="远程 GDB 调试示例 (Seeed)")
    parser.add_argument("--elf", required=True, help="固件 ELF 文件路径")
    parser.add_argument("--gdb", default="arm-none-eabi-gdb", help="GDB 路径")
    parser.add_argument("--port", default="3333", help="GDB 远程端口")
    args = parser.parse_args()

    print(f"ELF: {args.elf}")
    print(f"GDB: {args.gdb}")
    print()

    # === AI 闭环 GDB 调试示例 ===
    # 模拟 AI Agent 自主进行 crash 分析

    print("=" * 50)
    print("阶段 1：连接目标 + 加载固件")
    print("=" * 50)

    commands_phase1 = [
        f"target remote :{args.port}",
        "load",
    ]

    results = gdb_mi_command(args.gdb, args.elf, commands_phase1)
    for r in results:
        if r["type"] == "console":
            print(r["data"])

    print()
    print("=" * 50)
    print("阶段 2：设断点 + 运行（模拟 crash 分析）")
    print("=" * 50)

    commands_phase2 = [
        "break HardFault_Handler",
        "break main",
        "continue",
    ]

    # 注意：如果目标没运行，continue 会阻塞
    # 这里只演示命令发送，实际使用需要异步处理
    print("AI 会发送以下命令：")
    for cmd in commands_phase2:
        print(f"  (gdb) {cmd}")

    print()
    print("=" * 50)
    print("阶段 3：读取寄存器（crash 后分析）")
    print("=" * 50)

    commands_phase3 = [
        "info registers",
        "backtrace",
    ]

    results = gdb_mi_command(args.gdb, args.elf, [
        f"target remote :{args.port}",
        "info registers",
    ])

    for r in results:
        if r["type"] == "console":
            print(r["data"])

    print()
    print("=" * 50)
    print("AI 闭环分析流程：")
    print("=" * 50)
    print("""
在实际 AI 闭环调试中，大模型会：

1. 读取 PC/LR 寄存器值
2. 对照 ELF 文件的符号表，定位 crash 地址对应的函数
3. 读取 backtrace，分析调用链
4. 读取相关内存/变量值
5. 自动定位 bug 原因并报告

例如：
  PC = 0x08001234 → main.c:42 (null pointer dereference)
  AI 报告：在 main.c 第 42 行，指针 ptr 为 NULL 时被解引用
    """)


if __name__ == "__main__":
    main()
