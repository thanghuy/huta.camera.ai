import CoreGraphics

// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).

/// Where a guide frame sits in the preview box, as fractions (0…1) of the box.
struct LayoutParams: Equatable {
    /// Headroom: gap above the frame.
    var top: CGFloat
    /// Frame height.
    var height: CGFloat
    /// Gap at each side. When set the frame spans the box minus this margin (couple, group);
    /// when nil the width follows the mode's `subjectAspect`.
    var sideMargin: CGFloat?
}

/// The parts of `LayoutParams` one aspect ratio changes; the rest comes from the mode's base.
struct LayoutOverride: Equatable {
    var top: CGFloat?
    var height: CGFloat?
    var sideMargin: CGFloat?
}

/// Where the frame (and the person in it) sits side to side: in the middle, or on one of
/// the rule-of-thirds lines (the grid's vertical lines).
enum HorizontalAnchor: Equatable {
    case center, leftThird, rightThird

    /// The frame's center as a fraction of the box width.
    var fraction: CGFloat {
        switch self {
        case .center: 0.5
        case .leftThird: 1.0 / 3.0
        case .rightThird: 2.0 / 3.0
        }
    }
}

/// How the people are drawn in the mode's thumbnail (`ModeFiguresShape`). The figure is
/// cut where the mode cuts (`cropPoint`) and repeated `requiredPeople` times.
struct ThumbnailFigures: Equatable {
    /// Figure height as a fraction of the thumbnail height.
    var height: CGFloat
    /// Gap under the figures as a fraction of the height (0 = cut by the bottom edge).
    var bottomGap: CGFloat = 0

    /// No figure (the free mode shows an icon instead).
    static let none = ThumbnailFigures(height: 0)
}

/// A frame fixed by hand for one box (aspect ratio, upright or sideways), bypassing the builder.
struct FrameKey: Hashable {
    let ratio: AspectRatio
    let isLandscape: Bool
}

/// Everything that describes one shot mode: its name, who must be in the frame, where the
/// person is cut off, how the guide frame is laid out per aspect ratio and how the
/// thumbnail looks. The guide frames are computed from this (`GuideFrameBuilder`).
///
/// **Adding a shot mode** = a `case` in `ShotMode` + a row in `ShotSpec.all` (its position
/// is the position in the mode strip) + the English translation of `label` and `detail` in
/// `Localizable.xcstrings` + a `glyph` for its chip. Views, thumbnails, guide frames and scoring read the row.
struct ShotSpec: Equatable {
    let mode: ShotMode
    /// Name in the mode strip ("TOÀN THÂN"): the catalog key, i.e. the Vietnamese source text.
    /// Held as a plain key because this file can't use SwiftUI; shown as a `LocalizedStringKey`
    /// by `ShotMode+Style`. Its catalog entry is marked `"extractionState": "manual"`.
    let label: String
    /// One-line description ("Cả người, từ đầu tới chân"), catalog key like `label`.
    let detail: String
    /// People that must be in the frame.
    let requiredPeople: Int
    /// Whether every detected person is scored (group) or only the largest `requiredPeople`.
    let scoresEveryone: Bool
    /// Where the person is cut off; nil for the free mode (nobody is scored).
    let cropPoint: CropPoint?
    /// On-screen width ÷ height of the frame for one person, the same at every aspect ratio.
    /// Nil when the width comes from `sideMargin`.
    let subjectAspect: CGFloat?
    /// Side-to-side position of the frame, at every ratio and orientation.
    let anchor: HorizontalAnchor
    /// Layout at 4:3; nil for the free mode (no frame).
    let base: LayoutParams?
    /// What 16:9 and 1:1 change.
    let overrides: [AspectRatio: LayoutOverride]
    /// Frames fixed by hand, with a reason in the table below.
    let manualFrames: [FrameKey: GuideFrame]
    /// The icon in the mode's chip.
    let glyph: ModeGlyph
    /// The people drawn in the thumbnail (onboarding list).
    let thumbnail: ThumbnailFigures

