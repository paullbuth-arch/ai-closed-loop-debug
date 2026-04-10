# ESP32 串口透传固件

此目录应放置预编译的 ESP32 串口透传固件：`esp32-serial-bridge.bin`

## 获取方式

由于预编译二进制因 WiFi 配置不同而不同，你需要自行编译：

### 方式一：Arduino IDE（推荐）

1. 打开 Arduino IDE，选择 ESP32 开发板
2. 复制 `docs/embedded-devices/esp32-burn-debug.md` 中的透传固件源码
3. 修改 WiFi 名称和密码
4. 编译：项目 → 导出已编译的二进制文件
5. 将输出的 `.bin` 文件重命名为 `esp32-serial-bridge.bin` 放到本目录

### 方式二：Arduino CLI

```bash
# 将透传源码保存为 esp32_bridge.ino，修改 WiFi 信息后：
arduino-cli compile --fqbn esp32:esp32:esp32 esp32_bridge
arduino-cli upload --fqbn esp32:esp32:esp32 --port /dev/ttyUSB0 esp32_bridge
```

## 跳过预编译固件

也可以直接用一键烧录脚本（会自动检测固件是否存在并提示编译方式）：

```bash
bash scripts/linux/esp32-burn.sh /dev/ttyUSB0 YourWiFi YourPassword
```
