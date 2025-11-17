# Define the source and destination directories
$sourceFolder = "C:\Users\HP\Downloads\Fonts"
$destinationFolder = "C:\Users\HP\Downloads\Fonts-Extracted"

# Check if the destination folder exists, if not, create it
if (-not (Test-Path -Path $destinationFolder)) {
    New-Item -Path $destinationFolder -ItemType Directory
}

# Get all .zip files in the source folder
$zipFiles = Get-ChildItem -Path $sourceFolder -Filter "*.zip"

# Extract each .zip file
foreach ($zipFile in $zipFiles) {
    # Check and create destination paths for each
    $destinationPath = Join-Path -Path $destinationFolder -ChildPath $zipFile.BaseName
    if (-not (Test-Path -Path $destinationPath)) {
        New-Item -Path $destinationPath -ItemType Directory
    }
    # Extract the zip file
    Write-Host "Extracting: $($zipFile.FullName)"
    Expand-Archive -Path $zipFile.FullName -DestinationPath $destinationPath -Force
}

Write-Host "Extraction complete!"
