param(
    [int]$CheckInterval = 60,
    [int]$DisconnectThreshold = 600
)

function Write-Log {
    param([string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Write-Host "[$timestamp] $Message"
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

function Enable-WiFi {
    try {
        $adapters = Get-NetAdapter | Where-Object { $_.InterfaceDescription -like "*Wireless*" -or $_.Name -like "*Wi-Fi*" }
        foreach ($adapter in $adapters) {
            Enable-NetAdapter -Name $adapter.Name -Confirm:$false
            Write-Log "Enabled WiFi adapter: $($adapter.Name)"
        }
        Start-Sleep -Seconds 3
        return $true
    } catch {
        Write-Log "Error enabling WiFi adapter: $($_.Exception.Message)"
        return $false
    }
}

function Connect-ToWiFi {
    param([string]$SSID)
    try {
        Write-Log "Connecting to WiFi: $SSID"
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
    
    Write-Log "WiFi monitoring started"
    Write-Log "Target: HKUSTGZ"
    Write-Log "Check interval: $CheckInterval seconds"
    Write-Log "Disconnect threshold: $DisconnectThreshold seconds"
    
    while ($true) {
        try {
            $status = Get-WiFiStatus
            
            if ($status.Connected) {
                $disconnectStartTime = $null
                Write-Log "Connected to HKUSTGZ"
            } else {
                if ($null -eq $disconnectStartTime) {
                    $disconnectStartTime = Get-Date
                    Write-Log "WiFi disconnection detected"
                } else {
                    $duration = (Get-Date) - $disconnectStartTime
                    $seconds = [math]::Round($duration.TotalSeconds)
                    Write-Log "Disconnected for $seconds seconds"
                    
                    if ($seconds -ge $DisconnectThreshold) {
                        Write-Log "Reconnection threshold reached"
                        
                        if (-not (Test-WiFiAdapter)) {
                            Write-Log "Enabling WiFi adapter"
                            if (-not (Enable-WiFi)) {
                                Write-Log "Failed to enable WiFi adapter"
                                continue
                            }
                        }
                        
                        if (Connect-ToWiFi -SSID "HKUSTGZ") {
                            Write-Log "Reconnection successful"
                            $disconnectStartTime = $null
                        } else {
                            Write-Log "Reconnection failed"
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
    Write-Log "WiFi Auto Reconnect Monitor"
    Write-Log "=================================="
    
    $admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $admin) {
        Write-Log "Warning: Administrator privileges recommended"
    }
    
    Start-Monitoring
    
} catch {
    Write-Log "Script error: $($_.Exception.Message)"
    exit 1
}