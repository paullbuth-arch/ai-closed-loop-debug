# 全平台 USB / 串口驱动安装指南

> 作者：Seeed

本文汇总所有方案可能需要的驱动，按芯片型号分类。

## USB 转串口驱动

### CP210x（Silicon Labs）

常见于：ESP32 开发板、各类 USB 转串口模块

| 平台 | 安装方式 |
|------|---------|
| Linux | 内核自带 (`cp210x`)，无需安装 |
| macOS | 内核自带，无需安装 |
| Windows | [下载 VCP 驱动](https://www.silabs.com/developers/usb-to-uart-bridge-vcp-drivers) |

### CH340 / CH341（南京沁恒）

常见于：Arduino 兼容板、廉价 USB 转串口模块

| 平台 | 安装方式 |
|------|---------|
| Linux | 内核自带 (`ch341`)，无需安装 |
| macOS | [下载 CH341SER MAC](http://www.wch.cn/downloads/CH341SER_MAC_ZIP.html) |
| Windows | [下载 CH341SER EXE](http://www.wch.cn/downloads/CH341SER_EXE.html) |

### FT232（FTDI）

常见于：高品质 USB 转串口线、工业设备

| 平台 | 安装方式 |
|------|---------|
| Linux | 内核自带 (`ftdi_sio`)，无需安装 |
| macOS | [下载 VCP 驱动](https://ftdichip.com/drivers/vcp-drivers/) |
| Windows | [下载 VCP 驱动](https://ftdichip.com/drivers/vcp-drivers/) |

### PL2303（Prolific）

常见于：旧式 USB 转串口线

| 平台 | 安装方式 |
|------|---------|
| Linux | 内核自带 (`pl2303`)，无需安装 |
| macOS | [下载 PL2303 MAC](https://www.prolific.com.tw/US/ShowProduct.aspx?p_id=229&pcid=41) |
| Windows | [下载 PL2303 Windows](https://www.prolific.com.tw/US/ShowProduct.aspx?p_id=225&pcid=41) |

## Linux 验证方法

```bash
# 查看已识别的 USB 串口设备
ls /dev/ttyUSB* /dev/ttyACM*

# 查看内核识别日志
dmesg | grep -i "tty\|usb.*serial\|cp210x\|ch341\|ftdi"

# 查看详细设备信息
udevadm info -a -n /dev/ttyUSB0

# 权限问题（普通用户无法访问）
sudo usermod -aG dialout $USER
# 重新登录后生效
```

## 调试器驱动

### ST-Link

| 平台 | 安装方式 |
|------|---------|
| Linux | 内核自带 (`cdc_acm`) + udev 规则 |
| Windows | [ST-LINK 驱动](https://www.st.com/en/development-tools/stsw-link009.html) |

```bash
# Linux udev 规则（免 sudo）
wget -O /tmp/49-stlinkv2.rules \
    https://raw.githubusercontent.com/stlink-org/stlink/master/config/udev/rules.d/49-stlinkv2.rules
sudo cp /tmp/49-stlinkv2.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules && sudo udevadm trigger
```

### J-Link

| 平台 | 安装方式 |
|------|---------|
| Linux | [J-Link Software Pack](https://www.segger.com/downloads/jlink/) |
| Windows | 同上 |
| macOS | 同上 |

```bash
# Linux 安装
sudo dpkg -i JLink_Linux_V*.deb
```

### DAPLink / CMSIS-DAP

| 平台 | 安装方式 |
|------|---------|
| Linux | 免驱（`hid-generic`） |
| Windows | 免驱（Win10+） |
| macOS | 免驱 |

## ADB USB 驱动（Windows）

| 厂商 | 驱动 | 适用芯片 |
|------|------|---------|
| Google | [SDK USB Driver](https://developer.android.com/studio/run/win-usb) | Pixel / Nexus |
| 全志 | PhoenixSuit 自带驱动 | V853 / V881 等 |
| 瑞芯微 | [RK USB Driver](https://www.t-firefly.com/doc/download/34.html) | RK3568 / RK3588 |
| NXP | [NXP USB Driver](https://www.nxp.com/) | i.MX 系列 |

Linux 不需要额外驱动。udev 规则见 `configs/udev/51-android.rules`。

## USBIP 驱动

```bash
# Linux（内核模块）
sudo modprobe usbip-core usbip-host   # Server 端
sudo modprobe vhci-hcd                # Client 端

# 开机自动加载
echo -e "usbip-core\nusbip-host\nvhci-hcd" | sudo tee /etc/modules-load.d/usbip.conf
```

> 注意：USBIP Server 端仅支持 Linux。Windows 只能做 Client。
