param(
    [ValidateSet("ask", "status", "login")]
    [string]$Action = "ask",

    [string]$Prompt = "",

    [string]$Model = "",

    [ValidateSet("", "low", "medium", "high", "xhigh", "max")]
    [string]$Effort = "",

    [ValidateSet("plan", "acceptEdits", "auto", "dontAsk", "bypassPermissions")]
    [string]$Mode = "plan",

    [string]$WorkingDirectory = "",

    [switch]$ContinueSession
)

$ErrorActionPreference = "Stop"
[Console]::InputEncoding = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

function Resolve-ClaudeExecutable {
    $shimDir = [System.IO.Path]::GetFullPath("$env:USERPROFILE\.local\bin").TrimEnd('\')

    $cmds = Get-Command claude -All -ErrorAction SilentlyContinue
    foreach ($c in $cmds) {
        if ($c.Source -and (Test-Path $c.Source)) {
            $dir = [System.IO.Path]::GetDirectoryName([System.IO.Path]::GetFullPath($c.Source)).TrimEnd('\')
            if ($dir -ieq $shimDir -and $c.Source -match 'claude\.(cmd|ps1|bat)$') {
                continue
            }
            return $c.Source
        }
    }

    $staticCandidates = @(
        "$env:USERPROFILE\.local\bin\claude.exe",
        "$env:APPDATA\npm\claude.cmd",
        "$env:LOCALAPPDATA\Programs\claude-code\claude.exe"
    )
    foreach ($candidate in $staticCandidates) {
        if (Test-Path $candidate) {
            return $candidate
        }
    }

    $desktopBundled = Get-ChildItem -Path "$env:LOCALAPPDATA\Claude-Data\*\claude-code\*\*\claude.exe" -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1

    if ($desktopBundled) {
        return $desktopBundled.FullName
    }

    throw "找不到 claude.exe。請確認已安裝 Claude Desktop 或 Claude Code CLI。"
}

$claudeExe = Resolve-ClaudeExecutable

if ($WorkingDirectory -and (Test-Path $WorkingDirectory)) {
    Set-Location $WorkingDirectory
}

switch ($Action) {
    "status" {
        $null | & $claudeExe auth status
        exit $LASTEXITCODE
    }
    "login" {
        & $claudeExe auth login --claudeai
        exit $LASTEXITCODE
    }
    "ask" {
        if ([string]::IsNullOrWhiteSpace($Prompt)) {
            throw "使用 -Action ask 時必須提供 -Prompt 參數。"
        }

        $cliArgs = @(
            "-p", $Prompt,
            "--permission-mode", $Mode,
            "--permission-prompts", "none"
        )

        if ($Model) {
            $cliArgs += @("--model", $Model)
        }
        if ($Effort) {
            $cliArgs += @("--effort", $Effort)
        }
        if ($ContinueSession) {
            $cliArgs += "--continue"
        }

        $null | & $claudeExe @cliArgs
        exit $LASTEXITCODE
    }
}
