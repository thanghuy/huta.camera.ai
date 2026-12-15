---
name: camera-ai-overview
description: >
  Bối cảnh kiến trúc của app Camera.AI native iOS (SwiftUI, trong casube.ios/) — camera
  giúp căn khung khi chụp bằng AI. Đọc skill này TRƯỚC khi sửa bất kỳ thứ gì trong repo:
  onboarding, màn xin quyền, màn camera, khung căn, kiểu chụp (toàn thân / nửa người /
  cận cảnh / đôi / nhóm), pipeline nhận diện và chấm điểm (PoseDetector, FrameMatcher,
  MatchSmoother, LightMeter), CameraStore, CaptureFlow, MatchState, AUTO / đếm ngược /
  hẹn giờ, màn Xem lại, lưu / chia sẻ ảnh, tỉ lệ khung hình, zoom, flash, giọng nói,
  màn ngang. Dùng khi task nhắc tới Camera.AI, "% khớp", match state, khung căn,
  viewfinder, hay bất kỳ file nào dưới casube.ios/. Nó ghi lại luồng dữ liệu, quyết định
  đã chốt và những thứ đã bị cắt — để không suy luận lại hay khôi phục chúng. Đọc kể cả
  khi yêu cầu có vẻ nhỏ.
---

# Camera.AI — Tổng quan kiến trúc (SwiftUI, design v2)

Những điều cốt lõi (phạm vi, công nghệ, quy tắc bắt buộc, cấu trúc thư mục) nằm trong
`CLAUDE.md` ở gốc repo. Spec chi tiết (thông số design, bảng khung căn, chuỗi, thứ tự giai
đoạn, checklist) nằm trong `docs/plan-new-flow-v2.md`. Skill này giải thích **cách các phần
nối với nhau** và **vì sao** — không lặp lại số liệu.

> Lịch sử:
> - Repo từng là app Expo/React Native (`src/`, zustand, expo-camera…) — đã thay hoàn toàn bằng
>   SwiftUI ở commit `1435dbd`. Tài liệu nhắc tới Expo, `src/`, `tokens.ts`, Jest là lỗi thời.
> - Bản SwiftUI v1 (PR #2, #3) chấm điểm theo **dáng mẫu** (thư viện dáng, `PoseMatcher` so khớp
>   xương với `ReferencePose`), 3 chế độ, lưu thẳng + toast. **Design v2 bỏ toàn bộ ý tưởng đó**:
>   giờ là **kiểu chụp + khung căn**. Đừng khôi phục thư viện dáng / so dáng mẫu.
> - Trong lúc chuyển đổi, code v1 vẫn còn trong repo — xem mục "Việc đang dở" của `CLAUDE.md`.

## Luồng màn hình

```
RootView: switch AppPhase.resolve(onboardingSeen, camera, permissionDeferred, replayingIntro)
          (phase suy ra, không lưu; đọc lại CameraPermission.status khi scenePhase = active)
  .onboarding  → OnboardingFlow: Giới thiệu → Chọn kiểu chụp → Tự động chụp
                 ("Bỏ qua" ở trang 1–2, "BẮT ĐẦU" ở trang 3) → .permission
  .permission  → PermissionScreen: "CHO PHÉP CAMERA" → requestAccess → .camera | .denied
                 "Để sau" → .denied.  onboardingSeen = true đặt khi xong/bỏ qua onboarding.
  .denied      → PermissionDeniedScreen: "MỞ CÀI ĐẶT" (openSettingsURL; nếu quyền còn notDetermined
                 thì hỏi bằng hộp thoại hệ thống, vì Cài đặt chưa có công tắc); quay lại app đã có quyền
                 → tự vào .camera. "Xem lại giới thiệu" → onboarding trang 1.
  .camera      → CameraScreen (dọc) / CameraLandscapeLayout (máy xoay ngang)
                 chụp → ReviewScreen (fullScreenCover) → "CHỤP LẠI" / "CHỤP TIẾP" / X → camera
                 menu "…" → Ngôn ngữ (SettingsSheet) · Xem lại hướng dẫn (onboarding, xong quay lại camera)
```

Không dùng NavigationStack push cho các phase: phase là state, chuyển bằng transition.

## Pipeline AI (mỗi frame)

