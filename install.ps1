param(
    [switch]$SkipLogin
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "  Antigravity + Claude Pro 雙引擎環境一鍵部署程式" -ForegroundColor Cyan
Write-Host "====================================================`n" -ForegroundColor Cyan

function Install-RuleFile([string]$SourcePath, [string]$DestPath) {
    $destDir = Split-Path -Parent $DestPath
    if (-not (Test-Path $destDir)) {
        New-Item -ItemType Directory -Force -Path $destDir | Out-Null
    }
    if (Test-Path $DestPath) {
        $existing = Get-Content -Path $DestPath -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
        if ($existing -and ($existing -notmatch "Dual-AI Seamless Workflow Rules")) {
            $backupPath = "$DestPath.bak"
            Copy-Item -Path $DestPath -Destination $backupPath -Force
            Write-Host "📦 已備份舊規則檔至：$backupPath" -ForegroundColor Yellow
        }
    }
    Copy-Item -Path $SourcePath -Destination $DestPath -Force
    Write-Host "✅ 已安裝全域規則：$DestPath" -ForegroundColor Green
}

# 1. 安裝雙邊全域規則 (GEMINI.md & CLAUDE.md)
$sharedRule = Join-Path $RepoRoot "rules\SHARED_GLOBAL_RULES.md"
Install-RuleFile -SourcePath $sharedRule -DestPath "$env:USERPROFILE\.gemini\GEMINI.md"
Install-RuleFile -SourcePath $sharedRule -DestPath "$env:USERPROFILE\.claude\CLAUDE.md"

# 2. 安裝 Antigravity 全域 Skills (claude-pro & dual-ai-init)
$skillsDest = "$env:USERPROFILE\.gemini\config\skills"
New-Item -ItemType Directory -Force -Path $skillsDest | Out-Null
Copy-Item -Path (Join-Path $RepoRoot "skills\*") -Destination $skillsDest -Recurse -Force
Write-Host "✅ 已安裝 Antigravity 全域 Skills：claude-pro, dual-ai-init" -ForegroundColor Green

# 3. 安裝終端機指令 (claude & init-dual-ai) 並加入使用者 PATH
$localBin = "$env:USERPROFILE\.local\bin"
New-Item -ItemType Directory -Force -Path $localBin | Out-Null
Copy-Item -Path (Join-Path $RepoRoot "bin\*") -Destination $localBin -Force
Write-Host "✅ 已安裝終端機指令至：$localBin (claude, init-dual-ai)" -ForegroundColor Green

$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if (-not $userPath) { $userPath = "" }
$pathEntries = $userPath -split ";" | Where-Object { $_ -ne "" }
$alreadyInPath = $pathEntries | Where-Object { $_.TrimEnd('\') -ieq $localBin.TrimEnd('\') }

if (-not $alreadyInPath) {
    $newUserPath = ($pathEntries + $localBin) -join ";"
    [Environment]::SetEnvironmentVariable("Path", $newUserPath, "User")
    Write-Host "✅ 已將 $localBin 寫入 Windows 使用者 PATH 環境變數" -ForegroundColor Green
} else {
    Write-Host "✅ $localBin 已在 Windows 使用者 PATH 中" -ForegroundColor Green
}

if (($env:Path -split ";") -notcontains $localBin) {
    $env:Path = "$localBin;$env:Path"
}

# 4. 檢查 Claude 執行檔與登入狀態
Write-Host "`n--- 檢查 Claude Pro 綁定狀態 ---" -ForegroundColor Cyan
$invokeScript = "$env:USERPROFILE\.gemini\config\skills\claude-pro\scripts\invoke-claude.ps1"

try {
    $statusJson = powershell -NoProfile -ExecutionPolicy Bypass -File $invokeScript -Action status 2>$null | Out-String
    $statusObj = $statusJson | ConvertFrom-Json -ErrorAction SilentlyContinue
    if ($statusObj -and $statusObj.loggedIn) {
        Write-Host "✅ Claude Pro 已登入綁定：$($statusObj.email) (方案：$($statusObj.planTier))" -ForegroundColor Green
    } elseif (-not $SkipLogin) {
        Write-Host "🔑 尚未綁定 Claude Pro 帳號，正在開啟瀏覽器進行授權登入..." -ForegroundColor Yellow
        powershell -NoProfile -ExecutionPolicy Bypass -File $invokeScript -Action login
    } else {
        Write-Host "ℹ️  Claude 尚未登入（已略過自動登入，稍後可隨時執行 'claude auth login'）。" -ForegroundColor Yellow
    }
} catch {
    Write-Host "⚠️  尚未偵測到 Claude 執行檔。請確認已開啟過一次 Claude Desktop（讓它自動解壓縮 Claude Code），或執行 irm https://claude.ai/install.ps1 | iex 安裝。" -ForegroundColor Yellow
}

Write-Host "`n🎉 雙引擎環境部署完成！" -ForegroundColor Cyan
Write-Host "  • 新開終端機輸入 'claude' 即可啟動 Claude Pro"
Write-Host "  • 在專案資料夾輸入 'init-dual-ai' 即可建立共用 AGENTS.md / CLAUDE.md / HANDOFF.md"
Write-Host "  • 在 Antigravity 直接說「問我的 Claude Pro ...」即可跨引擎呼叫`n"
