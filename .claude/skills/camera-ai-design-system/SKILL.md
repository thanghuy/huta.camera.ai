---
name: camera-ai-design-system
description: >
  Design system dạng hằng số (const) của app Camera.AI iOS (SwiftUI, casube.ios/CameraAI/DesignSystem)
  và chuỗi tiếng Việt (L10n). Dùng skill này mỗi khi viết, sửa, style hay review bất kỳ
  view SwiftUI nào trong repo; khi đổi màu, font, cỡ chữ, padding, spacing, bo góc, kích
  thước, opacity, animation, icon SF Symbol hay text hiển thị; khi thêm token mới; hoặc
  khi làm các giai đoạn refactor design system (B/C/D). Áp dụng cả khi người dùng chỉ nói
  "chỉnh UI", "đổi màu nút", "sửa chữ", "thêm màn hình", "làm cho giống mockup".
---

# Camera.AI — Design system dạng const

Mục tiêu: **sửa giao diện ở một chỗ.** Mọi giá trị thị giác là hằng số có tên trong
`casube.ios/CameraAI/DesignSystem/Tokens/`; mọi chuỗi hiển thị là hằng số trong `L10n`
(`Core/Localization/L10n.swift`). View chỉ
ghép các tên đó lại — không chứa con số hay mã màu.

Giá trị cụ thể **chỉ** nằm trong file Swift (nguồn sự thật). Tài liệu này mô tả cấu trúc
và quy tắc — đừng chép giá trị vào đây, sẽ lệch.

## Trạng thái

| Giai đoạn | Nội dung | Trạng thái |
|---|---|---|
| A | Tài liệu, `CLAUDE.md`, skill | xong |
| B | Dựng file token + `L10n` (chưa đổi view) | xong — **chưa build-verify trên Mac** |
| C | Chuyển từng view sang token, xoá literal, xoá `Tokens.swift` | xong — **chưa build-verify trên Mac** |
| D | Build + test + so screenshot trước/sau trên Mac | chưa làm |

Toàn bộ view/model đã dùng token + `L10n`; 3 lệnh rà soát bên dưới chỉ còn trúng comment.
Còn giai đoạn D (build, test, so screenshot trên Mac). Cập nhật bảng này và mục "Việc đang dở"
trong `CLAUDE.md` khi xong.

## Quyết định đã chốt

1. **Gom về thang chung.** Giá trị lệch thang được làm tròn về bậc gần nhất; **cách đều
   thì lấy bậc lớn hơn**. Chấp nhận lệch 1–2pt so với mockup gốc. Không tạo token chỉ để
   giữ một con số lẻ. Kích thước component (`Sizes`) và màu giữ chính xác, không làm tròn.
2. **Chuỗi dùng enum hằng số** (`L10n`, kiểu `LocalizedStringKey`, key = tiếng Việt). Bản dịch
   nằm ở `Resources/Localizable.xcstrings` (en); view không viết literal, chỉ đọc `L10n`.
3. Một bộ màu duy nhất (màn camera ép `.preferredColorScheme(.dark)`), chưa làm light/dark
   theo hệ thống.

## Cấu trúc file (`casube.ios/CameraAI/`)

```
DesignSystem/
  Tokens/
    Palette.swift      Lớp 1 — màu GỐC theo sắc + bậc (yellow50…600, sand50…700, charcoal700…970,
                       red/green, placeholderThumbs). Chỉ file này được gọi Color(hex:)
    AppColor.swift     Lớp 2 — màu THEO NGỮ NGHĨA: Brand / Surface / Foreground / Border / Overlay / Match
    Opacity.swift      Mức opacity có tên (gridLine, controlFill, dimmed, matchedGuide…)
    Gradients.swift    Gradient có tên (hero, cta, pill, glass, cardThumb, cardThumbShade, cardIdle,
                       cardSelected, photoButton, scanline) + shutterRing(color:light:)
    AppFont.swift      Đăng ký font Inter + AppFont.Face
    TextStyle.swift    FontSize (thang chữ) + TextStyle (kiểu chữ có tên)
    IconStyle.swift    IconSize (thang icon) + IconStyle (kiểu icon có tên)
    Spacing.swift      Thang khoảng cách xxs…huge (padding VÀ spacing của stack/grid)
    Radius.swift       Thang bo góc sm…xxl + bo góc ngữ nghĩa. Pill → Capsule()
    Sizes.swift        Kích thước cố định: nút, nút chụp, grabber, nét viền, brackets, silhouette
    AppLayout.swift    Vị trí/inset theo màn hình (Onboarding, Camera, Viewfinder, Sheet)
    Motion.swift       Animation có tên (menu, fade, state, pulse, scanline) + Timing + toastTransition
    Elevation.swift    Đổ bóng có tên (menu)
    Icons.swift        enum Icon — tên SF Symbols theo vai trò
  Modifiers/
    View+DesignSystem.swift   .textStyle(_:), .iconStyle(_:), .elevation(_:), .sheetChrome()
  Components/
    SheetHeader.swift         Grabber + tiêu đề + nút đóng cho mọi bottom sheet
    SilhouetteShape.swift     Silhouette thương hiệu (Shape + SilhouetteFigure)
Core/
  Localization/L10n.swift     Onboarding / Camera / Mode / Match (+Hint, Dev) / PoseLibrary
                              (+Category, Difficulty, PoseName) / PhotoLibrary
  Extensions/Color+Hex.swift  Color(hex:) — chỉ Palette dùng
```

Sheet mới phải dùng `SheetHeader` + `.sheetChrome()`.

