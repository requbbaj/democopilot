<#
Find the 5 largest files on the C: drive and display their full path and size in MB.
Usage: .\find-large-files.ps1 [-Count 5]
#>

param(
    [int]$Count = 5
)

Write-Output "Scanning C:\ for the largest $Count files (permission errors suppressed)..."

# Enumerate files, suppress common access errors, sort by size and take the top N
$files = Get-ChildItem -Path 'C:\' -Recurse -File -Force -ErrorAction SilentlyContinue |
    Where-Object { $_.Length -gt 0 } |
    Sort-Object -Property Length -Descending |
    Select-Object -First $Count |
    Select-Object @{Name='FullName';Expression={$_.FullName}}, @{Name='SizeMB';Expression={[math]::Round($_.Length / 1MB, 2)}}

if ($files -and $files.Count -gt 0) {
    $files | Format-Table -AutoSize
} else {
    Write-Output "No files found or insufficient permissions to read files on C:\"
}
