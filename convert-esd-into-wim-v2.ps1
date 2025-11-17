Clear-Host
Write-Host "CONVERT .esd INTO .wim" -ForegroundColor Cyan
Write-Host "----------------------" -ForegroundColor Cyan

# Source path (the location of install.esd file)
$sourcePath = "J:\sources\install.esd"

# Destination path (the location where install.wim file be saved)
$destinationPath = "C:\WinImages\"

# Get all available images and find max index
$images = Get-WindowsImage -ImagePath $sourcePath
$maxIndex = ($images | Measure-Object -Property ImageIndex -Maximum).Maximum


# Check destination folder exists, otherwise create it
if (-not (Test-Path $destinationPath)) {
    New-Item -ItemType Directory -Path $destinationPath | Out-Null
}

# Show image index of each windows versions
Get-WindowsImage -ImagePath $sourcePath
Write-Host ""

# Get user inputs on what they need
do {
    $rawInput = Read-Host "Enter all ImageIndexes you need separated by commas (no spaces)"
    if ([string]::IsNullOrWhiteSpace($rawInput)) {
        Write-Host "Terminated.You must enter at least one index." -ForegroundColor Red
        #continue
        Exit
    }

    $inputIndexArray = @()
    $isValid = $true

    foreach ($item in ($rawInput -split ',')) {
        if ($item -match '^\d+$') {
            $num = [int]$item
            if ($num -ge 1 -and $num -le $maxIndex) {
                $inputIndexArray += $num
            } else {
                Write-Host "'$num' is out of range. Valid range: 1 to $maxIndex" -ForegroundColor Yellow
                $isValid = $false
            }
        } else {
            Write-Host "'$item' is not a valid number." -ForegroundColor Yellow
            $isValid = $false
        }
    }
} until ($isValid -and $inputIndexArray.Count -gt 0)



# $inputIndexArray = Read-Host "Enter all ImageIndexes you need separated by commas. No spaces. " | ForEach-Object { $_ -split ',' }
$inputIndexArray = (Read-Host "Enter all ImageIndexes you need separated by commas. No spaces. ") -split ',' | ForEach-Object { [int]$_ } 
Write-Host "$inputIndexArray"

# Export into a file
foreach ($index in $inputIndexArray) {
    Write-Host "Exporting image for SourceIndex $index ..." 
    try {
    Export-WindowsImage -SourceImagePath $sourcePath -SourceIndex $index -DestinationImagePath "$destinationPath\install.wim" -Compress Maximum -CheckIntegrity
    Write-Host "Export complete for selected indexes." -ForegroundColor Green
    }
    catch {
    Write-Host "Failed to export SourceIndex $index. Error: $($_.Exception.Message)" -ForegroundColor Red
    }
}

