# Plan: dải kiểu chụp cuộn mượt (`ModeCarousel`)

Nhánh: `feature/chinh-khung-chup`. Trạng thái: **GĐ 1–4 đã code** (chưa build Xcode); còn GĐ 5 (Mac + máy thật).
Đổi quyết định đã chốt sau lần thử máy thật đầu tiên ("dải 6 kiểu cố định") sang dải **cuộn, tự dừng giữa**, để thêm kiểu chụp
sau này không phải ép chữ hay đổi layout.

## 1. Quyết định đã chốt

| # | Quyết định |
|---|---|
| 1 | Mỗi mục giữ **thumbnail + chữ** (`ModeThumbnail` + `mode.label`) |
| 2 | **Chọn khi dừng hẳn**, không chọn trong lúc đang cuộn |
| 3 | Làm cùng đợt cho **dải dọc (`ModeStrip`)** và **danh sách ngang (`ModeList`)** |
| 4 | Mặc định **không** thêm pill cố định ở giữa: mục đang chọn giữ kiểu hiện tại (vòng vàng + nền kính tô màu). Thêm pill chỉ khi thử máy thật thấy cần |
| 5 | **Chưa** làm vuốt trên vùng preview để đổi kiểu (dễ đụng chạm-lấy-nét và pinch zoom) |

## 2. Hành vi

- Cuộn ngang (dọc khi máy nằm ngang), mục đang chọn **tự dừng đúng giữa** (snap).
- Hai đầu dải có đệm để mục đầu và mục cuối cũng vào giữa được.
- Bấm một mục: dải trượt đưa nó vào giữa, rồi chọn (cùng đường chọn như cuộn).
- Trong lúc cuộn: chưa đổi `store.shotMode` → `pipeline.configure` không chạy lại liên tục. Khi dừng hẳn mới chọn mục nằm giữa.
- Rung nhẹ **một lần** khi chọn xong (không rung mỗi mục lướt qua).
- Đồng bộ hai chiều: khi `store.shotMode` đổi từ nơi khác (toast "chuyển sang Nhóm", khôi phục lúc mở app, xoay máy làm đổi layout), dải tự cuộn tới mục đó.
- Khoá dải khi đang chụp / mở Xem lại. **Không** khoá khi đang đếm ngược: `CaptureFlow` vốn cho đổi kiểu lúc đếm ngược và huỷ đếm ngược (giữ hành vi cũ).
- Reduce Motion: nhảy thẳng tới mục, không trượt.
- VoiceOver: mỗi mục vẫn là nút có trait `isSelected`, chọn được bằng thao tác thường, không bắt buộc cuộn. Thêm gợi ý "Vuốt để đổi kiểu chụp".

## 3. Kiến trúc

### 3.1 Phần thuần (`// PURE`, test được trên Linux)
`Features/Camera/ModeCarouselPolicy.swift` (cùng loại với `CaptureFlow`, `CameraLayout`):
- `commit(selected:, centered:, isScrolling:, isLocked:) -> ShotMode?` — trả về kiểu cần chọn, hoặc nil khi: đang cuộn, đang khoá, hoặc mục giữa đã là mục đang chọn. Đây là chỗ chặn vòng lặp "chọn → cuộn tới → chọn lại".
- `edgeInset(viewport:, item:)` — phần đệm hai đầu để mục đầu/cuối vào giữa.
- Quy tắc khoá nhận trạng thái bằng tham số (giai đoạn của `CaptureFlow`), không import UI.

### 3.2 Phần giao diện
- `Features/Camera/Components/ModeCarousel.swift`: container generic theo trục (ngang/dọc) và danh sách mục, dựng bằng `ScrollView` + `scrollTargetLayout` + `scrollTargetBehavior(.viewAligned)` + `scrollPosition(id:)` + `onScrollPhaseChange` + `contentMargins` (đều có từ iOS 17/18). Giữ toàn bộ logic cuộn một chỗ.
- `ModeStrip` và `ModeList` thu lại thành "cách vẽ một mục" (thumbnail + chữ dọc / hàng ngang), truyền cho `ModeCarousel`. Dùng chung logic chọn, đồng bộ, rung, khoá, Reduce Motion.
- Danh sách lấy từ `ShotMode.allCases` (sau này `ShotSpec.all`): thêm kiểu mới không phải sửa view.
- Dùng `HStack`/`VStack` thường khi còn ≤ ~30 mục; chuyển `Lazy*` nếu số kiểu tăng nhiều (thumbnail là hình vẽ nên nhẹ).

