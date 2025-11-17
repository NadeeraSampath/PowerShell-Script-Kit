# Duration Program stays open (in minutes)
$ProgramOpenDurationMinutes = 60

# Number of times the entire cycle (Open -> Close -> Break) should repeat
$RepeatCount = 10

# Duration of the break/wait time between cycles (in seconds)
$BreakDurationSeconds = 10

# Name of the Program executable process
$ProgramProcessName = "C:\Program Files\Microsoft Office\root\Office16\OUTLOOK.EXE"

# Convert the open duration to total seconds for Start-Sleep command
$ProgramOpenDurationSeconds = $ProgramOpenDurationMinutes * 60


Write-Host "--- Program Automation Script Started ---" -ForegroundColor Cyan

# Loop for the defined number of repetitions
for ($i = 1; $i -le $RepeatCount; $i++) {

    Write-Host "`n[Cycle $i of $RepeatCount] Started Program..."

    # 1. Open Program
    Start-Process -FilePath "$ProgramProcessName" -ErrorAction Stop

    # 2. Wait for the defined open duration (60 minutes)
    #Start-Sleep -Seconds $ProgramOpenDurationSeconds
    for ($j = $ProgramOpenDurationSeconds; $j -ge 0; $j--) {
        Write-Host "$j" -NoNewline
        Start-Sleep -Seconds 1
        Write-Host "`r" -NoNewline  # Carriage return to overwrite the line
    }

    # 3. Close the Program app
    Stop-Process -ProcessName Outlook -Force # Process name of the program

    # 4. Take a break
    #Start-Sleep -Seconds $BreakDurationSeconds
    for ($k = $BreakDurationSeconds; $k -ge 0; $k--) {
        Write-Host "$k" -NoNewline
        Start-Sleep -Seconds 1
        Write-Host "`r" -NoNewline  # Carriage return to overwrite the line
    }

}

Write-Host "`n--- Script Finished. All $RepeatCount cycles completed! ---"
