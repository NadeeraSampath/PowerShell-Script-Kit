# This script copies all files of the given type from the source folder (and its subfolders) into a single destination folder 
# If a file with the same name already exists, the newest file (based on LastWriteTime) is kept.
# A live progress bar will display the copy progress.
# ===============================================================================

# Define source and destination paths
$source = "C:\"
$destination = "F:\Nadeera (Softwares)\Copy-Collect-Backup-Files\Destination Folder"
$fileType = ".jpg"

# Ensure destination exists
if (-not (Test-Path $destination)) {
    New-Item -ItemType Directory -Path $destination -Force | Out-Null
}

# Clean Terminal
Clear-Host

# Get all matching files recursively from the source
Write-Host "Searching" -NoNewline
$files = Get-ChildItem -Path $source -Recurse -Filter *$fileType -File -ErrorAction SilentlyContinue
Write-Host "`r" -NoNewline
$total = $files.Count
$count = 0
$copied = 0
$skipped = 0

# If no files found
if ($total -eq 0) {
    Write-Host "No $fileType files found in '$source'." -ForegroundColor Yellow
    exit
}

# Start copying process
foreach ($file in $files) {
    $count++
    $targetPath = Join-Path $destination $file.Name

    $action = "Copied"

    if (Test-Path $targetPath) {
        $sourceTime = $file.LastWriteTime
        $destTime   = (Get-Item $targetPath).LastWriteTime

        if ($sourceTime -gt $destTime) {
            Copy-Item -Path $file.FullName -Destination $targetPath -Force
            $copied++
            $action = "Replaced (newer)"
        } else {
            # Destination newer —> skip
            $skipped++
            $action = "Skipped (older)"
        }
    } else {
        Copy-Item -Path $file.FullName -Destination $targetPath -Force
        $copied++
    }

    # Update progress bar
    $percent = [math]::Round(($count / $total) * 100, 2)
    Write-Progress -Activity "Copying $fileType files..." `
                   -Status "$count of $total processed | $copied copied | $skipped skipped | Current: $($file.Name)" `
                   -PercentComplete $percent
}

# Final message
Write-Progress -Activity "Copying $fileType files..." -Completed -Status "Done"
Write-Host "Processed: $count files"
Write-Host "Copied/Replaced: $copied"
Write-Host "Skipped: $skipped"
Write-Host "Process Completed Successfully!" -ForegroundColor Cyan
