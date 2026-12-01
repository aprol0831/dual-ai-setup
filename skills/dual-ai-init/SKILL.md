---
name: dual-ai-init
description: >-
  Initializes a project folder for seamless handoff and consistent coding standards between
  Antigravity and Claude Pro (creates AGENTS.md, CLAUDE.md importing @AGENTS.md, and HANDOFF.md).
  Use when the user starts a new project or asks to set up dual-AI / handoff files in a workspace.
---

# Initialize Dual-AI Project (`dual-ai-init`)

Creates the shared `AGENTS.md`, `CLAUDE.md` (`@AGENTS.md` + `@HANDOFF.md`), and `HANDOFF.md` files in a target project directory so Antigravity and Claude Pro follow identical rules and can hand off seamlessly when either hits quota limits.

## Usage

Run the installed helper script against the target project directory:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\.local\bin\init-dual-ai-impl.ps1" -TargetDir "<專案目錄路徑>"
```

After running it, inspect the project directory (if code already exists) and fill in the actual tech stack, build/test commands, and current status inside `AGENTS.md` and `HANDOFF.md`.
