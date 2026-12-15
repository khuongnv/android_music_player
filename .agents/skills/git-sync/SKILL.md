---
name: git-sync
description: >-
  Reviews workspace changes, verifies no sensitive certificates or secrets are staged, prepares
  standardized Vietnamese commit messages, and commits & pushes to GitHub. Use ONLY when the user
  explicitly says "/git", "commit push", "dong bo git", or "day code".
---

# Git Sync (Public Repo Safe Commit & Push)

## Purpose
Synchronize reviewed changes safely to the remote GitHub repository (`android_music_player`) with standardized Vietnamese commit messages and strict secret-leak protection.

## Mandatory Safety Rules
1. **Explicit Invocation Only**: Never run `git commit` or `git push` unless the user explicitly invokes this skill or asks to commit/push.
2. **Public Repository Secret Guard (CRITICAL)**: Before running `git add`, inspect `git status` and `git diff --cached` / `git diff` to verify NONE of the following are included:
   - `Docs/dev-ios/**`, `*.p12`, `*.mobileprovision`, `*.cer`, `*.key`, `*.pem`
   - `.secrets.ps1`, Telegram bot tokens, GitHub PATs, SSH passwords, or production signing credentials.
   - If any sensitive file appears untracked or modified, **STOP IMMEDIATELY** and alert the user before staging.
3. **Never Force Push** to `main`.

## Procedure
1. Check current branch and workspace state:
   ```powershell
   git branch --show-current
   git status -s
   ```
2. Perform the Secret Guard check on all modified/untracked files and diffs.
3. Review recent logs in `Docs/processes/`, `Docs/fixes/`, or `Docs/logs/` (if any) to capture complete business context.
4. Draft standardized Vietnamese commit messages following `Docs/rules/rule_git_deployment.md`:
   - **Title**: `<type>(<scope>): <Tiêu đề ngắn gọn tiếng Việt>` (e.g., `feat(ios): bổ sung hẹn giờ ngủ trong Cài đặt`, `fix(android): sửa lỗi tua dòng thời gian 24h`, `chore(agents): thiết lập bộ skills chuẩn hóa cho dự án`).
   - **Body**: Bullet-point summary of key changes in Vietnamese and reference to related log file(s).
5. Stage, commit, and push:
   ```powershell
   git add .
   git commit -m "<Tiêu đề commit>" -m "<Mô tả chi tiết tiếng Việt>"
   git push
   ```
   *(If pushing a new feature branch without upstream, use `git push -u origin <current_branch>`).*
6. Report the resulting commit hash, branch name, and remote sync status to the user.
