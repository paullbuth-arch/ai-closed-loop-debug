# USBIP 驱动

作者：Seeed

## Linux

USBIP 是 Linux 内核模块，无需额外下载：

```bash
sudo modprobe usbip-core usbip-host   # Server 端
sudo modprobe vhci-hcd                # Client 端
```

工具安装：
```bash
sudo apt install usbip
```

## Windows

USBIP Server 仅支持 Linux。Windows 只能做 Client。

Windows USBIP Client：
- https://github.com/cezanne/usbip-win/releases

推荐替代：使用 WSL2 运行 USBIP。