```
CameraController.onFrame(CameraFrame{pixelBuffer, orientation, brightness})   [video queue]
 → CameraPipeline.process (đọc mode/tỉ lệ qua lock; đổi mode/tỉ lệ → smoother.reset)
  ├─ LightMeter                   EXIF BrightnessValue + trễ → isLowLight (MỌI frame)
  ├─ PoseDetector.detectAll       throttle 0.12s; Vision → [PoseSnapshot] (MỌI người, 0…1, gốc trên-trái;
  │                               nil = frame bị bỏ do throttle, [] = không thấy ai)
  ├─ PreviewMapping               buffer dọc 3:4 → toạ độ trong khung preview theo tỉ lệ (aspectFill:
  │                               16:9 cắt hai bên, 1:1 cắt trên/dưới); camera trước đã mirror bởi `.leftMirrored`
  ├─ FrameMatcher.observations   mỗi người: outline (cả đỉnh đầu) + khung chấm theo coverage (nil nếu thiếu khớp)
  ├─ PersonTracker.update        id cố định qua frame, làm mượt khung, lọc người nhỏ, khoá người đang chấm
  ├─ FrameMatcher.match(tracked:, mode, guideFrame)  → MatchResult(state, percent, direction, personCount, people)
  ├─ MatchSmoother                EMA % + trễ (vào perfect ≥ 90, ra < 85) + giữ tối thiểu → chống nhấp nháy
  └─ main (chỉ khi đổi, hoặc khi bắt đầu lại sau đổi kiểu/tỉ lệ/restart): CameraPipeline.Output{match, isLowLight}
       → store.apply(...) → CaptureFlow.handle(.match) → effects
  + nhịp 10 Hz trong store khi camera chạy: .match (kết quả cuối) + .tick khi đang đếm ngược
Signpost (`PipelineSignpost`, category `pipeline`): frame / detect / map+match, event "first preview frame".
DEBUG `--perf`: `PerfStats` (thuần) → `PerfOverlay` (avg / p95 ms, lần phát hiện/giây, frame bị bỏ).
```

Store (`CameraStore`, @Observable, main): `shotMode`, `aspectRatio`, `preferences: CameraPreferences` (đều lưu
UserDefaults), `zoom` + `capabilities` (camera trước / flash / ultra-wide → `zoomOptions`), `matchResult`,
`isLowLight`, `isMoreSheetOpen` (sheet "…" khi ngang), `isSettingsOpen`, `isGuideReplayOpen`; phần chụp: `flow: CaptureFlow` (ẩn khỏi
Observation), `countdown` + `countdownSecondsLeft`, `suggestedGroupCount` (→ `SuggestGroupToast`), `lastCapture:
CapturedPhoto?`, `isReviewOpen`, `onCapture` (CameraScreen gán); DEBUG `manualMatchState`, `showsPerf`, `perfStats`,
`holdsCountdown`, `debugSaveFailure`. View đọc `displayMatch` / `displayMatchState` / `hint`, không đọc `matchResult` trực tiếp.
Hành động: `shutterTapped`, `cancelCountdown`, `openGallery`, `captured`, `captureFailed`, `reviewClosed`,
`resumeCapture` / `pauseCapture` (đi cặp với start/stop pipeline). Đổi `shotMode` / AUTO / hẹn giờ tự gửi event cho flow.

**FrameMatcher — vì sao như vậy:** người dùng không cần làm đúng một dáng, chỉ cần **đứng đúng
khung** của kiểu chụp. Nên chỉ cần: đủ khớp xương bắt buộc của kiểu (toàn thân cần tới mắt cá,
nửa người tới hông, cận cảnh mặt + vai), đủ số người (đôi 2, nhóm ≥ 3), rồi so **khung bao người**
(nới thêm đỉnh đầu / bàn chân / vai) với **khung căn**: nhỏ quá → far ("Tiến lại gần máy"),
lệch tâm → close + mũi tên theo trục lệch lớn nhất, quá to → close + "Lùi ra xa một chút",
cả kích thước lẫn vị trí trong dung sai → perfect. Hằng số tinh chỉnh gom trong `FrameMatcher.Tuning`
— chỉnh trên máy thật, có unit test cho từng nhánh.

