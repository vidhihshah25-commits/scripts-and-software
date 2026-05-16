# Start Transcript
$TranscriptPath = "$PSScriptRoot\Transcript_$(Get-Date -Format 'ddMMyyyy-HHmmss').log"
Start-Transcript -Path $TranscriptPath

$ScriptDir = $PSScriptRoot

$DumpItPath = "$ScriptDir\DumpIt.exe"
if (-not (Test-Path $DumpItPath)) {
    $altPaths = @(
        "$ScriptDir\..\DumpIt.exe",
        "C:\Tools\DumpIt.exe",
        "$env:LOCALAPPDATA\Programs\DumpIt\DumpIt.exe"
    )
    
    foreach ($path in $altPaths) {
        if (Test-Path $path) {
            $DumpItPath = $path
            $ScriptDir = Split-Path $path -Parent
            break
        }
    }
}

if (-not (Test-Path $DumpItPath)) {
    Write-Output "ERROR: DumpIt.exe not found"
    Stop-Transcript
    exit 1
}

Write-Output "=== Found DumpIt at: $DumpItPath ==="
Write-Output "=== Dumping RAM ==="

& $DumpItPath /quiet /accepteula

Write-Output "=== RAM Dump Complete ==="

$dumpFile = Get-ChildItem $ScriptDir -Filter "*.mem" | Sort-Object LastWriteTime -Descending | Select-Object -First 1
if ($dumpFile) {
    Write-Output "Dump file: $($dumpFile.FullName)"
    Write-Output "File size: $([math]::Round($dumpFile.Length / 1MB, 2)) MB"
    
    $hash = Get-FileHash $dumpFile.FullName -Algorithm MD5
    Write-Output "MD5 Hash: $($hash.Hash)"
}

Stop-Transcript
Write-Output "=== Transcript: $TranscriptPath ==="
