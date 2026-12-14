import SwiftUI

/// Every user-facing string. Views and models read from here — never write a
/// user-facing literal elsewhere. Strings with parameters are functions.
///
/// Values are `LocalizedStringKey`s whose key is the Vietnamese source text;
/// translations live in `Resources/Localizable.xcstrings` (source: vi, plus en).
/// `Text(key)` resolves against the environment locale, so the in-app language
/// setting (`AppLanguage`) switches every string at once. Adding a string here
/// means adding its translations to the catalog too.
///
/// Strings voice guidance also speaks are `SpokenText` (see that type).
/// Values that are never translated (brand, "AUTO", separators, DEBUG labels) stay
/// `String` and are shown with `Text(verbatim:)`.
///
/// Info.plist permission prompts: Vietnamese in the build settings
/// `INFOPLIST_KEY_NSCameraUsageDescription` / `INFOPLIST_KEY_NSPhotoLibraryAddUsageDescription`,
/// translations in `Resources/InfoPlist.xcstrings`.
enum L10n {
    /// Separator between parts of one line ("Gần rồi · 78% · Dịch theo mũi tên").
    static let dotSeparator = "·"
    /// The AUTO toggle label (same in every language).
    static let auto = "AUTO"

    /// Looks up `key` in one app language's string table, independent of the device
    /// language and the SwiftUI environment. Falls back to the key (Vietnamese source).
    static func resolve(_ key: String, languageCode: String, bundle: Bundle = .main) -> String {
        guard let path = bundle.path(forResource: languageCode, ofType: "lproj"),
              let table = Bundle(path: path) else { return key }
        return table.localizedString(forKey: key, value: key, table: nil)
    }

    enum Common {
        static let skip: LocalizedStringKey = "Bỏ qua"
        static let next: LocalizedStringKey = "TIẾP TỤC"
        static let later: LocalizedStringKey = "Để sau"
        static let retry: LocalizedStringKey = "THỬ LẠI"
        static let openSettings: LocalizedStringKey = "MỞ CÀI ĐẶT"
        /// VoiceOver label of round close (×) buttons.
        static let close: LocalizedStringKey = "Đóng"
    }

    enum Onboarding {
        static let brand = "CAMERA.AI"
        static let skip = Common.skip
        static let next = Common.next
        static let start: LocalizedStringKey = "BẮT ĐẦU"
        /// Accessibility label of the progress dots, e.g. "Bước 2 trên 3".
        static func step(_ index: Int, of total: Int) -> LocalizedStringKey { "Bước \(index) trên \(total)" }
        /// Two-digit step number in the intro's step list ("01"); not translated.
        static func stepNumber(_ index: Int) -> String { String(format: "%02d", index) }

        /// Page 1 — introduction.
        enum Intro {
            static let title: LocalizedStringKey = "Chụp đúng dáng, đẹp mọi khung hình"
            static let body: LocalizedStringKey = "Chọn kiểu chụp, đứng vào khung gợi ý. App tự bấm máy khi bạn đã khớp."
            static let stepPickMode: LocalizedStringKey = "Chọn kiểu chụp"
            static let stepAlign: LocalizedStringKey = "Căn vào khung"
            static let stepAutoCapture: LocalizedStringKey = "Tự động chụp"
            static let footnote: LocalizedStringKey = "Bước tiếp theo sẽ xin quyền dùng camera"
            /// Sample status pill in the animated mini viewfinder.
            static let sampleHint: LocalizedStringKey = "Giữ yên"
        }

        /// Page 2 — shot types.
        enum Modes {
            static let eyebrow: LocalizedStringKey = "CHỌN KIỂU CHỤP"
            static let title: LocalizedStringKey = "Mỗi kiểu chụp một khung riêng"
            static let body: LocalizedStringKey = "Lướt dải kiểu chụp phía trên nút chụp. Khung căn sẽ đổi theo kiểu bạn chọn."
        }

        /// Page 3 — auto capture.
        enum AutoCapture {
            static let eyebrow: LocalizedStringKey = "TỰ ĐỘNG CHỤP"
            static let title: LocalizedStringKey = "Khớp khung là app tự chụp"
            static let body: LocalizedStringKey = "Làm theo gợi ý trên màn hình cho tới khi khung chuyển xanh và hiện dấu ✓, rồi giữ yên."
            static let featureVoice: LocalizedStringKey = "Giọng nói hướng dẫn"
            static let featureTimer: LocalizedStringKey = "Hẹn giờ 3s / 10s"
            static let featureAutoNote: LocalizedStringKey = "Tắt để tự bấm máy"
        }
    }

