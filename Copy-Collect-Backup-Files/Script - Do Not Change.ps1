# Define source and destination paths
$source = "G:\"
$destination = "E:\JPGs in C\"
$count  = 0

# Get all .jpg files recursively from source directory
Get-ChildItem -Path $source -Recurse -Filter *.jpg -File | ForEach-Object {
    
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
    Write-Host "$count files copied..."
}

Write-Host "All .jpg files have been copied to $destination with original structure."
