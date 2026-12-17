Get-ChildItem -Filter "*.mp4" | ForEach-Object {
    $mkvFile = "$($_.BaseName).mkv"
    
    if (Test-Path $mkvFile) {
        $target = Get-Item $mkvFile
        $target.CreationTime = $_.CreationTime
        $target.LastWriteTime = $_.LastWriteTime
        $target.LastAccessTime = $_.LastAccessTime
        Write-Host "Updated timestamps for: $mkvFile" -ForegroundColor Green
    } else {
        Write-Host "No matching MKV found for: $($_.Name)" -ForegroundColor Yellow
    }
}
