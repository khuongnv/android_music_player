# ⚙️ PROCESS_20261215_01_ANDROID — Triển Khai Order & Hiển Thị ID3 Track Number (Android)

- **Ngày thực hiện**: 2026-12-15
- **Module**: `ANDROID` (`android/`)
- **Kế hoạch tham chiếu**: [`PLAN_20261215_01_ANDROID.md`](../plans/PLAN_20261215_01_ANDROID.md)
- **Trạng thái**: ✅ Hoàn thành & Đã xác minh Gradle (`testDebugUnitTest` + `assembleDebug`)

---

## 1. Danh Sách Tệp Đã Tạo / Chỉnh Sửa

### Tạo mới (`[Created]`)
- `android/app/src/main/java/com/apple/android/music/domain/model/SongSortOrder.kt` — Enum 7 chế độ sắp xếp (`TRACK_ASC` mặc định, `TRACK_DESC`, `TITLE_ASC`, `TITLE_DESC`, `ARTIST_ASC`, `DURATION_DESC`, `DURATION_ASC`) và logic sắp xếp số học (bài không có track xếp cuối theo tên A-Z).
- `android/app/src/main/java/com/apple/android/music/util/TrackNumberParser.kt` — Helper chuẩn hóa ID3 `TRCK` (`"102"`, `"102/120"`, `"05/12"`) và MediaStore `CD_TRACK_NUMBER` / `TRACK` (DTTT fallback).
- `android/app/src/test/java/com/apple/android/music/util/TrackNumberParserTest.kt` — Unit test cho parser.
- `android/app/src/test/java/com/apple/android/music/domain/model/SongSortOrderTest.kt` — Unit test cho đủ 7 chế độ sắp xếp và mặc định `TRACK_ASC`.

### Chỉnh sửa (`[Modified]`)
- `android/app/src/main/java/com/apple/android/music/domain/model/Song.kt` — Bổ sung `val trackNumber: Int? = null`.
- `android/app/src/main/java/com/apple/android/music/domain/repository/SettingsRepository.kt` — Khai báo `songSortOrder: Flow<SongSortOrder>` và `setSongSortOrder(order)`.
- `android/app/src/main/java/com/apple/android/music/data/local/room/entity/SongEntity.kt` — Thêm cột `trackNumber: Int? = null`.
- `android/app/src/main/java/com/apple/android/music/data/local/room/MusicDatabase.kt` — Nâng `version = 3 → 4` và thêm `MIGRATION_3_4` (`ALTER TABLE songs ADD COLUMN trackNumber INTEGER DEFAULT NULL`).
- `android/app/src/main/java/com/apple/android/music/di/AppModule.kt` — Đăng ký `.addMigrations(MusicDatabase.MIGRATION_3_4)` để bảo toàn dữ liệu `playlists`, `playlist_songs`, `playback_activities`.
- `android/app/src/main/java/com/apple/android/music/data/local/room/dao/SongDao.kt` — Thêm `updateTrackNumber(...)` và mặc định sắp xếp `getAllSongs()` / `getSongsByAlbum()` theo `trackNumber ASC`.
- `android/app/src/main/java/com/apple/android/music/data/local/scanner/MusicScanner.kt` — Trích xuất ID3 Track Number từ SAF (`METADATA_KEY_CD_TRACK_NUMBER`) & MediaStore (`CD_TRACK_NUMBER` API 30+ / `TRACK`), kèm cơ chế backfill an toàn cho bài đã quét trước đó có `trackNumber == null`.
- `android/app/src/main/java/com/apple/android/music/data/local/mediastore/MediaStoreDataSource.kt` — Đọc `TRACK` / `CD_TRACK_NUMBER` đồng bộ ở `getAllSongs`, `getSongsForAlbum`, `getSongsForArtist`.
- `android/app/src/main/java/com/apple/android/music/data/repository/MusicRepositoryImpl.kt` — Map `trackNumber` trong `SongEntity.toDomain()`.
- `android/app/src/main/java/com/apple/android/music/data/repository/SettingsRepositoryImpl.kt` — Lưu/đọc `song_sort_order` bằng Jetpack DataStore Preferences (mặc định `TRACK_ASC`).
- `android/app/src/main/java/com/apple/android/music/ui/screens/library/LibraryUiState.kt` & `LibraryViewModel.kt` — Dùng chung `domain.model.SongSortOrder` (mặc định `TRACK_ASC`).
- `android/app/src/main/java/com/apple/android/music/ui/screens/songs/SongsViewModel.kt` — Lắng nghe `settingsRepository.songSortOrder`, bổ sung `setSortOrder(order)`, hỗ trợ lọc tìm kiếm cả theo `trackNumber`.
- `android/app/src/main/java/com/apple/android/music/ui/screens/songs/SongsScreen.kt` — Thêm nút chọn Order (icon `SwapVert` + nhãn ngắn màu `AppleRed`) trên `TopAppBar` mở `DropdownMenu` có checkmark `AppleRed`.
- `android/app/src/main/java/com/apple/android/music/ui/components/SongItem.kt` — Hiển thị tinh tế `#102 • Nghệ sĩ` ở dòng phụ (màu `AppleRed` dịu khi đang phát, `Gray93` khi thường; ẩn sạch nếu không có track).

---

## 2. Chi Tiết Room Migration & Lưu Trữ

- **Migration SQL (`MIGRATION_3_4`)**:
  ```sql
  ALTER TABLE songs ADD COLUMN trackNumber INTEGER DEFAULT NULL
  ```
- **DataStore Key**: `song_sort_order` (`String`, default `"TRACK_ASC"`).
- **An toàn dữ liệu**: Không xóa bảng người dùng; bài hát đã tồn tại tự động được backfill `trackNumber` trong lần `refreshMusic()` / quét tiếp theo mà không tạo trùng dòng.

---

## 3. Kết Quả Kiểm Thử & Xác Minh

- **Lệnh kiểm thử**: `cd android; .\gradlew.bat testDebugUnitTest assembleDebug`
- **Kết quả**: `BUILD SUCCESSFUL in 1m 5s`
  - `:app:assembleDebug` — ✅ PASS (tạo APK debug hợp lệ)
  - `:app:testDebugUnitTest` — ✅ PASS (`TrackNumberParserTest` & `SongSortOrderTest`)
- **Rà soát hiệu năng & bộ nhớ**:
  - Toàn bộ thao tác `MediaMetadataRetriever`, `ContentResolver`, Room và DataStore chạy trên `Dispatchers.IO`.
  - `MediaMetadataRetriever` giải phóng đúng trong khối `finally { retriever.release() }`.
  - `LazyColumn` giữ `key = { it.id }` ổn định khi đổi thứ tự sắp xếp.
