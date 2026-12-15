import SwiftUI

/// One shot mode as a chip: its icon and name in a capsule (`CameraPillFace`). The selected
/// chip is filled with the accent. In the upright strip chips are as wide as their text; in
/// the landscape column `fillsWidth` makes them all as wide as the column.
struct ModeChip: View {
    let mode: ShotMode
    let isSelected: Bool
    var fillsWidth = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        CameraPillFace(isOn: isSelected, fillsWidth: fillsWidth) {
            Image(systemName: mode.symbol)
                .iconStyle(.pill)
            Text(mode.label)
                .lineLimit(1)
                .minimumScaleFactor(ButtonScale.minimumTextScale)
        }
        .animation(Motion.resolve(Motion.mode, reduceMotion: reduceMotion), value: isSelected)
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
#Preview {
    VStack(spacing: Spacing.s8) {
        ModeChip(mode: .free, isSelected: false)
        ModeChip(mode: .halfBody, isSelected: true)
        ModeChip(mode: .scene, isSelected: false)
        ModeChip(mode: .group, isSelected: false, fillsWidth: true)
    }
    .frame(width: AppLayout.CameraLandscape.modeColumn)
    .background(AppColor.Surface.base)
}
#endif
