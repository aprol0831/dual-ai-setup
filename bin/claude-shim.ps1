$ErrorActionPreference = "Stop"

$candidates = @(
    "$env:USERPROFILE\.local\bin\claude.exe",
    "$env:APPDATA\npm\claude.cmd",
    "$env:LOCALAPPDATA\Programs\claude-code\claude.exe"
)

$claudeExe = $null
foreach ($c in $candidates) {
    if (Test-Path $c) {
        $claudeExe = $c
        break
    }
}

if (-not $claudeExe) {
    $bundled = Get-ChildItem -Path "$env:LOCALAPPDATA\Claude-Data\*\claude-code\*\*\claude.exe" -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1
    if ($bundled) {
        $claudeExe = $bundled.FullName
    }
}

if (-not $claudeExe) {
    Write-Error "找不到 claude.exe！請先安裝 Claude Desktop 或 Claude Code。"
    exit 1
}

& $claudeExe @args
exit $LASTEXITCODE
