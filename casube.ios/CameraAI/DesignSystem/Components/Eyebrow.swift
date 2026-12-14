import SwiftUI

/// Small uppercase accent label above a headline ("CHỌN KIỂU CHỤP", "QUYỀN TRUY CẬP").
/// Pass `tint` for a non-accent eyebrow (the red "CAMERA ĐANG TẮT").
struct Eyebrow: View {
    let text: LocalizedStringKey
    var tint: Color = AppColor.Accent.base

    var body: some View {
        Text(text)
            .textStyle(.eyebrow)
            .foregroundStyle(tint)
            .accessibilityAddTraits(.isHeader)
    }
}
