# This will mofve provided file type in source folder into the destination folder
# Original folder structure will be created at the destination
# Run with highest privileges to move all possible files
# 
# WARNING! The files with the same name will be replace at destination folder
# ===============================================================================

# Clean terminal
Clear-Host

# Warning
Write-Host "This will move (NOT COPY) files to the destination. To Terminate task press Ctrl+C." -ForegroundColor Yellow
for ($i = 10; $i -ge 0; $i--) {
    Write-Host -NoNewLine "`r$i "
    Start-Sleep -Seconds 1
}
Write-Host "`r"

# Define source and destination paths
$source = "F:\Nadeera (Softwares)\Copy-Collect-Backup-Files\Source Folder"
$destination = "F:\Nadeera (Softwares)\Copy-Collect-Backup-Files\Destination Folder"
$fileType = ".jpg"
$count  = 0 #(Zero number of files has copied at the beginning.)


# Get all .jpg files recursively from source directory
Get-ChildItem -Path $source -Recurse -Filter *$fileType -File | ForEach-Object {
    
    # Get relative path from source directory
    $relativePath = $_.FullName.Substring($source.Length)

    # Combine with destination to form the full target path
    $targetPath = Join-Path $destination $relativePath

    # Ensure the destination directory exists
    $targetDir = Split-Path $targetPath
    if (-not (Test-Path $targetDir)) {
        New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
    }

    # Move the file to the destination path
    Move-Item -Path $_.FullName -Destination $targetPath -Force

    $count=$count+1
    Write-Host "$count files moved." -NoNewline
    Write-Host "`r" -NoNewline
}

# Remove empty folders from the source
Get-ChildItem -Path $source -Recurse -Directory | 
    Where-Object { -not (Get-ChildItem -Path $_.FullName -Recurse) } | 
    Remove-Item -Force


Write-Host "$count files moved."
Write-Host "All $fileType files have been moved to '$destination' with original structure." -ForegroundColor Cyan