Tên `AppLayout` / `Elevation` được chọn để tránh trùng `Layout` / `ShadowStyle` của SwiftUI.

## Bảng làm tròn (dùng khi chuyển view ở giai đoạn C)

| Loại | Thang | Giá trị cũ → bậc mới |
|---|---|---|
| Spacing | 2·4·6·8·12·16·20·24·32 (`xxs`…`huge`) | 5→6, 7→8, 9→8, 10→12, 11→12, 14→16, 18→20, 22→24, 28→32 |
| Cỡ chữ | 11·12·13·15·16·18·30 | 13.5→13, 14→15 |
| Cỡ icon | 10·12·14·16·18·28 | 9→10, 13→14, 15→16, 17→18, 20→18 |
| Bo góc | 8·12·16·20·24 + Capsule | 10→12, 18 (card)→20; chip/pill/CTA/badge/toast/grabber (14, 18, 27, 2) → Capsule |
| Thời gian | fast 0.2 · standard 0.3 · slow 0.5 | 0.15, 0.18 → fast |

Ánh xạ style chữ: CTA 16 → `.headline`; tiêu đề sheet 18 → `.title`; tiêu đề onboarding 30 →
`.display`; đoạn mô tả 15 → `.body`; tiêu đề màn xin quyền 14 → `.bodyEmphasis`; menu, chip
danh mục, toast, tên card, nút "Mở Cài đặt" (13/13.5) → `.callout`; zoom, nút tỉ lệ, hint,
layer chip (12) → `.label`; chip chế độ → `.labelCaps`; "CAMERA.AI" → `.eyebrow`; mô tả xin
quyền 12 regular → `.footnote`; badge, phụ đề card, dev chip (11) → `.caption`.

## Quy tắc dùng

- **Hai lớp màu:** view dùng `AppColor.*` (ngữ nghĩa), không dùng `Palette.*` trực tiếp.
  Đổi theme = sửa ánh xạ trong `AppColor`, không động vào view.
- **Không literal trong view:** cấm `Color(hex:)`, `Color.white.opacity(0.x)`, số trong
  `.font / .padding / .frame / cornerRadius / spacing / .shadow / .animation`, chuỗi SF
  Symbol, chuỗi tiếng Việt. Ngoại lệ: `0`, `.infinity`, `1` (hairline) và hằng số hình
  học của path vẽ (`SilhouetteShape`) — những cái đó thuộc về hình vẽ, không phải theme.
- **Icon** là SF Symbol qua `Icon.*`, style qua `.iconStyle(.toolbar)` thay cho
  `.font(.system(size:))` rải rác.
- **Chữ** dùng `TextStyle` qua `.textStyle(.label)`; không gọi `.custom("Inter-…")` hay
  `.font(.system(...))` cho chữ.
- **Chuỗi** có tham số → hàm tĩnh trong `L10n` (vd. `L10n.Match.percent(78)` → "78% khớp").
- Model (`MatchState.config`, `CameraMode.label`, `PoseCategory`, `ReferencePose.name`) cũng
  lấy chuỗi từ `L10n` và màu từ `AppColor.Match`.
- Đặt tên theo **vai trò**, không theo giá trị: `Radius.card`, không phải `Radius.r14`.
  Thang số dùng tên bậc: `Spacing.xs/sm/md/lg/xl…`.

## Thêm token mới

1. Kiểm tra token sẵn có gần nhất — ưu tiên dùng lại / làm tròn về thang (quyết định 1).
2. Nếu thật sự cần: thêm vào đúng file trong `DesignSystem/Tokens/` với comment một dòng nêu nơi dùng.
3. Màu: thêm vào `Palette` trước, rồi ánh xạ ngữ nghĩa trong `AppColor`.
4. Không thêm token "dự phòng" chưa có chỗ dùng.

## Quy trình chuyển một view (giai đoạn C)

1. Chụp screenshot "trước" trên simulator (skill `casube-ios-testing`), nếu có Mac.
2. Thay từng literal bằng token; giá trị lệch thang → bậc gần nhất.
3. Chạy lệnh rà soát bên dưới cho file đó → không còn kết quả.
4. Build + screenshot "sau", so với "trước": chỉ được lệch 1–2pt do làm tròn.
5. Commit mỗi nhóm view một commit.

## Lệnh rà soát literal

Chạy ở `casube.ios/CameraAI`; kết quả ngoài `DesignSystem/Tokens/` và `Core/` là chỗ cần chuyển:

```bash
grep -rnE 'Color\(hex|Color\.(white|black)|\.opacity\([0-9.]+\)' --include=*.swift . | grep -vE '^\./(DesignSystem/Tokens|Core)/'
```

```bash
grep -rnE '\.(padding|frame|font|shadow)\([^)]*[0-9]|cornerRadius: ?[0-9]|spacing: ?[1-9]|duration: ?[0-9]' --include=*.swift . | grep -vE '^\./(DesignSystem/Tokens|Core)/'
```

```bash
grep -rnE 'systemName: ?"|Text\("|"[^"]*[àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđĐ]' --include=*.swift . | grep -vE '^\./(DesignSystem/Tokens|Core)/'
```

Mốc trước giai đoạn C: **16 / 166 / 56** dòng. Sau giai đoạn C: **0 / 0 / 0** (lệnh 3 chỉ
còn trúng comment `///`). Code mới phải giữ nguyên mức này.

## Nguồn gốc giá trị

Mọi token ban đầu lấy từ một mockup HTML (đã xoá khỏi repo). Giờ **token trong `DesignSystem/Tokens/` là
nguồn thiết kế duy nhất**. Muốn đổi giao diện thì sửa token, không còn mockup để đối chiếu.
