# 简化版WiFi检测测试脚本

Write-Host "=== WiFi连接状态测试 ==="

try {
    Write-Host "正在获取WiFi接口信息..."
    $interfaces = netsh wlan show interfaces
    
    if ($interfaces) {
        Write-Host "WiFi接口信息:"
        $interfaces | ForEach-Object { Write-Host "  $_" }
        
        # 查找SSID行
        $ssidLines = $interfaces | Select-String "SSID"
        if ($ssidLines) {
            Write-Host "`n找到的SSID信息:"
            $ssidLines | ForEach-Object { 
                Write-Host "  $($_.ToString())"
                if ($_.ToString().Contains(":")) {
                    $ssid = $_.ToString().Split(":")[1].Trim()
                    Write-Host "  解析出的SSID: '$ssid'"
                }
            }
        } else {
            Write-Host "未找到SSID信息"
        }
        
        # 查找状态行
        $stateLines = $interfaces | Select-String "State"
        if ($stateLines) {
            Write-Host "`n找到的状态信息:"
            $stateLines | ForEach-Object { Write-Host "  $($_.ToString())" }
        }
        
    } else {
        Write-Host "无法获取WiFi接口信息"
    }
    
} catch {
    Write-Host "错误: $($_.Exception.Message)"
}

Write-Host "`n=== 测试完成 ==="