import SwiftUI

/// Bottom mode chips (CHỤP NGƯỜI / CHỤP CẬN / CHỤP NHÓM) + pose-library button.
/// CHỤP NHÓM is not available yet: it's dimmed with a "Sắp có" tag and tapping
/// it calls `onUnavailable` instead of switching mode.
struct ModeSelector: View {
    @Binding var mode: CameraMode
    var openLibrary: () -> Void
    var onUnavailable: (CameraMode) -> Void = { _ in }

    static func isAvailable(_ mode: CameraMode) -> Bool {
        mode != .nhom
    }

    var body: some View {
        HStack(spacing: 6) {
            ForEach(CameraMode.allCases) { m in
                let available = Self.isAvailable(m)
                Button {
                    if available {
                        mode = m
                    } else {
                        onUnavailable(m)
                    }
                } label: {
                    Text(m.label)
                        .font(AppFont.medium(12))
                        .kerning(0.24)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        .foregroundStyle(mode == m ? Tokens.ink : .white)
                        .opacity(available ? 1 : 0.45)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            mode == m ? Tokens.yellow : Color.clear,
                            in: RoundedRectangle(cornerRadius: 18)
                        )
                        .overlay(alignment: .topTrailing) {
                            if !available {
                                Text("Sắp có")
                                    .font(AppFont.medium(8))
                                    .foregroundStyle(Tokens.ink)
                                    .padding(.vertical, 1.5)
                                    .padding(.horizontal, 5)
                                    .background(Tokens.yellow, in: Capsule())
                                    .offset(x: 2, y: -6)
                            }
                        }
                }
                .buttonStyle(.plain)
            }

            Button(action: openLibrary) {
                Image(systemName: "square.grid.2x2")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Tokens.yellow)
                    .frame(width: 38, height: 38)
                    .background(Tokens.glassGradient, in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Thư viện dáng")
        }
    }
}
