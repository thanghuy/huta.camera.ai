import SwiftUI

/// The shot modes as a column of chips of equal width (landscape camera), scrolling up and
/// down and snapping the nearest one to the middle (`ModeCarousel`); a mode is picked once
/// scrolling stops.
struct ModeList: View {
    @Binding var selection: ShotMode
    var isLocked = false

    var body: some View {
        ModeCarousel(
            axis: .vertical,
            values: ShotMode.ordered,
            spacing: AppLayout.CameraLandscape.modeRowGap,
            selection: $selection,
            isLocked: isLocked
        ) { mode, isSelected in
            ModeChip(mode: mode, isSelected: isSelected, fillsWidth: true)
        }
        .padding(.horizontal, AppLayout.CameraLandscape.modeColumnPadding)
    }
}

#if DEBUG
#Preview {
    @Previewable @State var mode = ShotMode.halfBody
    ModeList(selection: $mode)
        .frame(width: AppLayout.CameraLandscape.modeColumn)
        .background(AppColor.Surface.base)
}
#endif
