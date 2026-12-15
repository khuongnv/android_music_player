# Quy Tắc UI/UX & Đồng Bộ Đa Nền Tảng (Apple Music x Liquid Glass Parity)

Quy chuẩn đảm bảo **Android** và **iOS** duy trì trải nghiệm thẩm mỹ đồng nhất theo phong cách **Apple Music x Liquid Glass** và đạt độ đồng bộ tính năng (**Feature Parity 100%**).

> **Tài liệu chuẩn tham chiếu bắt buộc**:
> - [`.agents/rules/ui-ux-apple-music.md`](../../.agents/rules/ui-ux-apple-music.md)
> - [`Docs/UI_UX_STYLE_GUIDE.md`](../UI_UX_STYLE_GUIDE.md)
> - [`Docs/UI_UX_DESIGN_STANDARDS.md`](../UI_UX_DESIGN_STANDARDS.md)

---

## 1. Hệ Màu & Vật Liệu (Color Tokens & Liquid Glass)

| Token | Giá Trị Hex | Android (`Color.kt`) | iOS (`LiquidGlassStyle.swift`) | Vai Trò |
| :--- | :--- | :--- | :--- | :--- |
| Primary Accent | `#FA2D55` | `AppleRed` | `Color(hex: "#FA2D55")` | CTA, active tab, slider track, active shuffle/repeat |
| Dark Background | `#000000` | `DarkBackground` | `.black` | Nền AMOLED đen thuần cho Dark Mode |
| Dark Surface | `#1C1C1E` | `DarkSurface` | `.secondarySystemBackground` | Card, dock, surface phụ |
| Dark Elevated | `#2C2C2E` | `DarkSurfaceVariant` | `.tertiarySystemBackground` | Surface nâng, viền kính, hover |
| Light Background | `#FFFFFF` | `LightBackground` | `.white` | Nền sáng thuần cho Light Mode |
| Secondary Text | `#8E8E93` | `Gray93` | `.secondary` | Nghệ sĩ, thời lượng, icon inactive |

- **Cấm kỵ**: Không dùng màu Material Blue/Purple mặc định cho nút điều hướng hoặc trình phát; không dùng nền xám đục thay cho đen thuần `#000000` ở Dark Mode.
- **Liquid Glass**: Thanh điều hướng nổi (floating pill dock), MiniPlayer nổi và nền NowPlaying phải dùng kính mờ (`RenderEffect` / alpha + viền sáng mảnh trên Android; `.ultraThinMaterial` + rim stroke trên iOS).

---

## 2. Chuyển Động & Cảm Giác Tương Tác (Motion & Physics)

- **Không dùng Linear Easing** cho các tương tác người dùng chính.
- **NowPlaying Artwork Scale**:
  - Đang phát: `scale = 1.0` với đổ bóng màu động theo bìa album.
  - Tạm dừng: `scale = 0.85` với hiệu ứng lò xo (Spring physics).
- **MiniPlayer**: Nằm cố định phía trên floating dock, chiều cao `60-64pt/dp`, bo góc `14pt/dp`, hỗ trợ chạm mở `NowPlaying`, có thanh tiến trình siêu mảnh (`2dp/pt`) màu `#FA2D55`.
- **Song Row**: Chiều cao `60-64dp/pt`, thumbnail `48x48` bo góc `8`, Hairline Divider `0.5dp/pt` thụt lề bắt đầu từ cột chữ (`72dp/pt`) — không đè lên ảnh bìa.

---

## 3. Ma Trận Đồng Bộ Tính Năng (Cross-Platform Parity Checklist)

Mỗi khi thêm mới hoặc thay đổi tính năng ở một nền tảng, **bắt buộc** rà soát ảnh hưởng lên nền tảng còn lại:

| Màn Hình / Tính Năng | Android (`android/`) | iOS (`ios/`) |
| :--- | :--- | :--- |
| Thư viện (Library) | `LibraryScreen.kt` | `LibraryView.swift` |
| Danh sách Bài hát (Songs) | `SongsScreen.kt` | `SongsView.swift` |
| Album & Chi tiết Album | `AlbumsScreen.kt`, `AlbumDetailScreen.kt` | `AlbumsView.swift`, `AlbumDetailView.swift` |
| Danh sách phát (Playlists) | `PlaylistsScreen.kt` | `PlaylistsView.swift` |
| Ký ức 24h (Interactive Timeline) | `TimelineScreen.kt` | `TimelineView.swift` |
| MiniPlayer & Now Playing | `MiniPlayer.kt`, `NowPlayingScreen.kt` | `MiniPlayerView.swift`, `NowPlayingView.swift` |
| Hẹn giờ ngủ (Sleep Timer) | Settings + NowPlaying | `SleepTimerManager.swift` (Settings + NowPlaying) |
| Cài đặt & Cập nhật OTA | `SettingsScreen.kt`, `UpdateRepositoryImpl.kt` | `SettingsView.swift`, `InHouseUpdater.swift` |

- Nếu yêu cầu của người dùng chỉ triển khai trước trên 1 nền tảng, phải ghi chú rõ trạng thái **Pending Parity** cho nền tảng còn lại trong file `PLAN_...` hoặc `PROCESS_...`.
