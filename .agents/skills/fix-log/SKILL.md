---
name: fix-log
description: >-
  Investigates and resolves unexpected bugs, crashes, or hotfixes outside an existing plan, and writes
  formal FIX logs in Docs/fixes/ by impacted module (ANDROID, IOS, SHARED). Use when the user says
  "/fix", "bug fix", "hotfix", "sua loi", "debug issue", or reports a defect outside the current plan.
---

# Fix Log (Out-of-Plan Bug Fixes & Hotfixes)

## Purpose
Diagnose, patch, verify, and trace unexpected defects (crashes, audio focus/background bugs, Room migration errors, UI glitches, scanner issues, OTA/signing bugs) outside formal feature plans.

## Safety Rules
- Read relevant rules in `Docs/rules/` before patching.
- Do not introduce destructive Room migrations or break iOS JSON backward compatibility while hotfixing.
- Do not create empty module log files — only create logs for modules actually modified.
- Do not auto-commit or push changes unless explicitly requested via `git-sync`.

## Procedure
1. Reproduce or trace the reported issue and identify the exact **Root Cause**.
2. Check whether the same bug also exists on the sibling platform (Android ↔ iOS) and note parity impact.
3. Implement the minimal, clean fix following `Docs/rules/` and `.agents/rules/ui-ux-apple-music.md`.
4. Verify the fix:
   - Android: run targeted unit tests and `.\gradlew.bat assembleDebug` in `android/`.
   - iOS: verify Swift compilation/references, `Info.plist`, `Assets.xcassets`, or `build_mac.sh` consistency.
5. Create only the impacted log file(s) in `Docs/fixes/`:
   - `Docs/fixes/FIX_YYYYMMDD_XX_ANDROID.md`
   - `Docs/fixes/FIX_YYYYMMDD_XX_IOS.md`
   - `Docs/fixes/FIX_YYYYMMDD_XX_SHARED.md`
6. Report root cause, changed files, verification outcome, and created `FIX_...` log path(s) to the user.

## Required Content in Each FIX File
- **Issue Summary**: Observed symptom and affected platform/screen/service.
- **Root Cause**: Technical explanation of why the bug occurred.
- **Changed Files & Patch Summary**: Exact paths and concise summary of code/config changes.
- **Verification**: Build/test command output or manual check steps.
- **Cross-Platform Parity Note**: Whether the other platform (Android/iOS) is unaffected, fixed together, or needs a follow-up fix.
