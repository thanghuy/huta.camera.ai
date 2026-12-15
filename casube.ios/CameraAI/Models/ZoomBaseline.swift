import CoreGraphics

// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).

/// Where the main wide lens sits on a virtual camera's `videoZoomFactor` scale.
/// `videoZoomFactor` is relative to the widest lens, so with an ultra-wide first the wide
/// lens is at the first switch-over factor (2.0 on triple / dual-wide cameras). On a
/// wide + tele device (iPhone XS) the widest lens already is the main one: baseline 1.
enum ZoomBaseline {
    /// - Parameters:
    ///   - firstLensIsUltraWide: the first of `constituentDevices` is the ultra-wide.
    ///   - firstSwitchOver: `virtualDeviceSwitchOverVideoZoomFactors.first`, if any.
    static func wide(firstLensIsUltraWide: Bool, firstSwitchOver: Double?) -> CGFloat {
        guard firstLensIsUltraWide, let firstSwitchOver, firstSwitchOver >= 1 else { return 1 }
        return CGFloat(firstSwitchOver)
    }

    /// The `videoZoomFactor` for a chip's `displayFactor`, kept inside what the device allows.
    static func videoZoomFactor(
        displayFactor: CGFloat, baseline: CGFloat, minimum: CGFloat, maximum: CGFloat
    ) -> CGFloat {
        min(max(displayFactor * baseline, minimum), maximum)
    }
}
