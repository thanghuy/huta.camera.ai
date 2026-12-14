import SwiftUI

/// Small uppercase accent label above a headline ("CHỌN KIỂU CHỤP", "QUYỀN TRUY CẬP").
/// Pass `tint` for a non-accent eyebrow.
struct Eyebrow: View {
    private let text: Text
    var tint: Color

    init(_ key: LocalizedStringKey, tint: Color = AppColor.Accent.base) {
        text = Text(key)
        self.tint = tint
    }

    /// For untranslated labels such as the brand name ("CAMERA.AI").
    init(verbatim: String, tint: Color = AppColor.Accent.base) {
        text = Text(verbatim: verbatim)
        self.tint = tint
    }

    var body: some View {
        text
            .textStyle(.eyebrow)
            .foregroundStyle(tint)
            .accessibilityAddTraits(.isHeader)
    }
}
