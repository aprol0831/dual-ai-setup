param(
    [string]$TargetDir = (Get-Location).Path,
    [switch]$Force
)

$ErrorActionPreference = "Stop"
if (-not (Test-Path $TargetDir)) {
    New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null
}

$projectName = Split-Path (Resolve-Path $TargetDir).Path -Leaf

$agentsPath = Join-Path $TargetDir "AGENTS.md"
$claudePath = Join-Path $TargetDir "CLAUDE.md"
$handoffPath = Join-Path $TargetDir "HANDOFF.md"

$agentsTemplate = @'
# Project Guidelines (__PROJECT_NAME__)

> 本檔案為 **Antigravity** 與 **Claude Code (Claude Pro)** 共用的唯一專案規範來源。

## 1. 專案目標與技術棧
- **專案概述**：（請填寫或由 AI 初次盤點後補上）
- **主要語言 / 框架**：
- **常用指令**：
  - 啟動開發：
  - 執行測試：
  - 建置打包：

## 2. 架構與程式碼規範
- 維持既有目錄結構與命名風格，新增模組前先確認現有慣例。
- 修改核心邏輯後請確認相關測試或型別檢查通過。
- 每完成一個階段性任務，請同步精簡更新根目錄的 `HANDOFF.md`。
'@.Replace("__PROJECT_NAME__", $projectName)

$claudeTemplate = @'
@AGENTS.md
@HANDOFF.md
'@

$handoffTemplate = @'
# 雙引擎交接進度單 (HANDOFF)

> Antigravity 與 Claude Pro 換手時請先閱讀本檔與 `git status`，每完成一個段落請精簡更新本檔（保持 40 行內）。

## 當前架構與關鍵決策
- 專案已初始化雙引擎協作結構（共用 `AGENTS.md` 規範）。

## 已完成事項
- [x] 建立 `AGENTS.md`、`CLAUDE.md`、`HANDOFF.md`

## 目前狀態
- 準備開始開發。

## 下一步待辦 (Next Steps)
- [ ] 盤點專案需求與建立基礎架構
'@

function Write-IfMissing([string]$Path, [string]$Content) {
    if ((Test-Path $Path) -and (-not $Force)) {
        Write-Host "⏭️  已存在，略過：$Path" -ForegroundColor Yellow
    } else {
        [System.IO.File]::WriteAllText($Path, $Content, (New-Object System.Text.UTF8Encoding($false)))
        Write-Host "✅ 已建立：$Path" -ForegroundColor Green
    }
}

Write-IfMissing -Path $agentsPath -Content $agentsTemplate
Write-IfMissing -Path $claudePath -Content $claudeTemplate
Write-IfMissing -Path $handoffPath -Content $handoffTemplate

Write-Host "`n🚀 [$projectName] 雙引擎協作檔案準備完成！Antigravity 與 Claude Pro 現在共用同一套規範與交接單。" -ForegroundColor Cyan
