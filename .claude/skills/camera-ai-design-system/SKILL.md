---
name: camera-ai-design-system
description: >
  Design system dạng hằng số (const) của app Camera.AI iOS (SwiftUI, casube.ios/CameraAI/DesignSystem)
  và chuỗi hiển thị (L10n, tiếng Việt + bản tiếng Anh). Dùng skill này mỗi khi viết, sửa, style hay
  review bất kỳ view SwiftUI nào trong repo; khi đổi màu, font, cỡ chữ, padding, spacing, bo góc,
  kích thước, opacity, animation, đổ bóng, icon SF Symbol hay text hiển thị; khi thêm token mới; khi
  dựng token theo design v2 (Barlow, theme tối + Increase Contrast, Reduce Motion). Áp dụng cả khi
  người dùng chỉ nói "chỉnh UI", "đổi màu nút", "sửa chữ", "thêm màn hình", "làm cho giống design".
---

# Camera.AI — Design system dạng const (design v2)

Mục tiêu: **sửa giao diện ở một chỗ.** Mọi giá trị thị giác là hằng số có tên trong
`casube.ios/CameraAI/DesignSystem/Tokens/`; mọi chuỗi hiển thị là hằng số trong `L10n`
(`Core/Localization/L10n.swift`). View chỉ ghép các tên đó lại — không chứa con số hay mã màu.

Nguồn giá trị:
- **Token Swift là nguồn sự thật** khi đã dựng.
- Giá trị gốc của design v2 (trích từ `tokens.json` của design) được chép ở **phụ lục B** của
  `docs/plan-new-flow-v2.md`; chuỗi ở **phụ lục C**. Dùng khi dựng token (GĐ 1 của plan).
- Đừng chép giá trị vào skill này — sẽ lệch.

## Trạng thái

| Việc | Trạng thái |
|---|---|
<<<<<<< Updated upstream
| v1: token dạng const + L10n + chuyển view (GĐ A–C cũ) | xong — chưa build-verify trên Mac |
| v2: dựng token theo design mới (GĐ 1 của plan) | xong — chưa build-verify trên Mac |
| v2: token màn ngang (`AppLayout.CameraLandscape`, `Sizes.Thumbnail.landscape`, `Radius.landscape*`, GĐ 7) | xong — chưa build-verify trên Mac |
| v2: xoá token LEGACY, Inter, Gradients thừa (GĐ 8 của plan) | xong — chưa build-verify trên Mac |
=======
| v1: token dạng const + L10n + chuyển view (GĐ A–C cũ) | xong — build + test trên Mac OK, chưa kiểm screenshot |
| v2: dựng token theo design mới (GĐ 1 của plan) | xong — build + test trên Mac OK, chưa kiểm screenshot |
| v2: token màn ngang (`AppLayout.CameraLandscape`, `Sizes.Thumbnail.landscape`, `Radius.landscape*`, GĐ 7) | xong — build + test trên Mac OK, chưa kiểm screenshot |
| v2: xoá token LEGACY, Inter, Gradients thừa (GĐ 8 của plan) | chưa làm |
>>>>>>> Stashed changes

Không còn token v1: mọi tên trong `DesignSystem/Tokens/` là tên v2. `Gradients` chỉ còn `shutterRing`.

## Quyết định đã chốt

1. **Gom về thang chung — thang của design v2.** Giá trị lệch thang làm tròn về bậc gần nhất;
   cách đều thì lấy bậc lớn hơn. Không tạo token chỉ để giữ một con số lẻ. Kích thước component
   (`Sizes`) và màu giữ chính xác, không làm tròn.
2. **Chuỗi dùng enum hằng số** (`L10n`, `LocalizedStringKey`, key = tiếng Việt). Bản dịch ở
   `Resources/Localizable.xcstrings` (en). Chuỗi không dịch (brand "CAMERA.AI", "AUTO", nhãn DEBUG)
   là `String`, hiển thị bằng `Text(verbatim:)`. Chuỗi cần đọc thành tiếng là `SpokenText`
   (`Core/Localization/SpokenText.swift`): view dùng `.text`, giọng nói dùng `.resolved(languageCode:)`;
   key của chúng trong catalog đánh dấu `"extractionState": "manual"`.
3. **Một theme tối** + biến thể **Increase Contrast**: token có 2 giá trị dựng bằng
   `Color(UIColor { $0.accessibilityContrast == .high ? hc : base })` — tự đổi, view không cần biết.
