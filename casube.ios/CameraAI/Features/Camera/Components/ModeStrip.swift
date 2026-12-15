import SwiftUI

/// The shot modes above the shutter: a row of chips (icon + name) that scrolls sideways and
/// snaps the nearest one to the middle (`ModeCarousel`). The chip in the middle looks selected
/// as it passes; the mode is picked once scrolling stops. New modes just appear in it.
struct ModeStrip: View {
    @Binding var selection: ShotMode
    var isLocked = false

    var body: some View {
        ModeCarousel(
            axis: .horizontal,
            values: ShotMode.ordered,
            spacing: AppLayout.Camera.modeChipGap,
            selection: $selection,
            isLocked: isLocked
        ) { mode, isSelected in
            ModeChip(mode: mode, isSelected: isSelected)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

#if DEBUG
#Preview {
    @Previewable @State var mode = ShotMode.halfBody
    ModeStrip(selection: $mode)
        .background(AppColor.Surface.base)
}
#endif
