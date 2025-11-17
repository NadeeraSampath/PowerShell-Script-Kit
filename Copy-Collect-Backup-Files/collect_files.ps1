# This script copies all files of the given type from the source folder (and its subfolders)
# into a single destination folder.
# 
# ===============================================================================

# Define source and destination paths
$source = "C:\"
$destination = "F:\Nadeera (Softwares)\Copy-Collect-Backup-Files\Destination Folder"
$fileType = ".jpg"
$count = 0  # Start count is zero

# Clean terminal
Clear-host

# Get action for files which has the same name
$replacementPolicy = Read-Host -Prompt "What need to do for files with the same file name? `
`t 1. Force replace. `
`t 2. Keep all files with unique file names. `
`t 3. Keep the lastly modified (newest) files. `n"

# Ensure destination exists
if (-not (Test-Path $destination)) {
    New-Item -ItemType Directory -Path $destination -Force | Out-Null
}

# Copy Files
Switch ($replacementPolicy) {
    # Force replace
    1 {
        # Get all matching files recursively from the source
        Get-ChildItem -Path $source -Recurse -Filter *$fileType -File -ErrorAction SilentlyContinue | ForEach-Object {
            $targetPath = Join-Path $destination $_.Name

            # Copy file (will overwrite if exists)
            Copy-Item -Path $_.FullName -Destination $targetPath -Force

            # Update progress counter on the same line
            $count++
            Write-Host -NoNewline "`r$count files copied..."
        }    
    }
    #Keep all files with unique file names. If a file with the same name already exists in the destination, it will be renamed automatically.
    2 {
        # Get all matching files recursively from the source
        Get-ChildItem -Path $source -Recurse -Filter *$fileType -File -ErrorAction SilentlyContinue | ForEach-Object {
            $fileName = $_.Name
            $baseName = [System.IO.Path]::GetFileNameWithoutExtension($fileName)
            $extension = [System.IO.Path]::GetExtension($fileName)
            $targetPath = Join-Path $destination $fileName

            # If a file with the same name exists, rename automatically
            $suffix = 1
            while (Test-Path $targetPath) {
                $newFileName = "{0}_{1}{2}" -f $baseName, $suffix, $extension
                $targetPath = Join-Path $destination $newFileName
                $suffix++
            }

            # Copy the files
            Copy-Item -Path $_.FullName -Destination $targetPath -Force

            # Update counter
            $count++
            Write-Host -NoNewline "`r$count files copied..."
        }
    }
    # Keep newsest files. If a file with the same name exists, the newest file (based on LastWriteTime) is kept.
    3 {
        # Get all matching files recursively from the source
        Get-ChildItem -Path $source -Recurse -Filter *$fileType -File -ErrorAction SilentlyContinue | ForEach-Object {
            $targetPath = Join-Path $destination $_.Name

            if (Test-Path $targetPath) {
                # Compare LastWriteTime of source and destination files
                $sourceTime = $_.LastWriteTime
                $destTime   = (Get-Item $targetPath).LastWriteTime

                if ($sourceTime -gt $destTime) {
                    # Source is newer → overwrite destination
                    Copy-Item -Path $_.FullName -Destination $targetPath -Force
                }
                # Else → destination is newer, do nothing
            } else {
                # File does not exist → copy directly
                Copy-Item -Path $_.FullName -Destination $targetPath -Force
            }

            # Update counter
            $count++
            Write-Host -NoNewline "`r$count files processed..."
        }

    }
    default  { 
        Write-Host "Invalid action. Task terminated." -ForegroundColor Red
        Exit
    }
}


# Final output
Write-Host ""
Write-Host "$count $fileType files have been copied to '$destination'." -ForegroundColor Cyan
