---
name: claude-pro
description: >-
  Calls the user's own local Claude Pro subscription via the installed Claude Code CLI (`claude.exe`).
  Use this skill whenever the user asks to call, consult, delegate to, or get a second opinion from
  their own Claude Pro / external Claude account (e.g. "問我的 Claude", "用 Claude Pro 跑",
  "讓 Claude 審查/寫程式", or `/claude-pro`).
---

# Claude Pro Bridge Skill (`claude-pro`)

Delegates prompts, code reviews, architecture discussions, or coding tasks to the user's personal **Claude Pro** subscription via the locally installed `claude.exe` CLI, consuming the user's Claude Pro quota rather than Antigravity's built-in models.

## Helper Script

Always run `invoke-claude.ps1` via PowerShell using `$HOME` so it works across any Windows machine/username:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\.gemini\config\skills\claude-pro\scripts\invoke-claude.ps1" ...
```

## Workflow

### 1. Ask / Delegate to Claude Pro (Read-Only, Q&A, Review, Planning)
Default `-Mode plan` lets Claude read workspace files and answer questions or review code safely without modifying files:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\.gemini\config\skills\claude-pro\scripts\invoke-claude.ps1" -Action ask -Prompt "<使用者的問題或任務描述>"
```

Optional parameters:
- `-Model <sonnet|opus|fable>`: Specify a Claude model alias if requested by the user.
- `-Effort <low|medium|high|xhigh|max>`: Adjust reasoning effort for harder problems.
- `-WorkingDirectory "<path>"`: Run inside a target project folder so Claude can read its files.
- `-ContinueSession`: Continue the most recent Claude session in that directory (`--continue`).

### 2. Allow Claude Pro to Edit Files Directly
Only pass `-Mode acceptEdits` (or `-Mode bypassPermissions` if running commands/tools is explicitly requested) when the user explicitly asks their Claude Pro to write or modify files directly:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\.gemini\config\skills\claude-pro\scripts\invoke-claude.ps1" -Action ask -Mode acceptEdits -WorkingDirectory "<project_path>" -Prompt "<修改指令>"
```

### 3. Handle Not-Logged-In / Expired Session
If `invoke-claude.ps1` exits with `Not logged in · Please run /login`:
1. Check status if needed:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\.gemini\config\skills\claude-pro\scripts\invoke-claude.ps1" -Action status
   ```
2. Trigger browser OAuth sign-in for the user's Claude Pro subscription:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\.gemini\config\skills\claude-pro\scripts\invoke-claude.ps1" -Action login
   ```
3. Inform the user to authorize in the browser (or paste the returned OAuth code), then re-run their prompt once login completes.

## Validation & Reporting
- Verify the command exited with code `0` and returned non-empty output.
- Clearly label the response from Claude Pro when presenting it to the user so they can distinguish Claude Pro's output from Antigravity's own commentary.