    /// Shot types (strip above the shutter, onboarding list, review subtitle).
    enum ShotMode {
        static let fullBody: LocalizedStringKey = "TOÀN THÂN"
        static let halfBody: LocalizedStringKey = "NỬA NGƯỜI"
        static let closeUp: LocalizedStringKey = "CẬN CẢNH"
        static let couple: LocalizedStringKey = "ĐÔI"
        static let group: LocalizedStringKey = "NHÓM"

        enum Detail {
            static let fullBody: LocalizedStringKey = "Cả người, từ đầu tới chân"
            static let halfBody: LocalizedStringKey = "Từ đầu tới eo"
            static let closeUp: LocalizedStringKey = "Mặt và vai"
            static let couple: LocalizedStringKey = "Hai người"
            static let group: LocalizedStringKey = "Ba người trở lên"
        }
    }

    enum Permission {
        static let eyebrow: LocalizedStringKey = "QUYỀN TRUY CẬP"
        static let title: LocalizedStringKey = "Cho phép dùng camera"
        static let body: LocalizedStringKey = "Camera.AI cần camera để nhận ra bạn trong khung và gợi ý cách đứng. Ảnh chỉ được lưu khi bạn bấm Lưu."
        static let allow: LocalizedStringKey = "CHO PHÉP CAMERA"
        static let later = Common.later
    }

    enum PermissionDenied {
        static let eyebrow: LocalizedStringKey = "CAMERA ĐANG TẮT"
        static let title: LocalizedStringKey = "Chưa có quyền camera"
        static let body: LocalizedStringKey = "Không có camera thì app chưa thể căn khung cho bạn. Bật lại trong Cài đặt, mất chưa tới 10 giây."
        static let stepOpenSettings: LocalizedStringKey = "Mở Cài đặt"
        static let stepChooseApp: LocalizedStringKey = "Chọn Camera.AI"
        static let stepEnableCamera: LocalizedStringKey = "Bật Camera"
        static let openSettings = Common.openSettings
        static let replayIntro: LocalizedStringKey = "Xem lại giới thiệu"
    }

    enum Match {
        /// Status-pill state labels.
        enum Label {
            static let none: LocalizedStringKey = "Chưa thấy bạn"
            static let far: LocalizedStringKey = "Còn xa"
            static let close: LocalizedStringKey = "Gần rồi"
            static let perfect: LocalizedStringKey = "Chuẩn rồi"
            static let lowlight: LocalizedStringKey = "Thiếu sáng"
        }

        /// What to do next — shown in the status pill and spoken by voice guidance.
        enum Hint {
            static let none = SpokenText(key: "Bước vào khung")
            static let far = SpokenText(key: "Tiến lại gần máy")
            static let close = SpokenText(key: "Dịch theo mũi tên")
            /// Person larger than the guide frame.
            static let stepBack = SpokenText(key: "Lùi ra xa một chút")
            /// Matched with AUTO on.
            static let perfect = SpokenText(key: "Giữ yên, máy tự chụp")
            /// Matched with AUTO off.
            static let perfectManual = SpokenText(key: "Bấm nút để chụp")
            static let lowlight = SpokenText(key: "Bật flash hoặc ra chỗ sáng hơn")
        }

        /// Match score in the status pill, e.g. "78%".
        static func percent(_ value: Int) -> LocalizedStringKey { "\(value)%" }

        /// Labels on the DEBUG-only match-state switch (not translated).
        enum Dev {
            static let ai = "AI"
            static let none = "Chưa thấy"
            static let far = "Còn xa"
            static let close = "Gần rồi"
            static let perfect = "Chuẩn rồi"
            static let lowlight = "Thiếu sáng"
        }

        // LEGACY (v1 MatchState) – xoá ở GĐ 8
        static let notDetected = Label.none
    }

    enum Camera {
        enum Menu {
            static let grid: LocalizedStringKey = "Lưới"
            static let voice: LocalizedStringKey = "Hướng dẫn bằng giọng nói"
            static let language = Settings.language
            static let replayGuide: LocalizedStringKey = "Xem lại hướng dẫn"
        }

