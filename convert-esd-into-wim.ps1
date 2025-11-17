Clear-Host
Write-Host "CONVERT .esd INTO .wim" -ForegroundColor Cyan
Write-Host "----------------------" -ForegroundColor Cyan

# Source path (the location of install.esd file)
$sourcePath = "J:\sources\install.esd"

# Destination path (the location where install.wim file be saved)
$destinationPath = "C:\WinImages\"

# Check destination folder exists, otherwise create it
if (-not (Test-Path $destinationPath)) {
    New-Item -ItemType Directory -Path $destinationPath | Out-Null
}

# Show image index of each windows versions
Get-WindowsImage -ImagePath $sourcePath
Write-Host ""

# Get user inputs on what they need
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

