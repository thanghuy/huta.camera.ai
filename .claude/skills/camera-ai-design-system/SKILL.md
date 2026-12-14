---
name: camera-ai-design-system
description: >
  Design system dạng hằng số (const) của app Camera.AI iOS (SwiftUI, casube.ios/CameraAI/Theme)
  và chuỗi tiếng Việt (L10n). Dùng skill này mỗi khi viết, sửa, style hay review bất kỳ
  view SwiftUI nào trong repo; khi đổi màu, font, cỡ chữ, padding, spacing, bo góc, kích
  thước, opacity, animation, icon SF Symbol hay text hiển thị; khi thêm token mới; hoặc
  khi làm các giai đoạn refactor design system (B/C/D). Áp dụng cả khi người dùng chỉ nói
  "chỉnh UI", "đổi màu nút", "sửa chữ", "thêm màn hình", "làm cho giống mockup".
---

# Camera.AI — Design system dạng const

Mục tiêu: **sửa giao diện ở một chỗ.** Mọi giá trị thị giác là hằng số có tên trong
`casube.ios/CameraAI/Theme/`; mọi chuỗi hiển thị là hằng số trong `L10n`. View chỉ
ghép các tên đó lại — không chứa con số hay mã màu.

Giá trị cụ thể **chỉ** nằm trong file Swift (nguồn sự thật). Tài liệu này mô tả cấu trúc
và quy tắc — đừng chép giá trị vào đây, sẽ lệch.

## Trạng thái

| Giai đoạn | Nội dung | Trạng thái |
|---|---|---|
| A | Tài liệu, `CLAUDE.md`, skill | xong |
| B | Dựng file token + `L10n` (chưa đổi view) | chưa làm |
| C | Chuyển từng view sang token, xoá literal | chưa làm |
| D | Build + test + so screenshot trước/sau trên Mac | chưa làm |

Hiện tại chỉ có `Theme/Tokens.swift` (màu + gradient) và `Theme/Fonts.swift`
(`AppFont.medium(size)`); view vẫn còn nhiều literal. Khi làm B/C, cập nhật bảng trên
và mục "Việc đang dở" trong `CLAUDE.md`.

## Quyết định đã chốt

1. **Gom về thang chung.** Giá trị lệch thang (vd. cỡ chữ 13.5, padding 9/11/22) được làm
   tròn về bước gần nhất. Chấp nhận lệch 1–2pt so với mockup HTML. Không tạo token chỉ để
   giữ một con số lẻ.
2. **Chuỗi dùng enum hằng số** (`L10n`), không dùng String Catalog (`.xcstrings`) ở giai
   đoạn này.
3. Một bộ màu duy nhất (màn camera ép `.preferredColorScheme(.dark)`), chưa làm light/dark
   theo hệ thống.

## Cấu trúc file (kế hoạch giai đoạn B)

```
Theme/
  Palette.swift      Lớp 1 — màu GỐC theo tên màu (yellow, ink, cream, red500…) + helper Color(hex:)
  AppColor.swift     Lớp 2 — màu THEO NGỮ NGHĨA: Surface / Text / Border / Match / Overlay
  Gradients.swift    Gradient có tên (hero, cta, pill, cardThumb, glass…), chỉ tham chiếu Palette
  Typography.swift   Đăng ký font Inter + thang chữ TextStyle (cỡ, độ đậm, tracking)
  Spacing.swift      Thang khoảng cách (dùng cho padding VÀ spacing của stack)
  Radius.swift       Thang bo góc + bo góc theo ngữ nghĩa (chip, pill, card, sheet…)
  Sizes.swift        Kích thước cố định: icon, nút, nút chụp, thumbnail, độ dày viền, silhouette
  Opacity.swift      Các mức opacity có tên (hoặc gộp vào Palette nếu ít)
  Motion.swift       Animation có tên (fast, standard, slow, scanline…) + thời gian toast
  Icons.swift        Tên SF Symbols: enum Icon { static let flip = "arrow.triangle.2.circlepath" … }
  Modifiers.swift    Style dùng chung: .textStyle(_:), .chipStyle(), .pillBackground()…
L10n/
  L10n.swift         enum L10n { enum Onboarding {…}; enum Camera {…}; enum PoseLibrary {…}; enum Match {…} }
```

