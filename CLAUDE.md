# Camera.AI — iOS app (SwiftUI)

App camera cho thị trường Việt Nam, giúp người dùng tạo dáng khi chụp ảnh: chọn một
dáng mẫu → app phủ silhouette lên khung ngắm, chấm điểm độ khớp dáng theo thời gian
thực ("% khớp") và tô màu viền khung / vòng nút chụp theo mức khớp. Bấm chụp → ảnh
được crop theo tỉ lệ đã chọn và lưu thẳng vào thư viện ảnh.

**Toàn bộ chữ hiển thị cho người dùng là tiếng Việt.**

Chi tiết kiến trúc, luồng dữ liệu, các lỗ hổng đã biết → skill `camera-ai-overview`.
Design system → skill `camera-ai-design-system`. Build/test → skill `casube-ios-testing`.

## Công nghệ

- SwiftUI thuần, iOS 18+, Swift 5 language mode, `@Observable` (không dùng Combine/TCA).
- Camera: AVFoundation (`CameraController`). Nhận diện dáng: Apple Vision
  `VNDetectHumanBodyPoseRequest` (`PoseDetector`). Không có dependency bên ngoài (không SPM/CocoaPods).
- Font Inter (OTF trong `Resources/Fonts`, đăng ký lúc chạy), icon là **SF Symbols**.
- Project: `casube.ios/CameraAI.xcodeproj`, scheme `CameraAI`, bundle id `com.casube.cameraai`.
  Dùng **filesystem-synchronized groups**: thêm file `.swift` vào thư mục là tự vào target —
  **không bao giờ sửa `project.pbxproj`**.
- Repo này từng là app Expo/React Native — đã bị thay hoàn toàn. Không còn `src/`, zustand,
  expo-*; đừng tham chiếu hay khôi phục chúng.

## Cấu trúc `casube.ios/CameraAI/`

```
App/          CameraAIApp (entry, đăng ký font), RootView (NavigationStack, cờ DEBUG --camera)
Screens/      OnboardingScreen, CameraScreen (màn chính: quyền, chrome, pipeline AI, chụp/lưu)
Views/        Component của màn camera (Viewfinder, MatchBadge, ShutterButton, ZoomSelector, ...)
PoseLibrary/  Sheet thư viện dáng, PoseCard, sheet thư viện ảnh (placeholder)
Camera/       CameraController (AVCaptureSession, zoom, flip, chụp), CameraPreview, PhotoSaver
ML/           PoseDetector (Vision → PoseSnapshot), PoseMatcher (THUẦN, có unit test)
Models/       MatchState, CameraMode, AspectRatio, Zoom, ReferencePose
Store/        CameraStore (@Observable, state UI toàn app)
Theme/        Design system dạng const (màu, chữ, spacing, radius, size, motion, icon...)
L10n/         Toàn bộ chuỗi tiếng Việt (enum L10n)
Resources/    Fonts
CameraAITests/  XCTest: PoseMatcherTests (matcher + crop math)
```

Thiết kế gốc: `design-reference/Camera.AI - standalone.html` (mockup HTML, nguồn của mọi token).

## Phạm vi (đã chốt — đừng tự mở rộng)

- **Chỉ 2 màn hình:** Onboarding và Camera.
- Nút chụp: chụp → crop theo tỉ lệ → lưu vào Photos + haptic + toast "Đã lưu".
  **Không** có màn đếm ngược, màn "AI đang xử lý", màn kết quả, nút chia sẻ/chụp lại.
- Chế độ `nhom` (chụp nhóm) **chỉ có UI**, không chấm điểm nhiều người.

## Quy tắc bắt buộc

1. **Không hardcode giá trị giao diện trong view.** Màu, font, cỡ chữ, spacing/padding,
   bo góc, kích thước, opacity, animation, tên SF Symbol — tất cả lấy từ hằng số trong
   `Theme/`. Giá trị lệch được **gom về thang chung** (chấp nhận lệch 1–2pt so với mockup),
   không thêm token chỉ để giữ một con số lẻ. Thiếu token → thêm vào `Theme/` trước rồi mới dùng.
2. **Chuỗi tiếng Việt nằm trong enum hằng số** (`L10n`), không viết literal trong view/model.
3. **`MatchState` là nguồn duy nhất** cho mọi hiển thị theo độ khớp (viền, góc khung, badge,
   mũi tên, hint, vòng nút chụp). Đổi một chỗ → giữ đồng bộ tất cả. View đọc
   `store.displayMatchState`, không đọc `matchState` trực tiếp.
4. **`ML/PoseMatcher.swift` phải thuần** — không import UIKit/AVFoundation/Vision — để test
   được không cần thiết bị.
5. Mỗi `#Preview` / code chỉ dành cho dev đặt trong `#if DEBUG`.

> Code hiện tại đã tuân thủ quy tắc 1–2 (lệnh rà soát trong skill `camera-ai-design-system`
> cho kết quả 0). Giữ nguyên như vậy.

## Kiểm tra thay đổi

- Container cloud của Claude chạy **Linux, không có Xcode** → không build/test được ở đó.
  Build, unit test, screenshot simulator chạy trên máy Mac theo skill `casube-ios-testing`.
- Camera + Vision không chạy trên simulator → đưa người dùng checklist test trên máy thật.
- Không được báo "xong" cho thay đổi Swift khi chưa build được; nếu không build được thì nói rõ.

## Git

- Nhánh làm việc hiện tại: `feature/new-flow` (tách từ `main`).
- Commit theo từng bước nhỏ, message tiếng Anh dạng mệnh lệnh.

## Việc đang dở

- **Refactor design system dạng const** (kế hoạch: skill `camera-ai-design-system`):
  - Giai đoạn A — tài liệu/bộ nhớ: xong.
  - Giai đoạn B — dựng các file token trong `Theme/` + `L10n/`: xong (chưa build-verify trên Mac).
  - Giai đoạn C — chuyển từng view sang dùng token, xoá literal: xong (chưa build-verify trên Mac).
  - Giai đoạn D — build, test, so screenshot trước/sau trên Mac: chưa làm.
