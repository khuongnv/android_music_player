# Quy Tắc Kiến Trúc Android Native (`android/`)

Quy chuẩn bắt buộc khi lập kế hoạch, viết mã nguồn và bảo trì phân hệ **Android Native** (Kotlin, Jetpack Compose, AndroidX Media3, Room, Hilt).

---

## 1. Công Nghệ & Môi Trường Chuẩn

- **Namespace / ApplicationId**: `com.apple.android.music`
- **SDK**: `minSdk = 26`, `targetSdk = 34`, `compileSdk = 34`, **JDK 17** (`jvmTarget = "17"`).
- **UI**: Jetpack Compose (BOM `2024.02.02`), Material 3, Navigation Compose, Coil Compose (`2.5.0`).
- **Audio Engine**: AndroidX Media3 `1.2.1` (`media3-exoplayer`, `media3-session`, `media3-ui`). **Cấm** dùng `android.media.MediaPlayer` cũ.
- **Storage**: Room Database `2.6.1` (`MusicDatabase`, KSP), Jetpack DataStore Preferences `1.0.0`, MediaStore `ContentResolver`.
- **DI**: Hilt `2.50` (`@HiltViewModel`, `@Singleton`, `@Module` tại `di/AppModule.kt`).

---

## 2. Clean Architecture & Quy Tắc Phụ Thuộc

Cấu trúc package tại `android/app/src/main/java/com/apple/android/music/`:

```text
├── domain/          # Thuần Kotlin: model/, repository/ (interfaces), usecase/
├── data/            # Triển khai: local/room/, local/mediastore/, local/scanner/, local/updater/, repository/
├── player/          # Media3: MusicService, MusicServiceConnection, AudioFocus & Notification
├── ui/              # Presentation: screens/, components/, navigation/, theme/
├── di/              # Hilt Modules (AppModule.kt)
└── util/            # Helpers thuần (TimeUtils, AudioArtworkFetcher, MediaScannerUtil)
```

- **Quy tắc bất biến**:
  - `domain/` **tuyệt đối không** import `android.*`, `androidx.*`, Room Entity hay Compose.
  - `ui/` chỉ tương tác với `data/` và `player/` thông qua ViewModel (`StateFlow`/`UiState`) và Domain Repository/UseCase — **không** gọi trực tiếp DAO hoặc `MusicService`.
  - Mọi Repository phải có interface trong `domain/repository/` và implementation trong `data/repository/`.

---

## 3. Room Database & Lưu Trữ Dữ Liệu Cục Bộ

- Database chính: `MusicDatabase` (`music_player_db`, hiện tại `version = 3`), gồm các bảng:
  - `SongEntity`, `AlbumEntity`, `ArtistEntity`, `PlaylistEntity`, `PlaylistSongEntity`, `PlaybackActivityEntity`.
- **An toàn schema & dữ liệu người dùng**:
  - Mọi thay đổi schema (thêm cột, thêm bảng, sửa index) **bắt buộc** tăng `version` trong `MusicDatabase` và viết `Migration(old, new)` rõ ràng — **không** dùng `fallbackToDestructiveMigration()` âm thầm làm mất Playlist hoặc lịch sử 24h của người dùng khi chưa được xác nhận.
  - Mọi truy vấn Room, đọc ghi DataStore, quét `MediaStore` / `DocumentFile` **bắt buộc** chạy trên `Dispatchers.IO`.
  - Xử lý an toàn các trường hợp tệp âm thanh bị xóa ngoài ứng dụng, hỏng header hoặc thiếu quyền (`READ_MEDIA_AUDIO` API 33+ / `READ_EXTERNAL_STORAGE` API <= 32).

---

## 4. Audio Pipeline (Media3) & Tiết Kiệm Pin

- Toàn bộ lệnh gọi tới `ExoPlayer` / `MediaController` phải thực thi trên **Main Thread**.
- `MusicService` (`MediaSessionService`) phải khai báo đúng `foregroundServiceType="mediaPlayback"`, xử lý chuẩn:
  - Audio Focus (tạm dừng khi có cuộc gọi, ducking khi có thông báo).
  - `ACTION_AUDIO_BECOMING_NOISY` (tự dừng khi rút tai nghe / ngắt Bluetooth).
  - Không giữ WakeLock hoặc Foreground notification khi phát nhạc đã dừng lâu / hủy service.
- Giải phóng triệt để listener, timer (`SleepTimer`), `MediaController` trong `onCleared()` / `onDestroy()`.

---

## 5. Hiệu Năng Jetpack Compose & Bộ Nhớ

- Tránh recomposition thừa: sử dụng `remember`, `derivedStateOf`, state bất biến (`@Immutable` / `val`), và luôn truyền `key` ổn định cho `LazyColumn` / `LazyVerticalGrid`.
- Ảnh bìa album tải qua Coil với kích thước downsample phù hợp (thumbnail `48.dp`, hero artwork theo màn hình) để tránh OOM khi thư viện có hàng nghìn bài hát.
- Kiểm tra build trước khi hoàn tất tác vụ Android:
  ```powershell
  cd android
  .\gradlew.bat testDebugUnitTest assembleDebug
  ```