Chi tiết đã code (GĐ 2):
- Khớp "thấy được" = confidence ≥ 0.3 và nằm trong preview ±2%. Khớp bắt buộc theo `BodyCoverage`
  (`ShotMode.coverage`: toàn thân `.fullBody`; nửa người / đôi / nhóm `.halfBody`; cận cảnh
  `.headAndShoulders`) — mỗi nhóm khớp cần ≥ 1 khớp thấy được; `boxJoints` quyết định khớp nào kéo giãn khung.
  Nửa người **không bắt buộc hông** (người ngồi sau bàn): thiếu hông → hông = vai + max(1.4 × rộng vai, 3 × mũi→cổ);
  khung nửa người **không tính tay** (cổ tay/khuỷu) để cử chỉ không làm khung nhảy.
- Khung người: bbox các `boxJoints` + đỉnh đầu (0.9 × mũi→cổ phía trên mũi) + đáy theo coverage (mắt cá + 4%
  chiều cao / hông / vai + 0.6 × mũi→cổ) + 15% bề rộng vai mỗi bên. Ai chấm do `PersonTracker` chọn: kiểu 1 người
  lấy người **lớn nhất** rồi **khoá** (người khác phải to hơn 1,5× diện tích liên tục 0,6 s mới thay), đôi khoá
  **2 người lớn nhất**, nhóm lấy **mọi người nổi bật**; nhiều người = hợp các khung.
- `PersonTracker` (thuần): ghép người với frame trước theo IoU ≥ 0.2 → id cố định (Vision không giữ thứ tự); khung
  làm mượt 50%; mất ≤ 0,4 s vẫn giữ; khung chấm giữ 0,5 s khi khớp bắt buộc chập chờn. "Nổi bật" = cao ≥ 60% người cao
  nhất — người lạ nhỏ phía sau không được vẽ, đếm hay chấm.
- `sizeRatio = max(w/w_khung, h/h_khung)`; điểm kích thước = 1 trong ±12%, giảm tuyến tính về 0 thêm 60%;
  điểm vị trí theo độ lệch tâm lớn nhất (theo % khung) = 1 trong 8%, về 0 thêm 50%; `percent = round(100 × hai điểm)`.
  ≥ 90 perfect, < 50 far, còn lại close. Thiếu khớp / thiếu người → none, 0%.
- `direction` (nil khi perfect): `sizeRatio > 1.25` → `back`; điểm kích thước kém hơn điểm vị trí → `closer`
  (nhỏ) / `back` (to); còn lại theo trục lệch lớn nhất, **toạ độ màn hình** (người lệch trái → `.right`).
  far vẫn có thể mang mũi tên ngang: hint/mũi tên đi theo direction (`MatchState+Style`).
- `personCount` = số người **nổi bật** (≥ 4 khớp thấy được, cao ≥ 60% người cao nhất) → gợi ý nhóm, mặt nạ tối.
  `people: [TrackedPerson]` (id, outline có đỉnh đầu, `isSubject`) → `PeopleOutline` (người đang chấm sáng, người khác mờ,
  `ForEach` theo id, `Motion.track` tuyến tính 0,12 s).
- Hiệu năng: tập khớp dựng một lần (static), lọc khớp một lần mỗi người; ~0.01 ms/người (debug, Linux).

`MatchSmoother`: EMA α 0.35; perfect vào ≥ 90 / ra < 85; state mới phải giữ 0.3 s mới hiện (cả khi về none);
frame none không kéo % xuống (giữ % cũ trong lúc chờ), về hẳn none thì người tiếp theo bắt đầu trung bình mới;
`personCount` / `people` luôn lấy frame mới nhất; `direction` mới phải giữ 0,3 s mới thay mũi tên đang hiện (frame
không có mũi tên giữ mũi tên cũ). `LightMeter`: tối khi Bv < −1.5 liên tục 1 s, hết tối khi
> −0.5 liên tục 1 s; frame không có EXIF giữ nguyên kết luận.

## MatchState — nguồn duy nhất

5 giá trị `none / far / close / perfect / lowlight`. `MatchState` (thuần) + `MatchState+Style`
(màu, màu light cho vòng nút chụp, icon, nhãn, hint, kiểu viền, kiểu mũi tên). `%` **không**
nằm trong style — lấy từ `MatchResult.percent` thật. Hint của perfect phụ thuộc AUTO
("Giữ yên, máy tự chụp" / "Bấm nút để chụp").

