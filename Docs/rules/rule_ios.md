# Quy Tắc Kiến Trúc iOS Native (`ios/`)

Quy chuẩn bắt buộc khi lập kế hoạch, viết mã nguồn và bảo trì phân hệ **iOS Native** (Swift, SwiftUI, AVFoundation, MediaPlayer, Enterprise In-House Distribution).

---

## 1. Công Nghệ & Môi Trường Chuẩn

- **Ngôn ngữ**: Swift 5.9+ (Structured Concurrency `async/await`, `@MainActor`, Combine).
- **UI**: SwiftUI (tối thiểu iOS 16.0+), tương thích toàn màn hình trên cả iPhone và iPad (`LaunchScreen.storyboard`, `Info.plist`).
- **Audio Engine**: `AVFoundation` (`AVQueuePlayer`, `AVPlayerItem`, `AVAudioSession` với `.playback`).
- **System Integration**: `MediaPlayer` (`MPNowPlayingInfoCenter`, `MPRemoteCommandCenter`, `MPMediaLibrary`).
- **Phân phối**: VNPT Enterprise In-House Signing (`Bundle ID: com.dhtthni.dhxe`), Apple OTA (`itms-services://`), biên dịch qua `ios/build_mac.sh` trên Mac M1 Pro.

---

## 2. Cấu Trúc Thư Mục & Tách Tầng (`ios/MusicPlayer/`)

```text
ios/MusicPlayer/
├── App/             # MusicPlayerApp.swift (App entry point)
├── Core/
│   ├── Audio/       # AudioPlayerService.swift, SleepTimerManager.swift
│   ├── Storage/     # LocalAudioScanner.swift, StorageManager.swift
│   ├── Theme/       # LiquidGlassStyle.swift (Tokens, Blur, Rim borders)
│   └── Update/      # InHouseUpdater.swift (OTA check & install)
├── Models/          # Song.swift, Album.swift, Playlist.swift, PlaybackHistoryRecord.swift
├── Views/
│   ├── MainTabView.swift
│   ├── Components/  # MiniPlayerView.swift, SongArtworkView.swift
│   └── Screens/     # LibraryView, SongsView, AlbumsView, AlbumDetailView, PlaylistsView, TimelineView, NowPlayingView, SettingsView
└── Resources/       # Info.plist, LaunchScreen.storyboard, Assets.xcassets
```

- **Quy tắc tách tầng**:
  - `Views/` không thực hiện I/O tệp trực tiếp hay thao tác `AVAudioSession` thô — mọi logic phát nhạc đi qua `AudioPlayerService`, dữ liệu qua `StorageManager` / `LocalAudioScanner`.
  - Các `ObservableObject` cấp ứng dụng (`AudioPlayerService`, `StorageManager`, `SleepTimerManager`) đánh dấu `@MainActor` để đảm bảo cập nhật UI an toàn luồng.

---

## 3. Lưu Trữ Cục Bộ & Tương Thích Dữ Liệu (`StorageManager`)

- Dữ liệu cục bộ lưu dạng JSON trong thư mục Documents của app (`playlists.json`, `playback_history.json`) và cache ảnh bìa dạng JPEG.
- **Tương thích ngược (`Codable`)**:
  - Khi bổ sung thuộc tính mới vào `Song`, `Playlist` hoặc `PlaybackHistoryRecord`, **bắt buộc** dùng kiểu Optional hoặc custom `init(from decoder:)` có giá trị mặc định để không làm lỗi decode file JSON đã tồn tại trên thiết bị người dùng.
  - Ghi file JSON cần dùng tùy chọn `.atomic` khi cập nhật danh sách lớn để tránh hỏng file nếu app bị đóng đột ngột.
  - Không thực hiện quét đĩa đồng bộ (`LocalAudioScanner`, trích xuất ID3 APIC artwork) trên Main Thread — phải chạy trong `Task.detached` / background queue rồi mới publish về `@MainActor`.

---

## 4. Audio Session, Lockscreen & Background Mode

- `Info.plist` phải giữ `UIBackgroundModes` chứa `audio`.
- Kích hoạt `AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)` và xử lý:
  - Interruption notification (`AVAudioSession.interruptionNotification`) khi có cuộc gọi hoặc báo thức.
  - Route change (`AVAudioSession.routeChangeNotification`, lý do `.oldDeviceUnavailable`) để tự động pause khi rút tai nghe.
- Đồng bộ đầy đủ `MPNowPlayingInfoCenter.default().nowPlayingInfo` (tên bài, nghệ sĩ, album, thời lượng, tiến độ hiện tại, `MPMediaItemArtwork`) và `MPRemoteCommandCenter` (Play/Pause, Next, Previous, ChangePlaybackPosition).

---

## 5. Quy Tắc Build & Bảo Mật Enterprise Signing

- **TUYỆT ĐỐI KHÔNG** commit chứng chỉ `.p12`, `.mobileprovision`, mật khẩu keystore hay tệp `.secrets.ps1` vào Git. Toàn bộ hồ sơ ký số nằm tại `Docs/dev-ios/` (đã nằm trong `.gitignore`).
- Khi thêm tệp `.swift` mới vào `ios/MusicPlayer/`, kiểm tra `ios/build_mac.sh` để đảm bảo tệp được gom biên dịch đầy đủ vào binary `arm64`.
- Khi chỉnh sửa App Icon hoặc `LaunchScreen.storyboard`, xác minh bằng các script kiểm tra trong `.agents/skills/deploy-app/scripts/` và đảm bảo icon full-bleed chuẩn mọi kích cỡ trong `Assets.xcassets`.
