# Camera.AI — iOS app (SwiftUI)

App camera cho thị trường Việt Nam, giúp người dùng **căn khung khi chụp ảnh**: chọn một
**kiểu chụp** (Tự do / Toàn thân / Nửa người / Cận cảnh / Ngồi / 1/3 Trái / 1/3 Phải / Người & cảnh / Đôi / Nhóm) → app vẽ **khung căn** lên khung
ngắm (Tự do: không khung, camera thường, cho đồ vật / phong cảnh), nhận diện người bằng Vision, chấm "% khớp" theo thời gian thực và tô màu khung / pill trạng
thái / vòng nút chụp theo mức khớp. Khớp khung → app **tự đếm ngược và chụp** (AUTO) → màn
**Xem lại** → người dùng bấm "Lưu ảnh" mới lưu vào Photos, có thể chia sẻ hoặc chụp lại.

**Ngôn ngữ gốc là tiếng Việt, có bản tiếng Anh.** Người dùng chọn ngôn ngữ trong menu "…" của
camera → sheet Ngôn ngữ (Theo hệ thống / Tiếng Việt / English).

> **Design v2 đã code xong (GĐ 0–8) nhưng chưa build lần nào trong Xcode.** Plan chi tiết, quyết định đã chốt
> và toàn bộ thông số/chuỗi của design nằm ở `docs/plan-new-flow-v2.md` — **đọc trước khi code**. Việc còn lại
> (build-verify trên Mac, checklist máy thật) ở mục "Việc đang dở".

Chi tiết kiến trúc, luồng dữ liệu, quyết định đã chốt → skill `camera-ai-overview`.
Design system → skill `camera-ai-design-system`. Build/test → skill `casube-ios-testing`.

## Công nghệ

- SwiftUI thuần, iOS 18+, Swift 5 language mode, `@Observable` (không dùng Combine/TCA).
- Camera: AVFoundation (`CameraController`). Nhận diện người: Apple Vision
  `VNDetectHumanBodyPoseRequest` (`PoseDetector`, nhiều người). Giọng nói: `AVSpeechSynthesizer`.
  Không có dependency bên ngoài (không SPM/CocoaPods).
- Font **Barlow Condensed + Barlow** (TTF trong `Resources/Fonts`, OFL, đăng ký lúc chạy); pill trạng
  thái và badge dùng font hệ thống (SF). Icon là **SF Symbols**.
- Giao diện tối duy nhất, có biến thể **Increase Contrast**; tôn trọng **Reduce Motion** và Dynamic Type.
- Project: `casube.ios/CameraAI.xcodeproj`, scheme `CameraAI`, bundle id `com.casube.cameraai`.
  Dùng **filesystem-synchronized groups**: thêm file `.swift` vào thư mục là tự vào target —
  **không bao giờ sửa `project.pbxproj`**. App **khoá dọc**; màn ngang của camera làm bằng cách
  xoay layout theo hướng máy, không đổi orientation của app.
- Repo này từng là app Expo/React Native — đã bị thay hoàn toàn. Không còn `src/`, zustand,
  expo-*; đừng tham chiếu hay khôi phục chúng.

## Cấu trúc `casube.ios/CameraAI/` (feature-first, trạng thái đích)

