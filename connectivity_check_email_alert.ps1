# ===============================================
# Servers Connectivity Check and Send Email Alert
# ===============================================


# Log saving path
$logPath = "C:\Connectivity Check Status"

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

# Email Settings (Gmail)
$smtpServer   = "smtp.gmail.com"
$smtpPort     = 587
$fromEmail    = "sender@gmail.com"
$toEmail      = "receiver1@mail.any"
$ccEmail      = @("receiver2@mail.any", "receiver3@mail.any")
$emailSubject = "Alert - Servers Connectivity Issue"
$emailUser    = "sender@gmail.com"
$emailPass    = "" # app password for Gmail (Ex:"qwer tyui asdf ghjk")


# Generate timestamp and filename
$timestamp = Get-Date -Format "yyyy-MM-dd_HHmmss"
$logFile = Join-Path $logPath "Connectivity_Status_$timestamp.txt"

# Create destination folder
if (-not (Test-Path $logPath)) {
    New-Item -ItemType Directory -Path $logPath | Out-Null
}

# Write log file header
"Connectivity Status Log - $timestamp" | Out-File $logFile
"___________________________________________`n" | Out-File $logFile -Append

# No failure at the begining
$hasFailure = $false

# Failure report for mailing
$failureReport = @()

# Test connectivity and write logs
foreach ($target in $targets) {
    
    $result = Test-NetConnection -ComputerName $target.IP -WarningAction SilentlyContinue

    $status = if ($result.PingSucceeded) { "Online ✅" } else { "Offline ❌" }
        
    # If failure occurs
    if (-not $result.PingSucceeded) {
       $hasFailure = $true
       $failureReport += "$($target.Name) ($($target.IP)) is Offline. " 
    }
      
    # Write result to log
    Add-Content $logFile "[$($target.Name)] $($target.IP) : $status"
}


# Send a mail if there is a failure
if ($hasFailure) {

   # Send Email Alert
   try {
   $body = @"
Servers connectivity failed at $timestamp. The following devices were unreachable:
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - `n
$($failureReport -join "`n")

*Full log file is  attached. This is an automated alert.
"@

    $securePass = ConvertTo-SecureString $emailPass -AsPlainText -Force
    $cred = New-Object System.Management.Automation.PSCredential ($emailUser, $securePass)

    Send-MailMessage -From $fromEmail -To $toEmail -Cc $ccEmail -Subject $emailSubject `
         -Body $body -SmtpServer $smtpServer -Port $smtpPort `
         -UseSsl -Credential $cred -Attachments $logFile

         Add-Content $logFile "`n"
         Add-Content $logFile "[$(Get-Date -Format 'HH:mm:ss')] Email alert sent successfully."
         Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Email alert sent successfully."
    }
    catch {
         Add-Content $logFile "`n"
         Add-Content $logFile "[$(Get-Date -Format 'HH:mm:ss')] ERROR: Failed to send email. $_"
         Write-Host "[$(Get-Date -Format 'HH:mm:ss')] ERROR: Failed to send email. $_"
    }
}

# Open the log file
Start-Sleep -Seconds 1
Start-Process notepad.exe $logFile