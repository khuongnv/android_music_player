# 📋 PLAN_20261215_01_ANDROID — Order Danh Sách Bài Hát & Hiển Thị Track ID (Android Native)

- **Ngày lập kế hoạch**: 2026-12-15
- **Module**: `ANDROID` (`android/`)
- **Kế hoạch tổng quan**: [`PLAN_20261215_01_SHARED.md`](./PLAN_20261215_01_SHARED.md)
- **Trạng thái**: ⏳ Chờ duyệt (Plan Only)

---

## 1. Phân Tích Hiện Trạng (`android/`)

- **`Song.kt` (Domain)** & **`SongEntity.kt` (Room)**: Hiện chưa có trường `trackNumber`.
- **`MusicDatabase.kt` & `AppModule.kt`**: Đang ở `version = 3` và dùng `fallbackToDestructiveMigration()`. Cần bổ sung `MIGRATION_3_4` rõ ràng để bảo toàn `playlists`, `playlist_songs`, `playback_activities` của người dùng.
- **`MusicScanner.kt`**:
  - `processFile(DocumentFile)`: chưa đọc `MediaMetadataRetriever.METADATA_KEY_CD_TRACK_NUMBER`.
  - `scanMediaStore()`: chưa query `MediaStore.Audio.Media.TRACK` / `CD_TRACK_NUMBER`.
  - Cả 2 hàm hiện `return`/`continue` ngay khi `songDao.getSongByPath(...) != null`, nên bài hát đã quét từ trước sẽ không tự được điền `trackNumber` nếu không có bước backfill.
- **`SongsViewModel.kt` & `LibraryUiState.kt`**:
  - `SongSortOrder` đang nằm sai tầng (trong `ui/screens/library/LibraryUiState.kt`) và chỉ có 2 giá trị `NAME_ASC`, `NAME_DESC`.
  - `SongsViewModel` hardcode `_sortOrder = MutableStateFlow(SongSortOrder.NAME_ASC)`, chưa có hàm `setSortOrder(...)` và chưa lưu vào DataStore.
- **`SongsScreen.kt` & `SongItem.kt`**:
  - `SongsScreen` chưa có nút/menu chọn thứ tự sắp xếp.
  - `SongItem` chưa hiển thị thông tin `trackNumber`.

---

## 2. Kế Hoạch Triển Khai Theo Tầng (Clean Architecture)

### 2.1. Domain Layer (`domain/`)
1. **`domain/model/Song.kt`**:
   - Bổ sung trường `val trackNumber: Int? = null` (giữ default `null` để không phá vỡ call-sites cũ).
2. **`domain/model/SongSortOrder.kt`** *(Tạo mới — chuẩn hóa về Domain layer)*:
   - Định nghĩa enum `SongSortOrder`:
     - `TRACK_ASC` *(Mặc định)*
     - `TRACK_DESC`
     - `TITLE_ASC`
     - `TITLE_DESC`
     - `ARTIST_ASC`
     - `DURATION_DESC`
     - `DURATION_ASC`
   - Cung cấp thuộc tính `displayName: String` tiếng Việt và hàm mở rộng/helper sắp xếp chuẩn hóa (bài `trackNumber == null || trackNumber <= 0` luôn xếp cuối khi order theo Track ID).
3. **`domain/repository/SettingsRepository.kt`**:
   - Bổ sung:
     - `val songSortOrder: Flow<SongSortOrder>`
     - `suspend fun setSongSortOrder(order: SongSortOrder)`

### 2.2. Data Layer (`data/` & `di/`)
1. **Room Schema & Non-Destructive Migration**:
   - **`data/local/room/entity/SongEntity.kt`**: Thêm `val trackNumber: Int? = null`.
   - **`data/local/room/MusicDatabase.kt`**:
     - Nâng `version = 3` → `version = 4`.
     - Thêm `MIGRATION_3_4`:
       ```kotlin
       val MIGRATION_3_4 = object : Migration(3, 4) {
           override fun migrate(db: SupportSQLiteDatabase) {
               db.execSQL("ALTER TABLE songs ADD COLUMN trackNumber INTEGER DEFAULT NULL")
           }
       }
       ```
   - **`di/AppModule.kt`**: Đăng ký `.addMigrations(MusicDatabase.MIGRATION_3_4)` trong `DatabaseModule.provideDatabase(...)` (giữ an toàn dữ liệu khi nâng cấp từ v3 lên v4).
   - **`data/local/room/dao/SongDao.kt`**:
     - Bổ sung `@Query("UPDATE songs SET trackNumber = :trackNumber WHERE id = :songId") suspend fun updateTrackNumber(songId: Long, trackNumber: Int?)`.
     - Điều chỉnh thứ tự mặc định của `getAllSongs()` / `getSongsByAlbum()` nếu phù hợp (ưu tiên `CASE WHEN trackNumber IS NULL OR trackNumber <= 0 THEN 1 ELSE 0 END, trackNumber ASC, title ASC`).
