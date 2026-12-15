---
name: process-log
description: >-
  Implements an approved plan across Android, iOS, or Shared modules and writes structured PROCESS
  execution logs in Docs/processes/. Use whenever the user approves a plan or says "/process",
  "thuc thi plan", "trien khai ke hoach", or "ghi nhat ky thuc thi".
---

# Process Log (Execution & Traceability)

## Purpose
Execute an approved implementation plan cleanly while recording module-level execution logs in `Docs/processes/`.

## Safety Rules
1. **No Unapproved Destructive Data Changes**:
   - On Android: Never add `fallbackToDestructiveMigration()` or drop user tables (`PlaylistEntity`, `PlaybackActivityEntity`) silently; always write explicit Room `Migration` and document schema SQL/migration notes in the log.
   - On iOS: Never break decoding of existing `playlists.json` or `playback_history.json` files; preserve backward-compatible `Codable` defaults.
2. **No Auto Commit or Push**: Never run `git commit` or `git push` automatically; leave VCS sync to explicit user invocation via `git-sync`.
3. **Rule Compliance**: Adhere to `Docs/rules/` (`rule_android.md`, `rule_ios.md`, `rule_ui_ux_parity.md`, `rule_git_deployment.md`) and `.agents/rules/ui-ux-apple-music.md`.

## Procedure
1. Read the approved `Docs/plans/PLAN_YYYYMMDD_XX_*.md` file(s).
2. Implement the code changes cleanly per module:
   - **Android**: Respect Clean Architecture (`domain` -> `data`/`player` -> `ui`), run I/O on `Dispatchers.IO`, Media3 calls on Main Thread.
   - **iOS**: Keep `@MainActor` isolation on UI/Services, offload scanning/artwork extraction to background tasks, check `ios/build_mac.sh` if adding new `.swift` files.
3. Verify changes before logging completion:
   - Android changes: run `.\gradlew.bat testDebugUnitTest assembleDebug` in `android/` (or document environment blockers clearly).
   - iOS changes: review Swift syntax, `Codable` compatibility, and `build_mac.sh` coverage (or remote Mac build if requested).
4. Determine the matching/next sequence `XX` for today `YYYYMMDD` and create **only impacted module logs** in `Docs/processes/`:
   - `Docs/processes/PROCESS_YYYYMMDD_XX_ANDROID.md`
   - `Docs/processes/PROCESS_YYYYMMDD_XX_IOS.md`
   - `Docs/processes/PROCESS_YYYYMMDD_XX_SHARED.md`
5. If the task is a major milestone or Swarm session, also ensure compliance with `AGENTS.md` by updating `Docs/logs/README.md` or referencing the process log.
6. Report all modified source files, verification results, and generated log paths to the user.

## Required Content by Module
- **ANDROID**: Linked Plan ID, changed/created files list, concise diff summary, Room migration / DataStore details (if any), Gradle build/test output, memory/battery/AudioFocus check.
- **IOS**: Linked Plan ID, changed/created files list, concise diff summary, `StorageManager`/JSON compatibility notes, `Info.plist`/`build_mac.sh` updates, parity status vs Android.
- **SHARED**: Linked Plan ID, parity matrix updates, CI/CD or script updates, remaining follow-ups.
