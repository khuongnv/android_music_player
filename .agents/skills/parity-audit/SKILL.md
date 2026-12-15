---
name: parity-audit
description: >-
  Audits functional, UI/UX (Apple Music x Liquid Glass), audio playback, and storage parity between
  Android (android/) and iOS (ios/) native apps in this Dual-Native Monorepo. Use when the user asks
  to compare Android vs iOS, check feature parity, audit missing screens/controls, or says
  "doi chieu android ios", "kiem tra parity", or "so sanh hai nen tang".
---

# Dual-Native Parity Audit (Android ↔ iOS)

## Purpose
Systematically compare the Android (`android/`) and iOS (`ios/`) implementations to identify feature gaps, UI/UX inconsistencies against Apple Music x Liquid Glass standards, or divergent playback/storage behaviors.

## Rules & References
- Read [`Docs/rules/rule_ui_ux_parity.md`](../../Docs/rules/rule_ui_ux_parity.md) and [`.agents/rules/ui-ux-apple-music.md`](../../.agents/rules/ui-ux-apple-music.md).
- This skill is **audit-only** by default: do not edit source code unless the user follows up with `plan-docs` or `fix-log`.

## Procedure
1. **Screen & Navigation Parity**:
   - Compare Android `ui/screens/*` & `ui/navigation/NavGraph.kt` against iOS `Views/MainTabView.swift` & `Views/Screens/*`.
   - Check Floating Dock / Bottom Nav tabs, Back navigation, MiniPlayer gestures, and NowPlaying sheet dismissal.
2. **Audio Playback & System Integration Parity**:
   - Compare Android `player/MusicService.kt` + `MusicServiceConnection.kt` against iOS `Core/Audio/AudioPlayerService.swift` + `SleepTimerManager.swift`.
   - Verify Shuffle, Repeat (Off/One/All), Seek, Sleep Timer presets/custom, Lockscreen metadata/artwork, and AudioFocus / RouteChange handling.
3. **Storage, Scanner & 24h Timeline Parity**:
   - Compare Android Room (`MusicDatabase`, `PlaybackActivityDao`, `MusicScanner`) against iOS (`StorageManager.swift`, `LocalAudioScanner.swift`).
   - Verify 24h Timeline scrubber percentage calculation, artwork extraction/caching, and Playlist CRUD.
4. **OTA Update & Settings Parity**:
   - Compare Android `UpdateRepositoryImpl.kt` / `SettingsScreen.kt` against iOS `InHouseUpdater.swift` / `SettingsView.swift`.
   - Verify theme options (Dark AMOLED / Light / System), version display, and update prompts.
5. **Visual & Motion Parity**:
   - Check `#FA2D55` accent consistency, `#000000` AMOLED Dark Mode, Liquid Glass blur/rim borders, Song row inset dividers (`72dp/pt`), and NowPlaying artwork spring scale (`1.0` playing / `0.85` paused).

## Output Format
Produce a concise comparison report containing:
1. **Parity Matrix Table**: Feature | Android Status | iOS Status | Gap / Divergence.
2. **Prioritized Gaps**: High (functional/playback), Medium (UI/navigation), Low (visual polish).
3. **Recommended Next Step**: Offer to create a `PLAN_...` via `plan-docs` for selected gaps.
