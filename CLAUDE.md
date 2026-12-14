# Camera.AI — iOS app (SwiftUI)

App camera cho thị trường Việt Nam, giúp người dùng tạo dáng khi chụp ảnh: chọn một
dáng mẫu → app phủ silhouette lên khung ngắm, chấm điểm độ khớp dáng theo thời gian
thực ("% khớp") và tô màu viền khung / vòng nút chụp theo mức khớp. Bấm chụp → ảnh
được crop theo tỉ lệ đã chọn và lưu thẳng vào thư viện ảnh.

**Ngôn ngữ gốc là tiếng Việt, có bản tiếng Anh.** Người dùng chọn ngôn ngữ trong sheet Cài đặt
(Theo hệ thống / Tiếng Việt / English).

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

## Cấu trúc `casube.ios/CameraAI/` (feature-first)

```
App/                      CameraAIApp (entry, đăng ký font), RootView (NavigationStack, cờ DEBUG)
Features/                 Mỗi màn/tính năng một thư mục: Screen + state + component riêng
  Onboarding/             OnboardingScreen
  Camera/                 CameraScreen, CameraStore (@Observable, state UI toàn app)
    Components/           Viewfinder, MatchBadge, ShutterButton, ZoomSelector, ModeSelector,
                          AspectRatioButton/Menu, CameraPreview, MatchStateDevSwitch (DEBUG), ...
  PoseLibrary/            PoseLibrarySheet, PoseCard, CategoryChips
  PhotoLibrary/           PhotoLibrarySheet (placeholder)
  Settings/               SettingsSheet (chọn ngôn ngữ), AppLanguage
Models/                   Kiểu dữ liệu thuần: MatchState, CameraMode, AspectRatio, Zoom,
                          ReferencePose, PoseCategory, PoseDifficulty, PoseSnapshot (+ PoseJoint)
Services/
  Camera/                 CameraController (AVCaptureSession, zoom, flip, chụp), PhotoSaver
  PoseDetection/          PoseDetector (Vision → PoseSnapshot), PoseMatcher (THUẦN, có unit test)
DesignSystem/
  Tokens/                 Hằng số thiết kế: Palette, AppColor, Gradients, AppFont, TextStyle,
                          IconStyle, Spacing, Radius, Sizes, AppLayout, Opacity, Motion, Elevation, Icons
  Modifiers/              View+DesignSystem (.textStyle, .iconStyle, .elevation, .sheetChrome)
  Components/             Component dùng chung nhiều feature: SheetHeader, SilhouetteShape/Figure
Core/
  Localization/           L10n — mọi chuỗi hiển thị (LocalizedStringKey, key = tiếng Việt)
  Extensions/             Color+Hex
Resources/                Assets.xcassets, Fonts (Inter Regular/Medium + LICENSE),
                          Localizable.xcstrings + InfoPlist.xcstrings (bản dịch en)
CameraAITests/            XCTest: PoseMatcherTests (matcher + crop math)
```

Đặt file mới: component chỉ một màn dùng → `Features/<Màn>/Components/`; dùng ≥ 2 feature →
`DesignSystem/Components/`. Mỗi file một kiểu chính, tên file = tên kiểu (extension: `Kiểu+Việc.swift`).

Mockup HTML gốc đã bị xoá khỏi repo: **token trong `DesignSystem/Tokens/` là nguồn thiết kế duy nhất**.

## Phạm vi (đã chốt — đừng tự mở rộng)

- **Chỉ 2 màn hình:** Onboarding và Camera (cộng các sheet: thư viện dáng, thư viện ảnh, cài đặt).
- Nút chụp: chụp → crop theo tỉ lệ → lưu vào Photos + haptic + toast "Đã lưu".
  **Không** có màn đếm ngược, màn "AI đang xử lý", màn kết quả, nút chia sẻ/chụp lại.
- Chế độ `nhom` (chụp nhóm) **chỉ có UI**, không chấm điểm nhiều người.

## Quy tắc bắt buộc

1. **Không hardcode giá trị giao diện trong view.** Màu, font, cỡ chữ, spacing/padding,
   bo góc, kích thước, opacity, animation, tên SF Symbol — tất cả lấy từ hằng số trong
   `DesignSystem/Tokens/`. Giá trị lệch được **gom về thang chung** (chấp nhận lệch 1–2pt so với mockup),
   không thêm token chỉ để giữ một con số lẻ. Thiếu token → thêm vào `DesignSystem/Tokens/` trước rồi mới dùng.
2. **Chuỗi nằm trong enum hằng số** (`L10n`, kiểu `LocalizedStringKey`), không viết literal trong view/model.
   Thêm chuỗi mới → thêm bản dịch tiếng Anh vào `Resources/Localizable.xcstrings`.
3. **`MatchState` là nguồn duy nhất** cho mọi hiển thị theo độ khớp (viền, góc khung, badge,
   mũi tên, hint, vòng nút chụp). Đổi một chỗ → giữ đồng bộ tất cả. View đọc
   `store.displayMatchState`, không đọc `matchState` trực tiếp.
4. **`Services/PoseDetection/PoseMatcher.swift` và `Models/PoseSnapshot.swift` phải thuần** — không import UIKit/AVFoundation/Vision — để test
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

- Nhánh làm việc hiện tại: `feature/new-flow-vv2` (tách từ `main`).
- Commit theo từng bước nhỏ, message tiếng Anh dạng mệnh lệnh.

## Việc đang dở

- **Làm lại app theo design mới (new-flow v2)**: plan chi tiết, quyết định đã chốt và toàn bộ
  thông số/chuỗi của design ở `docs/plan-new-flow-v2.md`. Đọc file đó trước khi code. Design này
  **thay** phần "Phạm vi" ở trên; GĐ 0 của plan sẽ viết lại CLAUDE.md cho khớp.

- **Refactor design system dạng const** (kế hoạch: skill `camera-ai-design-system`):
  - Giai đoạn A — tài liệu/bộ nhớ: xong.
  - Giai đoạn B — dựng các file token + `L10n`: xong (chưa build-verify trên Mac).
  - Giai đoạn C — chuyển từng view sang dùng token, xoá literal: xong (chưa build-verify trên Mac).
  - Giai đoạn D — build, test, so screenshot trước/sau trên Mac: chưa làm.