```
App/                      CameraAIApp (entry, đăng ký font), RootView (router theo AppPhase, cờ DEBUG),
                          AppPhase (THUẦN)
Features/                 Mỗi màn/tính năng một thư mục: Screen + state + component riêng
  Onboarding/             OnboardingFlow (3 trang) + Components/
  Permission/             PermissionScreen, PermissionDeniedScreen + Components/
  Camera/                 CameraScreen, CameraLandscapeLayout, CameraStore (@Observable),
                          CameraPipeline (nối services ↔ store), CaptureFlow, CameraLayout (THUẦN)
    Components/           CameraTopBar, CameraTool, CameraPill, CameraPillFace, TimerBadge, MoreMenu (Menu chuẩn), MoreSheet (ngang), AspectRatioMenu (Menu + Picker),
                          Viewfinder (ngang), GuideMask, PeopleOutline, GuideFrameOverlay, GridOverlay, MatchArrows, ZoomPill,
                          ModeCarousel (dải cuộn tự dừng giữa, dùng chung) + ModeCarouselSnap, ModeChip, ModeStrip, ModeList (ngang), MoreOption + MoreOptionControl (danh sách mục "…" dùng chung cho menu và sheet), ShutterRow, ShutterButton, CameraSideButton, CountdownOverlay,
                          SuggestGroupToast, CameraPreview, MatchStateDevSwitch + PerfOverlay (DEBUG), ...
  Review/                 ReviewScreen (xem lại, lưu, chia sẻ, lỗi lưu), CapturedPhoto (+Transferable, +Sample DEBUG)
    Components/           ReviewHeader, ReviewMatchPill, SavedPill, ReviewActions, PhotoShareLink
  Settings/               SettingsSheet (chọn ngôn ngữ), AppLanguage (THUẦN; bảng thông tin mỗi ngôn ngữ)
Models/                   ShotMode, BodyCoverage, GuideFrame, AspectRatio, Zoom, MatchState, MatchResult,
                          MoveDirection, TimerOption, PoseSnapshot (+ PoseJoint), CameraPreferences, CameraRotation,
                          DeviceOrientation (đều THUẦN)
Services/
  Camera/                 CameraController (session, zoom, flip, flash, chụp, độ sáng) + CameraFrame,
                          CameraCapabilities, CameraPermission, PhotoSaver, SaveErrorClassifier (THUẦN), StorageChecker
  Guidance/               FrameMatcher, PersonTracker, PreviewMapping, MatchSmoother, LightMeter, SpeechPacer (đều THUẦN),
                          VoiceGuide
  PoseDetection/          PoseDetector (Vision → [PoseSnapshot])
  Diagnostics/            PerfStats (THUẦN), PipelineSignpost (os_signpost)
DesignSystem/
  Tokens/                 Hằng số thiết kế: Palette, AppColor, AppFont, TextStyle, IconStyle, Spacing,
                          Radius, Sizes, AppLayout, Opacity, Motion, Elevation, Icons
  Modifiers/              View+DesignSystem (.textStyle, .iconStyle, .elevation),
                          ButtonScale + Primary/Secondary/TextLink ButtonStyle
  Components/             Component dùng chung ≥ 2 feature: PrimaryButton, Eyebrow, HeadingBlock, IconBadge,
                          IconCircle, IconCircleButton, SilhouetteShape, StatusPill, GuideFrameOutline,
                          GuideCutoutShape, GridLinesShape, ModeThumbnail, FillingScrollView
  Styles/                 Phần hiển thị của model thuần: MatchState+Style (màu/icon/nhãn/hint/mũi tên/viền),
                          ShotMode+Style, GuideArrows
Core/
  Localization/           L10n — mọi chuỗi hiển thị (LocalizedStringKey, key = tiếng Việt), SpokenText
  Extensions/             Color+Hex
Resources/                Assets.xcassets, Fonts (Barlow Condensed/Barlow + OFL),
                          Localizable.xcstrings + InfoPlist.xcstrings (bản dịch en)
CameraAITests/            XCTest cho mọi file THUẦN + AppLanguageTests; Support/ (PoseFixtures — người giả);
                          Benchmarks/ (hiệu năng, mục 2b của plan); Fixtures/ (ảnh mẫu cho benchmark Vision)
```

Đặt file mới: component chỉ một màn dùng → `Features/<Màn>/Components/`; dùng ≥ 2 feature →
`DesignSystem/Components/`. Mỗi file một kiểu chính, tên file = tên kiểu (extension: `Kiểu+Việc.swift`).

Nguồn thiết kế: **token trong `DesignSystem/Tokens/`**. Giá trị gốc của design v2 (màu, chữ, khoảng cách,
bảng khung căn, chuỗi) được chép trong phụ lục của `docs/plan-new-flow-v2.md`; khi token đã dựng xong
thì token là nguồn sự thật.

## Phạm vi (đã chốt theo design v2 — đừng tự mở rộng)

- **Màn hình:** Onboarding (3 trang) → Xin quyền camera / Chưa có quyền → Camera → Xem lại ảnh.
  Sheet/overlay: menu tỉ lệ, menu "…", sheet ngôn ngữ, toast gợi ý nhóm,
  hộp thoại lỗi lưu.
- **10 kiểu chụp** (duyệt mở rộng 2026-12-15, trước là 6): Tự do (không khung, không chấm điểm, không AUTO) + 9 kiểu
  người: Toàn thân, Nửa người, Cận cảnh, Ngồi, 1/3 Trái, 1/3 Phải (người trên đường 1/3, cắt eo), Người & cảnh (người
  nhỏ toàn thân trên đường 1/3), Đôi, Nhóm. Mỗi kiểu một dòng `ShotSpec.all`, khung căn theo tỉ lệ 4:3 / 16:9 / 1:1.
  **Không có thư viện dáng mẫu**.
