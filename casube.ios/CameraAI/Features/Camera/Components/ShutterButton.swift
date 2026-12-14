import SwiftUI

/// 76pt shutter: a conic ring in the match color (state color → light → state color,
/// starting at the bottom) around a white core with a dark gap. The core is a 58pt
/// circle, a 50pt circle with ✓ when matched, and a 30pt rounded square ("stop") during
/// a countdown.
struct ShutterButton: View {
    let state: MatchState
    var isCountingDown = false
    let action: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isMatched: Bool { state == .perfect && !isCountingDown }

    private var coreSize: CGFloat {
        if isCountingDown { return Sizes.Shutter.innerStop }
        return isMatched ? Sizes.Shutter.innerMatched : Sizes.Shutter.inner
    }

    private var coreRadius: CGFloat {
        isCountingDown ? Radius.sm : coreSize / 2
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(AngularGradient(
                        colors: [state.color, state.lightColor, state.color],
                        center: .center,
                        // CSS `conic-gradient(from 180deg)`: starts at the bottom.
                        startAngle: .degrees(90),
                        endAngle: .degrees(450)
                    ))
                core
            }
            .frame(width: Sizes.Shutter.outer, height: Sizes.Shutter.outer)
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .animation(Motion.resolve(Motion.shutter, reduceMotion: reduceMotion), value: coreSize)
        .animation(Motion.fade, value: state)
        .accessibilityLabel(Text(accessibilityLabel))
    }

    private var core: some View {
        RoundedRectangle(cornerRadius: coreRadius, style: .continuous)
            .fill(AppColor.Shutter.core)
            .frame(width: coreSize, height: coreSize)
            .overlay {
                if isMatched {
                    Image(systemName: Icon.checkmark)
                        .iconStyle(.shutterCheck)
                        .foregroundStyle(AppColor.Shutter.coreRing)
                        .transition(.opacity)
                }
            }
            .padding(Sizes.Shutter.coreGap)
            .background(
                AppColor.Shutter.coreRing,
                in: RoundedRectangle(cornerRadius: coreRadius + Sizes.Shutter.coreGap, style: .continuous)
            )
    }

    private var accessibilityLabel: LocalizedStringKey {
        if isCountingDown { return L10n.Camera.A11y.stop }
        return isMatched ? L10n.Camera.A11y.shutterMatched : L10n.Camera.A11y.shutter
    }
}

#if DEBUG
#Preview {
    HStack(spacing: Spacing.s16) {
        ForEach(MatchState.allCases) { ShutterButton(state: $0) {} }
        ShutterButton(state: .perfect, isCountingDown: true) {}
    }
    .padding(AppLayout.Screen.gutter)
    .background(AppColor.Surface.base)
}
#endif
