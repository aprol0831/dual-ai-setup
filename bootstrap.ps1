# Antigravity + Claude Pro Dual-Engine Bootstrap
$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$zipUrl = "https://github.com/aprol0831/dual-ai-setup/archive/refs/heads/main.zip"
$tempRoot = Join-Path $env:TEMP ("dual-ai-setup-" + [guid]::NewGuid().ToString("N"))
$zipFile = Join-Path $tempRoot "repo.zip"

New-Item -ItemType Directory -Force -Path $tempRoot | Out-Null

try {
    Write-Host "Downloading dual-ai-setup from GitHub..." -ForegroundColor Cyan
    Invoke-WebRequest -Uri $zipUrl -OutFile $zipFile -UseBasicParsing

    Expand-Archive -Path $zipFile -DestinationPath $tempRoot -Force
    $extractedDir = Get-ChildItem -Path $tempRoot -Directory | Select-Object -First 1
    $installScript = Join-Path $extractedDir.FullName "install.ps1"

    & powershell -NoProfile -ExecutionPolicy Bypass -File $installScript
} finally {
    Remove-Item -Path $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
}