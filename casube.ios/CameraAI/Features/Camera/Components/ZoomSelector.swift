import SwiftUI

/// Horizontal zoom chips (0.5x…5x).
struct ZoomSelector: View {
    @Binding var zoom: Zoom

    var body: some View {
        HStack(spacing: Spacing.xs) {
            ForEach(Zoom.allCases) { z in
                let isSelected = zoom == z
                Button {
                    zoom = z
                } label: {
                    Text(z.rawValue)
                        .textStyle(.label)
                        .foregroundStyle(isSelected ? AppColor.Foreground.onPrimary : AppColor.Foreground.onDark)
                        .padding(.vertical, Spacing.sm)
                        .padding(.horizontal, Spacing.lg)
                        .background(isSelected ? AppColor.Surface.selected : Color.clear, in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(Spacing.sm)
    }
}
