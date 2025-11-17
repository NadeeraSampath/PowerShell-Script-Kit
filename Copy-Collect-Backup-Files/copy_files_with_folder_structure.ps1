# This will copy provided file type in source folder into the destination folder
# Original folder structure will be created at the destination
# Run with highest privileges to copy all possible files
# 
# WARNING! The files with the same name will be replace at destination folder
# ===============================================================================


# Define source and destination paths
$source = "F:\Nadeera (Softwares)\Copy-Collect-Backup-Files\Source Folder"
$destination = "F:\Nadeera (Softwares)\Copy-Collect-Backup-Files\Destination Folder"
$fileType = ".jpg"
$count  = 0 #(Zero number of files has copied at the beginning.)


# Get all .jpg files recursively from source directory
Get-ChildItem -Path $source -Recurse -Filter *$fileType -File -ErrorAction SilentlyContinue | ForEach-Object {
    
    # Get relative path from source directory
    $relativePath = $_.FullName.Substring($source.Length)

    # Combine with destination to form the full target path
    $targetPath = Join-Path $destination $relativePath

    # Ensure the destination directory exists
    $targetDir = Split-Path $targetPath
    if (-not (Test-Path $targetDir)) {
        New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
    }

    # Copy the file to the destination path
    Copy-Item -Path $_.FullName -Destination $targetPath -Force

    $count=$count+1
    Write-Host "$count files copied." -NoNewline
    Write-Host "`r" -NoNewline
}

Write-Host "$count files copied."
Write-Host "All $fileType files have been copied to '$destination' with original structure." -ForegroundColor Cyan