    init(
        mode: ShotMode,
        label: String,
        detail: String,
        requiredPeople: Int,
        scoresEveryone: Bool = false,
        cropPoint: CropPoint?,
        subjectAspect: CGFloat? = nil,
        anchor: HorizontalAnchor = .center,
        base: LayoutParams? = nil,
        overrides: [AspectRatio: LayoutOverride] = [:],
        manualFrames: [FrameKey: GuideFrame] = [:],
        glyph: ModeGlyph,
        thumbnail: ThumbnailFigures
    ) {
        self.mode = mode
        self.label = label
        self.detail = detail
        self.requiredPeople = requiredPeople
        self.scoresEveryone = scoresEveryone
        self.cropPoint = cropPoint
        self.subjectAspect = subjectAspect
        self.anchor = anchor
        self.base = base
        self.overrides = overrides
        self.manualFrames = manualFrames
        self.glyph = glyph
        self.thumbnail = thumbnail
    }

    /// Whether the mode has a guide frame and scores the people in it.
    var isGuided: Bool { base != nil }

    /// The base layout with this ratio's overrides applied.
    func layout(for ratio: AspectRatio) -> LayoutParams? {
        guard var layout = base else { return nil }
        if let override = overrides[ratio] {
            layout.top = override.top ?? layout.top
            layout.height = override.height ?? layout.height
            layout.sideMargin = override.sideMargin ?? layout.sideMargin
        }
        return layout
    }
}

