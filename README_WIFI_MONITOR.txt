# WiFi 自动重连脚本使用说明

## 文件列表
- `wifi_auto_reconnect.ps1` - 主监控脚本
- `run_wifi_monitor.bat` - Windows批处理启动文件
- `wifi_config.ps1` - 配置文件（可选）
- `wifi_test.ps1` - 测试脚本

## 功能特性
- 实时监控WiFi连接状态
- 检测到HKUSTGZ网络断开超过设定时间后自动重连
- 自动检测并启用WiFi适配器（如需要）
- 详细的日志输出
- 可自定义检测间隔和断开阈值

## 使用方法

### 方法1：直接运行PowerShell脚本
```powershell
powershell -ExecutionPolicy Bypass -File "wifi_auto_reconnect.ps1"
```

### 方法2：使用批处理文件
双击运行 `run_wifi_monitor.bat`

### 方法3：带自定义参数运行
```powershell
powershell -ExecutionPolicy Bypass -File "wifi_auto_reconnect.ps1" -CheckInterval 30 -DisconnectThreshold 600
```

## 参数说明
- `CheckInterval`：检测间隔（秒），默认60秒
- `DisconnectThreshold`：断开连接阈值（秒），默认600秒（10分钟）

## 默认设置
- 目标网络：HKUSTGZ
- 检测间隔：60秒
- 断开阈值：600秒（10分钟）

## 运行要求
- Windows操作系统
- PowerShell 3.0或更高版本
- 建议以管理员身份运行以获得完整功能
- 系统需支持WiFi功能

## 日志输出示例
```
[2026-02-13 09:27:11] ==================================
[2026-02-13 09:27:11] WiFi Auto Reconnect Monitor
[2026-02-13 09:27:11] ==================================
[2026-02-13 09:27:11] Warning: Administrator privileges recommended
[2026-02-13 09:27:11] WiFi monitoring started
[2026-02-13 09:27:11] Target: HKUSTGZ
[2026-02-13 09:27:11] Check interval: 15 seconds
[2026-02-13 09:27:11] Disconnect threshold: 45 seconds
[2026-02-13 09:27:11] Connected to HKUSTGZ
[2026-02-13 09:27:26] Connected to HKUSTGZ
```

## 故障排除
1. 如果遇到执行策略错误，请使用 `-ExecutionPolicy Bypass` 参数
2. 如果功能受限，请以管理员身份运行
3. 确保系统WiFi服务正常运行
4. 检查HKUSTGZ网络是否在已保存的网络列表中

## 注意事项
- 脚本会持续运行直到手动停止
- 按Ctrl+C可以停止脚本执行
- 建议在稳定的网络环境中使用