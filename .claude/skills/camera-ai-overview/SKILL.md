---
name: camera-ai-overview
description: >
  Bối cảnh kiến trúc của app Camera.AI native iOS (SwiftUI, trong casube.ios/) — camera
  hướng dẫn tạo dáng bằng AI. Đọc skill này TRƯỚC khi sửa bất kỳ thứ gì trong repo:
  màn hình, component camera, pipeline nhận diện/chấm điểm dáng (PoseDetector,
  PoseMatcher), CameraStore, MatchState, thư viện dáng, chọn tỉ lệ khung hình, zoom,
  chụp/lưu ảnh, onboarding. Dùng khi task nhắc tới Camera.AI, "% khớp", match state,
  dáng mẫu, silhouette, viewfinder, hay bất kỳ file nào dưới casube.ios/. Nó ghi lại
  luồng dữ liệu, quyết định đã chốt và lỗ hổng đã biết — những thứ không thấy được khi
  đọc một file lẻ — để không suy luận lại hay khôi phục thứ đã bị cắt. Đọc kể cả khi
  yêu cầu có vẻ nhỏ.
---

# Camera.AI — Tổng quan kiến trúc (SwiftUI)

Những điều cốt lõi (phạm vi, công nghệ, quy tắc bắt buộc, cấu trúc thư mục) nằm trong
`CLAUDE.md` ở gốc repo — skill này bổ sung chi tiết, không lặp lại.

> Lịch sử: repo từng là app Expo/React Native (`src/`, zustand, expo-camera, kế hoạch
> vision-camera + TFLite MoveNet). Tất cả đã bị thay bằng app SwiftUI ở commit
> `1435dbd`. Mọi tài liệu/ghi chú nhắc tới Expo, `src/`, `useCameraStore`, `tokens.ts`,
> Jest là **lỗi thời** — bỏ qua.

## Luồng điều hướng

`RootView` giữ `CameraStore` (inject qua `.environment`) và một `NavigationStack`:
`OnboardingScreen` → nút "Bắt đầu" push `.camera` → `CameraScreen`. Navigation bar ẩn.
Bản DEBUG: launch argument `--camera` nhảy thẳng vào màn camera (dùng cho screenshot).

## Pipeline AI (mỗi frame)

```
CameraController (AVCaptureVideoDataOutput)
  └─ onFrame(pixelBuffer, orientation)          [session queue]
       ├─ bỏ qua nếu mode == .nhom               (chế độ nhóm chỉ có UI)
       ├─ PoseDetector.detect                    throttle 0.12s; Vision → PoseSnapshot
       │                                         (toạ độ chuẩn hoá 0…1, gốc trên-trái, y hướng xuống)
       ├─ reference = selectedPose?.keypoints ?? .standing()
       │    mode .can → chỉ so nửa thân trên (.upperBody)
       ├─ PoseMatcher.match(live:reference:)     THUẦN — bất biến tịnh tiến & tỉ lệ
       └─ main queue: store.matchState = result.state
```

Ngưỡng của `PoseMatcher` (hằng số `static let` trong file):
`minJointConfidence 0.3`, `minCoverage 0.5`, `minSizeRatio 0.55` (người quá nhỏ → tối đa
`.far`), `closeThreshold 0.60`, `perfectThreshold 0.85`.

## MatchState — nguồn duy nhất cho mọi màu theo độ khớp

4 giá trị: `none / far / close / perfect` → màu xám / đỏ / vàng / xanh (+ biến thể sáng).
`MatchState.config` gom: màu, màu sáng, %, nhãn badge, hint, kiểu mũi tên
(`edges / side / none`), viền nét đứt (chỉ `.none`).

Component đọc nó: `Viewfinder` (viền + scanline), `CornerBrackets`, `MatchBadge`,
`DirectionArrows`, hint, `ShutterButton` (vòng). Tất cả đọc **`store.displayMatchState`**:
ở DEBUG, `MatchStateDevSwitch` đặt `manualMatchState` để ghi đè kết quả AI (xem các
trạng thái trên simulator / khi demo); bản Release chỉ dùng `matchState` từ AI.

## Các model khác

- `CameraMode`: `nguoi` (toàn thân), `can` (cận mặt — viewBox silhouette crop phần mặt),
  `nhom` (3 silhouette nhỏ, chỉ UI). Giữ kích thước/viewBox silhouette theo mode.
- `AspectRatio`: `4:3 / 16:9 / 1:1`, lưu bền qua `UserDefaults` (`cameraai.aspectRatio`).
  Điều khiển cả khung preview (`previewRatio`, dọc) lẫn crop sau khi chụp (`cropRect`,
  chạy cho ảnh dọc lẫn ngang — có unit test). UI chọn tỉ lệ (icon góc trên phải → popup)
  theo đặc tả skill `camera-aspect-ratio-feature`.
- `Zoom`: chip `0.5x…5x`. `displayFactor` là hệ số người dùng thấy (1x = ống kính wide
  chính); `CameraController.applyZoom` nhân với switch-over factor đầu tiên của virtual
  device rồi clamp — 0.5x chỉ có ý nghĩa trên máy có ultra-wide.
- `ReferencePose`: 6 dáng seed thuộc 4 danh mục (`Chân dung / Toàn thân / Đôi / Yoga`),
  keypoints viết tay (ước lượng hợp lý, sẽ tinh chỉnh dần).

## Chụp & lưu

`ShutterButton` → `capturePhoto()`: haptic impact → `CameraController.capturePhoto` →
`PhotoSaver.save` (vẽ lại để "nướng" EXIF orientation, center-crop theo tỉ lệ, xin quyền
`addOnly`, lưu vào Photos) → haptic success + toast "Đã lưu" (1.6s) hoặc haptic error.

## Lỗ hổng / điểm lệch đã biết (đừng "sửa" ngầm — hỏi trước)

- Badge hiển thị **% cố định theo state** (0/35/78/97 trong `MatchState.config`), không
  phải `PoseMatchResult.score` thật.
- Hint của `.perfect` ghi "Đang tự động chụp..." nhưng **không có auto-capture**.
- Hint của `.close` luôn là "Dịch chuyển sang phải một chút" — không tính hướng thật.
- `PhotoLibrarySheet` là placeholder (lưới ô màu), chưa nối PhotoKit.
- Group mode không chấm điểm; khi đổi sang `nhom` state bị reset về `.none`.

## Design system

Xem skill `camera-ai-design-system` (token hằng số trong `DesignSystem/Tokens/`, chuỗi trong `L10n`,
quy tắc gom về thang chung). `PoseCategory.label` / `PoseDifficulty.label` cung cấp chữ hiển thị
(raw value của enum chỉ là khoá, không hiển thị).

## Kiểm tra

Xem skill `casube-ios-testing`. Bề mặt test tự động chính: `PoseMatcher`, `PoseSnapshot`,
`AspectRatio.cropRect`, cấu hình `MatchState`. Camera/Vision chỉ kiểm được trên máy thật.