- Preview **tràn sát hai mép** màn hình; thanh công cụ và cụm nút dưới đè lên hình khi tỉ lệ cao. Lưới bật mặc định.
- Không thấy ai: chỉ viền khung đứt, **không tối, không thông báo**. Thấy người: viền bám theo người + tối nhẹ
  (đen 40%, không blur) ngoài khung.
- Chụp: AUTO (mặc định bật) khớp khung → đếm ngược 3s → chụp; hẹn giờ 3s/10s; tắt AUTO thì tự bấm.
  Ảnh được crop theo tỉ lệ rồi mở màn Xem lại; **chỉ lưu khi bấm "Lưu ảnh"**; có chia sẻ, chụp lại.
- Đôi / Nhóm chấm điểm thật nhưng đơn giản (đếm người + khung bao chung). Không chấm dáng chi tiết.
- Trường hợp đặc biệt: thiếu sáng, thấy ≥ 3 người → gợi ý Nhóm, bộ nhớ đầy. (Sheet "không thấy ai 10s" đã bỏ.)
- **Không** có: màn "AI đang xử lý", chỉnh sửa ảnh, thư viện ảnh riêng (nút thư viện chỉ mở lại ảnh
  vừa chụp trong phiên), tài khoản/đồng bộ.

## Quy tắc bắt buộc

1. **Không hardcode giá trị giao diện trong view.** Màu, font, cỡ chữ, spacing/padding,
   bo góc, kích thước, opacity, animation, tên SF Symbol — tất cả lấy từ hằng số trong
   `DesignSystem/Tokens/`. Giá trị lệch được **gom về thang chung** (thang của design v2),
   không thêm token chỉ để giữ một con số lẻ. Thiếu token → thêm vào `DesignSystem/Tokens/` trước rồi mới dùng.
2. **Chuỗi nằm trong enum hằng số** (`L10n`, kiểu `LocalizedStringKey`), không viết literal trong view/model.
   Thêm chuỗi mới → thêm bản dịch tiếng Anh vào `Resources/Localizable.xcstrings`.
   Ngoại lệ có chủ đích: tên và mô tả kiểu chụp nằm trong dòng `ShotSpec.all` (khoá catalog = câu tiếng Việt,
   `"extractionState": "manual"`), giống `SpokenText`.
3. **`MatchState` là nguồn duy nhất** cho mọi hiển thị theo độ khớp (khung căn, pill trạng thái,
   mũi tên, hint, vòng + lõi nút chụp, giọng nói). Đổi một chỗ → giữ đồng bộ tất cả. View đọc
   `store.displayMatchState` (đã gộp thiếu sáng + DEBUG override), không đọc kết quả AI trực tiếp.
4. **File THUẦN không import UIKit/AVFoundation/Vision/SwiftUI** để test được không cần thiết bị:
   `Models/{PoseSnapshot, ShotMode, ShotSpec, ModeGlyph, CropPoint, GuideFrameBuilder, BodyCoverage, GuideFrame, MatchState, MatchResult, TrackedPerson, MoveDirection,
   TimerOption, AspectRatio, Zoom, ZoomBaseline, CameraPreferences, DeviceOrientation, CameraRotation}`, `Features/Settings/AppLanguage`, `DesignSystem/Styles/GuideArrows`, `App/AppPhase`,
   `Features/Camera/{CaptureFlow, CameraLayout, ModeCarouselPolicy, ModeCarouselGeometry}`, `Services/Guidance/{FrameMatcher, PersonTracker, PreviewMapping, MatchSmoother,
   LightMeter, SpeechPacer}`, `Services/Camera/SaveErrorClassifier`, `Services/Diagnostics/PerfStats`. Dòng đầu file ghi `// PURE …` (script Linux tìm
   theo dấu này). Thời gian truyền vào dưới dạng tham số (`now`), không gọi `Date()` bên trong.
   Mỗi file thuần phải có unit test.
5. Mỗi `#Preview` / code chỉ dành cho dev đặt trong `#if DEBUG`.
6. Animation đi qua `Motion` và phải có nhánh Reduce Motion (crossfade, tắt vòng lặp).

## Kiểm tra thay đổi

- Container cloud của Claude chạy **Linux, không có Xcode** → không build app được ở đó.
  Build, unit test, screenshot simulator chạy trên máy Mac theo skill `casube-ios-testing`
  (`casube.ios/scripts/verify.sh`; chỉ benchmark: `verify.sh --bench`).
