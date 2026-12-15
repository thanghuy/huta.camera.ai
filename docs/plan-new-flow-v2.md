# Plan: làm lại app theo design "Camera.AI – App screens" (new-flow v2)

- Nhánh: `feature/new-flow-vv2` (tách từ `main` e7b81c0).
- Nguồn design: artifact `cb271abc-2e8b-461a-abab-1eebe40c0fd5` (20 artboard + `ds/hutaca-camera/tokens.json`).
  Mọi thông số/chuỗi cần dùng đã chép vào phụ lục A–C của file này → **file này là nguồn khi code**,
  không cần mở lại artifact.
- Trạng thái: ⬜ chưa làm · 🟨 đang làm · ✅ xong (chưa build) · ✔️ đã build + test trên Mac.
- Lần build-verify gần nhất: 2026-12-14, commit `7840a97`, simulator iPhone 17 Pro (iOS 26.5): 123 unit test + benchmark
  pass, 2 benchmark Vision bị bỏ qua (chưa có ảnh trong `Fixtures/`). ✔️ **không** gồm kiểm giao diện (screenshot) và test máy thật.

> **2026-12-14 — sửa sau lần thử máy thật đầu tiên** (thắng các mục bên dưới nếu khác nhau): preview tràn hai mép;
> thêm kiểu Tự do (6 kiểu); bỏ sheet "mất người"; ngoài khung tối 40% không blur, chỉ khi có người; viền bám người;
> dải kiểu chụp cố định; lưới bật mặc định; góc xoay camera theo `RotationCoordinator`; khung 16:9 nâng lên trên
> cụm nút.

## 0. Quyết định đã chốt (theo đề xuất, người dùng duyệt 2026-12-14)

