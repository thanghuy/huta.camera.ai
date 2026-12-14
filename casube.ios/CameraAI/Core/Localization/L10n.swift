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
/// Values that are never translated (brand, placeholders, DEBUG labels) stay `String`
/// and are shown with `Text(verbatim:)`.
///
/// Info.plist permission prompts: Vietnamese in the build settings
/// `INFOPLIST_KEY_NSCameraUsageDescription` / `INFOPLIST_KEY_NSPhotoLibraryAddUsageDescription`,
/// translations in `Resources/InfoPlist.xcstrings`.
enum L10n {
    enum Onboarding {
        static let brand = "CAMERA.AI"
        static let title: LocalizedStringKey = "Chụp đúng dáng, đẹp mọi khung hình"
        static let subtitle: LocalizedStringKey = "Chọn một tư thế mẫu, khung xương AI sẽ dẫn bạn căn đúng vị trí trước khi bấm chụp."
        static let start: LocalizedStringKey = "Bắt đầu"
        static let languageButton: LocalizedStringKey = "Ngôn ngữ"
    }

    enum Camera {
        static let permissionTitle: LocalizedStringKey = "Camera.AI cần quyền truy cập camera"
        static let permissionMessage: LocalizedStringKey = "Vào Cài đặt để cấp quyền camera cho ứng dụng."
        static let openSettings: LocalizedStringKey = "Mở Cài đặt"
        static let saved: LocalizedStringKey = "Đã lưu"
        static let settingsButton: LocalizedStringKey = "Cài đặt"
        /// Placeholder count on the top-bar layers chip (mockup value, not wired).
        static let layerCountPlaceholder = "4"
    }

    enum Mode {
        static let person: LocalizedStringKey = "CHỤP NGƯỜI"
        static let closeUp: LocalizedStringKey = "CHỤP CẬN"
        static let group: LocalizedStringKey = "CHỤP NHÓM"
    }

    enum Match {
        static let notDetected: LocalizedStringKey = "Không nhận diện"

        /// Badge label, e.g. "78% khớp" (catalog key "%lld%% khớp").
        static func percent(_ value: Int) -> LocalizedStringKey { "\(value)% khớp" }

        enum Hint {
            static let none: LocalizedStringKey = "Di chuyển vào khung hình"
            static let far: LocalizedStringKey = "Tiến gần hơn để lấp đầy khung"
            static let close: LocalizedStringKey = "Dịch chuyển sang phải một chút"
            static let perfect: LocalizedStringKey = "Đã khớp! Đang tự động chụp..."
        }

        /// Labels on the DEBUG-only match-state switch (not translated).
        enum Dev {
            static let ai = "AI"
            static let none = "Không nhận diện"
            static let far = "Lệch xa"
            static let close = "Gần khớp"
            static let perfect = "Khớp hoàn hảo"
        }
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

    enum PhotoLibrary {
        static let title: LocalizedStringKey = "Thư viện ảnh"
    }

    enum Settings {
        static let title: LocalizedStringKey = "Cài đặt"
        static let languageSection: LocalizedStringKey = "NGÔN NGỮ"
        static let followSystem: LocalizedStringKey = "Theo hệ thống"
        static let restartNote: LocalizedStringKey = "Lời nhắc quyền của iOS (camera, ảnh) sẽ đổi ngôn ngữ sau khi mở lại ứng dụng."
        /// Language names are written in their own language and never translated.
        static let vietnamese = "Tiếng Việt"
        static let english = "English"
    }
}