- Riêng file THUẦN: `casube.ios/scripts/test-pure-linux.sh` compile + chạy unit test và benchmark thuần
  bằng Docker (image `swift:6.0-noble`) — chạy được trong container cloud (`dockerd &` trước). Pass ở đây
  **không** có nghĩa app build được: view SwiftUI, UIKit, Vision, project Xcode vẫn "chưa build".
- Camera + Vision không chạy trên simulator → đưa người dùng checklist test trên máy thật
  (checklist đầy đủ ở mục 3 của `docs/plan-new-flow-v2.md`).
- Không được báo "xong" cho thay đổi Swift khi chưa build được; nếu không build được thì nói rõ.

## Git

- Nhánh làm việc hiện tại: `feature/new-flow-vv2` (tách từ `main`).
- Commit theo từng bước nhỏ, message tiếng Anh dạng mệnh lệnh.

## Việc đang dở

- **Chống "nhảy" khi có nhiều người (nhánh `claude/jolly-ramanujan-t6m5ja`, 2026-12-15):** sau ảnh thử máy thật ở quán
  cà phê (khung góc bay qua lại giữa 4 người lạ, toast Nhóm sai). `PersonTracker` (thuần) giữ id từng người qua các frame
  (ghép theo độ chồng khung), làm mượt khung, giữ người mất 1–2 frame; chỉ người cao ≥ 60% người cao nhất mới được đếm /
  vẽ / chấm; khoá người đang chấm (người khác phải to hơn 1,5× diện tích trong 0,6 s mới thay). Nửa người: khung không
  tính tay, thiếu hông thì ước lượng từ vai. Khung góc có đỉnh đầu, người đang chấm sáng, người khác mờ, theo id.
  `MatchSmoother` giữ mũi tên 0,3 s mới đổi. 188 test thuần + benchmark pass trên Linux; **chưa build Xcode**
  (`PeopleOutline`, token mới), chưa thử máy thật (ngưỡng trong `PersonTracker.Tuning`).

- **Gom dữ liệu vào bảng (nhánh `feature/chinh-khung-chup`, PR #5):** `ShotSpec` + `GuideFrameBuilder` (khung căn tính từ
  tham số), `AppLanguage` (một dòng mỗi ngôn ngữ, giờ là file thuần và test được trên Linux), `MoreOption` (một danh sách
  cho menu "…" dọc và sheet ngang), `MatchStateStyle` (mỗi trạng thái khớp một giá trị, `switch` vẫn đầy đủ). Test thuần +
  benchmark pass trên Linux; **chưa build Xcode** (phần SwiftUI và `MoreOptionTests`, `MatchStateStyleTests` chỉ chạy được
  trên Mac), chưa thử máy thật (tinh chỉnh số khung căn).
- **Thêm kiểu chụp = thêm dòng `ShotSpec.all`:** tên, mô tả, số người, điểm cắt, bố cục khung theo tỉ lệ và hình
  thumbnail đều ở một dòng; thứ tự mảng là thứ tự trên dải. Thêm kiểu: một `case` trong `ShotMode` (định danh để lưu,
  không đổi tên) + một dòng trong `ShotSpec.all` + bản dịch tiếng Anh của tên và mô tả. `ShotSpecTests` kiểm dòng
  đủ trường, không trùng, có bản dịch. Thêm kiểu vẫn là mở rộng phạm vi → cần duyệt. Khung có thể đặt giữa hoặc trên
  đường 1/3 (`HorizontalAnchor`). Đợt 1 (2026-12-15): Ngồi, 1/3 Trái, 1/3 Phải, Người & cảnh — test thuần pass trên Linux,
  **chưa build Xcode**, chưa thử máy thật (Vision với người nhỏ ở Người & cảnh, người ngồi ở Ngồi; số khung là giả thuyết).
- **Dải kiểu chụp dạng chip (`docs/plan-mode-carousel.md`, cùng nhánh):** `ModeStrip` (ngang, chip rộng theo chữ) và `ModeList`
  (dọc, chip rộng bằng nhau) dùng chung `ModeCarousel` + `ModeChip` (icon `ModeGlyph` của dòng `ShotSpec` + tên): cuộn, tự dừng
  giữa bằng `ModeCarouselSnap` (snap tự viết, tính từ khung đo từng chip, `ModeCarouselGeometry` thuần). Chip ở giữa **sáng vàng
  ngay khi cuộn qua** (kèm haptic), nhưng kiểu chụp **chỉ đổi khi dừng hẳn** (`ModeCarouselPolicy`); bấm chip = chọn ngay rồi
  trượt vào giữa. Không còn đọc id từ `scrollPosition(id:)` (nghi là nguyên nhân dải tự quay về kiểu cũ). Khoá khi đang chụp /
  Xem lại (`store.isModeLocked`). Test thuần pass trên Linux (`swiftc -parse` 0 lỗi); **chưa build Xcode**, chưa thử trên máy
  thật (checklist mục 6 của plan; chú ý tên SF Symbol của `ModeGlyph` và vị trí cuộn với `onScrollGeometryChange`).