        /// Zoom chips (numbers, not translated): "0.5", "1×", "2".
        enum Zoom {
            static func label(_ zoom: CameraAI.Zoom) -> String {
                switch zoom {
                case .x0_5: "0.5"
                case .x1: "1×"
                case .x2: "2"
                }
            }

            /// The factor read out by VoiceOver ("Thu phóng 0.5 lần").
            static func spoken(_ zoom: CameraAI.Zoom) -> String {
                switch zoom {
                case .x0_5: "0.5"
                case .x1: "1"
                case .x2: "2"
                }
            }
        }

        /// Seconds badge on the timer button, e.g. "10s".
        static func timerBadge(_ seconds: Int) -> LocalizedStringKey { "\(seconds)s" }

        enum Countdown {
            static let auto: LocalizedStringKey = "TỰ ĐỘNG CHỤP SAU"
            static let timer: LocalizedStringKey = "HẸN GIỜ · CHỤP SAU"
            static let cancel: LocalizedStringKey = "HUỶ"
        }

        enum SuggestGroup {
            /// e.g. "Thấy 3 người trong khung".
            static func peopleInFrame(_ count: Int) -> LocalizedStringKey { "Thấy \(count) người trong khung" }
            static let switchToGroup: LocalizedStringKey = "CHUYỂN SANG NHÓM"
            static let dismiss: LocalizedStringKey = "Bỏ qua gợi ý"
        }

        enum Lost {
            static let title: LocalizedStringKey = "Chưa thấy ai trong khung"
            static let body: LocalizedStringKey = "Đã tìm 10 giây. Thử vài cách sau nhé:"
            static let tipDistance: LocalizedStringKey = "Đứng cách máy khoảng 2–3 m, thấy đủ người"
            static let tipLight: LocalizedStringKey = "Đứng chỗ đủ sáng, tránh ngược sáng"
            static let tipMode: LocalizedStringKey = "Chọn kiểu chụp hợp với số người"
            static let manual: LocalizedStringKey = "CHỤP THỦ CÔNG"
            static let retry = Common.retry
        }

        /// VoiceOver labels of icon-only controls.
        enum A11y {
            static let flash: LocalizedStringKey = "Đèn flash"
            static let timer: LocalizedStringKey = "Hẹn giờ"
            static let more: LocalizedStringKey = "Thêm tuỳ chọn"
            static let autoCapture = Onboarding.Intro.stepAutoCapture
            /// e.g. "Tỉ lệ khung hình 4:3".
            static func aspectRatio(_ ratio: String) -> LocalizedStringKey { "Tỉ lệ khung hình \(ratio)" }
            static let zoom: LocalizedStringKey = "Thu phóng"
            /// e.g. "Thu phóng 0.5 lần".
            static func zoomLevel(_ factor: String) -> LocalizedStringKey { "Thu phóng \(factor) lần" }
            static let shotModes: LocalizedStringKey = "Chế độ chụp"
            static let gallery = PhotoLibrary.title
            static let flip: LocalizedStringKey = "Đổi camera"
            static let shutter: LocalizedStringKey = "Chụp ảnh"
            static let shutterMatched: LocalizedStringKey = "Chụp ảnh, đã khớp khung"
            static let stop: LocalizedStringKey = "Dừng chụp"
        }

        /// DEBUG-only readouts (not translated).
        enum Dev {
            static func perf(average: Double, p95: Double, perSecond: Double, dropped: Int) -> String {
                String(format: "avg %.1f ms · p95 %.1f ms\n%.0f det/s · %d dropped", average, p95, perSecond, dropped)
            }
        }

        // LEGACY (v1 CameraScreen) – xoá ở GĐ 8
        static let permissionTitle: LocalizedStringKey = "Camera.AI cần quyền truy cập camera"
        static let permissionMessage: LocalizedStringKey = "Vào Cài đặt để cấp quyền camera cho ứng dụng."
        static let openSettings = PermissionDenied.stepOpenSettings
        static let saved: LocalizedStringKey = "Đã lưu"
        static let settingsButton = Settings.title
        static let layerCountPlaceholder = "4"
    }