### 3.3 Token và chuỗi (quy tắc 1 và 2)
- `AppLayout.Camera`: độ rộng một mục, khoảng cách giữa các mục (thay cho cột chia đều).
- `AppLayout.CameraLandscape`: chiều cao một hàng, khoảng cách hàng.
- `Motion`: dùng lại `Motion.mode`; thêm token nếu cần cho trượt tới mục (có nhánh Reduce Motion qua `Motion.resolve`).
- `L10n.Camera.A11y`: gợi ý VoiceOver mới + bản dịch tiếng Anh trong `Localizable.xcstrings`.

## 4. Các giai đoạn

### GĐ 0 — Đã xong: chốt quyết định (mục 1).

### GĐ 1 — Token + chuỗi
Thêm token layout, chuỗi gợi ý VoiceOver (vi + en). Chưa đổi hành vi.

### GĐ 2 — Logic thuần + test
`ModeCarouselPolicy` + `ModeCarouselPolicyTests`. Chạy `test-pure-linux.sh`. Thêm file vào danh sách thuần trong `CLAUDE.md`.

### GĐ 3 — `ModeCarousel` + viết lại `ModeStrip`, `ModeList`
- Container generic, hai cách vẽ mục.
- `#Preview` trong `#if DEBUG`: 6 mục và 20 mục giả để kiểm tràn.
- Giữ nguyên thumbnail, màu chọn, `.accessibilityLabel(shotModes)`.

### GĐ 4 — Nối vào `CameraStore`
- Đồng bộ hai chiều với `store.shotMode` (toast Nhóm, khôi phục từ `UserDefaults`, đổi layout dọc ↔ ngang).
- Khoá theo giai đoạn của `CaptureFlow`.
- Kiểm tra `modeChanged` chỉ bắn một lần mỗi lần chọn.

### GĐ 5 — Kiểm chứng và fixbug
1. Linux: `casube.ios/scripts/test-pure-linux.sh` pass (kèm test chính sách).
2. Mac: `casube.ios/scripts/verify.sh` build + test; chụp screenshot dải dọc và ngang.
3. Máy thật (cảm giác "mượt" chỉ đánh giá được ở đây).
4. Mỗi vòng sửa chỉ chỉnh token hoặc chính sách, thêm test hồi quy cho lỗi đã gặp.

## 5. Kế hoạch test

**Thuần (`ModeCarouselPolicyTests`, chạy được trên Linux):**
- Đang cuộn → không chọn (nil).
- Dừng, mục giữa khác mục đang chọn → trả về mục giữa.
- Dừng, mục giữa đã là mục đang chọn → nil (không vòng lặp).
- Đang khoá (đếm ngược / chụp / Xem lại) → nil, kể cả khi mục giữa khác.
- `edgeInset` đúng với nhiều kích thước màn, và không âm khi mục rộng hơn khung nhìn.
- Giai đoạn của `CaptureFlow`: ngắm và đếm ngược cho đổi kiểu; đang chụp và Xem lại thì khoá.

**iOS-only (Mac, bỏ khỏi script Linux như `MoreOptionTests`):**
- Số mục của dải = số `ShotMode`, đúng thứ tự.
- Chọn một mục cập nhật `store.shotMode` đúng một lần.

**Benchmark:** không có đường nóng mới (không chạy mỗi frame). Chỉ đo cảm giác cuộn trên máy thật. Giữ nguyên benchmark `FrameMatcher` để chắc việc đổi kiểu không làm chậm.

## 6. Checklist máy thật (cảm giác)

1. Vuốt chậm và vuốt nhanh: luôn dừng đúng giữa, không kẹt nửa chừng.
2. Vuốt nhanh qua nhiều kiểu: khung căn và pill **không** nhấp nháy qua từng kiểu, chỉ đổi khi dừng.
3. Bấm mục ở rìa: trượt vào giữa rồi chọn.
4. Toast "chuyển sang Nhóm": dải tự cuộn tới Nhóm.
5. Tắt rồi mở lại app: dải cuộn sẵn tới kiểu đã lưu, không nháy.
6. Xoay máy giữa chừng khi đang cuộn: không mất vị trí, không đổi kiểu ngoài ý muốn.
7. Đang đếm ngược: đổi kiểu thì đếm ngược bị huỷ (hành vi cũ). Đang chụp: không đổi được kiểu.
8. Reduce Motion bật: không trượt. VoiceOver: chọn được từng kiểu.
9. Dải 20 mục giả (preview): cuộn đủ mượt, không giật.

