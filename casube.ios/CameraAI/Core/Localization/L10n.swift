/// Every user-facing string, in Vietnamese. Views and models read from here —
/// never write a Vietnamese literal elsewhere. Strings with parameters are functions.
///
/// (Info.plist permission prompts live in the Xcode build settings
/// `INFOPLIST_KEY_NSCameraUsageDescription` / `INFOPLIST_KEY_NSPhotoLibraryAddUsageDescription`.)
enum L10n {
    enum Onboarding {
        static let brand = "CAMERA.AI"
        static let title = "Chụp đúng dáng, đẹp mọi khung hình"
        static let subtitle = "Chọn một tư thế mẫu, khung xương AI sẽ dẫn bạn căn đúng vị trí trước khi bấm chụp."
        static let start = "Bắt đầu"
    }

    enum Camera {
        static let permissionTitle = "Camera.AI cần quyền truy cập camera"
        static let permissionMessage = "Vào Cài đặt để cấp quyền camera cho ứng dụng."
        static let openSettings = "Mở Cài đặt"
        static let saved = "Đã lưu"
        /// Placeholder count on the top-bar layers chip (mockup value, not wired).
        static let layerCountPlaceholder = "4"
    }

    enum Mode {
        static let person = "CHỤP NGƯỜI"
        static let closeUp = "CHỤP CẬN"
        static let group = "CHỤP NHÓM"
    }

    enum Match {
        static let notDetected = "Không nhận diện"

        /// Badge label, e.g. "78% khớp".
        static func percent(_ value: Int) -> String { "\(value)% khớp" }

        enum Hint {
            static let none = "Di chuyển vào khung hình"
            static let far = "Tiến gần hơn để lấp đầy khung"
            static let close = "Dịch chuyển sang phải một chút"
            static let perfect = "Đã khớp! Đang tự động chụp..."
        }

        /// Labels on the DEBUG-only match-state switch.
        enum Dev {
            static let ai = "AI"
            static let none = "Không nhận diện"
            static let far = "Lệch xa"
            static let close = "Gần khớp"
            static let perfect = "Khớp hoàn hảo"
        }
    }

    enum PoseLibrary {
        static let title = "Thư viện dáng"
        static let allCategories = "Tất cả"

        /// Card subtitle, e.g. "Chân dung · Dễ".
        static func cardSubtitle(category: String, difficulty: String) -> String {
            "\(category) · \(difficulty)"
        }

        enum Category {
            static let portrait = "Chân dung"
            static let fullBody = "Toàn thân"
            static let couple = "Đôi"
            static let yoga = "Yoga"
        }

        enum Difficulty {
            static let easy = "Dễ"
            static let medium = "Vừa"
            static let hard = "Khó"
        }

        /// Seed pose names (see `ReferencePose.all`).
        enum PoseName {
            static let slightTilt = "Nghiêng nhẹ"
            static let handOnChin = "Tay chống cằm"
            static let walking = "Bước đi"
            static let turned = "Xoay người"
            static let leaning = "Tựa vai"
            static let warriorII = "Chiến binh II"
        }
    }

    enum PhotoLibrary {
        static let title = "Thư viện ảnh"
    }
}