4. **Font:** Barlow Condensed (display, nút, nhãn, eyebrow, countdown) + Barlow (body, caption);
   chỉ weight 400. Pill trạng thái + badge dùng font hệ thống. Dùng `Font.custom(_:size:relativeTo:)`
   để theo Dynamic Type.
5. **Reduce Motion:** mọi animation đi qua `Motion`; khi bật Reduce Motion → crossfade `fade`,
   tắt vòng lặp (mũi tên nhún, mini viewfinder onboarding).
6. **Accent (#FFC72C) chỉ có 2 nghĩa:** hành động chính và trạng thái đang chọn. Không dùng accent
   cho trạng thái khớp (close là trắng, không phải vàng).

## Cấu trúc file (`casube.ios/CameraAI/`, đích v2)

```
DesignSystem/
  Tokens/
    Palette.swift      Lớp 1 — màu GỐC (hex/rgba). Chỉ file này được gọi Color(hex:)
    AppColor.swift     Lớp 2 — màu THEO NGỮ NGHĨA: Surface / Control / Row / Text / Border / Accent /
                       Match / Warning / Scrim / Mask / Grid / Figure (2 giá trị dark / dark-hc)
    Opacity.swift      Mức opacity có tên (thumbnail chưa chọn, disabled…)
    AppFont.swift      Đăng ký font Barlow + AppFont.Face (display / body / system)
    TextStyle.swift    TextStyle: countdown, displayL, title, titleS, buttonL, button, nav, control,
                       status, eyebrow, badge, body, bodyS, caption, micro (font, size, lineHeight,
                       tracking, uppercase)
    IconStyle.swift    IconSize + IconStyle
    Spacing.swift      Thang khoảng cách s2·s4·s6·s8·s10·s12·s16·s20·s24·s28·s32 (tên theo token `space-N`)
    Radius.swift       Thang bo góc xs…3xl + pill (Capsule)
    Sizes.swift        Kích thước component: touch target, nút, icon button, chip, shutter, thumbnail…
    AppLayout.swift    Vị trí/inset theo màn (gutter, lề chữ onboarding, lề hàng shutter…)
    Motion.swift       frame / mode / shutter / nudge / fade + resolve(_:reduceMotion:)
    Elevation.swift    popover, toast, card, arrow (bóng mũi tên nhún)
    Icons.swift        enum Icon — tên SF Symbols theo vai trò
  Modifiers/
    View+DesignSystem.swift   .textStyle(_:), .iconStyle(_:), .elevation(_:), .sheetChrome()
    ButtonScale.swift         large 56 / medium 50 / small 36 (chiều cao + kiểu chữ nút)
    PrimaryButtonStyle.swift  .buttonStyle(.primary) / .primary(.medium) — capsule accent
    SecondaryButtonStyle.swift .buttonStyle(.secondary) — capsule viền
    TextLinkStyle.swift       .buttonStyle(.textLink) — link chữ, vùng bấm 44
    CapsuleButtonBody.swift   thân capsule dùng chung (đọc isEnabled, mờ khi disabled)
  Components/
    PrimaryButton, Eyebrow (key | verbatim), HeadingBlock (eyebrow + h1 + body), IconBadge, SheetHeader,
    IconCircle (mặt nút tròn 34; dùng cho nhãn `ShareLink`), IconCircleButton (IconCircle trong vùng bấm 44, có badge), SilhouetteShape, FillingScrollView (cuộn khi màn thấp, cao tối thiểu = màn),
    StatusPill + MatchStatusLine (pill trạng thái), GuideFrameOutline (viền khung theo MatchState),
    GuideCutoutShape (mặt nạ khoét lỗ), GridLinesShape, ModeThumbnail + ModeFiguresShape
  Styles/              Phần hiển thị của model THUẦN (model không import SwiftUI):
    MatchState+Style.swift  color / lightColor / label / showsPercent / icon(direction:) /
                            hint(direction:autoCapture:) → SpokenText / arrows(direction:) / kiểu viền khung /
                            labelColor (none = trắng) / DEBUG devSample
    ShotMode+Style.swift    label / detail
    GuideArrows.swift       none / inward / single(MoveDirection)
Core/
  Localization/L10n.swift     Common / Onboarding / ShotMode / Permission / PermissionDenied / Match /
                              Camera (Menu, Countdown, SuggestGroup, Lost, A11y) / Review / SaveError / Settings
                              + resolve(_:languageCode:)
  Localization/SpokenText.swift  chuỗi vừa hiển thị vừa đọc thành tiếng
  Extensions/Color+Hex.swift  Color(hex:) — chỉ Palette dùng; Color(_:highContrast:) — chỉ token dùng
```

Tên `AppLayout` / `Elevation` được chọn để tránh trùng `Layout` / `ShadowStyle` của SwiftUI.

## Quy tắc dùng

- **Hai lớp màu:** view dùng `AppColor.*` (ngữ nghĩa), không dùng `Palette.*` trực tiếp.
- **Màu theo độ khớp** chỉ lấy qua `MatchState+Style` (đọc `AppColor.Match` / `AppColor.Warning`),
  không view nào tự chọn màu match. Icon, nhãn, hint, mũi tên, viền khung theo state cũng vậy — thêm
  thuộc tính vào `MatchState+Style` chứ không `switch state` trong view.
- **Không literal trong view:** cấm `Color(hex:)`, `Color.white.opacity(0.x)`, số trong
  `.font / .padding / .frame / cornerRadius / spacing / .shadow / .animation / .blur / lineWidth`,
  chuỗi SF Symbol, chuỗi tiếng Việt. Ngoại lệ: `0`, `.infinity`, `1` (hairline) và hằng số hình
  học của path vẽ (`SilhouetteShape`, mũi tên) — những cái đó thuộc về hình vẽ, không phải theme.
- **Icon** là SF Symbol qua `Icon.*`, style qua `.iconStyle(...)`.
- **Chữ** dùng `.textStyle(...)`; không gọi `.custom("Barlow…")` hay `.font(.system(...))` trong view.
- **Nút:** nút chính dùng `PrimaryButton` / `PrimaryButtonStyle`; nút viền dùng `SecondaryButtonStyle`;
  link phụ ("Bỏ qua", "Để sau") dùng `TextLinkStyle`. Mọi vùng bấm ≥ `Sizes.touchTarget`.
- **Chuỗi** có tham số → hàm tĩnh trong `L10n`.
- Đặt tên theo **vai trò** cho token ngữ nghĩa (`AppColor.Surface.raised`, `Radius.guideFrame`), theo **bậc**
  cho thang: `Spacing.s12` (bậc = giá trị, khớp token `space-12`), `Radius.xs…xxxl`, `IconSize.xs…badge`.

## Thêm token mới

1. Kiểm tra token sẵn có gần nhất — ưu tiên dùng lại / làm tròn về thang.
2. Nếu thật sự cần: thêm vào đúng file trong `DesignSystem/Tokens/` với comment một dòng nêu nơi dùng.
3. Màu: thêm vào `Palette` trước (cả giá trị dark-hc nếu có), rồi ánh xạ ngữ nghĩa trong `AppColor`.
4. Không thêm token "dự phòng" chưa có chỗ dùng.

## Lệnh rà soát literal

Chạy ở `casube.ios/CameraAI`; kết quả ngoài `DesignSystem/Tokens/` và `Core/` là chỗ cần chuyển:

```bash
grep -rnE 'Color\(hex|Color\.(white|black)|\.opacity\([0-9.]+\)' --include=*.swift . | grep -vE '^\./(DesignSystem/Tokens|Core)/'
```

```bash
P='\.(padding|frame|font|shadow|blur)\([^)]*[0-9]|cornerRadius: ?[0-9]|spacing: ?[1-9]|duration: ?[0-9]|lineWidth: ?[0-9]'
grep -rnE "$P" --include=*.swift . | grep -vE '^\./(DesignSystem/Tokens|Core)/' | sed -E 's/Spacing\.s[0-9]+/Spacing.sN/g' | grep -E "$P"
```
(`Spacing.s12` có chữ số nhưng là token: lệnh thay tên thang trước khi lọc lại.)

```bash
grep -rnE 'systemName: ?"|Text\("|"[^"]*[àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđĐ]' --include=*.swift . | grep -vE '^\./(DesignSystem/Tokens|Core)/'
```

Mốc hiện tại: **0 / 0 / 0** (lệnh 3 chỉ còn trúng comment `///`). Code mới phải giữ mức này.

## Kiểm tra giao diện

- Screenshot simulator qua `casube.ios/scripts/verify.sh` (skill `casube-ios-testing`), so với
  artboard tương ứng trong design (danh sách màn ở mục 3 của plan).
- Kiểm thêm: tiếng Anh (chuỗi dài hơn không vỡ layout), Increase Contrast, Reduce Motion,
  Dynamic Type lớn.