`store.displayMatch` (→ `displayMatchState`) gộp theo thứ tự: DEBUG override (`MatchStateDevSwitch` /
`--match-state`, dùng kết quả mẫu `MatchState.devSample`: 35% / 78% → / 97%) → thiếu sáng
(`MatchState.shown(isLowLight:)`, thuần: đè none/far/close, **không** đè perfect) → kết quả AI đã làm mượt. Mọi view
(GuideFrame, StatusPill, MatchArrows, ShutterButton, CountdownOverlay) và VoiceGuide đọc giá trị này.

## CaptureFlow — máy trạng thái chụp (thuần)

`Features/Camera/CaptureFlow.swift`. Phase `aiming → countdown(Countdown{kind auto|timer, endsAt, total})
→ capturing → reviewing`. Đồng hồ truyền vào (`now: TimeInterval`). `handle(Event) -> [Effect]`.
- Event: `match(result, now)` (kết quả ĐÃ làm mượt), `tick(now)`, `shutterTapped(now)`, `cancelTapped`,
  `captured`, `captureFailed`, `reviewOpened` (nút thư viện), `reviewClosed(now)`, `lostRetry(now)`, `lostManual`,
  `suggestAccepted`, `suggestDismissed`, `settingsChanged(autoCapture:timer:)`, `modeChanged`.
- Effect: `startCountdown(Countdown)`, `cancelCountdown`, `capture`, `showLost`/`hideLost`,
  `showSuggestGroup(personCount:)`/`hideSuggestGroup`, `setAutoCapture(false)`, `setMode(.group)`.
- AUTO bật + perfect giữ ≥ 0.4 s (`Tuning.autoArmDelay`, cộng với 0.3 s của smoother) → đếm 3s (nếu đang hẹn giờ
  thì đếm theo hẹn giờ, D6). Rời perfect → dừng (được tự đếm lại khi khớp lại).
- Người dùng huỷ (HUỶ, bấm nút chụp lúc đang đếm, tắt AUTO) hoặc vừa đóng màn Xem lại / chụp lỗi → chặn AUTO tới khi
  rời perfect rồi khớp lại (D7, không chụp lại ngay). Đổi kiểu chụp chỉ dừng, không chặn.
- Hẹn giờ + bấm chụp → đếm 3/10s, không huỷ theo state. Không hẹn giờ → chụp ngay. Bấm chụp ẩn sheet/toast.
- Không thấy ai: không có gì xảy ra (đã bỏ sheet "mất người"). Kiểu Tự do (`ShotMode.isGuided == false`) không bao giờ
  AUTO hay gợi ý Nhóm.
- ≥ 3 người liên tục 1.5s, mode ≠ nhóm, chưa bỏ qua → toast; chấp nhận → `setMode(.group)` (giữ tỉ lệ);
  bỏ qua có hiệu lực tới khi số người < 3. Countdown số hiển thị: `countdown.secondsLeft(at: now)`.

CaptureFlow chỉ trả về **effects**; `CameraStore.perform` thực thi (countdown, cờ sheet/toast, đổi AUTO/kiểu chụp) và
gọi `onCapture` cho `.capture` — `CameraScreen` chụp, crop, rồi `store.captured(...)` mở Review.
`AppPhase.resolve(onboardingSeen:camera:permissionDeferred:replayingIntro:)` quyết định màn gốc (thuần, có test).

## Chụp → Xem lại → Lưu

Chụp: `CameraController.capturePhoto` (flash theo cài đặt, camera trước không có flash) →
`PhotoSaver.crop` theo tỉ lệ **ngay trong bộ nhớ** → `CapturedPhoto { image, mode, ratio, matchState, percent, isSaved }`
→ dừng session (`pauseCamera`) → `ReviewScreen` (fullScreenCover, binding vào `store.lastCapture`). Ảnh **chưa lưu**
cho tới khi bấm "LƯU ẢNH" → `PhotoSaver.save`: JPEG 0.92 → `StorageChecker` + `SaveErrorClassifier.preflight`
(≥ 50 MB trống) → quyền `addOnly` → `PHAssetCreationRequest`; lỗi luôn là `SaveFailure` (bộ nhớ đầy / chưa có quyền /
khác) → `.alert` hệ thống ("THỬ LẠI" hoặc "MỞ CÀI ĐẶT" + "Để sau"; `.other` chỉ haptic); ảnh vẫn giữ trên màn.
"CHIA SẺ" và nút header dùng `PhotoShareLink` (`CapturedPhoto: Transferable`, JPEG). Đóng Review → `reviewClosed`
(D7) → chạy lại camera. Nút thư viện ở camera chỉ mở lại ảnh vừa chụp **trong phiên**, đúng trạng thái đã lưu/chưa (Q6).

