# 故障排查手册

> 作者：Seeed

按报错关键词检索，快速定位问题。

---

## 串口相关

### `/dev/ttyUSB0: Permission denied`

```bash
# 原因：当前用户无串口访问权限
sudo usermod -aG dialout $USER
# 重新登录生效

# 临时解决
sudo chmod 666 /dev/ttyUSB0
```

### `ttyUSB0` 不出现

```bash
# 1. 检查 USB 设备是否识别
lsusb

# 2. 手动加载驱动
sudo modprobe cp210x    # 或 ch341 / ftdi_sio / pl2303

# 3. 检查内核日志
dmesg | tail -20

# 4. USB 线问题：换一根数据线（有些线只能充电）
```

### 串口输出乱码

```bash
# 原因：波特率不匹配
# 波特率在 ser2net 配置中设置（设备端），不是在 socat TCP 连接端
# 修改 configs/ser2net/ser2net-v4.yaml 中的 115200n81 参数
# 常见波特率：9600, 57600, 115200, 1500000

# 修改 ser2net 配置后重启
sudo systemctl restart ser2net
```

### 串口无输出

```
1. 检查 TX/RX 是否接反（TX→RX, RX→TX）
2. 检查 GND 是否连接
3. 检查电平（3.3V vs 5V）
4. 设备可能未启动——检查供电
5. 波特率可能不对——尝试常见值
```

---

## FRP 相关

### `login to the server failed: authorization failed`

```ini
# frpc.toml 和 frps.toml 的 auth.token 必须一致
# frps.toml
auth.token = "your_token"
# frpc.toml
auth.token = "your_token"
```

### FRP 连接成功但 TCP 不通

```bash
# 1. 检查防火墙（服务器端）
sudo ufw allow 6000/tcp     # 开放映射端口
sudo ufw allow 7000/tcp     # 开放控制端口

# 2. 检查 ser2net 是否运行
sudo systemctl status ser2net

# 3. 本地测试串口转 TCP
socat - TCP:127.0.0.1:6000  # 在设备端本地测试
```

### FRP 端口被占用

```bash
# 查看端口占用
sudo ss -tlnp | grep 6000

# 修改 frps.toml 中的 bindPort 或 remotePort
```

---

## USBIP 相关

### `usbip: command not found`

```bash
sudo apt install linux-tools-generic linux-tools-$(uname -r)
# 或
sudo apt install usbip
```

### `usbip bind: error`

```bash
# 1. 确认内核模块加载
lsmod | grep usbip

# 2. 确认设备未被其他驱动占用
usbip list -l

# 3. 先 unbind 再 bind
sudo usbip unbind -b <busid>
sudo usbip bind -b <busid>
```

### USBIP 连接后设备不稳定

```
1. 检查网络延迟（ping 远程端）
2. USBIP 对延迟敏感，建议延迟 < 50ms
3. 避免通过 VPN / 多层 NAT
4. 尝试降低 JTAG/SWD 时钟频率
```

---

## ADB 相关

### `adb: command not found`

```bash
# Linux
sudo apt install android-tools-adb
# 或使用仓库内置
export PATH=$PATH:$(pwd)/tools/binaries/adb/platform-tools

# Windows：添加 platform-tools 到 PATH
```

### `adb devices` 显示 `unauthorized`

```
1. 设备屏幕上点击"允许 USB 调试"
2. 勾选"始终允许"
3. 如果无屏幕：重新插拔 USB，通过串口先确认 adbd 正常
```

### `adb devices` 显示 `no permissions`

```bash
# Linux udev 规则未配置
sudo cp configs/udev/51-android.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules && sudo udevadm trigger

# 或临时
adb kill-server && sudo adb start-server
```

### `adb connect` 失败

```bash
# 1. 确认设备端已开启 TCP 模式
adb shell getprop service.adb.tcp.port
# 应返回 5555

# 2. 检查网络连通性
ping <设备IP>
nc -zv <设备IP> 5555

# 3. 重启 adbd
adb shell stop adbd && adb shell start adbd
```

---

## SSH 相关

### `Permission denied (publickey)`

```bash
# 1. 确认公钥已推送
ssh-copy-id root@<IP>

# 2. Dropbear 设备检查 authorized_keys 位置
ssh root@<IP> 'cat /etc/dropbear/authorized_keys'

# 3. 检查权限
# 设备端
chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys
```

### `Connection refused`

```bash
# 1. 检查 sshd 是否运行
# 设备端
netstat -tlnp | grep :22

# 2. 检查防火墙
iptables -L -n | grep 22

# 3. 检查 sshd 配置
cat /etc/ssh/sshd_config | grep -i listen
```

### `Connection timed out`

```
1. 检查 IP 是否正确
2. 检查是否同一网段
3. 跨网络需要 FRP / VPN
4. 设备可能未启动或网络未连接
```

---

## OpenOCD 相关

### `Error: libusb_open() failed`

```bash
# 权限问题
sudo cp configs/udev/49-stlinkv2.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules && sudo udevadm trigger

# 或临时
sudo openocd -f configs/openocd/openocd.cfg
```

### `Error: target not examined`

```
1. 检查 SWD/JTAG 接线（SWDIO/SWCLK/GND）
2. 检查目标 MCU 是否供电
3. 降低 JTAG 时钟频率
4. 确认 openocd.cfg 中 target 配置匹配 MCU 型号
```

---

## 通用排查思路

```
1. 物理层：线接对了没？供电正常不？
2. 驱动层：设备识别了没？lsusb / ls /dev/ttyUSB*
3. 网络层：通了没？ping / nc -zv
4. 服务层：跑了没？systemctl status / netstat
5. 权限层：有权限没？dialout 组 / udev 规则 / sudo
```
