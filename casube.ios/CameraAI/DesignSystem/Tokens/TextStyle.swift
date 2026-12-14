import SwiftUI

/// A named text style: face + size + line height + tracking, scaled with Dynamic Type
/// relative to a system text style. Apply with `.textStyle(.body)`.
/// Values: design v2 type scale (`docs/plan-new-flow-v2.md`, appendix B.2). All weights are 400.
struct TextStyle {
    let face: AppFont.Face
    let size: CGFloat
    /// CSS-style line height as a multiple of `size` (1 = lines touch).
    var lineHeight: CGFloat = 1
    /// Letter spacing in points.
    var tracking: CGFloat = 0
    /// Dynamic Type category the size scales with.
    var relativeTo: Font.TextStyle = .body

    /// Line height the fonts already give a line on their own (ascender + descender + gap).
    static let naturalLineHeight: CGFloat = 1.2

    var font: Font { AppFont.font(face, size: size, relativeTo: relativeTo) }

    /// Extra space between lines so baselines sit `lineHeight × size` apart.
    var lineSpacing: CGFloat { max(0, size * (lineHeight - Self.naturalLineHeight)) }
}

extension TextStyle {
    // MARK: Barlow Condensed — display & UI

    /// Countdown digits ("3").
    static let countdown = TextStyle(face: .display, size: 84, relativeTo: .largeTitle)
    /// Onboarding / permission headline.
    static let displayL = TextStyle(face: .display, size: 36, lineHeight: 1.12, tracking: 0.2, relativeTo: .largeTitle)
    /// Dialog title ("Bộ nhớ đầy, chưa lưu được ảnh").
    static let title = TextStyle(face: .display, size: 24, lineHeight: 1.2, relativeTo: .title)
    /// Bottom-sheet title ("Chưa thấy ai trong khung").
    static let titleS = TextStyle(face: .display, size: 22, lineHeight: 1.2, tracking: 0.3, relativeTo: .title2)
    /// Full-width primary buttons ("TIẾP TỤC"); review header title (design 18 / .5, snapped).
    static let buttonL = TextStyle(face: .display, size: 18, tracking: 1.2, relativeTo: .headline)
    /// Paired / sheet buttons ("LƯU ẢNH", "THỬ LẠI").
    static let button = TextStyle(face: .display, size: 17, tracking: 1, relativeTo: .headline)
    /// Text links ("Bỏ qua", "Để sau").
    static let nav = TextStyle(face: .display, size: 16, tracking: 0.6, relativeTo: .callout)
    /// Camera controls and labels ("AUTO", "4:3", mode names, zoom).
    static let control = TextStyle(face: .display, size: 15, tracking: 0.8, relativeTo: .callout)
    /// Uppercase eyebrow above headlines ("CHỌN KIỂU CHỤP").
    static let eyebrow = TextStyle(face: .display, size: 13, tracking: 2.4, relativeTo: .caption)

    // MARK: SF — text over the camera image

    /// Status pill ("Gần rồi · 78% · Dịch theo mũi tên").
    static let status = TextStyle(face: .system, size: 14, relativeTo: .subheadline)
    /// Tiny badges ("10s" on the timer button).
    static let badge = TextStyle(face: .system, size: 11, lineHeight: 14.0 / 11.0, relativeTo: .caption2)

    // MARK: Barlow — copy

    /// Paragraphs.
    static let body = TextStyle(face: .body, size: 15, lineHeight: 1.5, relativeTo: .body)
    /// Short paragraphs in sheets and list rows.
    static let bodyS = TextStyle(face: .body, size: 14, lineHeight: 1.4, relativeTo: .subheadline)
    /// Notes under buttons ("Ảnh chỉ được lưu khi bạn bấm Lưu ảnh").
    static let caption = TextStyle(face: .body, size: 13, lineHeight: 1.4, relativeTo: .footnote)
    /// Smallest copy ("Bước tiếp theo sẽ xin quyền dùng camera").
    static let micro = TextStyle(face: .body, size: 12, lineHeight: 1.4, relativeTo: .caption)

    // MARK: - LEGACY (v1 names) – xoá ở GĐ 8

    static let display = displayL
    static let headline = buttonL
    static let bodyEmphasis = body
    static let callout = bodyS
    static let label = control
    static let labelCaps = control
    static let footnote = micro
}