## Màn ngang (GĐ 7)

App khoá dọc (D10). `CameraScreen` nghe `UIDevice.orientationDidChangeNotification` → `DeviceOrientation.resolve`
(THUẦN: úp ngửa / lật ngược giữ hướng cũ) → `store.deviceOrientation`; `store.orientation` (DEBUG `--landscape` ghi đè).
Ngang: `CameraLandscapeLayout` vẽ ở cao × rộng của màn rồi `rotationEffect(layoutRotationDegrees)` (trái +90, phải −90),
safe area được xoay tay. Công cụ dùng chung với thanh dọc qua `CameraTool`; `ModeList` (cột kiểu chụp); `ShutterRow(axis: .vertical)`.
- **Giữ tỉ lệ đã chọn**, khung ngắm nằm ngang (`AspectRatio.boxRatio(isLandscape:)`); không có nút tỉ lệ khi ngang.
- Khung căn ngang `ShotMode.guideFrame(for:isLandscape:)`: suy từ khung 1:1 (giữ top/height, width ÷ dài/ngắn, căn giữa);
  Nhóm 16:9 theo design. Bảng ở plan GĐ 7.
- `PreviewMapping(ratio:isLandscape:)`: buffer dựng thẳng là 4:3 nằm. Đổi hướng → pipeline tăng generation.
- Camera: `captureRotationAngle` (dọc 90 / trái 0 / phải 180) cho kết nối ảnh và kết nối preview (bù góc xoay layout);
  Vision sau `.right/.up/.down`, trước `.leftMirrored/.downMirrored/.upMirrored` (`CameraController.frameOrientation`).
- Một `AVCaptureVideoPreviewLayer` duy nhất (`CameraPreview.LayerView` trong `@State`), khung dọc/ngang mượn lại;
  góc áp lại theo `store.cameraRevision` (camera cấu hình / lật tạo kết nối preview mới).
- Xem lại / Cài đặt / Xem lại hướng dẫn vẫn dọc.

## Model khác

- `ShotMode`: 10 kiểu (gồm Tự do; Ngồi, 1/3 Trái/Phải, Người & cảnh thêm 2026-12-15); khung đặt giữa hoặc trên đường 1/3
  (`HorizontalAnchor`); mọi thông tin của một kiểu nằm ở dòng của nó trong `ShotSpec.all` (tên, mô tả,
  `requiredPeople`, `scoresEveryone`, `cropPoint` → `coverage`, bố cục khung theo tỉ lệ, `glyph` cho chip, hình thumbnail của onboarding). Thứ tự mảng
  là thứ tự trên dải (`ShotMode.ordered`). `guideFrame(for:)` do `GuideFrameBuilder` tính từ dòng đó.
  `ShotMode+Style` chỉ đổi khoá tên/mô tả thành `LocalizedStringKey`.
  Khung animate `Motion.frame` khi đổi kiểu/tỉ lệ.
- `TimerOption`: off / 3s / 10s, `next` cho nút hẹn giờ. `MoveDirection`: up/down/left/right/closer/back
  (toạ độ màn hình), `isLateral`. `GuideArrows` (none / inward / single) do `MatchState+Style.arrows` trả về.
- `DesignSystem/Styles/`: phần hiển thị của model thuần (`MatchState+Style`, `ShotMode+Style`, `GuideArrows`) —
  model thuần không import SwiftUI, view không tự chọn màu/icon theo state.
- `AspectRatio`: 4:3 / 16:9 / 1:1 — điều khiển hộp preview (`previewRatio`), khung căn, crop
  (`cropRect`, có unit test). UI chọn tỉ lệ theo skill `camera-aspect-ratio-feature`, restyle theo v2.
- `Zoom` (thuần): 0.5 / 1× / 2 (`displayFactor`; `CameraController.applyZoom` nhân switch-over factor đầu
  tiên của virtual device rồi clamp). `Zoom.options(isFrontCamera:hasUltraWide:)`: camera trước hoặc máy không có
  ultra-wide ẩn 0.5; `available(in:)` về 1× khi zoom đang chọn không còn.