| # | Chủ đề | Quyết định |
|---|---|---|
| Q1 | Thư viện dáng mẫu | **Xoá hẳn.** Chấm điểm = căn người vào khung căn của kiểu chụp |
| Q2 | Font | **Barlow Condensed** (display/nút/nhãn) + **Barlow** (body), chỉ Regular 400. Pill trạng thái + badge dùng SF (system). Bỏ Inter |
| Q3 | Thumbnail 5 kiểu chụp | **Vẽ bằng SwiftUI** từ `SilhouetteFigure` (màu `figure` #E5E5EA), không dùng ảnh |
| Q4 | Đôi / Nhóm | **Chấm thật, đơn giản**: Vision đếm người, khung bao chung của mọi người so với khung căn |
| Q5 | Ngôn ngữ (PR #3) | Thêm mục **"Ngôn ngữ"** vào menu "…" → mở `SettingsSheet` hiện có |
| Q6 | Nút thư viện ảnh | Thumbnail **ảnh vừa chụp trong phiên**; bấm → mở lại màn Xem lại ảnh đó. Chưa có ảnh → nút mờ, không bấm được. Xoá `PhotoLibrarySheet` |
| Q7 | Đếm ngược AUTO | **3 giây**; tự huỷ khi rời trạng thái perfect |
| Q8 | Màn ngang | Làm **sau cùng** (GĐ 7), có thể tách PR |

Quyết định nhỏ do Claude chốt (ghi lại để không suy luận lại):

- D1. Phạm vi cũ trong CLAUDE.md ("không đếm ngược / không màn kết quả / không chia sẻ / nhóm chỉ UI") **bị thay** bởi design này.
- D2. Ảnh **không tự lưu**: chụp → màn Xem lại → chỉ lưu khi bấm "LƯU ẢNH" (đúng design).
- D3. Zoom rút còn **0.5 · 1× · 2** như design (camera trước: ẩn 0.5).
- D4. Người **quá to** so với khung (sizeRatio > 1.25): state `close`, hint mới "Lùi ra xa một chút" — chuỗi duy nhất ngoài design, cần cho thuật toán.
- D5. `lowlight` hiển thị thay cho none/far/close khi trời tối; **không** đè `perfect`.
- D6. AUTO + hẹn giờ cùng bật: đếm ngược dài bằng hẹn giờ (3/10s) thay vì 3s.
- D7. Bấm HUỶ khi đếm AUTO → không tự đếm lại cho tới khi rời perfect rồi khớp lại.
- D8. Chấp nhận gợi ý nhóm → chỉ đổi mode sang NHÓM, giữ tỉ lệ khung đang chọn.
- D9. Giọng nói mặc định **tắt**; AUTO mặc định **bật**; lưới, flash, hẹn giờ mặc định tắt. Tất cả nhớ qua lần mở app.
- D10. Màn ngang: app **vẫn khoá dọc** (không sửa `project.pbxproj`). Đọc hướng máy (`UIDevice.orientation`)
  rồi xoay layout camera như design 20, đồng thời xoay ảnh chụp / orientation cho Vision.
- D11. Màn Xem lại: pill "Chuẩn khung · N%" chỉ hiện khi lúc chụp state = perfect; còn lại ẩn pill.
- D12. Lỗi chưa có quyền lưu ảnh (không có trong design): dùng hộp thoại cùng kiểu bộ nhớ đầy, nút "MỞ CÀI ĐẶT" / "Để sau".
- D13. Nhóm ở màn ngang có "4/5 người · Người bên trái bước vào": **không làm** (không biết số người mong muốn). Nhóm chỉ cần ≥ 3 người.

## 1. Kiến trúc đích

```
App/
  CameraAIApp            đăng ký font Barlow
  RootView               AppPhase router (onboarding/permission/denied/camera) + cờ DEBUG
  AppPhase               enum + hàm thuần resolve(onboardingSeen:, cameraStatus:)
Features/
  Onboarding/            OnboardingFlow (pager 3 trang), OnboardingIntroPage, OnboardingModesPage,
                         OnboardingAutoPage, Components/ (MiniViewfinder, StepList, ProgressDots,
                         ModeRow, StatusRowSample, FeatureTile)
  Permission/            PermissionScreen, PermissionDeniedScreen, Components/NumberedSteps
  Camera/                CameraScreen (dọc), CameraLandscapeLayout, CameraStore, CameraPipeline
                         (nối services ↔ store), CaptureFlow (THUẦN, máy trạng thái chụp)
    Components/          CameraTopBar, IconCircleButton, TimerButton, AutoPill, RatioPill, MoreMenu,
                         AspectRatioMenu, Viewfinder, CameraPreview, GuideMask, GuideFrame, GridOverlay,
                         MatchArrows, StatusPill, ZoomPill, ModeCarousel, ModeThumbnail, BottomControls,
                         GalleryButton, ShutterButton, FlipButton, CountdownOverlay, LostSheet,
                         SuggestGroupToast, MatchStateDevSwitch (DEBUG)
  Review/                ReviewScreen, ReviewModel, Components/ (ReviewHeader, ReviewActions,
                         SavedPill, MatchPill, SaveErrorDialog)
  Settings/              SettingsSheet, AppLanguage (giữ nguyên, restyle theo token mới)
Models/                  ShotMode, GuideFrame, AspectRatio, Zoom, MatchState, MatchResult, MoveDirection,
                         PoseSnapshot (+PoseJoint, PersonsSnapshot), CameraPreferences (TimerOption, FlashMode)
Services/
  Camera/                CameraController, CameraPermission, PhotoSaver, SaveErrorClassifier (THUẦN),
                         StorageChecker
  Guidance/              FrameMatcher (THUẦN), PreviewMapping (THUẦN), MatchSmoother (THUẦN),
                         LightMeter (THUẦN), VoiceGuide (AVSpeechSynthesizer)
  PoseDetection/         PoseDetector (Vision → [PoseSnapshot] + đo sáng từ EXIF)
DesignSystem/
  Tokens/                Palette, AppColor (dark + dark-hc), AppFont, TextStyle, IconStyle, Spacing,
                         Radius, Sizes, AppLayout, Opacity, Motion, Elevation, Icons
  Modifiers/             View+DesignSystem (.textStyle, .iconStyle, .elevation, .sheetChrome,
                         .motion(reduceMotion:)), PrimaryButtonStyle, SecondaryButtonStyle, TextLinkStyle
  Components/            PrimaryButton, SilhouetteShape/Figure, SheetHeader, Eyebrow, IconBadge (vòng tròn icon)
Core/Localization/L10n   (+ L10n.resolve(key, language) để đọc chuỗi cho giọng nói)
Resources/Fonts          BarlowCondensed-Regular.ttf, Barlow-Regular.ttf, OFL.txt
```

**File THUẦN** (không import UIKit/AVFoundation/Vision/SwiftUI, có unit test):
`PoseSnapshot`, `ShotMode`, `GuideFrame`, `MatchResult`, `MoveDirection`, `AppPhase`, `CaptureFlow`,
`FrameMatcher`, `PreviewMapping`, `MatchSmoother`, `LightMeter`, `SaveErrorClassifier`, `AspectRatio`.
→ `MatchState` hiện import SwiftUI (vì `Config.color`) — tách: `MatchState` thuần + `MatchState+Style.swift` (màu/icon/chuỗi) trong DesignSystem hoặc Features/Camera.

**Luồng dữ liệu camera:**
```
CameraController.onFrame(pixelBuffer, orientation, exifBrightness)
  → PoseDetector.detect → [PoseSnapshot]  (throttle 0.12s)
  → PreviewMapping.toPreview(points, ratio, mirrored)          (thuần)
  → FrameMatcher.match(persons, mode, frame) → MatchResult      (thuần)
  → MatchSmoother.feed(result, now) → MatchResult ổn định       (thuần)
  → LightMeter.feed(brightness, now) → isDark                   (thuần)
  → main: store.matchResult / store.isLowLight / store.personCount
  → CaptureFlow.handle(.tick/.match/...) → effects (startCountdown, capture, showLost, suggestGroup)
  → VoiceGuide.speak(hint) khi state đổi (nếu bật)
View đọc store.displayMatchState (DEBUG override vẫn thắng) — quy tắc 3 giữ nguyên.
```

## 2. Các giai đoạn

Mỗi giai đoạn: commit nhỏ, message tiếng Anh dạng mệnh lệnh, push lên `feature/new-flow-vv2`.
Không có Xcode trong container → mỗi giai đoạn kết thúc ở ✅ "chưa build"; người dùng chạy
`casube.ios/scripts/verify.sh` trên Mac để lên ✔️. Từ GĐ 2, file THUẦN còn được compile + test ngay trong
container bằng `casube.ios/scripts/test-pure-linux.sh` (Docker, Swift 6.0 Linux) — không thay cho build Xcode.

Để app **vẫn biên dịch được giữa các giai đoạn**: GĐ 1 thêm token mới **bên cạnh** token cũ
(token cũ còn view dùng thì đánh dấu `// LEGACY – xoá ở GĐ 8`); view cũ chỉ bị xoá khi view mới thay xong.

---

### GĐ 0 — Tài liệu & bộ nhớ ✅

- [x] `CLAUDE.md`: phạm vi mới (D1, D2), luồng màn hình, 5 kiểu chụp, danh sách file thuần (quy tắc 4),
      font Barlow, nhánh `feature/new-flow-vv2`, mục "Việc đang dở" trỏ về file plan này.
- [x] Skill `camera-ai-overview`: luồng màn, pipeline FrameMatcher, CaptureFlow, quyết định Q1–Q8/D1–D13,
      bỏ phần lỗ hổng đã được design giải quyết (badge % cố định, hint auto-capture, mũi tên luôn phải).
- [x] Skill `camera-ai-design-system`: thang mới (phụ lục B), theme dark-hc, Reduce Motion, bảng quy đổi token cũ → mới.
- [x] Skill `casube-ios-testing`: cờ DEBUG mới, danh sách screenshot mới, checklist máy thật mới.
- Commit: `Document new-flow v2 scope and plan`.

### GĐ 1 — Design tokens, font, L10n ✔️

1. **Font** ✅ — `BarlowCondensed-Regular.ttf`, `Barlow-Regular.ttf` + `OFL.txt` (google/fonts) trong `Resources/Fonts/`.
   `AppFont.Face`: `.display`, `.body`, `.system`; `AppFont.font(_:size:relativeTo:)` theo Dynamic Type.
   **Inter đã xoá ngay** (không đợi GĐ 8): mọi `TextStyle` v1 giờ là alias tới style v2.
2. **Màu** ✅ — `Palette` (yellow, ink, graphite, mist, stone, red/green/amber) + LEGACY v1;
   `AppColor`: `Surface, Control, Text, Border, Accent, Match, Warning, Overlay, figure` (+ LEGACY `Brand, Foreground`).
   Token 2 giá trị dùng `Color(_:highContrast:)` (Core/Extensions/Color+Hex) — tự đổi khi bật Increase Contrast.
   `AppColor.Match` đã theo v2 (close trắng, perfect #5FD68F) → màn v1 cũng đổi màu theo.
3. **Chữ** ✅ — `TextStyle`: `countdown, displayL, title, titleS, buttonL, button, nav, control, eyebrow, status, badge,
   body, bodyS, caption, micro` (face, size, lineHeight → `lineSpacing`, tracking, relativeTo). Chuỗi đã viết hoa sẵn
   trong L10n nên không cần cờ `uppercase`.
4. **Thang** ✅ — `Spacing.s2…s32` (tên theo token `space-N`; tên v1 `xxs…huge` là alias), `Radius.xs…xxxl` + semantic,
   `Sizes` (touchTarget, iconButton, chip, sideButton, topBar, Button.large/medium/small, Shutter, Thumbnail, ProgressDot,
   Stroke, Viewfinder.maskBlur/nudge…), `Elevation.popover/toast/card` (vòng mảnh vẽ bằng stroke trong component),
   `Motion.frame/mode/shutter/nudge/fade` + `resolve(_:reduceMotion:)` + `loops(reduceMotion:)`, `Opacity.unselectedMode/disabled`,
   `AppLayout.Screen` (gutter 20, text 28, wide 32, sheet 24…).
5. **Icon** ✅ — `Icon` v2 (flash on/off, timer, more, grid, voice, language, replayGuide, photoLibrary, flipCamera,
   match none/far/perfect, lowLight, arrows, camera, cameraDenied, next, voiceGuide, close, share, storageFull, personMissing).
6. **Component chung** ✅ — `ButtonScale` (large 56 / medium 50 / small 36), `PrimaryButtonStyle` (`.primary`),
   `SecondaryButtonStyle` (`.secondary`), `TextLinkStyle` (`.textLink`), `CapsuleButtonBody`; `PrimaryButton`, `Eyebrow`, `IconBadge`.
7. **L10n** ✅ — namespace `Common, Onboarding(.Intro/.Modes/.AutoCapture), ShotMode(.Detail), Permission, PermissionDenied,
   Match(.Label/.Hint/.Dev), Camera(.Menu/.Countdown/.SuggestGroup/.Lost/.A11y), Review(.A11y), SaveError, Settings`.
   Hint là `SpokenText` (key `String` + `.text`), `L10n.resolve(_:languageCode:)` đọc đúng bảng ngôn ngữ cho giọng nói.
   Catalog: 127 key khớp 1-1 với L10n (đã kiểm bằng script), key `SpokenText` đánh dấu `extractionState: manual`;
   đã xoá 8 key v1 bị thay.
- Commit: `Add Barlow fonts`, `Add v2 color, type and spacing tokens`, `Add shared v2 button components`, `Add v2 strings with English translations`.

### GĐ 2 — Model + logic thuần + unit test ✔️

1. **ShotMode** ✅ — `fullBody, halfBody, closeUp, couple, group`; `requiredPeople` (1,1,1,2,3), `scoresEveryone` (nhóm),
   `coverage: BodyCoverage` (thay cho `requiredJoints`: `requiredJointGroups` + `boxJoints`, dựng một lần dạng static),
   `guideFrame(for:)` theo bảng A.2. Nhãn/mô tả ở `DesignSystem/Styles/ShotMode+Style`. `CameraMode` v1 vẫn còn tới GĐ 4/8.
2. **GuideFrame** ✅ — `rect` chuẩn hoá 0…1, `init(percentLeft:top:width:height:)`, `rect(in: CGSize)`.
3. **PoseJoint** ✅ — thêm mắt, tai; `PoseDetector.detectAll` trả mọi người (nil = bỏ do throttle), bản ảnh tĩnh không
   throttle cho benchmark; `detect` 1 người giữ làm LEGACY cho `CameraScreen` v1.
4. **PreviewMapping** ✅ — như mô tả; `map(pose)` dùng `mapValues`. Lật ngang khi camera trước: tham số `mirrored`,
   cần xác nhận trên máy (Vision với `.leftMirrored` có thể đã lật sẵn).
5. **MatchResult / MoveDirection / TimerOption** ✅ — `MatchResult.empty`; `MoveDirection` theo toạ độ màn hình, `isLateral`;
   `TimerOption` off/3/10 + `next`.
6. **FrameMatcher** ✅ — theo A.3, chi tiết đã chốt trong code:
   - người được đếm (`personCount`) khi có ≥ 4 khớp thấy được; kiểu 1 người chấm người **lớn nhất**, đôi chấm **2 người
     lớn nhất** (bỏ người qua đường), nhóm chấm mọi người;
   - (2026-12-15, sau thử máy thật) `PersonTracker` giữ id người qua các frame, khoá người đang chấm, chỉ đếm người cao
     ≥ 60% người cao nhất; nửa người không bắt buộc hông (ước lượng từ vai) và không tính tay — xem skill `camera-ai-overview`;
   - điểm kích thước: dung sai ±12%, về 0 sau thêm 60%; điểm vị trí: dung sai 8% khung, về 0 sau thêm 50%;
   - direction: `sizeRatio > 1.25` → `back`; điểm kích thước kém hơn → `closer`/`back`; còn lại trục lệch lớn nhất.
     far có thể mang mũi tên ngang (người đủ to nhưng lệch xa) — hint "Dịch theo mũi tên" cho trường hợp đó.
7. **MatchSmoother** ✅ — EMA α 0.35, perfect vào 90 / ra 85, giữ 0.3 s; frame none không kéo % (giữ % trong lúc chờ).
8. **LightMeter** ✅ — như mô tả; frame thiếu EXIF giữ kết luận.
9. **MatchState** ✅ — thuần, thêm `lowlight`; style ở `DesignSystem/Styles/MatchState+Style` (+ `GuideArrows`), giữ
   `config` LEGACY (% cố định) cho view v1.
10. **CaptureFlow** ✅ (`Features/Camera/CaptureFlow.swift`) — như mô tả, bổ sung:
    - event `captureFailed`, `reviewOpened` (nút thư viện mở lại ảnh), `modeChanged`; effect `showSuggestGroup(personCount:)`;
    - AUTO cần perfect giữ thêm 0.4 s (`autoArmDelay`) sau smoother; đóng Xem lại / chụp lỗi cũng chặn AUTO như HUỶ (D7);
      rời perfect hay đổi kiểu chỉ dừng đếm, không chặn;
    - "mất người" dựa vào `personCount == 0` (đôi thiếu 1 người không phải mất người); sheet đang hiện thì AUTO không đếm.
11. **AppPhase** ✅ — `resolve(onboardingSeen:camera:permissionDeferred:replayingIntro:)`, `CameraAuthorization` thuần
    ("Để sau" → denied; "Xem lại giới thiệu" → onboarding).
12. **SaveErrorClassifier** ✅ — `SaveFailure.storageFull | notAuthorized | other`; Cocoa 640, POSIX ENOSPC, PhotoKit 3305 /
    3310 / 3311 (so theo domain + số để file thuần; test trên iOS đối chiếu với `PHPhotosError`), đọc `NSUnderlyingErrorKey`;
    `preflight(availableBytes:photoBytes:)` chừa 50 MB.
13. **Tests** ✅ — `ShotModeTests` (gồm GuideFrame, BodyCoverage, TimerOption, MoveDirection), `PreviewMappingTests`,
    `FrameMatcherTests` (23), `MatchSmootherTests`, `LightMeterTests`, `CaptureFlowTests` (23), `AppPhaseTests`,
    `SaveErrorClassifierTests`, `AspectRatioCropTests` (đã chuyển khỏi `PoseMatcherTests`). Người giả: `Support/PoseFixtures`.
14. **Benchmark** ✅ — 5 lớp trong `CameraAITests/Benchmarks/` + `BenchmarkSupport` (`measureStandard`, `assertAverage`
    in dòng `[bench]`), `Fixtures/README.md`, `verify.sh --bench` → `build/verify/bench.txt`.
    Lần đo đầu (Linux, debug) bắt được matcher dựng lại tập khớp mỗi lần gọi (5 người 0.53 ms > 0.2) → đã sửa:
    matcher 0.010 / 0.019 / 0.045 ms (1 / 2 / 5 người), mapping 0.004 ms, chuỗi guidance 0.001 ms/frame.
    Crop và Vision chỉ đo được trên Mac/simulator.
15. **Thêm** — `scripts/test-pure-linux.sh`: gom file `// PURE` + test không cần iOS vào gói SwiftPM tạm, chạy bằng Docker.
- Commit: `Add shot modes, guide frames and pure match models`, `Add frame matcher, preview mapping, smoother and light meter`,
  `Add capture flow state machine with tests`, `Add app phase resolver and save error classifier`,
  `Speed up the frame matcher and preview mapping`, `Add benchmarks and verify.sh --bench`, + docs.
- Cần làm trên Mac: `verify.sh` (build + toàn bộ test) và `verify.sh --bench` (ghi số crop/simulator vào đây).

### GĐ 3 — Onboarding + quyền camera + điều hướng ✔️

1. [x] `Services/Camera/CameraPermission` (AVFoundation): `status` → `AppPhase.CameraAuthorization`, `request() async -> Bool`, `openSettings()`.
2. [x] `RootView`: `switch phase` (không NavigationStack), phase **suy ra** từ `AppPhase.resolve` — không lưu;
       `@AppStorage("cameraai.onboardingSeen")`; `scenePhase == .active` → đọc lại quyền (quay về từ Cài đặt → tự vào Camera);
       crossfade `Motion.fade`; `.environment(\.locale)` giữ nguyên.
3. [x] `OnboardingFlow`: `TabView(.page)` ẩn chỉ báo, mỗi trang trong `FillingScrollView` (màn thấp thì cuộn),
       `ProgressDots`, "Bỏ qua" (trang 1–2), CTA "TIẾP TỤC" / "BẮT ĐẦU", a11y "Bước n trên 3".
   - Trang 1: `MiniViewfinder` (`PhaseAnimator` far→close→perfect→close, nhịp `Motion.demo` 1,2s; Reduce Motion → tĩnh `perfect`),
     `HeadingBlock`, `StepList` 01/02/03, footnote.
   - Trang 2: 5 `ModeRow` (`ModeThumbnail` + tên + mô tả) → ghi `store.shotMode` (mới, lưu `UserDefaults` key `cameraai.shotMode`).
   - Trang 3: 3 `StatusRowSample` (35% / 78% / Chuẩn rồi), 3 `FeatureTile` (Giọng nói / Hẹn giờ / AUTO).
4. [x] `PermissionScreen`: `IconBadge` + camera, eyebrow, h1, body, "CHO PHÉP CAMERA" (request → camera | denied), "Để sau" → denied.
5. [x] `PermissionDeniedScreen`: icon camera gạch (`AppColor.Danger`), `NumberedSteps` 1–3, "MỞ CÀI ĐẶT", "Xem lại giới thiệu" → onboarding trang 1.
6. [x] Xoá `OnboardingScreen` cũ + token/chuỗi LEGACY chỉ nó dùng (`Gradients.hero`, `Opacity.heroFigure`,
       `Sizes.Silhouette.onboarding*`, `AppLayout.Onboarding`, `L10n.Onboarding.title/subtitle/languageButton`).
7. [x] DEBUG: `--phase onboarding|permission|denied|camera`, `--onboarding-page 1|2|3` (+ `--camera`, `--match-state` giữ nguyên).

Ghi chú khi làm:
- `onboardingSeen = true` đặt khi **xong/bỏ qua onboarding** (không đợi tới màn quyền) — kết quả như plan: không xem lại onboarding.
- "MỞ CÀI ĐẶT" khi quyền còn `notDetermined` (người dùng bấm "Để sau") → gọi hộp thoại hệ thống thay vì mở Cài đặt,
  vì Cài đặt chưa có công tắc Camera trước khi app hỏi lần đầu.
- Component tách sẵn cho GĐ 4 (đặt ở `DesignSystem/Components/`): `StatusPill`, `MatchStatusLine`, `GuideFrameOutline`,
  `GuideCutoutShape`, `GridLinesShape`, `ModeThumbnail` (+ `ModeFiguresShape`), `HeadingBlock`, `FillingScrollView`.
- Lệch so với plan, theo file design: chấm progress thường 8×4 (plan ghi 4×4), màu `Border.strong`; lưới mini viewfinder `Border.subtle`.
  Không có nút ngôn ngữ ở onboarding (ngôn ngữ nằm ở menu "…" của camera, theo Q5).
- `AppPhase` thành `enum AppPhase: String` để parse `--phase`.
- `CameraScreen` v1 vẫn còn cổng xin quyền riêng — GĐ 4 thay.

### GĐ 4 — Camera chrome mới ✔️

1. [x] `CameraStore`: bỏ pose/library/`CameraMode`; `shotMode`, `aspectRatio`, `preferences: CameraPreferences`
       (AUTO, hẹn giờ, flash, lưới, giọng nói — JSON trong UserDefaults), `zoom` + `capabilities` (→ `zoomOptions`),
       `matchResult`, `isLowLight`, `isMoreSheetOpen` (chỉ khi ngang), `isSettingsOpen`, `isGuideReplayOpen`, `lastPhoto`;
       `displayMatch` / `displayMatchState` (DEBUG override → thiếu sáng D5 → AI), `hint`.
2. [x] `CameraPipeline`: `CameraController` + `PoseDetector` + `PreviewMapping` + `FrameMatcher` + `MatchSmoother` + `LightMeter`
       trên video queue; mode/tỉ lệ đọc qua lock (đổi → smoother reset); đẩy `Output{match, isLowLight}` lên main chỉ khi đổi.
3. [x] `CameraController`: `CameraFrame` (pixel buffer, orientation, EXIF brightness), `setFlash`, `CameraCapabilities`
       (camera trước, flash, ultra-wide) báo qua `onCapabilitiesChange`, `onFrameDropped`; chụp vẫn trả `UIImage`.
4. [x] `PoseDetector`: chỉ còn `detectAll` (bỏ `detect` 1 người).
5. [x] UI (phụ lục A.1): `CameraTopBar` (`IconCircleButton` flash/hẹn giờ + `TimerBadge`/"…", `CameraPill` AUTO/tỉ lệ),
       `MoreMenu` (`Menu` chuẩn: `Toggle` Lưới, Giọng nói; `Button` Ngôn ngữ, Xem lại hướng dẫn → onboarding fullScreenCover),
       `AspectRatioMenu` (`Menu` + `Picker`), `Viewfinder`, `GuideMask`, `GridOverlay`, `GuideFrameOverlay` + `MatchArrows`, `StatusPill`,
       `ZoomPill`, `ModeCarousel`, `ShutterButton`, `CameraSideButton`, `ShutterRow`.
6. [x] Xoá khỏi màn **và xoá file** (đưa lên từ GĐ 8 vì thành code chết): `MatchBadge`, `SavedToast`, `Scanline`, `CornerBrackets`,
       `ModeSelector`, `ZoomSelector`, `DirectionArrows`, `AspectRatioButton`, `Features/PoseLibrary`, `Features/PhotoLibrary`
       (Q6), `ReferencePose`, `PoseCategory`, `PoseDifficulty`, `CameraMode`, `PoseMatcher` + `PoseMatcherTests`,
       `SilhouetteFigure`, `MatchState.config`.
7. [x] DEBUG: `--match-state`, `--mode`, `--ratio`, `--more-sheet` (với `--landscape`), `--grid`, `--perf`.
8. [x] Hiệu năng (mục 2b): `PipelineSignpost` (OSSignposter: `frame`, `detect`, `map+match`, event `first preview frame`),
       `PerfStats` (thuần: avg / p95 / lần phát hiện mỗi giây / frame bị bỏ) + `PerfOverlay` DEBUG `--perf`.

Ghi chú khi làm:
- **Tạm thời ở GĐ 4**: nút chụp = chụp → crop → lưu thẳng vào Ảnh (haptic, không toast) và đặt `lastPhoto` cho nút thư viện;
  nút thư viện chưa bấm được (`onOpenGallery: nil`) — GĐ 5 nối `CaptureFlow`, đếm ngược, AUTO và màn Xem lại (đã làm).
  Pill AUTO / nút hẹn giờ / giọng nói mới lưu cài đặt, chưa có tác dụng (GĐ 5 / GĐ 6).
- Thiếu sáng đã chạy thật (LightMeter + D5 + icon flash màu amber) — phần còn lại của GĐ 6 mục 1 chỉ là kiểm trên máy.
- Mũi tên "Tiến lại gần" theo **file design**: 4 mũi tên nằm trong khung, chỉ ra phía các cạnh (plan ghi "hướng vào").
  Mũi tên đơn (close) nằm giữa cạnh theo hướng cần dịch, nhún 5pt (`PhaseAnimator`; Reduce Motion → đứng yên).
- Mặt nạ: `.ultraThinMaterial` + đen 80% (không đặt được blur 16 lên preview layer). Nhãn trạng thái none màu trắng (design).
- Dải kiểu chụp: `ScrollView(.horizontal)` chuẩn — `.scrollTargetBehavior(.viewAligned)`, `.scrollPosition(id:anchor: .center)`,
  lề nội dung 2 mục mỗi bên để mục chọn nằm giữa, `.sensoryFeedback(.selection)`. **Không còn cuộn vô tận** (2026-12-14, thay bản
  7 bản sao × 5 kiểu + DragGesture): 5 mục, nảy ở hai đầu như dải chế độ của Camera iOS. VoiceOver: một phần tử adjustable.
- `Zoom` rút còn 0.5 / 1× / 2; 0.5 chỉ hiện khi có ultra-wide và không phải camera trước (thuần, có test).
- Sheet Ngôn ngữ, `SheetHeader`, `sheetChrome` chuyển sang nền tối `surface-raised` (mở từ màn camera tối).
- Thêm chuỗi "Đóng" (VoiceOver nút × của sheet) + bản `en`.
- Token mới: `AppLayout.Camera` (v2, thay bản LEGACY), `Sizes.Badge/Menu/chipMinWidth/Shutter.coreGap`,
  `IconStyle.guideNudge/shutterCheck/menuCheck` (`guide` 18 → 22 theo design), `AppColor.Control.fillActive`,
  `AppColor.Shutter`, `Overlay.viewfinderBlur/arrowShadow`, `Elevation.arrow`; `Motion.nudge` thành nửa nhịp cho
  `PhaseAnimator`; bỏ `Sizes.Viewfinder.maskBlur`, `AppLayout.Viewfinder` LEGACY.
- Token/chuỗi LEGACY còn lại (Gradients, `Sizes.Silhouette`, `L10n.PoseLibrary`, …) vẫn để GĐ 8 dọn.

### GĐ 5 — Đếm ngược → chụp → Xem lại → Lưu ✔️

1. [x] `CountdownOverlay`: nhãn `eyebrow` ("TỰ ĐỘNG CHỤP SAU" / "HẸN GIỜ · CHỤP SAU"), vòng 132 viền `match-perfect`, số `countdown` 84, nút "HUỶ";
       haptic nhẹ mỗi giây; shutter thành nút dừng.
2. [x] Chụp: crop theo tỉ lệ ngay trong bộ nhớ (`PhotoSaver.crop`), ghi `CapturedPhoto { image, mode, ratio, matchState, percent }`,
       dừng session camera, mở `ReviewScreen` (fullScreenCover); đóng Review → chạy lại session.
3. [x] `ReviewScreen` (nền đen):
   - Header: X ("Đóng, quay lại camera"), "Ảnh vừa chụp" + "TOÀN THÂN · 4:3", nút chia sẻ (`ShareLink`).
   - Ảnh (aspectFit), `MatchPill` "Chuẩn khung · N%" (D11).
   - Chưa lưu: "CHỤP LẠI" (outline) + "LƯU ẢNH" (accent, flex 1.4) + ghi chú.
   - Đã lưu: `SavedPill` "Đã lưu vào Ảnh", "CHIA SẺ" + "CHỤP TIẾP", ghi chú.
4. [x] `PhotoSaver.save` trả lỗi có kiểu; `StorageChecker` kiểm dung lượng trống trước khi lưu.
5. [x] `SaveErrorDialog` (alertdialog trên Review, radius-2xl, `surface-raised`, scrim): bộ nhớ đầy → "THỬ LẠI" / "Để sau"; chưa có quyền (D12) → "MỞ CÀI ĐẶT" / "Để sau".
6. [x] Nút thư viện (`ShutterRow`, đã hiện ảnh vừa chụp từ GĐ 4) → bấm mở Review ở trạng thái tương ứng (Q6). (`PhotoLibrarySheet` đã xoá ở GĐ 4.)
7. [x] DEBUG: `--countdown auto|timer`, `--review unsaved|saved`, `--save-error storage|auth`.
- Commit: `Add countdown overlay and auto-capture`, `Add review screen with save and share`, `Handle storage-full and permission save errors`.

Ghi chú khi làm GĐ 5:
- `CaptureFlow` chạy trong `CameraStore`: mỗi output của pipeline + **nhịp 10 Hz** (`heartbeat`, chạy khi camera đang chạy)
  gửi `.match`, có countdown thì gửi thêm `.tick`. Cần nhịp vì pipeline chỉ báo khi kết quả đổi — đứng yên ở "perfect"
  hay không thấy ai thì không có output mới để AUTO kích hoạt / đếm 10s. Khi sheet ngôn ngữ, hướng dẫn hay Review đang mở
  thì không gửi `.match`; mở sheet ngôn ngữ huỷ countdown (không chụp sau sheet).
- Effect `.capture` → `store.onCapture` (do `CameraScreen` gán, vì màn này giữ camera) → haptic → `capturePhoto` →
  crop (task nền) → `CapturedPhoto` → `store.captured` → Review. Chụp hỏng → `.captureFailed` + haptic lỗi.
  `CameraController.capturePhoto` trả nil khi session không chạy / không có kết nối video (simulator) thay vì để AVFoundation ném lỗi.
- Mở Review / hướng dẫn → `pauseCamera()` (dừng session + nhịp, quên match cũ); đóng → `reviewClosed` (D7: chặn AUTO tới khi
  rời khung) → chạy lại. `CameraPipeline.start()` reset smoother và báo `.empty` để không còn "perfect" cũ.
- `CapturedPhoto` (`Features/Review`, không thuần vì giữ `UIImage`) có `isSaved`; nút thư viện mở lại đúng trạng thái (Q6).
  Pill "Chuẩn khung · N%" chỉ khi state lúc chụp là perfect (D11). Chuỗi pill tách thành "Chuẩn khung" + `Match.percent`
  để tô màu như design (bỏ key "Chuẩn khung · %lld%%").
- Lưu: `PhotoSaver.save` mã hoá JPEG 0.92 ở task nền → `StorageChecker` + `SaveErrorClassifier.preflight` → xin quyền `addOnly`
  → `PHAssetCreationRequest` với dữ liệu JPEG. Mọi lỗi ném ra là `SaveFailure`. `.other` không có hộp thoại (design không có),
  chỉ haptic lỗi, nút "LƯU ẢNH" bấm lại được.
- Hộp thoại lỗi dùng một icon tam giác cảnh báo cho cả hai trường hợp (design; D12 cùng kiểu) → `Icon.saveError` thay `storageFull`.
- Chia sẻ: `CapturedPhoto: Transferable` (JPEG) qua `PhotoShareLink`; nút tròn header dùng `IconCircle` (mặt nút tách từ `IconCircleButton`).
- Gom về thang: tiêu đề header 18/.5 → `buttonL`; phụ đề 13/1.4 → `eyebrow`; nhãn đếm ngược 13/2 → `eyebrow`; "HUỶ" 16/1 → `nav`;
  pill "Đã lưu" 16/.5 → `nav`; "Để sau" 17 → `textLink` (16); 14 (inset ảnh, gap thẻ đếm ngược) → s16; 22 → s24.
  `Sizes.Stroke.countdown` 4 → 3 theo design. Token mới: `Sizes.dialogBadge` 64, `Sizes.reviewHeader` 52,
  `AppLayout.Countdown/Review/Dialog`, `AppColor.Overlay.countdownFill`, `AppColor.Success.base`.
- DEBUG: `--countdown auto|timer` giữ countdown ở số đầu, không chụp (auto = mẫu perfect + AUTO bật; timer = hẹn 10s + bấm chụp;
  cả hai ghi lại cài đặt AUTO/hẹn giờ). `--review`, `--save-error` mở Review với ảnh giả (`CapturedPhoto.sample`). Ba cờ này tự vào màn camera.

### GĐ 6 — Trường hợp đặc biệt ✔️

1. [x] Thiếu sáng: `LightMeter` → `store.isLowLight` → state `lowlight` (màu amber, icon mặt trời, hint) + icon flash amber.
2. [x] Mất người: `LostSheet` (bottom sheet `surface-raised`, góc radius-3xl, scrim): icon, "Chưa thấy ai trong khung", mô tả, 3 mẹo đánh số,
       "CHỤP THỦ CÔNG" (tắt AUTO) / "THỬ LẠI" (reset 10s).
3. [x] Gợi ý nhóm: `SuggestGroupToast` (`surface-overlay-strong`, `shadow-toast`): "Thấy 3 người trong khung" (số thật) + "CHUYỂN SANG NHÓM" (nút 36) + X "Bỏ qua gợi ý".
4. [x] `VoiceGuide`: `AVSpeechSynthesizer`, giọng `vi-VN`/`en-US` theo `AppLanguage`; đọc hint khi state đổi (tối thiểu 2s giữa 2 lần), đọc số đếm ngược;
       session audio `.ambient` (không cắt nhạc người dùng).
5. [x] DEBUG: `--lost`, `--people <n>`.
- Commit: `Add low-light state`, `Add lost-subject sheet`, `Add group suggestion toast`, `Add voice guidance`.

Ghi chú khi làm GĐ 6:
- Thiếu sáng đã chạy từ GĐ 4 — không có commit riêng; chỉ còn kiểm trên máy.
- `LostSheet` vẽ trên toàn màn camera (scrim + sheet trượt từ dưới, Reduce Motion → mờ dần), không dùng `.sheet` hệ thống
  để giữ đúng design và không cho vuốt đóng (sheet tự ẩn khi thấy người). Escape (VoiceOver) = "THỬ LẠI".
  Icon `person.fill.questionmark` trong vòng 44 (`Sizes.sheetBadge` 56 → 44 theo design, trước đó chưa dùng).
  `Sizes.Grabber` ra khỏi LEGACY, cao 5 theo design (SheetHeader dùng chung).
- `SuggestGroupToast` nằm cuối khung ngắm, trên pill zoom (`AppLayout.Camera.toastBottom` = 44 + 12); viền accent 1pt +
  `Elevation.toast`. Chữ 15/.5 → `control`; nút dùng `ButtonScale.small` sẵn có (chữ `button` 17, design 15).
- Giọng nói: `SpeechPacer` (THUẦN, có test) quyết định khi nào đọc — dòng mới chỉ đọc khi đã cách lần đọc trước ≥ 2s
  (dòng mới nhất thắng), không lặp lại dòng đang hiện, nil (tắt / đang đếm / có sheet) quên dòng cũ. Số đếm ngược đọc ngay,
  không chờ khoảng 2s, rồi tính lại khoảng 2s từ đó. `VoiceGuide`: `AVSpeechSynthesizer`, session `.ambient` + `.voicePrompt` + `mixWithOthers`
  (công tắc im lặng sẽ tắt tiếng — đúng `.ambient`), câu mới cắt câu đang đọc. Ngôn ngữ đọc = `AppLanguage.saved()`
  (`.system` → ngôn ngữ đang dùng), giọng `vi-VN` / `en-US`. Tắt giọng nói hoặc dừng camera → im ngay.
- DEBUG `--lost` báo cho flow là đã 10s không thấy ai (hiện sheet ngay); `--people <n>` ghi đè số người flow thấy
  (≥ 3 ở kiểu khác Nhóm → toast sau 1.5s). Cả hai tự vào màn camera.

### GĐ 7 — Màn ngang ✔️

1. [x] Theo dõi hướng máy: `CameraScreen` `.task` nghe `UIDevice.orientationDidChangeNotification` →
       `DeviceOrientation.resolve` (THUẦN): úp ngửa / lật ngược / không rõ giữ hướng cũ → `store.deviceOrientation`.
2. [x] `CameraLandscapeLayout` (design 20, 844×390): cột công cụ 56 (flash · hẹn giờ · "…" · AUTO, `CameraTool` dùng chung
       với `CameraTopBar`) · khung ngắm nằm ngang · `ModeList` 128 · cột chụp 104 (`ShutterRow(axis: .vertical)`: lật · chụp · thư viện,
       cách 28). Vẽ ở kích thước cao × rộng của màn rồi xoay (`layoutRotationDegrees`); app vẫn khoá dọc (D10).
3. [x] Ảnh + Vision theo hướng máy: `videoRotationAngle` của kết nối ảnh = `captureRotationAngle` (dọc 90, trái 0, phải 180);
       Vision: sau `.right/.up/.down`, trước `.leftMirrored/.downMirrored/.upMirrored`.
4. [x] DEBUG: `--landscape [left|right]` (mặc định `left`, tự vào camera).
- Commit: `Add landscape geometry for guide frames and preview mapping`, `Add landscape camera layout that turns with the phone`.

Ghi chú khi làm GĐ 7:
- Design chỉ có màn ngang Nhóm 16:9. Quyết định: **giữ tỉ lệ đã chọn** (khung ngắm nằm ngang: 4:3 → 4:3 ngang, 16:9 → 16:9 ngang,
  1:1 giữ nguyên), **không có nút tỉ lệ** ở màn ngang (như design; đổi tỉ lệ thì cầm dọc). Khung căn ngang **suy từ bảng dọc 1:1**:
  giữ `top` / `height` và hình dáng khung (tỉ lệ rộng/cao theo điểm) → `width = width₁:₁ ÷ (dài/ngắn)`, căn giữa.
  Riêng Nhóm 16:9 dùng đúng số design (12 / 16 / 76 / 64). Hàm `ShotMode.guideFrame(for:isLandscape:)` — đổi bảng ở đây.

  | Kiểu (left/top/width/height %) | 4:3 ngang | 16:9 ngang | 1:1 |
  |---|---|---|---|
  | Toàn thân | 37.25 / 12 / 25.5 / 78 | 40.44 / 12 / 19.13 / 78 | như dọc |
  | Nửa người | 29 / 14 / 42 / 70 | 34.25 / 14 / 31.5 / 70 | như dọc |
  | Cận cảnh | 30.5 / 16 / 39 / 56 | 35.38 / 16 / 29.25 / 56 | như dọc |
  | Đôi | 21.5 / 14 / 57 / 72 | 28.63 / 14 / 42.75 / 72 | như dọc |
  | Nhóm | 17 / 22 / 66 / 56 | **12 / 16 / 76 / 64** (design) | như dọc |

- `PreviewMapping(ratio:isLandscape:)`: buffer dựng thẳng lúc ngang là 4:3 **nằm** (`landscapeSourceAspect` 4/3), hộp xem trước
  rộng/cao = `AspectRatio.boxRatio(isLandscape:)`. Đổi hướng → pipeline tăng `generation` (bộ làm mượt chạy lại từ đầu).
- Chỉ có **một** `AVCaptureVideoPreviewLayer` (`CameraPreview.LayerView` giữ trong `@State` của `CameraScreen`): khi chuyển dọc ↔ ngang
  khung mới "mượn" lại layer, không gắn layer thứ hai vào session. Góc xoay của kết nối preview = `captureRotationAngle` (bù lại góc xoay
  layout); áp lại mỗi khi camera được cấu hình / lật (`store.cameraRevision`) vì kết nối preview là kết nối mới.
- Safe area: layout ngang bỏ qua safe area và nhận safe area đã xoay (trái = cạnh trên màn khi xoay trái); hai đầu tối thiểu 20 (design).
  Thanh trạng thái ẩn khi ngang. Nút "…" mở `MoreSheet` (sheet dưới, vẽ trong layout đã xoay, rộng tối đa 480) vì app khoá dọc nên `Menu` hệ thống sẽ hiện nghiêng; sheet đóng khi về dọc. Sheet "mất người" rộng tối đa 480, căn giữa.
- Chuyển dọc ↔ ngang: crossfade (`Motion.fade`, hợp Reduce Motion). Xem lại / Cài đặt / Xem lại hướng dẫn vẫn dọc (ảnh ngang hiển thị
  nằm ngang trong màn Xem lại). Dev switch `MatchStateDevSwitch` chỉ có ở màn dọc.
- Token mới: `AppLayout.CameraLandscape` (cột 56/128/104, khoảng cách 2/4/6/8/28, đệm khung ngắm 4, tối thiểu 20,
  sheet 480), `Sizes.Thumbnail.landscape` 32, `Radius.landscapeThumbnail` (sm 8, design 7), `Radius.landscapeModeRow` (md 10).
  Cột chụp design cách 26 → 28 (thang chung).

### GĐ 8 — Dọn dẹp + rà soát ✅ (chưa build)

- [x] Code v1 (`Features/PoseLibrary`, `Features/PhotoLibrary`, `ReferencePose`, `PoseCategory`, `PoseDifficulty`, `CameraMode`,
      `PoseMatcher` + test, component camera cũ) đã xoá từ GĐ 4; font Inter xoá ở GĐ 1.
- [x] Xoá mọi token `// LEGACY` (Palette sáng v1, `AppColor.Brand/Foreground/photoPlaceholders`, alias Spacing/Radius/TextStyle/
      IconStyle/Motion/Elevation cũ, `Sizes.Silhouette/Bracket/…`, Opacity v1, Icon v1); `Gradients` chỉ còn `shutterRing`
      (nút chụp dùng nó thay vì tự dựng `AngularGradient`). Xoá thêm token không còn chỗ dùng: `Icon.voiceGuide`, `Sizes.Shutter.ring`.
- [x] Xoá chuỗi L10n v1 (`Mode`, `PoseLibrary`, `PhotoLibrary`, `Match.notDetected`, phần v1 của `Camera`) và 20 key thừa trong
      `Localizable.xcstrings` (chỉ xoá, không đổi thứ tự key). Mọi `LocalizedStringKey` của L10n đều có bản `en`.
- [x] 3 lệnh rà soát literal → 0/0/0 (lệnh 2 sửa để không bắt nhầm `Spacing.s12`).
- [x] Rà lại: `#Preview` đều trong `#if DEBUG`; 22 file THUẦN không import UIKit/SwiftUI/AVFoundation/Vision. Mỗi file một kiểu
      chính — còn vài kiểu phụ đi kèm có chủ ý (`PoseJoint` + `PoseSnapshot`, `SaveFailure` + `SaveErrorClassifier`,
      `IconSize` + `IconStyle`, `CapsuleButtonColors` + `CapsuleButtonBody`).
- [x] `scripts/verify.sh`: chụp đủ danh sách màn ở mục 3 (mỗi lần cài lại app để cài đặt lưu không lan sang lần sau);
      `--bench` ghi `build/verify/bench.txt` (đã có từ GĐ 2). DEBUG thêm `--auto on|off`, `--timer 0|3|10`.
- [x] Cập nhật CLAUDE.md + 3 skill.
- Commit: `Remove legacy v1 tokens and strings`, `Shoot the full v2 screen list in verify.sh`, docs.

**Việc còn lại sau GĐ 8:** build + test + screenshot trên Mac (`verify.sh`, `verify.sh --bench`), sửa lỗi compile nếu có,
rồi checklist máy thật ở mục 3.

## 2b. Benchmark (hiệu năng)

Mục tiêu: chấm điểm theo thời gian thực không làm giật preview, không nóng máy, chụp → Xem lại nhanh.

**Benchmark tự động (XCTest, chạy trên simulator / máy Mac):**

| Test | Đo gì | Ngân sách (giả định, chỉnh sau lần đo đầu) |
|---|---|---|
| `FrameMatcherBenchmarks` | `FrameMatcher.match` với 1 / 2 / 5 người, mỗi kiểu chụp × tỉ lệ | < 0.2 ms / lần |
| `PreviewMappingBenchmarks` | đổi toạ độ 5 người × 18 khớp | < 0.05 ms / frame |
| `FrameGuidanceBenchmarks` | chuỗi 10 000 frame giả (smoother + light meter + CaptureFlow) | < 0.05 ms / frame |
| `PhotoCropBenchmarks` | `PhotoSaver.crop` ảnh 4032×3024 sang 4:3 / 16:9 / 1:1 | < 250 ms, bộ nhớ đỉnh < 150 MB |
| `PoseDetectorBenchmarks` | Vision trên ảnh mẫu trong `CameraAITests/Fixtures/` (người dùng tự thêm; thiếu → `XCTSkip`) | ghi số liệu, không chặn |

- Dùng `measure(metrics: [XCTClockMetric(), XCTCPUMetric(), XCTMemoryMetric()])` để có số liệu trong báo cáo Xcode,
  **và** một phép kiểm ngân sách riêng (trung bình qua N lần bằng `ContinuousClock`) để test fail khi chậm đi nhiều.
  Ngân sách đặt rộng (simulator chậm và dao động); không lưu baseline của Xcode (nằm trong `.xcodeproj`).
- Benchmark nằm trong target `CameraAITests` (không cần sửa pbxproj); `verify.sh --bench` chạy riêng bằng
  `-only-testing:CameraAITests/<Tên>Benchmarks`, `verify.sh` thường vẫn chạy chúng (đủ nhanh, < 10 s tổng).
- Không có benchmark khởi động app / cuộn UI vì `XCTApplicationLaunchMetric` cần target UI test (phải sửa pbxproj).
  Thay bằng signpost "time to first preview frame" đo trên máy thật.

**Đo trên máy thật (không tự động):**
- Signpost (`OSLog` category `pipeline`, Instruments › Points of Interest): `detect`, `map+match`, `frame`, `capture→review`,
  `launch→first preview frame`.
- Overlay DEBUG `--perf`: ms trung bình / p95 của pipeline, số lần phát hiện mỗi giây, frame camera bị bỏ.
- Ngưỡng chấp nhận (iPhone 12 trở lên): pipeline p95 < 40 ms; phát hiện ổn định ~8 lần/giây (throttle 0.12 s);
  preview không giật; chụp → Xem lại < 600 ms; chạy 5 phút không quá "fair" về nhiệt (`ProcessInfo.thermalState`).

## 3. Kiểm tra

**Unit test** (Mac, `xcodebuild test`): toàn bộ test ở GĐ 2 + `AppLanguageTests`.

**Benchmark** (`verify.sh --bench`): các test ở mục 2b; trên máy thật thêm số liệu signpost + overlay `--perf`.

**Screenshot simulator** (`verify.sh`, cờ DEBUG): onboarding 1/2/3, permission, denied, camera × {none, far, close, perfect, lowlight},
AUTO tắt + perfect, hẹn giờ 10s, nhóm 16:9, đếm ngược, review chưa lưu, đã lưu, bộ nhớ đầy, mất người, gợi ý nhóm,
màn ngang, sheet "…" khi ngang, tiếng Anh (`-AppleLanguages (en)`), Increase Contrast.

**Checklist máy thật** (Camera + Vision không chạy trên simulator):
1. Lần đầu mở: đủ 3 trang → Permission → cho phép → Camera. Từ chối → Denied → Mở Cài đặt → bật → quay lại app tự vào Camera.
2. Mỗi kiểu chụp × mỗi tỉ lệ: khung căn đúng vị trí, đổi mượt; đứng xa → đỏ + 4 mũi tên; lệch → trắng + mũi tên đúng hướng; khớp → xanh, ✓, glow.
3. AUTO bật: khớp → đếm 3 → chụp → Review. Lệch khi đang đếm → huỷ. HUỶ → không tự đếm lại tới khi lệch rồi khớp lại.
4. AUTO tắt: khớp → hint "Bấm nút để chụp", bấm → chụp ngay. Hẹn giờ 3/10s chạy đúng.
5. Review: Lưu → có trong Photos; Chia sẻ mở share sheet; Chụp lại không lưu gì.
6. Đôi (2 người), Nhóm (≥ 3 người) chấm được; 3 người ở mode khác → gợi ý nhóm.
7. Phòng tối → trạng thái thiếu sáng, flash gợi ý; bật flash → ảnh có flash. Camera trước: không có flash, không có 0.5.
8. Không có ai 10s → sheet mất người; "Chụp thủ công" tắt AUTO.
9. Giọng nói bật → đọc gợi ý tiếng Việt / tiếng Anh theo cài đặt; không cắt nhạc đang phát.
10. Xoay ngang → layout ngang; ảnh chụp ngang đúng chiều.
11. Bật Reduce Motion / Increase Contrast / Dynamic Type lớn: không vỡ layout.
12. Hiệu năng: bật `--perf` (bản DEBUG từ Xcode), đứng trước máy 1 phút ở mỗi kiểu chụp → ghi lại ms p95, fps phát hiện,
    nhiệt độ; chụp 10 ảnh liên tiếp → thời gian chụp → Xem lại.

---

## Phụ lục A — Thông số design

### A.1 Camera (390×844)

- Thanh trên 48; nút tròn 34 (icon 17), nền `control-fill`; vùng bấm 44.
- Viewfinder: 4:3 = 366×488, 16:9 = 288×512, 1:1 = 366×366; radius 12; nền `#151513`.
- Khung căn: radius 10, viền 1.5 (perfect 3 + glow `0 0 0 4px rgba(95,214,143,.28)`), nét đứt khi none; chuyển 0.35s cubic(.2,.8,.2,1).
- Ngoài khung căn: đen 80% + blur 16.
- Lưới 3×3: trắng 35% (hc 55%), 1px.
- Đếm ngược: vòng 132, viền xanh perfect, số 84; nút HUỶ.
- Dải kiểu chụp: thumbnail 58 radius 14, vòng chọn 2px accent, chưa chọn scale .88 / opacity .55, nhãn 14–15.
- Hàng dưới: thư viện 50 (trắng 16%), shutter 76 vòng conic + lõi trắng 58 (perfect: 50 + ✓; đếm ngược: vuông bo 30), đổi camera 50 (icon 22).

### A.2 Bảng khung căn `[left, top, width, height]` (% của khung preview)

| Kiểu | 4:3 | 16:9 | 1:1 |
|---|---|---|---|
| TOÀN THÂN | 22, 14, 56, 72 | 25, 13, 50, 74 | 33, 12, 34, 78 |
| NỬA NGƯỜI | 19, 16, 62, 58 | 15, 18, 70, 50 | 22, 14, 56, 70 |
| CẬN CẢNH | 21, 20, 58, 44 | 17, 20, 66, 40 | 24, 16, 52, 56 |
| ĐÔI | 12, 16, 76, 64 | 8, 16, 84, 60 | 12, 14, 76, 72 |
| NHÓM | 6, 25, 88, 50 | 4, 28, 92, 44 | 6, 22, 88, 56 |

### A.3 Thuật toán khớp khung (khởi điểm, tinh chỉnh trên máy thật)

- Khớp bắt buộc (confidence ≥ 0.3):
  - TOÀN THÂN: (mũi | cổ), 2 vai, ≥ 1 hông, ≥ 1 mắt cá.
  - NỬA NGƯỜI: (mũi | cổ), 2 vai, ≥ 1 hông.
  - CẬN CẢNH: mũi, ≥ 1 mắt, 2 vai.
  - ĐÔI / NHÓM: mỗi người như NỬA NGƯỜI; đủ 2 / ≥ 3 người.
- Nới bbox: trên thêm 0.9 × (cổ − mũi) cho đỉnh đầu; dưới thêm 4% chiều cao cho bàn chân (toàn thân); ngang thêm 15% bề rộng vai.
- Ngưỡng: far < 50, close 50–89, perfect ≥ 90 (ra perfect khi < 85); quá to khi sizeRatio > 1.25.
- Mất người: none liên tục 10s. Gợi ý nhóm: ≥ 3 người liên tục 1.5s.
- Thiếu sáng: EXIF BrightnessValue < −1.5 trong 1s; hết khi > −0.5 trong 1s.

### A.4 Bảng trạng thái

| State | Màu / light | Nhãn | % | Hint | Icon | Viền |
|---|---|---|---|---|---|---|
| none | #7A746A (hc #A8A296) / #A8A296 | Chưa thấy bạn | – | Bước vào khung | ! | 1.5 nét đứt |
| far | #E2574C / #F4958C | Còn xa | thật | Tiến lại gần máy | × | 1.5 + 4 mũi tên vào |
| close | #F2F2F2 / #FFFFFF | Gần rồi | thật | Dịch theo mũi tên (D4: Lùi ra xa một chút) | mũi tên | 1.5 + 1 mũi tên nhún |
| perfect | #5FD68F / #A6EEC2 | Chuẩn rồi | thật | Giữ yên, máy tự chụp · (AUTO tắt) Bấm nút để chụp | ✓ | 3 + glow |
| lowlight | #F5A623 / #FFD08A | Thiếu sáng | – | Bật flash hoặc ra chỗ sáng hơn | mặt trời | 1.5 |

## Phụ lục B — Token (từ `tokens.json`)

### B.1 Màu (dark / dark-hc)

| Token | Dark | Dark-hc | Dùng cho |
|---|---|---|---|
| surface-base | #1C1C1E | | nền onboarding, quyền, camera chrome |
| surface-viewfinder | #000000 | | vùng ngắm, màn xem lại |
| surface-preview | #151513 | | khung preview khi chưa có hình |
| surface-raised | #2C2C2E | | bottom sheet, hộp thoại, menu |
| surface-overlay | rgba(28,28,30,.88) | rgba(0,0,0,.92) | pill trạng thái, zoom, đếm ngược |
| surface-overlay-strong | rgba(28,28,30,.94) | rgba(0,0,0,.94) | toast gợi ý |
| control-fill | rgba(255,255,255,.12) | .22 | nút tròn 34, chip tắt |
| control-fill-strong | rgba(255,255,255,.16) | .28 | nút tròn 50 |
| row-fill | rgba(255,255,255,.06) | .12 | hàng danh sách chưa chọn |
| scrim | rgba(0,0,0,.6) | | sau hộp thoại / sheet |
| mask-viewfinder | rgba(0,0,0,.8) | | ngoài khung căn |
| grid-line | rgba(255,255,255,.35) | .55 | lưới |
| text-primary | #FFFFFF | | |
| text-secondary | rgba(255,255,255,.72) | .88 | mô tả, link phụ |
| text-tertiary | rgba(255,255,255,.56) | .78 | chú thích nhỏ |
| border-subtle | rgba(255,255,255,.12) | .28 | hairline |
| border-strong | rgba(255,255,255,.32) | .6 | nút outline |
| accent | #FFC72C | | hành động chính, đang chọn |
| accent-hover | #FFE59B | | pressed |
| on-accent | #1A1A16 | | chữ trên accent |
| accent-tint | rgba(255,199,44,.12) | | hàng đang chọn |
| accent-tint-strong | rgba(255,199,44,.2) | | zoom đang chọn |
| accent-badge | rgba(255,199,44,.16) | | vòng icon minh hoạ |
| figure | #E5E5EA | | silhouette |
| match-* / warning-lowlight | xem A.4 | | |

### B.2 Chữ (tất cả weight 400)

| Style | Family | Size | Line height | Tracking |
|---|---|---|---|---|
| countdown | Barlow Condensed | 84 | 1.0 | 0 |
| displayL | Barlow Condensed | 36 | 1.12 | 0.2 |
| title | Barlow Condensed | 24 | 1.2 | 0 |
| titleS | Barlow Condensed | 22 | 1.2 | 0.3 |
| buttonL | Barlow Condensed | 18 | 1.0 | 1.2 |
| button | Barlow Condensed | 17 | 1.0 | 1.0 |
| nav | Barlow Condensed | 16 | 1.0 | 0.6 |
| control | Barlow Condensed | 15 | 1.0 | 0.8 |
| status | SF | 14 | 1.0 | 0 |
| eyebrow | Barlow Condensed | 13 | 1.0 | 2.4 |
| badge | SF | 11 | 14pt | 0 |
| body | Barlow | 15 | 1.5 | 0 |
| bodyS | Barlow | 14 | 1.4 | 0 |
| caption | Barlow | 13 | 1.4 | 0 |
| micro | Barlow | 12 | 1.4 | 0 |

### B.3 Thang

- Spacing: 2 · 4 · 6 · 8 · 10 · 12 · 16 · 20 (gutter) · 24 (sheet) · 28 (chữ onboarding) · 32 (hàng shutter, màn quyền).
- Size: touch 44 · nút chính 56 · nút sheet 50 · nút toast 36 · icon button 34 · chip 30 · nút cạnh shutter 50 · shutter 76 (lõi 58/50/30) ·
  thumbnail kiểu chụp 58 · thumbnail danh sách 52 · mục menu ≥ 44 · chấm tiến trình 22×4 / 4×4 · vòng đếm ngược 132 · icon quyền 120.
- Radius: xs 2 · sm 8 · md 10 · lg 12 · xl 14 · 2xl 22 · 3xl 24 · pill.
- Shadow: popover `0 8 24 .4` · toast `ring accent .6 + 0 8 24 .4` · card `ring white .08 + 0 24 48 .45` · ringSelected inset 1.5 accent · glowMatch 4px xanh .28.
- Motion: frame 350ms cubic(.2,.8,.2,1) · mode 300 · shutter 250 · nudge 1200 (lặp, 5px) · fade 200. Reduce Motion → crossfade 200, tắt vòng lặp.

## Phụ lục C — Chuỗi (vi → cần bản en)

**Onboarding**: CAMERA.AI (không dịch) · Bỏ qua · Bước %d trên 3 · TIẾP TỤC · BẮT ĐẦU ·
Chụp đúng dáng, đẹp mọi khung hình · Chọn kiểu chụp, đứng vào khung gợi ý. App tự bấm máy khi bạn đã khớp. ·
Chọn kiểu chụp · Căn vào khung · Tự động chụp · Bước tiếp theo sẽ xin quyền dùng camera · Chuẩn rồi · Giữ yên ·
CHỌN KIỂU CHỤP · Mỗi kiểu chụp một khung riêng · Lướt dải kiểu chụp phía trên nút chụp. Khung căn sẽ đổi theo kiểu bạn chọn. ·
TỰ ĐỘNG CHỤP · Khớp khung là app tự chụp · Làm theo gợi ý trên màn hình cho tới khi khung chuyển xanh và hiện dấu ✓, rồi giữ yên. ·
Giọng nói hướng dẫn · Hẹn giờ 3s / 10s · AUTO (không dịch) · Tắt để tự bấm máy.

**Kiểu chụp**: TOÀN THÂN – Cả người, từ đầu tới chân · NỬA NGƯỜI – Từ đầu tới eo · CẬN CẢNH – Mặt và vai · ĐÔI – Hai người · NHÓM – Ba người trở lên.

**Quyền**: QUYỀN TRUY CẬP · Cho phép dùng camera · Camera.AI cần camera để nhận ra bạn trong khung và gợi ý cách đứng. Ảnh chỉ được lưu khi bạn bấm Lưu. ·
CHO PHÉP CAMERA · Để sau · CAMERA ĐANG TẮT · Chưa có quyền camera ·
Không có camera thì app chưa thể căn khung cho bạn. Bật lại trong Cài đặt, mất chưa tới 10 giây. ·
Mở Cài đặt · Chọn Camera.AI · Bật Camera · MỞ CÀI ĐẶT · Xem lại giới thiệu.

**Trạng thái**: Chưa thấy bạn · Bước vào khung · Còn xa · Tiến lại gần máy · Gần rồi · Dịch theo mũi tên · Lùi ra xa một chút (D4) ·
Chuẩn rồi · Giữ yên, máy tự chụp · Bấm nút để chụp · Thiếu sáng · Bật flash hoặc ra chỗ sáng hơn · %d%%.

**Camera**: Lưới · Hướng dẫn bằng giọng nói · Ngôn ngữ · Xem lại hướng dẫn · TỰ ĐỘNG CHỤP SAU · HẸN GIỜ · CHỤP SAU · HUỶ ·
Thấy %d người trong khung · CHUYỂN SANG NHÓM · Chưa thấy ai trong khung · Đã tìm 10 giây. Thử vài cách sau nhé: ·
Đứng cách máy khoảng 2–3 m, thấy đủ người · Đứng chỗ đủ sáng, tránh ngược sáng · Chọn kiểu chụp hợp với số người · CHỤP THỦ CÔNG · THỬ LẠI.

**Accessibility**: Đèn flash · Hẹn giờ · Thêm tuỳ chọn · Tự động chụp · Tỉ lệ khung hình %@ · Thu phóng · Thu phóng %@ lần · Chế độ chụp ·
Thư viện ảnh · Đổi camera · Chụp ảnh · Chụp ảnh, đã khớp khung · Dừng chụp · Bỏ qua gợi ý · Đóng, quay lại camera · Chia sẻ.

**Xem lại**: Ảnh vừa chụp · %@ · %@ (kiểu · tỉ lệ) · Chuẩn khung · CHỤP LẠI · LƯU ẢNH · Ảnh chỉ được lưu khi bạn bấm Lưu ảnh ·
Đã lưu vào Ảnh · CHIA SẺ · CHỤP TIẾP · Ảnh đã nằm trong thư viện Ảnh của máy.

**Lỗi lưu**: Bộ nhớ đầy, chưa lưu được ảnh · Máy không còn đủ dung lượng. Xoá bớt ảnh hoặc video rồi thử lại. Ảnh này vẫn được giữ ở đây. ·
THỬ LẠI · Để sau · (D12) Chưa có quyền lưu ảnh · Cho phép Camera.AI thêm ảnh vào thư viện trong Cài đặt rồi thử lại. · MỞ CÀI ĐẶT.

### Menu chuẩn SwiftUI (2026-12-14)

- Menu tỉ lệ và menu "…" trước đây tự dựng (overlay + lớp chạm-để-đóng, `MenuCard`/`MenuRow`, `store.openMenu`). Đổi sang
  control chuẩn: tỉ lệ = `Menu` + `Picker(.inline)` (dấu check hệ thống); "…" = `Menu` với `Section` `Toggle` Lưới/Giọng nói
  (`.menuActionDismissBehavior(.disabled)`) + `Button` Ngôn ngữ/Xem lại hướng dẫn; `.menuOrder(.fixed)`.
- Chấp nhận lệch design v2: menu hệ thống (kính mờ, SF, check bên phải) thay nền `surface-raised`, Barlow, dòng tô accent.
- Màn ngang: nút "…" mở `MoreSheet` vẽ trong layout xoay (giống sheet "mất người").
- Đã xoá `CameraMenu`, `MenuCard`, `MenuRow`, `Sizes.Menu`, `Radius.menu/menuItem`, `Elevation.popover`,
  `AppLayout.Camera.menuEdge`, `AppLayout.CameraLandscape.menuTop`, cờ `--menu`.
- Dải chip DEBUG `MatchStateDevSwitch`: `.scrollIndicators(.hidden)` + `.contentMargins` thay `showsIndicators:` (soft-deprecated) và padding.
- Menu hệ thống không mở được bằng code → screenshot không chụp được; kiểm tay trên simulator/máy thật (VoiceOver đọc trạng thái
  Toggle/Picker, Dynamic Type lớn, menu mở đúng chỗ dưới nút).
- Liquid Glass (iOS 26+, 2026-12-14): ô kiểu chụp (dải dọc + danh sách ngang) dùng `glassSurface` (`glassEffect` `.interactive()`,
  ô đang chọn tint accent), chip DEBUG dùng `.buttonStyle(.glass/.glassProminent)`; gom trong `GlassGroup` (`GlassEffectContainer`).
  iOS 18 giữ nền đặc. Thu nhỏ ô chưa chọn bằng kích thước, không `scaleEffect` (kính lệch với nội dung). Onboarding giữ nền đặc.
- Liquid Glass mở rộng cho các nút camera: flash, hẹn giờ, "…" (`IconCircle(isGlass:)`), pill AUTO/tỉ lệ (`CameraPillFace`),
  thanh zoom, thư viện/đổi camera (`CameraSideButton`). Nút chụp giữ vẽ riêng (vòng màu theo `MatchState`). Thanh trên
  **không** gom `GlassEffectContainer`: pill dính nhau và badge hẹn giờ bị kính che. Màn Xem lại, sheet giữ nền đặc.
