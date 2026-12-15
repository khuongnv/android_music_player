# Quy Tắc Git, Bảo Mật & Phát Hành (Git & Deployment Rules)

Quy chuẩn quản lý mã nguồn, bảo vệ bí mật trên repository public và quy trình phát hành OTA cho cả Android và iOS Enterprise.

---

## 1. Chiến Lược Nhánh (Branching Strategy)

- **`main`**: Nhánh chính ổn định, luôn sẵn sàng biên dịch và phát hành.
- **`feature/<ten_issue>`**: Nhánh phát triển tính năng mới (tạo từ `main` mới nhất qua skill `issue-start`).
- **`fix/<ten_loi>`** hoặc **`hotfix/<ten_loi>`**: Nhánh sửa lỗi khẩn cấp ngoài kế hoạch.
- **Quy tắc an toàn**:
  - **KHÔNG** tự động `git commit` hoặc `git push` khi chưa có lệnh rõ ràng từ người dùng (ví dụ qua skill `git-sync` hoặc yêu cầu trực tiếp).
  - **KHÔNG** force-push (`git push --force`) lên `main`.

---

## 2. Quy Ước Thông Điệp Commit

- Sử dụng tiêu đề ngắn gọn (có thể dùng prefix chuẩn: `feat:`, `fix:`, `refactor:`, `docs:`, `chore:`, `security:`) kết hợp mô tả tiếng Việt rõ ràng về nghiệp vụ và nền tảng bị tác động (`[Android]`, `[iOS]`, `[Shared]`).
- Ví dụ:
  - Tiêu đề: `feat(ios): bổ sung hẹn giờ ngủ trong Cài đặt và cân đối thanh menu`
  - Nội dung chi tiết: Liệt kê gạch đầu dòng các thay đổi chính và tham chiếu tệp log (`Docs/processes/...` hoặc `Docs/fixes/...`).

---

## 3. Bảo Mật Repository Public (BẮT BUỘC KIỂM TRA TRƯỚC MỖI COMMIT)

Repository này ở chế độ **Public** trên GitHub. Trước khi `git add` / `git commit`, **bắt buộc** rà soát `git status` để chắc chắn KHÔNG đưa lên các tệp nhạy cảm:
- `Docs/dev-ios/**` (chứng chỉ `.p12`, `.mobileprovision`, provisioning profiles).
- `*.p12`, `*.mobileprovision`, `*.cer`, `*.key`, `*.pem`.
- `.secrets.ps1` hoặc bất kỳ token Telegram / GitHub PAT / mật khẩu SSH Mac nào.
- Keystore production hoặc thông tin IP/mật khẩu nội bộ không được che chắn.

---

## 4. Quy Chuẩn Phát Hành & CI/CD (`deploy-app`)

Việc build release, gắn Git tag và phát hành GitHub Releases được tự động hóa qua skill [`.agents/skills/deploy-app/SKILL.md`](../../.agents/skills/deploy-app/SKILL.md):

| Nền tảng | Git Tag | Cơ Chế Build & Phân Phối | Release Assets |
| :--- | :--- | :--- | :--- |
| **Android** | `vX.Y.Z` | GitHub Actions (`.github/workflows/release.yml`) & `deploy.ps1` | `app-release.apk` |
| **iOS Enterprise** | `ios-vX.Y.Z` | Remote Mac M1 Pro (`build_mac.sh` + `deploy_ios.ps1`), ký VNPT Enterprise | `MusicPlayer-ios-X.Y.Z.ipa`, `manifest.plist`, `MusicPlayer-ios-X.Y.Z-qr.png` |

---

## 5. Vòng Đời Tài Liệu Quản Lý (`Docs/`)

Hệ thống tài liệu vòng đời gồm 2 lớp bổ trợ nhau:
1. **Vòng đời theo phiên làm việc (Lifecycle Docs)**:
   - `Docs/plans/PLAN_YYYYMMDD_XX_{ANDROID|IOS|SHARED}.md`: Kế hoạch trước khi code.
   - `Docs/processes/PROCESS_YYYYMMDD_XX_{ANDROID|IOS|SHARED}.md`: Nhật ký thực thi sau khi code.
   - `Docs/fixes/FIX_YYYYMMDD_XX_{ANDROID|IOS|SHARED}.md`: Nhật ký vá lỗi ngoài kế hoạch.
   - `Docs/history/HISTORY_YYYYMMDD.md`: Bản đóng gói lịch sử định kỳ.
2. **Nhật ký truy vết tổng hợp (`Docs/logs/`)**:
   - Duy trì tương thích với `AGENTS.md` (tạo/cập nhật `Docs/logs/YYYY-MM-DD_<slug>.md` và `Docs/logs/README.md` cho các cột mốc lớn hoặc phiên Swarm).