2. **Trích xuất & Backfill `trackNumber`**:
   - **`data/local/scanner/MusicScanner.kt`**:
     - Viết helper `parseTrackNumber(raw: String?): Int?` xử lý `"102"`, `"102/120"`, `"01/12"`, loại bỏ `<= 0`.
     - Trong `processFile(DocumentFile)`:
       - Đọc `retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_CD_TRACK_NUMBER)` -> `parseTrackNumber(...)`.
       - Nếu `existingSong != null`: chỉ chạy `retriever` khi `existingSong.trackNumber == null` để backfill `songDao.updateTrackNumber(existingSong.id, trackNumber)`, tránh giảm hiệu năng các lần quét sau.
     - Trong `scanMediaStore()`:
       - Thêm `MediaStore.Audio.Media.TRACK` (và `MediaStore.Audio.Media.CD_TRACK_NUMBER` trên `Build.VERSION.SDK_INT >= Build.VERSION_CODES.R`) vào `projection`.
       - Ưu tiên `parseTrackNumber(cdTrackNumber)`; fallback sang `TRACK` (nếu `track > 0`: API < 30 xử lý `if (track >= 1000) track % 1000 else track`).
       - Backfill `trackNumber` cho bản ghi cũ đang bị `null` trong Room.
   - **`data/local/mediastore/MediaStoreDataSource.kt`**:
     - Bổ sung đọc `TRACK` / `CD_TRACK_NUMBER` vào `SONG_PROJECTION` và map vào `Song.trackNumber` cho đồng bộ toàn bộ nguồn dữ liệu.
   - **`data/repository/MusicRepositoryImpl.kt`**:
     - Cập nhật `SongEntity.toDomain()` truyền `trackNumber = trackNumber`.
3. **Lưu cấu hình sắp xếp (DataStore)**:
   - **`data/repository/SettingsRepositoryImpl.kt`**:
     - Thêm `PreferencesKeys.SONG_SORT_ORDER = stringPreferencesKey("song_sort_order")`.
     - Mặc định trả về `SongSortOrder.TRACK_ASC` nếu chưa có giá trị hoặc parse lỗi.

### 2.3. Presentation / UI Layer (`ui/`)
1. **`ui/screens/songs/SongsViewModel.kt`**:
   - Inject thêm `SettingsRepository` (và `MusicRepository` nếu cần kích hoạt backfill nhẹ lần đầu).
   - Lắng nghe `settingsRepository.songSortOrder` kết hợp `getSongsUseCase()` và `_searchQuery` để tạo `SongsUiState(songs, sortOrder, isLoading)`.
   - Thêm hàm `setSortOrder(order: SongSortOrder)` lưu vào `settingsRepository` trên `viewModelScope`.
2. **`ui/screens/library/LibraryUiState.kt` & `LibraryViewModel.kt`**:
   - Chuyển sang dùng chung `com.apple.android.music.domain.model.SongSortOrder` (mặc định `TRACK_ASC`) để tránh trùng lặp enum và đồng bộ logic sắp xếp.
3. **`ui/screens/songs/SongsScreen.kt`**:
   - Trên `TopAppBar.actions`: Bổ sung nút **Sắp xếp (Order)** phong cách Apple Music (icon `Icons.Default.SwapVert` + nhãn chế độ ngắn màu `AppleRed`).
   - Mở `DropdownMenu` (bo góc `16.dp`, nền kính mờ/surface theo `LocalIsDarkTheme`) liệt kê đầy đủ các tùy chọn sắp xếp, hiển thị dấu check `Icons.Default.Check` màu `AppleRed` cho mục đang chọn.
   - Giữ `LazyColumn` dùng `key = { it.id }` ổn định để animation/scroll mượt 60/120 FPS.
4. **`ui/components/SongItem.kt`**:
   - Bổ sung tham số tùy chọn `showTrackNumber: Boolean = true`.
   - Hiển thị Track ID tinh tế ngay đầu dòng phụ:
     - Nếu `showTrackNumber && song.trackNumber != null && song.trackNumber > 0`: hiển thị `#${song.trackNumber}` (chữ đậm nhẹ / tabular font, màu `AppleRed` khi `isPlaying`, màu `Gray93` khi thường) nối bằng ` • ` trước `${song.artist}`.
     - Giữ nguyên layout `54.dp` artwork và không gây tràn chữ trên màn hình nhỏ (`maxLines = 1, TextOverflow.Ellipsis`).

---

## 3. Kế Hoạch Kiểm Thử & Xác Minh (Verification)

1. **Unit Tests (`android/app/src/test/`)**:
   - Viết unit test kiểm tra `parseTrackNumber` (`"102"`, `"102/120"`, `"01"`, `"0"`, `""`, `null`, `"abc"`).
   - Viết unit test kiểm tra hàm sort cho đủ 7 chế độ của `SongSortOrder` (đặc biệt: sắp xếp số học `2 < 10 < 102`, bài không có `trackNumber` luôn nằm cuối).
2. **Build & Compile Verification**:
   ```powershell
   cd android
   .\gradlew.bat testDebugUnitTest assembleDebug
   ```
3. **Kiểm tra nâng cấp DB & hiệu năng**:
   - Đảm bảo `MIGRATION_3_4` giữ nguyên bảng `playlists`, `playlist_songs`, `playback_activities`.
   - Đảm bảo toàn bộ thao tác Room/MediaStore/MediaMetadataRetriever chạy trên `Dispatchers.IO`.
   - Không rò rỉ `MediaMetadataRetriever` (đã có khối `finally { retriever.release() }`).
