# ⚙️ PROCESS_20261215_01_SHARED — Tổng Hợp Thực Thi Order & Hiển Thị ID3 Track Number (Android & iOS)

- **Ngày thực hiện**: 2026-12-15
- **Kế hoạch tham chiếu**: [`PLAN_20261215_01_SHARED.md`](../plans/PLAN_20261215_01_SHARED.md)
- **Nhật ký từng nền tảng**:
  - Android: [`PROCESS_20261215_01_ANDROID.md`](./PROCESS_20261215_01_ANDROID.md)
  - iOS: [`PROCESS_20261215_01_IOS.md`](./PROCESS_20261215_01_IOS.md)
- **Trạng thái**: ✅ Hoàn thành 100% Parity (Android & iOS)

---

## 1. Xác Nhận Đồng Bộ Đa Nền Tảng (Cross-Platform Parity)

| Hạng mục | Android (`android/`) | iOS (`ios/`) | Trạng thái |
| :--- | :--- | :--- | :---: |
| Trích xuất ID3 Track Number | SAF (`METADATA_KEY_CD_TRACK_NUMBER`) + MediaStore (`CD_TRACK_NUMBER` / `TRACK`) | `AVURLAsset.load(.metadata)` (ID3 `TRCK` / M4A `trkn`) + `MPMediaItem.albumTrackNumber` | ✅ Parity |
| Tương thích dữ liệu cũ | Room `MIGRATION_3_4` + backfill không xóa dữ liệu | `Song.trackNumber: Int?` tương thích ngược `Codable` | ✅ Parity |
| Mặc định sắp xếp | `TRACK_ASC` (1 → 102 → 120, thiếu track xếp cuối A-Z) | `.trackAsc` (cùng quy tắc số học & fallback) | ✅ Parity |
| Đủ 7 chế độ Order | Track ↑/↓, Tên A-Z/Z-A, Nghệ sĩ A-Z, Thời lượng Dài/Ngắn | Track ↑/↓, Tên A-Z/Z-A, Nghệ sĩ A-Z, Thời lượng Dài/Ngắn | ✅ Parity |
| Lưu lựa chọn người dùng | DataStore (`song_sort_order`) | `@AppStorage("songs_sort_order")` | ✅ Parity |
| Hiển thị trên danh sách | `#102 • Nghệ sĩ` ở dòng phụ (`SongItem`) | `#102 • Nghệ sĩ` ở dòng phụ (`SongsView` & `LibraryView`) | ✅ Parity |
| Đồng bộ Queue phát nhạc | Phát theo đúng danh sách đã sắp xếp | Phát theo đúng danh sách đã sắp xếp | ✅ Parity |

---

## 2. Bước Tiếp Theo Đề Xuất
- Chạy thử ứng dụng trên thiết bị Android (APK debug tại `android/app/build/outputs/apk/debug/app-debug.apk`) — lần quét đầu tiên sau khi nâng cấp sẽ tự động backfill `trackNumber` cho các bài hát hiện có trong Room.
- Khi sẵn sàng phát hành lên thiết bị iOS / Android, gọi skill `deploy-app`; khi muốn đẩy mã nguồn lên GitHub, gọi skill `git-sync`.
