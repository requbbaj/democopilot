<#
Find the largest files on a specified drive and display their full path and size in MB.
Usage: .\find-large-files.ps1 [-Drive C] [-Count 5]
#>

param(
    [string]$Drive = 'C',
    [int]$Count = 5
)

# Validate drive exists
$drivePath = "${Drive}:\"
if (-not (Test-Path $drivePath)) {
    Write-Error "Drive $Drive does not exist or is not accessible."
    exit 1
}

Write-Output "Scanning $drivePath for the largest $Count files (permission errors suppressed)..."

# Enumerate files, suppress common access errors, sort by size and take the top N
$files = Get-ChildItem -Path $drivePath -Recurse -File -Force -ErrorAction SilentlyContinue |
    Where-Object { $_.Length -gt 0 } |
    Sort-Object -Property Length -Descending |
    Select-Object -First $Count |
    Select-Object @{Name='FullName';Expression={$_.FullName}}, @{Name='SizeMB';Expression={[math]::Round($_.Length / 1MB, 2)}}

if ($files -and $files.Count -gt 0) {
    $files | Format-Table -AutoSize
} else {
    Write-Output "No files found or insufficient permissions to read files on $drivePath"
}
