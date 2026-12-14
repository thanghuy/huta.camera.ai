import CoreGraphics

/// Height + label style shared by the capsule button styles.
enum ButtonScale {
    /// Full-width screen CTAs, review button pair (56pt, `buttonL`).
    case large
    /// Bottom-sheet and dialog buttons (50pt, `button`).
    case medium
    /// Button inside a toast (36pt, `button`).
    case small

    /// Long English labels may shrink this far before truncating.
    static let minimumTextScale: CGFloat = 0.8

    var height: CGFloat {
        switch self {
        case .large: Sizes.Button.large
        case .medium: Sizes.Button.medium
        case .small: Sizes.Button.small
        }
    }

    var textStyle: TextStyle {
        switch self {
        case .large: .buttonL
        case .medium, .small: .button
        }
    }

    /// Horizontal label padding.
    var horizontalPadding: CGFloat {
        switch self {
        case .large, .medium: Spacing.s24
        case .small: Spacing.s16
        }
    }
}
