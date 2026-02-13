# 简单WiFi监控脚本 - 基于网络连通性检测
param(
    [int]$CheckInterval = 60,
    [int]$DisconnectThreshold = 600
)

function Write-Log {
    param([string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Write-Host "[$timestamp] $Message"
}

function Test-NetworkConnectivity {
    try {
        # 多种方法测试网络连通性
        # 方法1: 使用Test-Connection
        $pingResult = Test-Connection -ComputerName "baidu.com" -Count 1 -Quiet -TimeoutSeconds 5
        if ($pingResult) {
            return $true
        }
        
        # 方法2: 使用传统的ping命令
        $pingOutput = ping baidu.com -n 1 -w 5000 2>$null
        if ($pingOutput -match "TTL") {
            return $true
        }
        
        # 方法3: 尝试DNS解析
        try {
            $dnsResult = [System.Net.Dns]::GetHostEntry("baidu.com")
            if ($dnsResult) {
                return $true
            }
        } catch {
            # DNS解析失败继续尝试其他方法
        }
        
        return $false
    } catch {
        # 最后的备用方法：尝试访问本地网络
        try {
            $localPing = Test-Connection -ComputerName "127.0.0.1" -Count 1 -Quiet
            return $localPing
        } catch {
            return $false
        }
    }
}

function Get-WiFiStatus {
    try {
        $output = netsh wlan show interfaces
        $lines = $output -split "`n"
        
        foreach ($line in $lines) {
            if ($line -match "SSID\s*:\s*(.+)$") {
                $ssid = $matches[1].Trim()
                if ($ssid -eq "HKUSTGZ") {
                    return @{
                        Connected = $true
                        SSID = $ssid
                    }
                }
            }
        }
        
        return @{
            Connected = $false
            SSID = ""
        }
    } catch {
        return @{
            Connected = $false
            SSID = ""
        }
    }
}

function Connect-ToWiFi {
    param([string]$SSID)
    try {
        Write-Log "Attempting to connect to WiFi: $SSID"
        $result = netsh wlan connect name="$SSID"
        if ($result -match "successfully") {
            Write-Log "Connected successfully to $SSID"
            Start-Sleep -Seconds 5
            return $true
        } else {
            Write-Log "Connection failed: $result"
            return $false
        }
    } catch {
        Write-Log "Error connecting to WiFi: $($_.Exception.Message)"
        return $false
    }
}

function Stop-AllWifiProcesses {
    # 安全关闭所有相关的WiFi监控进程
    try {
        $currentPID = $PID
        Get-Process | Where-Object { 
            $_.ProcessName -eq "powershell" -and 
            $_.Id -ne $currentPID -and
            ($_.CommandLine -like "*wifi_auto_reconnect*" -or $_.CommandLine -like "*WiFi监控*")
        } | ForEach-Object {
            Write-Log "Stopping existing WiFi monitor process PID: $($_.Id)"
            Stop-Process -Id $_.Id -Force
        }
    } catch {
        Write-Log "Error stopping processes: $($_.Exception.Message)"
    }
}

function Start-Monitoring {
    $disconnectStartTime = $null
    $lastConnectivity = $true
    
    Write-Log "Simple WiFi monitoring started"
    Write-Log "Target: HKUSTGZ"
    Write-Log "Check interval: $CheckInterval seconds"
    Write-Log "Disconnect threshold: $DisconnectThreshold seconds"
    
    # 先清理可能存在的旧进程
    Stop-AllWifiProcesses
    
    while ($true) {
        try {
            # 检测网络连通性
            $isConnected = Test-NetworkConnectivity
            
            if ($isConnected) {
                # 网络连通正常
                $disconnectStartTime = $null
                if (-not $lastConnectivity) {
                    Write-Log "Network connectivity restored"
                    $lastConnectivity = $true
                }
                
                # 检查是否连接到HKUSTGZ
                $wifiStatus = Get-WiFiStatus
                if ($wifiStatus.Connected) {
                    Write-Log "Network OK - Connected to HKUSTGZ"
                } else {
                    Write-Log "Network OK - Using other connection"
                }
                
            } else {
                # 网络不通
                if ($lastConnectivity) {
                    Write-Log "Network connectivity lost detected"
                    $lastConnectivity = $false
                }
                
                if ($null -eq $disconnectStartTime) {
                    $disconnectStartTime = Get-Date
                    Write-Log "Starting disconnect timer"
                } else {
                    $duration = (Get-Date) - $disconnectStartTime
                    $seconds = [math]::Round($duration.TotalSeconds)
                    Write-Log "Network disconnected for $seconds seconds"
                    
                    # 只有当断开时间超过阈值时才尝试重连
                    if ($seconds -ge $DisconnectThreshold) {
                        Write-Log "Network disconnect threshold reached"
                        
                        # 检查WiFi状态并尝试连接HKUSTGZ
                        $wifiStatus = Get-WiFiStatus
                        if (-not $wifiStatus.Connected) {
                            Write-Log "Attempting to connect to HKUSTGZ"
                            if (Connect-ToWiFi -SSID "HKUSTGZ") {
                                Write-Log "Successfully connected to HKUSTGZ"
                                $disconnectStartTime = $null
                            } else {
                                Write-Log "Failed to connect to HKUSTGZ"
                            }
                        } else {
                            Write-Log "Already connected to HKUSTGZ"
                            $disconnectStartTime = $null
                        }
                    }
                }
            }
            
            Start-Sleep -Seconds $CheckInterval
            
        } catch {
            Write-Log "Monitoring error: $($_.Exception.Message)"
            Start-Sleep -Seconds $CheckInterval
        }
    }
}

try {
    Write-Log "=================================="
    Write-Log "Simple WiFi Auto Reconnect Monitor"
    Write-Log "=================================="
    
    $admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $admin) {
        Write-Log "Warning: Administrator privileges recommended"
    }
    
    # 显示初始状态
    $initialConnectivity = Test-NetworkConnectivity
    Write-Log "Initial network connectivity: $(if($initialConnectivity){'OK'}else{'FAILED'})"
    
    Start-Monitoring
    
} catch {
    Write-Log "Script error: $($_.Exception.Message)"
    exit 1
}