- `CameraPreferences` (thuần, JSON trong UserDefaults `cameraai.preferences`): AUTO (mặc định bật), hẹn giờ
  (tắt/3/10), flash, lưới, giọng nói (mặc định tắt) — D9; khoá thiếu/hỏng → mặc định. Mode và tỉ lệ lưu khoá riêng.
- Ngôn ngữ: `AppLanguage` (PR #3) — `.environment(\.locale)` ở root + `AppleLanguages`.
  `VoiceGuide` đọc hint bằng `L10n.resolve(key, language)` vì `LocalizedStringKey` không đổi được ra `String`.
- Giọng nói (bật trong menu "…"): nhịp 10 Hz của store đưa `hint.key` (hoặc nil khi đang đếm / có sheet / Review) vào
  `SpeechPacer` (thuần: cách nhau ≥ 2s, không lặp, dòng mới nhất thắng); số đếm ngược đọc ngay rồi `didSpeak`.
  `VoiceGuide` = `AVSpeechSynthesizer`, session `.ambient` (không cắt nhạc, công tắc im lặng tắt tiếng),
  ngôn ngữ `AppLanguage.saved()` → `languageCode` / `speechVoice` (`vi-VN`, `en-US`).

## Sửa sau thử máy thật (2026-12-14) — thắng mọi mô tả cũ ở trên

- Màn dọc: `CameraLayout.previewFrame` (thuần) đặt preview sát hai mép; `Viewfinder` chỉ còn dùng khi ngang.
- `.free` là kiểu thứ 6. `MatchResult.people` = khung mỗi người → `PeopleOutline`. Mask đen 40%, chỉ khi có người.
- `store.showsStatus`: ẩn pill (và im giọng nói) khi state none; Tự do chỉ báo thiếu sáng.
- Góc xoay: `CameraRotation` (thuần) từ `capabilities.portraitAngle` (hỏi `RotationCoordinator`), dùng chung cho
  preview, ảnh và Vision. Không gán cứng 90° cho mọi camera.
- Menu "…" / tỉ lệ: mặt nút tự vẽ, `Menu` trong suốt đè lên (label của Menu bị hệ thống phóng to kính).
- Khung 16:9 thấp hơn design để không nằm dưới cụm nút.

## Quyết định đã chốt (đừng đổi ngầm — hỏi trước)

Danh sách đầy đủ Q1–Q8, D1–D13 ở mục 0 của `docs/plan-new-flow-v2.md`. Những cái dễ bị "sửa" nhầm:
- Không thư viện dáng mẫu; thumbnail kiểu chụp vẽ bằng `ModeThumbnail` / `ModeFiguresShape` (từ `SilhouetteShape`),
  không dùng ảnh.
- Ảnh không tự lưu. Màn Xem lại là bắt buộc.
- App khoá dọc (không sửa pbxproj); màn ngang = xoay layout camera theo `UIDevice.orientation`; giữ tỉ lệ đã chọn,
  không có nút tỉ lệ khi ngang.
- Nhóm chỉ cần ≥ 3 người; không có "4/5 người" (không biết số người mong muốn).
- Chuỗi ngoài design chỉ có: "Lùi ra xa một chút" (người quá to so với khung) và hộp thoại
  "Chưa có quyền lưu ảnh".

## Lỗ hổng / điểm cần tinh chỉnh

- Ngưỡng `FrameMatcher.Tuning` và `LightMeter` là giá trị khởi điểm — phải chỉnh trên máy thật.
- Mapping toạ độ camera trước (mirror) cần xác nhận trên máy thật.
- Mặt nạ ngoài khung căn dùng `.ultraThinMaterial` + đen 80% (SwiftUI không đặt được bán kính blur 16 của design
  lên preview layer) — so màu trên máy thật.
- v2 (GĐ 1–7) đã build + pass unit test/benchmark trên simulator (2026-12-14, `7840a97`). Giao diện chưa kiểm bằng screenshot;
  camera / Vision chưa test trên máy thật.

## Kiểm tra

Xem skill `casube-ios-testing`. Bề mặt test tự động: mọi file THUẦN (danh sách ở quy tắc 4 trong
`CLAUDE.md`) + `AppLanguage`. Camera, Vision, flash, đo sáng, giọng nói chỉ kiểm được trên máy thật.
