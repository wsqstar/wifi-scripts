# 网络类型检测测试脚本
Write-Host "=== Network Connection Type Detection Test ==="

try {
    Write-Host "Testing route-based detection:"
    $routes = Get-NetRoute -DestinationPrefix "0.0.0.0/0" | Sort-Object RouteMetric | Select-Object -First 1
    if ($routes) {
        Write-Host "Default route found:"
        Write-Host "  Interface Index: $($routes.InterfaceIndex)"
        Write-Host "  Route Metric: $($routes.RouteMetric)"
        
        $interface = Get-NetAdapter -InterfaceIndex $routes.InterfaceIndex -ErrorAction SilentlyContinue
        if ($interface) {
            Write-Host "Interface details:"
            Write-Host "  Name: $($interface.Name)"
            Write-Host "  Interface Description: $($interface.InterfaceDescription)"
            Write-Host "  Interface Type: $($interface.InterfaceType)"
            Write-Host "  Status: $($interface.Status)"
            
            # 判断连接类型
            if ($interface.InterfaceDescription -like "*Wireless*" -or $interface.Name -like "*Wi-Fi*") {
                Write-Host "Detected connection type: WiFi"
            } elseif ($interface.InterfaceDescription -like "*Ethernet*" -or $interface.InterfaceType -eq 6) {
                Write-Host "Detected connection type: Ethernet"
            } else {
                Write-Host "Detected connection type: Other"
            }
        } else {
            Write-Host "Could not get interface details"
        }
    } else {
        Write-Host "No default route found"
    }
    
    Write-Host "`nTesting adapter-based detection:"
    $adapters = Get-NetAdapter | Where-Object {$_.Status -eq "Up"}
    Write-Host "Active adapters:"
    foreach ($adapter in $adapters) {
        Write-Host "  - $($adapter.Name) ($($adapter.InterfaceDescription))"
    }
    
} catch {
    Write-Host "Error: $($_.Exception.Message)"
}

Write-Host "`n=== Test Complete ==="