`Tokens.swift` và `Fonts.swift` hiện tại được tách vào các file trên rồi **xoá ở cuối giai
đoạn C** (giữ tạm làm alias trong lúc chuyển để build không gãy).

## Quy tắc dùng

- **Hai lớp màu:** view dùng `AppColor.*` (ngữ nghĩa), không dùng `Palette.*` trực tiếp.
  Đổi theme = sửa ánh xạ trong `AppColor`, không động vào view.
- **Không literal trong view:** cấm `Color(hex:)`, `Color.white.opacity(0.x)`, số trong
  `.font / .padding / .frame / cornerRadius / spacing / .shadow / .animation`, chuỗi SF
  Symbol, chuỗi tiếng Việt. Ngoại lệ: `0`, `.infinity`, `1` (hairline) và hằng số hình
  học của path vẽ (`SilhouetteShape`) — những cái đó thuộc về hình vẽ, không phải theme.
- **Icon** cũng là SF Symbol qua `Icon.*`; cỡ icon dùng token trong `Sizes`/`Typography`
  thay cho `.font(.system(size:))` rải rác.
- **Chữ** dùng `TextStyle` qua `.textStyle(.label)`; không gọi `.custom("Inter-…")` hay
  `.font(.system(...))` cho chữ.
- **Chuỗi** có tham số → hàm tĩnh trong `L10n` (vd. `L10n.Match.percent(78)` → "78% khớp").
- Model (`MatchState.config`, `CameraMode.label`, `PoseCategory`, `ReferencePose.name`) cũng
  lấy chuỗi từ `L10n` và màu từ `AppColor.Match`.
- Đặt tên theo **vai trò**, không theo giá trị: `Radius.card`, không phải `Radius.r14`.
  Thang số dùng tên bậc: `Spacing.xs/sm/md/lg/xl…`.

## Thêm token mới

1. Kiểm tra token sẵn có gần nhất — ưu tiên dùng lại / làm tròn về thang (quyết định 1).
2. Nếu thật sự cần: thêm vào đúng file `Theme/` với comment một dòng nêu nơi dùng.
3. Màu: thêm vào `Palette` trước, rồi ánh xạ ngữ nghĩa trong `AppColor`.
4. Không thêm token "dự phòng" chưa có chỗ dùng.

## Quy trình chuyển một view (giai đoạn C)

1. Chụp screenshot "trước" trên simulator (skill `casube-ios-testing`), nếu có Mac.
2. Thay từng literal bằng token; giá trị lệch thang → bậc gần nhất.
3. Chạy lệnh rà soát bên dưới cho file đó → không còn kết quả.
4. Build + screenshot "sau", so với "trước": chỉ được lệch 1–2pt do làm tròn.
5. Commit mỗi nhóm view một commit.

## Lệnh rà soát literal

Chạy ở `casube.ios/CameraAI`; kết quả ngoài `Theme/` và `L10n/` là chỗ cần chuyển:

```bash
grep -rnE 'Color\(hex|Color\.(white|black)|\.opacity\([0-9.]+\)' --include=*.swift . | grep -vE '^\./(Theme|L10n)/'
```

```bash
grep -rnE '\.(padding|frame|font|shadow)\([^)]*[0-9]|cornerRadius: ?[0-9]|spacing: ?[1-9]|duration: ?[0-9]' --include=*.swift . | grep -vE '^\./(Theme|L10n)/'
```

```bash
grep -rnE 'systemName: ?"|Text\("|"[^"]*[àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđĐ]' --include=*.swift . | grep -vE '^\./(Theme|L10n)/'
```

Mốc ban đầu (trước giai đoạn C, 3 lệnh trên lần lượt): **16 / 166 / 56** dòng.
Mục tiêu cuối giai đoạn C: lệnh 1 và 3 về 0; lệnh 2 chỉ còn ngoại lệ hợp lệ (path vẽ).

## Nguồn gốc giá trị

Mọi token ban đầu lấy từ mockup `design-reference/Camera.AI - standalone.html`. Khi mockup
và token mâu thuẫn sau khi đã gom thang, **token thắng** — mockup chỉ là tham khảo ban đầu.
