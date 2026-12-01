# Antigravity + Claude Pro 雙引擎無縫協作環境 (`dual-ai-setup`)

讓 **Google Antigravity** 與 **Claude Code (Claude Pro)** 在任何 Windows 電腦上共用同一套專案規範（`AGENTS.md`）與即時交接單（`HANDOFF.md`），任一邊額度用盡時皆可 5 秒無縫換手，並支援在 Antigravity 內直接呼叫個人 Claude Pro。

---

## 🚀 新電腦 / 公司電腦一鍵部署（只需 3 步）

### Step 1：安裝並開啟兩個主程式
1. 安裝 **Google Antigravity** 並登入 Google 帳號。
2. 安裝 **Claude Desktop**（Windows 版）並打開登入一次（讓它在背景自動解壓縮內建的 `claude.exe`）。

### Step 2：執行一行指令自動架好全部環境（免裝 Git 也能跑）
打開 **PowerShell**，複製貼上這一行並按 Enter：

```powershell
irm https://raw.githubusercontent.com/aprol0831/dual-ai-setup/main/bootstrap.ps1 | iex
```

*(替代方式：也可以在本頁右上角點 **Code → Download ZIP** 解壓縮後，直接點兩下執行裡面的 `雙擊安裝_setup.cmd`；或使用 `git clone https://github.com/aprol0831/dual-ai-setup.git` 後執行 `雙擊安裝_setup.cmd`。)*

### Step 3：完成 Claude Pro 瀏覽器授權
安裝腳本若偵測到該電腦尚未綁定 Claude Code，會自動彈出授權網址（或顯示 `https://claude.ai/oauth/authorize?...`），點選 **Authorize**（若有顯示授權碼則貼回終端機）即完成全部設定！

---

## 📦 自動部署內容一覽

| 項目 | 安裝位置 | 用途 |
| :--- | :--- | :--- |
| **Antigravity 全域規則** | `~/.gemini/GEMINI.md` | 規定先讀 `AGENTS.md` 與 `HANDOFF.md`、自動更新交接單 |
| **Claude 全域規則** | `~/.claude/CLAUDE.md` | 與 Antigravity 同步完全一致的開發與交接規範 |
| **`claude-pro` Skill** | `~/.gemini/config/skills/claude-pro/` | 在 Antigravity 對話框直接呼叫本機 Claude Pro |
| **`dual-ai-init` Skill** | `~/.gemini/config/skills/dual-ai-init/` | 在 Antigravity 一句話初始化雙引擎專案結構 |
| **終端機 `claude` 指令** | `~/.local/bin/claude.cmd`（自動加入 `PATH`） | 自動追蹤最新版 `claude.exe`，任何資料夾打 `claude` 即可啟動 |
| **終端機 `init-dual-ai`** | `~/.local/bin/init-dual-ai.cmd`（自動加入 `PATH`） | 在任何專案資料夾輸入 `init-dual-ai` 自動產生共用規範與交接檔 |

---

## 🔄 日常雙引擎無縫換手流程

1. **開新專案時**：
   - 在專案資料夾終端機輸入 `init-dual-ai`（或對 AI 說「幫我初始化雙引擎專案」），會自動產生：
     - `AGENTS.md`：兩邊共用的唯一架構與程式碼規範。
     - `CLAUDE.md`：自動引入 `@AGENTS.md` 與 `@HANDOFF.md`。
     - `HANDOFF.md`：即時交接看板（AI 每完成一個段落會自動精簡更新）。
2. **當 Antigravity 額度用盡 → 切去 Claude Pro**：
   - 打開終端機切到專案資料夾輸入 `claude`（或開 Claude Desktop 的 Code 模式），輸入：
     > `讀 AGENTS.md、HANDOFF.md 跟 git status，接著往下做。`
   - **100% 只消耗 Claude Pro 額度**，Antigravity 0 消耗。
3. **當 Claude Pro 額度用盡 → 切回 Antigravity**：
   - 在 Antigravity 打開同一個專案資料夾，輸入同一句話即可無縫接手。
4. **兩邊都有額度、想交叉審查時**：
   - 在 Antigravity 直接說：`問我的 Claude Pro 這段架構有沒有問題`。
