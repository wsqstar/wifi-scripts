param(
    [int]$CheckInterval = 60,
    [int]$DisconnectThreshold = 600
)

function Write-Log {
    param([string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Write-Host "[$timestamp] $Message"
}

# 检查当前网络连接类型
function Get-NetworkConnectionType {
    try {
        # 首先检查是否有活跃的WiFi连接
        $wifiAdapters = Get-NetAdapter | Where-Object { 
            ($_.InterfaceDescription -like "*Wireless*" -or $_.Name -like "*Wi-Fi*") -and 
            $_.Status -eq "Up" 
        }
        
        if ($wifiAdapters.Count -gt 0) {
            # 检查WiFi是否连接到HKUSTGZ
            $wifiStatus = Get-WiFiStatus
            if ($wifiStatus.Connected) {
                return "WiFi-HKUSTGZ"
            } else {
                return "WiFi-Other"
            }
        }
        
        # 检查有线连接
        $ethernetAdapters = Get-NetAdapter | Where-Object { 
            ($_.InterfaceDescription -like "*Ethernet*" -or $_.InterfaceType -eq 6) -and 
            $_.Status -eq "Up" 
        }
        
        if ($ethernetAdapters.Count -gt 0) {
            return "Ethernet"
        }
        
        # 检查默认路由
        $routes = Get-NetRoute -DestinationPrefix "0.0.0.0/0" | Sort-Object RouteMetric | Select-Object -First 1
        if ($routes) {
            $interface = Get-NetAdapter -InterfaceIndex $routes.InterfaceIndex -ErrorAction SilentlyContinue
            if ($interface) {
                if ($interface.InterfaceDescription -like "*Wireless*" -or $interface.Name -like "*Wi-Fi*") {
                    $wifiStatus = Get-WiFiStatus
                    if ($wifiStatus.Connected) {
                        return "WiFi-HKUSTGZ"
                    } else {
                        return "WiFi-Other"
                    }
                } elseif ($interface.InterfaceDescription -like "*Ethernet*" -or $interface.InterfaceType -eq 6) {
                    return "Ethernet"
                } else {
                    # 对于其他类型的连接（如VPN、隧道等），检查WiFi状态作为备用
                    $wifiStatus = Get-WiFiStatus
                    if ($wifiStatus.Connected) {
                        return "WiFi-HKUSTGZ"
                    } else {
                        return "Other"
                    }
                }
            }
        }
        
        # 最后检查WiFi状态
        $wifiStatus = Get-WiFiStatus
        if ($wifiStatus.Connected) {
            return "WiFi-HKUSTGZ"
        }
        
        return "Unknown"
    } catch {
        Write-Log "Error detecting network type: $($_.Exception.Message)"
        return "Unknown"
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
        Write-Log "Error getting WiFi status: $($_.Exception.Message)"
        return @{
            Connected = $false
            SSID = ""
        }
    }
}

function Test-WiFiAdapter {
    try {
        $adapters = Get-NetAdapter | Where-Object { $_.InterfaceDescription -like "*Wireless*" -or $_.Name -like "*Wi-Fi*" }
        foreach ($adapter in $adapters) {
            if ($adapter.Status -eq "Up") {
                return $true
            }
        }
        return $false
    } catch {
        Write-Log "Error checking WiFi adapter: $($_.Exception.Message)"
        return $false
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

function Start-Monitoring {
    $disconnectStartTime = $null
    $lastNetworkType = ""
    
    Write-Log "WiFi monitoring started"
    Write-Log "Target: HKUSTGZ"
    Write-Log "Check interval: $CheckInterval seconds"
    Write-Log "Disconnect threshold: $DisconnectThreshold seconds"
    
    while ($true) {
        try {
            # 检查当前网络连接类型
            $currentNetworkType = Get-NetworkConnectionType
            
            # 只有在网络类型发生变化时才记录
            if ($currentNetworkType -ne $lastNetworkType) {
                Write-Log "Network type changed to: $currentNetworkType"
                $lastNetworkType = $currentNetworkType
            }
            
            # 只有当WiFi是主要连接且连接到HKUSTGZ时才监控
            if ($currentNetworkType -eq "WiFi-HKUSTGZ") {
                $status = Get-WiFiStatus
                
                if ($status.Connected) {
                    $disconnectStartTime = $null
                    Write-Log "Connected to HKUSTGZ (WiFi active)"
                } else {
                    if ($null -eq $disconnectStartTime) {
                        $disconnectStartTime = Get-Date
                        Write-Log "WiFi disconnection from HKUSTGZ detected"
                    } else {
                        $duration = (Get-Date) - $disconnectStartTime
                        $seconds = [math]::Round($duration.TotalSeconds)
                        Write-Log "Disconnected from HKUSTGZ for $seconds seconds"
                        
                        if ($seconds -ge $DisconnectThreshold) {
                            Write-Log "Reconnection threshold reached for HKUSTGZ"
                            
                            # 尝试重新连接，但不强制启用适配器
                            if (Connect-ToWiFi -SSID "HKUSTGZ") {
                                Write-Log "Reconnection to HKUSTGZ successful"
                                $disconnectStartTime = $null
                            } else {
                                Write-Log "Reconnection to HKUSTGZ failed"
                            }
                        }
                    }
                }
            } else {
                # 当使用其他连接时，重置断开计时器
                $disconnectStartTime = $null
                if ($currentNetworkType -eq "Ethernet") {
                    Write-Log "Using Ethernet connection, monitoring paused"
                } elseif ($currentNetworkType -eq "WiFi-Other") {
                    Write-Log "Using WiFi but not connected to HKUSTGZ, monitoring paused"
                } else {
                    Write-Log "Using $currentNetworkType connection, monitoring paused"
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
    Write-Log "WiFi Auto Reconnect Monitor (Safe Mode)"
    Write-Log "=================================="
    
    $admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $admin) {
        Write-Log "Warning: Administrator privileges recommended"
    }
    
    # 显示初始网络状态
    $initialNetworkType = Get-NetworkConnectionType
    Write-Log "Initial network type: $initialNetworkType"
    
    Start-Monitoring
    
} catch {
    Write-Log "Script error: $($_.Exception.Message)"
    exit 1
}