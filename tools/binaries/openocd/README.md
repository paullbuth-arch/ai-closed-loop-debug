# OpenOCD

作者：Seeed

OpenOCD 官方不提供预编译二进制包，需通过以下方式安装：

## Linux

```bash
# Ubuntu / Debian
sudo apt install openocd

# 或从源码编译
git clone https://github.com/openocd-org/openocd.git
cd openocd && ./bootstrap
./configure --enable-stlink --enable-jlink --enable-cmsis-dap
make -j$(nproc) && sudo make install
```

## Windows

下载预编译版本：
- https://github.com/xpack-dev-tools/openocd-xpack/releases
- 下载 `xpack-openocd-*.win-x64.zip`，解压到本目录即可