## 7. Rủi ro

| Rủi ro | Giảm thiểu |
|---|---|
| Vòng lặp: chọn → cuộn tới → chọn lại | Chính sách trả nil khi mục giữa đã là mục đang chọn; test |
| Đổi kiểu liên tục lúc cuộn làm pipeline cấu hình lại nhiều lần | Chỉ chọn khi dừng hẳn |
| Mất vị trí khi xoay máy hoặc layout đổi | Cuộn lại theo `store.shotMode` mỗi khi dải xuất hiện |
| Cuộn trơn tuột hoặc kẹt giữa hai mục | Chỉnh trên máy thật (điểm dừng, đệm hai đầu) |
| API cuộn khác nhau theo bản iOS | Dùng API iOS 17/18 đã có trong mục tiêu iOS 18+; ghi lại nếu phát hiện khác biệt |
| Phần SwiftUI chưa build | Nói rõ "chưa build" cho tới khi chạy `verify.sh` trên Mac |

## 8. Ngoài phạm vi

- Vuốt trên preview để đổi kiểu.
- Chuyển sang chữ thuần như iOS (chỉ cần khi có hàng chục kiểu).
- Phân nhóm kiểu chụp thành các mục (ví dụ "Người", "Vật").
- Thêm kiểu chụp mới.

## 9. Tiêu chí hoàn thành

- `ModeStrip` và `ModeList` cuộn, tự dừng giữa, chỉ chọn khi dừng.
- Logic chọn nằm trong file thuần có test pass trên Linux.
- `verify.sh` trên Mac build OK, screenshot dọc và ngang đã xem.
- Checklist máy thật mục 6 đã chạy.
- `CLAUDE.md` cập nhật: bỏ "dải 6 kiểu cố định", thêm file thuần mới vào danh sách, ghi trạng thái vào mục "Việc đang dở".

## 10. Cập nhật 2026-12-15: dải chip (thay thumbnail + nhãn)

Quyết định: chip (icon + tên) dạng capsule như `CameraPillFace`, vẫn snap giữa và chọn khi dừng; chữ vàng đổi ngay khi cuộn
qua giữa; dải dọc dùng chip rộng bằng nhau; mỗi kiểu có `glyph` trong dòng `ShotSpec`.

- **Vì sao đổi cách đo:** `.viewAligned` chỉ căn giữa khi mọi mục dài bằng nhau, và `scrollPosition(id:)` có lúc trả rỗng
  khi dừng (video 2026-12-15: cuộn tới Nhóm, không chọn, dải quay về). Nay mỗi chip báo khung của nó, `ModeCarouselGeometry`
  tìm chip gần giữa nhất từ vị trí cuộn (luôn có đáp án), `ModeCarouselSnap` (`ScrollTargetBehavior`) đưa chip đó vào giữa.
- **Hai trạng thái:** `highlighted` (chip ở giữa lúc cuộn: chỉ đổi màu + haptic) và `selection` (đổi khi dừng hẳn).
  Bấm chip: `selection` đổi ngay, `target` giữ highlight khỏi quét qua các chip ở giữa đường.
- **Checklist máy thật thêm:** (a) vuốt mạnh tới Nhóm rồi thả: chọn Nhóm, không quay về; (b) thả giữa hai chip: trượt vào chip gần
  hơn; (c) chip đầu và cuối căn giữa được; (d) ngón tay đặt lên chip không sáng trắng; (e) cột dọc khi xoay ngang: "NGƯỜI & CẢNH"
  co chữ vừa chip; (f) mọi icon hiện (tên SF Symbol trong `Icon.glyph*`, `ShotModeStyleTests` kiểm trên Mac).
- **Rủi ro còn mở:** `onScrollGeometryChange` / `ScrollPosition.scrollTo` có tính contentInsets không (chưa kiểm); chip chưa đo
  được lúc khởi động nên dải ẩn đến lần căn giữa đầu tiên (`isPlaced`).
