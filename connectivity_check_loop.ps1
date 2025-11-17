# Devices Connectivity Checking
# =============================



# Configuration
# =============

# Log saving path
$logPath = "C:\Connectivity Check Status"

# Repeat interval
$intervalHours = 6

# Devices list with IP Addresses
$targets = @(
    @{ Name = "ADDS Server"; IP = "192.168.0.1" }
    @{ Name = "Radius Server"; IP = "192.168.0.2" }
    @{ Name = "Azure FileShare"; IP = "192.168.0.3" }
    @{ Name = "Synology RackStation"; IP = "192.168.0.4" }
    @{ Name = "WLAN Controller"; IP = "192.168.0.5" }
    @{ Name = "CCTV-NVR"; IP = "192.168.0.6" }
    @{ Name = "Google DNS"; IP = "8.8.8.8" }
)



# Connection checking loop forever
# ================================


# Create destination folder
if (-not (Test-Path $logPath)) {
    New-Item -ItemType Directory -Path $logPath | Out-Null
}


while ($true) {

    # Generate timestamp and filename
    $timestamp = Get-Date -Format "yyyy-MM-dd_HHmmss"
    $logFile = Join-Path $logPath "Connectivity_Status_$timestamp.txt"

    # Write log file header
    "Connectivity Status Log - $timestamp" | Out-File $logFile
    "___________________________________________`n" | Out-File $logFile -Append

    $hasFailure = $false

    # Test connectivity 
    foreach ($target in $targets) {
        $result = Test-NetConnection -ComputerName $target.IP -WarningAction SilentlyContinue
        $status = if ($result.PingSucceeded) { "Online ✔️" } else { "Unreachable ❌" }
        if (-not $result.PingSucceeded) { $hasFailure = $true }

        # Write result to log
        Add-Content $logFile "[$($target.Name)] $($target.IP) : $status"
        Add-Content $logFile ("Tested at: " + (Get-Date -Format "HH:mm:ss"))
        Add-Content $logFile "-------------------------------------------"
    }

    # If any failed, open the log file
    if ($hasFailure) {
        Start-Sleep -Seconds 1
        Start-Process notepad.exe $logFile
    }

    # Wait for next loop    
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Tests completed. Next check in $intervalHours hours..."
    Start-Sleep -Seconds (3600 * $intervalHours)
}
