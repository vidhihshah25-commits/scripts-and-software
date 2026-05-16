# Start Transcript
$TranscriptPath = "$PSScriptRoot\Transcript_$(Get-Date -Format 'ddMMyyyy-HHmmss').log"
Start-Transcript -Path $TranscriptPath

$ScriptDir = $PSScriptRoot

if (-not (Test-Path "$ScriptDir\bin\winpmem\winpmem_mini_x64_rc2.exe")) {
    $altPaths = @(
        "$ScriptDir\SimpleImager-main\winpmem_mini_x64_rc2.exe",
        "$ScriptDir\..\bin\winpmem\winpmem_mini_x64_rc2.exe",
        "$env:LOCALAPPDATA\Programs\winpmem\winpmem_mini_x64_rc2.exe",
        "C:\Tools\winpmem_mini_x64_rc2.exe"
    )
    
    foreach ($path in $altPaths) {
        if (Test-Path $path) {
            $ScriptDir = Split-Path $path -Parent
            break
        }
    }
}

$WinPmemPath = "$ScriptDir\bin\winpmem\winpmem_mini_x64_rc2.exe"
if (-not (Test-Path $WinPmemPath)) {
    $WinPmemPath = "$ScriptDir\SimpleImager-main\winpmem_mini_x64_rc2.exe"
}

if (-not (Test-Path $WinPmemPath)) {
    Write-Output "ERROR: winpmem.exe not found in expected locations"
    Write-Output "Searched paths:"
    Write-Output "  - $ScriptDir\bin\winpmem\"
    Write-Output "  - $ScriptDir\SimpleImager-main\"
    Stop-Transcript
    exit 1
}

Write-Output "=== Found winpmem at: $WinPmemPath ==="

$OutputPath = "$ScriptDir\memorydump.raw"
Write-Output "=== Dumping RAM to: $OutputPath ==="

$process = Start-Process -FilePath $WinPmemPath -ArgumentList $OutputPath -PassThru -Wait -NoNewWindow

if ($LASTEXITCODE -eq 0) {
    Write-Output "=== RAM Dump Complete ==="
    Write-Output "Output file: $OutputPath"
    Write-Output "File size: $((Get-Item $OutputPath).Length / 1MB) MB"
} else {
    Write-Output "=== RAM Dump Failed with ExitCode: $LASTEXITCODE ==="
}

$hash = Get-FileHash $OutputPath -Algorithm MD5
Write-Output "=== MD5 Hash: $($hash.Hash) ==="

Stop-Transcript
Write-Output "=== Transcript: $TranscriptPath ==="
Write-Output "=== RAM Dump: $OutputPath ==="
