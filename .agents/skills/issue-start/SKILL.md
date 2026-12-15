---
name: issue-start
description: >-
  Starts a clean feature or fix Git branch from the latest main branch using standardized naming
  (feature/<issue_name> or fix/<issue_name>). Use when the user says "START [issue_name]",
  "tao nhanh moi", "bat dau issue", or invokes issue-start.
---

# Issue Start

## Purpose
Standardize starting a new feature or bugfix work item on a dedicated branch created from the latest `main` branch.

## Pre-flight Checks
1. Check working tree cleanliness with `git status -s`.
   - If there are uncommitted changes, **STOP** and ask the user whether to stash, commit via `git-sync`, or keep them before switching branches.
2. Normalize `<issue_name>` to lowercase kebab-case (e.g., `equalizer-5-band`, `ios-cover-art-cache`).
3. Determine branch prefix:
   - Default: `feature/<issue_name>`
   - For bugfix/hotfix tasks explicitly requested as fix: `fix/<issue_name>`

## Procedure
1. Switch to `main` and pull latest remote changes:
   ```powershell
   git checkout main
   git pull origin main
   ```
2. Create and switch to the new branch:
   ```powershell
   git checkout -b feature/<issue_name>
   ```
3. Verify and report the active branch and base commit hash (`git status -sb; git log -n 1 --oneline`) to the user.