    enum Review {
        static let title: LocalizedStringKey = "Ảnh vừa chụp"
        /// Header subtitle, e.g. "TOÀN THÂN · 4:3" (catalog key "%@ · %@").
        static func subtitle(mode: LocalizedStringKey, ratio: String) -> LocalizedStringKey {
            "\(Text(mode)) · \(ratio)"
        }
        /// Pill on the photo, e.g. "Chuẩn khung · 97%".
        static func matchPill(_ percent: Int) -> LocalizedStringKey { "Chuẩn khung · \(percent)%" }
        static let retake: LocalizedStringKey = "CHỤP LẠI"
        static let save: LocalizedStringKey = "LƯU ẢNH"
        static let saveNote: LocalizedStringKey = "Ảnh chỉ được lưu khi bạn bấm Lưu ảnh"
        static let saved: LocalizedStringKey = "Đã lưu vào Ảnh"
        static let share: LocalizedStringKey = "CHIA SẺ"
        static let takeAnother: LocalizedStringKey = "CHỤP TIẾP"
        static let savedNote: LocalizedStringKey = "Ảnh đã nằm trong thư viện Ảnh của máy"

        enum A11y {
            static let close: LocalizedStringKey = "Đóng, quay lại camera"
            static let share: LocalizedStringKey = "Chia sẻ"
        }
    }

    /// Dialogs when saving the photo fails (the photo stays on the review screen).
    enum SaveError {
        static let storageTitle: LocalizedStringKey = "Bộ nhớ đầy, chưa lưu được ảnh"
        static let storageBody: LocalizedStringKey = "Máy không còn đủ dung lượng. Xoá bớt ảnh hoặc video rồi thử lại. Ảnh này vẫn được giữ ở đây."
        static let authTitle: LocalizedStringKey = "Chưa có quyền lưu ảnh"
        static let authBody: LocalizedStringKey = "Cho phép Camera.AI thêm ảnh vào thư viện trong Cài đặt rồi thử lại."
        static let retry = Common.retry
        static let later = Common.later
        static let openSettings = Common.openSettings
    }

    enum Settings {
        static let title: LocalizedStringKey = "Cài đặt"
        static let language: LocalizedStringKey = "Ngôn ngữ"
        static let languageSection: LocalizedStringKey = "NGÔN NGỮ"
        static let followSystem: LocalizedStringKey = "Theo hệ thống"
        static let restartNote: LocalizedStringKey = "Lời nhắc quyền của iOS (camera, ảnh) sẽ đổi ngôn ngữ sau khi mở lại ứng dụng."
        /// Language names are written in their own language and never translated.
        static let vietnamese = "Tiếng Việt"
        static let english = "English"
    }

    enum PhotoLibrary {
        static let title: LocalizedStringKey = "Thư viện ảnh"
    }

    // MARK: - LEGACY (v1) – xoá ở GĐ 8

    enum Mode {
        static let person: LocalizedStringKey = "CHỤP NGƯỜI"
        static let closeUp: LocalizedStringKey = "CHỤP CẬN"
        static let group: LocalizedStringKey = "CHỤP NHÓM"
    }

    enum PoseLibrary {
        static let title: LocalizedStringKey = "Thư viện dáng"
        static let allCategories: LocalizedStringKey = "Tất cả"

        /// Card subtitle, e.g. "Chân dung · Dễ" (catalog key "%@ · %@").
        static func cardSubtitle(category: LocalizedStringKey, difficulty: LocalizedStringKey) -> LocalizedStringKey {
            "\(Text(category)) · \(Text(difficulty))"
        }

        enum Category {
            static let portrait: LocalizedStringKey = "Chân dung"
            static let fullBody: LocalizedStringKey = "Toàn thân"
            static let couple: LocalizedStringKey = "Đôi"
            static let yoga: LocalizedStringKey = "Yoga"
        }

        enum Difficulty {
            static let easy: LocalizedStringKey = "Dễ"
            static let medium: LocalizedStringKey = "Vừa"
            static let hard: LocalizedStringKey = "Khó"
        }

        /// Seed pose names (see `ReferencePose.all`).
        enum PoseName {
            static let slightTilt: LocalizedStringKey = "Nghiêng nhẹ"
            static let handOnChin: LocalizedStringKey = "Tay chống cằm"
            static let walking: LocalizedStringKey = "Bước đi"
            static let turned: LocalizedStringKey = "Xoay người"
            static let leaning: LocalizedStringKey = "Tựa vai"
            static let warriorII: LocalizedStringKey = "Chiến binh II"
        }
    }
}