- **Sửa sau lần thử máy thật đầu tiên (2026-12-14):** preview tràn mép, kiểu Tự do, bỏ sheet mất người, tối ngoài
  khung 40%, viền bám người, dải 6 kiểu cố định (nay đã đổi sang dải cuộn), nút menu cùng cỡ, lưới bật mặc định, góc xoay camera lấy từ
  `RotationCoordinator`. Build + 141 test pass, đã xem screenshot simulator. **Chưa thử máy thật** (quan trọng nhất:
  camera trước dọc/ngang). Lưu ý: `project.pbxproj` đang có thay đổi chưa commit (`explicitFolders` cho thư mục test)
  làm test target không biên dịch được.
- **Làm lại app theo design v2** — `docs/plan-new-flow-v2.md` (trạng thái từng giai đoạn ghi trong file đó).
  Build-verify 2026-12-14 (commit `7840a97`, simulator iPhone 17 Pro iOS 26.5): build Xcode OK, 123 unit test +
  benchmark pass (2 benchmark Vision bị bỏ qua vì chưa có ảnh trong `Fixtures/`). **Chưa** kiểm giao diện bằng
  screenshot, chưa test trên máy thật.
  - GĐ 0 — tài liệu/bộ nhớ: xong.
  - GĐ 1 — font Barlow, token v2 (có Increase Contrast), nút dùng chung, chuỗi v2 + tiếng Anh: xong.
  - GĐ 2 — model + logic thuần (FrameMatcher, PreviewMapping, MatchSmoother, LightMeter, CaptureFlow,
    AppPhase, SaveErrorClassifier) + unit test + benchmark: xong.
  - GĐ 3 — onboarding 3 trang, màn xin quyền / chưa có quyền, router `RootView` theo `AppPhase`: xong.
  - GĐ 4 — camera chrome v2 + `CameraPipeline` (Vision → FrameMatcher → MatchSmoother, LightMeter, signpost, `--perf`):
    xong.
  - GĐ 5 — `CaptureFlow` nối vào `CameraStore` (nhịp 10 Hz), đếm ngược AUTO/hẹn giờ, chụp → `ReviewScreen` → "LƯU ẢNH"
    (kiểm dung lượng, hộp thoại bộ nhớ đầy / chưa có quyền), chia sẻ, nút thư viện mở lại ảnh: xong.
  - GĐ 6 — sheet "mất người", toast gợi ý Nhóm, giọng nói (`SpeechPacer` thuần + `VoiceGuide`), `--lost` / `--people`:
    xong.
  - GĐ 7 — màn ngang (`CameraLandscapeLayout` xoay theo hướng máy, giữ tỉ lệ đã chọn, khung căn ngang suy từ bảng 1:1,
    ảnh + Vision theo hướng máy, một preview layer dùng chung, `--landscape`): xong (chưa build; 119 unit test + 9 benchmark
    thuần pass trên Linux).
  - GĐ 8 — dọn dẹp: xong. Đã xoá hết token/chuỗi `LEGACY` v1 (và key thừa trong `Localizable.xcstrings`);
    `Gradients` chỉ còn vòng conic nút chụp; `verify.sh` chụp đủ danh sách màn ở mục 3 của plan.
  - Menu chuẩn SwiftUI: menu tỉ lệ = `Menu` + `Picker`, menu "…" = `Menu` + `Toggle`/`Button` khi dọc; khi ngang nút "…"
    mở `MoreSheet` vẽ trong layout đã xoay (menu hệ thống sẽ hiện theo hướng dọc). Đã bỏ `CameraMenu`, `MenuCard`, `MenuRow`.
  - **Còn lại:** screenshot trên Mac (`casube.ios/scripts/verify.sh`) và checklist máy thật (mục 3 của plan).
- **Design system dạng const (v1)**: GĐ A–C xong; GĐ D (build/test/screenshot trên Mac) gộp vào việc build-verify ở trên.
