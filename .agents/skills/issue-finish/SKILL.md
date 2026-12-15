---
name: issue-finish
description: >-
  Finishes an active feature or fix branch by merging it into main, pushing to origin, and deleting
  the local branch on success. Use when the user says "FINISH [issue_name]", "merge nhanh",
  "hoan thanh issue", or invokes issue-finish.
---

# Issue Finish

## Purpose
Safely integrate a completed `feature/<issue_name>` (or `fix/<issue_name>`) branch back into `main`, push to GitHub, and clean up the local branch.

## Safety Rules
- Never merge with uncommitted changes or untracked sensitive files (`Docs/dev-ios/`, `.secrets.ps1`, `.p12`, `.mobileprovision`).
- If a merge conflict occurs, **STOP** and report conflicting files to the user instead of force-resolving blindly.
- Delete the local feature branch **only** after both merge and push to `origin main` succeed.

## Procedure
1. Verify current branch and clean working tree:
   ```powershell
   git status -sb
   ```
   If uncommitted changes exist, ask the user to run `git-sync` or commit them on the feature branch first.
2. Check if Android files changed (`git diff --name-only main...HEAD`) and recommend/run `.\gradlew.bat testDebugUnitTest assembleDebug` in `android/` if not already verified.
3. Switch to `main` and pull latest updates:
   ```powershell
   git checkout main
   git pull origin main
   ```
4. Merge the issue branch into `main`:
   ```powershell
   git merge feature/<issue_name>
   ```
5. Push updated `main` to origin:
   ```powershell
   git push origin main
   ```
6. Delete the merged local branch upon success:
   ```powershell
   git branch -d feature/<issue_name>
   ```
7. Report merge commit hash and remind the user of any post-merge manual steps:
   - Testing Android Room DB migration on an existing install (if `MusicDatabase` version bumped).
   - Running remote Mac iOS build / VNPT Enterprise signing via `deploy-app` (if `ios/` changed).
   - Archiving completed logs via `archive-history` when ready.
