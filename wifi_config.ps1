# WiFi 自动重连配置文件

# 目标WiFi网络名称
$TargetSSID = "HKUSTGZ"

# 检测间隔（秒）- 默认60秒检测一次
$CheckInterval = 60

# 断开连接阈值（秒）- 默认600秒（10分钟）
$DisconnectThreshold = 600

# 是否启用详细日志输出
$VerboseLogging = $true

# 日志文件路径（留空则不记录到文件）
$LogFilePath = ""

# 最大重连尝试次数
$MaxRetryAttempts = 10

# 重连间隔（秒）
$RetryInterval = 30