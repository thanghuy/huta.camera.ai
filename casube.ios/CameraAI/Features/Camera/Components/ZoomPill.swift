import SwiftUI

/// Zoom chips in the preview's bottom-left corner: 0.5 · 1× · 2 (0.5 only when the
/// camera has an ultra-wide lens). Each chip is 30pt inside a 44pt hit area; the
/// selected one is tinted with the accent.
struct ZoomPill: View {
    let options: [Zoom]
    @Binding var selection: Zoom

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options) { zoom in
                chip(zoom)
            }
        }
        .padding(.horizontal, Spacing.s4)
        .glassSurface(in: Capsule(), fallback: AppColor.Surface.overlay)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(L10n.Camera.A11y.zoom))
    }

    private func chip(_ zoom: Zoom) -> some View {
        let isSelected = selection == zoom
        return Button {
            selection = zoom
        } label: {
            Text(verbatim: L10n.Camera.Zoom.label(zoom))
                .textStyle(.status)
                .foregroundStyle(isSelected ? AppColor.Accent.base : AppColor.Text.primary)
                .padding(.horizontal, Spacing.s6)
                .frame(minWidth: Sizes.chipMinWidth, minHeight: Sizes.chip)
                .background(isSelected ? AppColor.Accent.tintStrong : Color.clear, in: Capsule())
                .frame(minWidth: Sizes.touchTarget, minHeight: Sizes.touchTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(L10n.Camera.A11y.zoomLevel(L10n.Camera.Zoom.spoken(zoom))))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
