---
name: plan-docs
description: >-
  Creates formal implementation plans split by impacted Dual-Native modules (ANDROID, IOS, SHARED)
  inside Docs/plans/ before any coding begins. Use whenever the user asks to plan a feature,
  write an implementation plan, or says "/plan", "lap ke hoach", "len plan", or "viet tai lieu trien khai".
---

# Plan Docs (Dual-Native Android & iOS)

## Purpose
Create structured, reviewable implementation plans in `Docs/plans/` before touching source code.

## Mandatory Safety Rules
- **PLAN ONLY — DO NOT EDIT CODE**: Never modify source files (`android/`, `ios/`), build configs, Room schemas, or run state-mutating commands during this skill.
- **Follow Project Rules**: Always read the relevant files in `Docs/rules/` (`rule_android.md`, `rule_ios.md`, `rule_ui_ux_parity.md`, `rule_git_deployment.md`) and `.agents/rules/ui-ux-apple-music.md` before drafting the plan.
- **No Empty Module Files**: Generate plan files **only** for modules actually impacted by the request.

## Procedure
1. Analyze the user's feature request or refactor scope across the monorepo (`android/`, `ios/`, shared design/CI).
2. Inspect affected files (read-only) to verify existing architecture, models, DAOs, audio services, and UI screens.
3. Determine the next sequence number `XX` (`01`, `02`, ...) for today's date `YYYYMMDD` in `Docs/plans/`.
4. Create only the impacted plan files in `Docs/plans/`:
   - `Docs/plans/PLAN_YYYYMMDD_XX_ANDROID.md`
   - `Docs/plans/PLAN_YYYYMMDD_XX_IOS.md`
   - `Docs/plans/PLAN_YYYYMMDD_XX_SHARED.md`
5. Present the created plan file links to the user and explicitly ask for review and approval before moving to `process-log`.

## Required Content by Module
- **ANDROID (`PLAN_YYYYMMDD_XX_ANDROID.md`)**:
  - Scope & impacted Clean Architecture layers (`domain`, `data`, `player`, `ui`, `di`).
  - Room `MusicDatabase` schema/version & non-destructive `Migration` plan (if DB changes) + DataStore keys.
  - Media3 `MusicService` / `MusicServiceConnection` / AudioFocus impact (if playback changes).
  - Compose screens, ViewModels, `UiState`, Apple Music x Liquid Glass tokens, and verification commands (`./gradlew testDebugUnitTest assembleDebug`).
- **IOS (`PLAN_YYYYMMDD_XX_IOS.md`)**:
  - Scope & impacted folders (`Core/Audio`, `Core/Storage`, `Core/Theme`, `Core/Update`, `Models`, `Views`).
  - Backward-compatible `Codable` / `StorageManager` JSON persistence notes (if storage changes).
  - `AVQueuePlayer` / `AVAudioSession` / `MPNowPlayingInfoCenter` impact (if playback changes).
  - SwiftUI views, Liquid Glass styling, `build_mac.sh` file inclusion check, and Android parity status.
- **SHARED (`PLAN_YYYYMMDD_XX_SHARED.md`)**:
  - Cross-platform Feature Parity matrix (Android vs iOS, noting any intentionally deferred platform as *Pending Parity*).
  - Design system tokens, OTA/CI/CD pipeline changes, documentation or release plan.
