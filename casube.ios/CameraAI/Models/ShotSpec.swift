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

/// A frame fixed by hand for one box (aspect ratio, upright or sideways), bypassing the builder.
struct FrameKey: Hashable {
    let ratio: AspectRatio
    let isLandscape: Bool
}

/// Everything that describes one shot mode: who must be in the frame, where the person
/// is cut off, and how the guide frame is laid out per aspect ratio. The guide frames
/// are computed from this (`GuideFrameBuilder`), not looked up in a table of numbers.
struct ShotSpec: Equatable {
    let mode: ShotMode
    /// People that must be in the frame.
    let requiredPeople: Int
    /// Whether every detected person is scored (group) or only the largest `requiredPeople`.
    let scoresEveryone: Bool
    /// Where the person is cut off; nil for the free mode (nobody is scored).
    let cropPoint: CropPoint?
    /// On-screen width ÷ height of the frame for one person, the same at every aspect ratio.
    /// Nil when the width comes from `sideMargin`.
    let subjectAspect: CGFloat?
    /// Layout at 4:3; nil for the free mode (no frame).
    let base: LayoutParams?
    /// What 16:9 and 1:1 change.
    let overrides: [AspectRatio: LayoutOverride]
    /// Frames fixed by hand, with a reason in the table below.
    let manualFrames: [FrameKey: GuideFrame]

    init(
        mode: ShotMode,
        requiredPeople: Int,
        scoresEveryone: Bool = false,
        cropPoint: CropPoint?,
        subjectAspect: CGFloat? = nil,
        base: LayoutParams? = nil,
        overrides: [AspectRatio: LayoutOverride] = [:],
        manualFrames: [FrameKey: GuideFrame] = [:]
    ) {
        self.mode = mode
        self.requiredPeople = requiredPeople
        self.scoresEveryone = scoresEveryone
        self.cropPoint = cropPoint
        self.subjectAspect = subjectAspect
        self.base = base
        self.overrides = overrides
        self.manualFrames = manualFrames
    }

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
        ShotSpec(mode: .free, requiredPeople: 0, cropPoint: nil),
        // One person, cut below the feet. The frame keeps one shape on screen (0.5) at every ratio.
        ShotSpec(
            mode: .fullBody, requiredPeople: 1, cropPoint: .belowFeet, subjectAspect: 0.5,
            base: LayoutParams(top: 0.14, height: 0.72),
            overrides: [
                .r16_9: LayoutOverride(top: 0.08, height: 0.57), // ends higher to clear the bottom controls
                .r1_1: LayoutOverride(top: 0.12, height: 0.78),
            ]
        ),
        // One person, cut at the waist.
        ShotSpec(
            mode: .halfBody, requiredPeople: 1, cropPoint: .waist, subjectAspect: 0.8,
            base: LayoutParams(top: 0.16, height: 0.58),
            overrides: [
                .r16_9: LayoutOverride(top: 0.15, height: 0.50),
                .r1_1: LayoutOverride(top: 0.14, height: 0.70),
            ]
        ),
        // Face and shoulders; the eyes land near the upper third line.
        ShotSpec(
            mode: .closeUp, requiredPeople: 1, cropPoint: .shoulders, subjectAspect: 0.95,
            base: LayoutParams(top: 0.20, height: 0.44),
            overrides: [
                .r16_9: LayoutOverride(top: 0.20, height: 0.40),
                .r1_1: LayoutOverride(top: 0.16, height: 0.56),
            ]
        ),
        // Two people: wide frame, centered, margin at both sides.
        ShotSpec(
            mode: .couple, requiredPeople: 2, cropPoint: .waist,
            base: LayoutParams(top: 0.16, height: 0.64, sideMargin: 0.12),
            overrides: [
                .r16_9: LayoutOverride(top: 0.13, height: 0.52, sideMargin: 0.08),
                .r1_1: LayoutOverride(top: 0.14, height: 0.72),
            ]
        ),
        // Three or more, everyone scored. Sideways 16:9 is the design's own frame (design 20).
        ShotSpec(
            mode: .group, requiredPeople: 3, scoresEveryone: true, cropPoint: .waist,
            base: LayoutParams(top: 0.25, height: 0.50, sideMargin: 0.06),
            overrides: [
                .r16_9: LayoutOverride(top: 0.21, height: 0.44, sideMargin: 0.04),
                .r1_1: LayoutOverride(top: 0.22, height: 0.56),
            ],
            manualFrames: [
                FrameKey(ratio: .r16_9, isLandscape: true): GuideFrame(percentLeft: 12, top: 16, width: 76, height: 64),
            ]
        ),
    ]

    /// The spec of a mode.
    static func spec(for mode: ShotMode) -> ShotSpec {
        all.first { $0.mode == mode } ?? all[0]
    }
}