extension ShotSpec {
    /// The spec of every mode, in the order of the mode strip.
    static let all: [ShotSpec] = [
        ShotSpec(
            mode: .free, label: "TỰ DO", detail: "Đồ vật, phong cảnh, không khung căn",
            requiredPeople: 0, cropPoint: nil, glyph: .landscape, thumbnail: .none
        ),
        // One person, cut below the feet. The frame keeps one shape on screen (0.5) at every ratio.
        ShotSpec(
            mode: .fullBody, label: "TOÀN THÂN", detail: "Cả người, từ đầu tới chân",
            requiredPeople: 1, cropPoint: .belowFeet, subjectAspect: 0.5,
            base: LayoutParams(top: 0.14, height: 0.72),
            overrides: [
                .r16_9: LayoutOverride(top: 0.08, height: 0.57), // ends higher to clear the bottom controls
                .r1_1: LayoutOverride(top: 0.12, height: 0.78),
            ],
            glyph: .standing,
            thumbnail: ThumbnailFigures(height: 0.84, bottomGap: 0.06)
        ),
        // One person, cut at the waist.
        ShotSpec(
            mode: .halfBody, label: "NỬA NGƯỜI", detail: "Từ đầu tới eo",
            requiredPeople: 1, cropPoint: .waist, subjectAspect: 0.8,
            base: LayoutParams(top: 0.16, height: 0.58),
            overrides: [
                .r16_9: LayoutOverride(top: 0.15, height: 0.50),
                .r1_1: LayoutOverride(top: 0.14, height: 0.70),
            ],
            glyph: .halfBody,
            thumbnail: ThumbnailFigures(height: 0.86)
        ),
        // Face and shoulders; the eyes land near the upper third line.
        ShotSpec(
            mode: .closeUp, label: "CẬN CẢNH", detail: "Mặt và vai",
            requiredPeople: 1, cropPoint: .shoulders, subjectAspect: 0.95,
            base: LayoutParams(top: 0.20, height: 0.44),
            overrides: [
                .r16_9: LayoutOverride(top: 0.20, height: 0.40),
                .r1_1: LayoutOverride(top: 0.16, height: 0.56),
            ],
            glyph: .face,
            thumbnail: ThumbnailFigures(height: 0.9)
        ),
        // Seated, whole body: a lower, wider frame than standing.
        ShotSpec(
            mode: .seated, label: "NGỒI", detail: "Ngồi, cả người trong khung",
            requiredPeople: 1, cropPoint: .belowFeet, subjectAspect: 0.75,
            base: LayoutParams(top: 0.22, height: 0.60),
            overrides: [
                .r16_9: LayoutOverride(top: 0.14, height: 0.48),
                .r1_1: LayoutOverride(top: 0.16, height: 0.66),
            ],
            glyph: .seated,
            thumbnail: ThumbnailFigures(height: 0.7, bottomGap: 0.1)
        ),
        // Rule of thirds, cut at the waist: the person on the left third line, room on the right.
        ShotSpec(
            mode: .thirdLeft, label: "1/3 TRÁI", detail: "Đứng ở đường 1/3 bên trái, chừa khoảng trống phía trước",
            requiredPeople: 1, cropPoint: .waist, subjectAspect: 0.8, anchor: .leftThird,
            base: LayoutParams(top: 0.18, height: 0.50),
            overrides: [
                .r16_9: LayoutOverride(top: 0.16, height: 0.44),
                .r1_1: LayoutOverride(top: 0.14, height: 0.60),
            ],
            glyph: .leftThird,
            thumbnail: ThumbnailFigures(height: 0.8)
        ),
        // The mirror of the left third.
        ShotSpec(
            mode: .thirdRight, label: "1/3 PHẢI", detail: "Đứng ở đường 1/3 bên phải, chừa khoảng trống phía trước",
            requiredPeople: 1, cropPoint: .waist, subjectAspect: 0.8, anchor: .rightThird,
            base: LayoutParams(top: 0.18, height: 0.50),
            overrides: [
                .r16_9: LayoutOverride(top: 0.16, height: 0.44),
                .r1_1: LayoutOverride(top: 0.14, height: 0.60),
            ],
            glyph: .rightThird,
            thumbnail: ThumbnailFigures(height: 0.8)
        ),
        // Environmental portrait: a small whole-body figure on the left third, lots of scenery.
        ShotSpec(
            mode: .scene, label: "NGƯỜI & CẢNH", detail: "Người nhỏ trên đường 1/3, chừa nhiều cảnh",
            requiredPeople: 1, cropPoint: .belowFeet, subjectAspect: 0.5, anchor: .leftThird,
            base: LayoutParams(top: 0.36, height: 0.44),
            overrides: [
                .r16_9: LayoutOverride(top: 0.30, height: 0.34),
                .r1_1: LayoutOverride(top: 0.38, height: 0.48),
            ],
            glyph: .personInScene,
            thumbnail: ThumbnailFigures(height: 0.5, bottomGap: 0.12)
        ),
        // Two people: wide frame, centered, margin at both sides.
        ShotSpec(
            mode: .couple, label: "ĐÔI", detail: "Hai người",
            requiredPeople: 2, cropPoint: .waist,
            base: LayoutParams(top: 0.16, height: 0.64, sideMargin: 0.12),
            overrides: [
                .r16_9: LayoutOverride(top: 0.13, height: 0.52, sideMargin: 0.08),
                .r1_1: LayoutOverride(top: 0.14, height: 0.72),
            ],
            glyph: .pair,
            thumbnail: ThumbnailFigures(height: 0.62)
        ),
        // Three or more, everyone scored. Sideways 16:9 is the design's own frame (design 20).
        ShotSpec(
            mode: .group, label: "NHÓM", detail: "Ba người trở lên",
            requiredPeople: 3, scoresEveryone: true, cropPoint: .waist,
            base: LayoutParams(top: 0.25, height: 0.50, sideMargin: 0.06),
            overrides: [
                .r16_9: LayoutOverride(top: 0.21, height: 0.44, sideMargin: 0.04),
                .r1_1: LayoutOverride(top: 0.22, height: 0.56),
            ],
            manualFrames: [
                FrameKey(ratio: .r16_9, isLandscape: true): GuideFrame(percentLeft: 12, top: 16, width: 76, height: 64),
            ],
            glyph: .crowd,
            thumbnail: ThumbnailFigures(height: 0.46)
        ),
    ]

    /// The modes in mode-strip order: the order of `all`.
    static let modes: [ShotMode] = all.map(\.mode)

    private static let byMode = Dictionary(all.map { ($0.mode, $0) }, uniquingKeysWith: { first, _ in first })

    /// The spec of a mode. Every mode has a row (`ShotSpecTests`); the free mode stands in
    /// for a missing one rather than crashing.
    static func spec(for mode: ShotMode) -> ShotSpec {
        byMode[mode] ?? all[0]
    }
}
