import SwiftUI

/// Directional guide arrows inside the viewfinder.
///
/// With real matcher `guidance` (state far/close):
/// - `.shift(dx, dy)`: ONE pulsing arrow along the dominant axis, pointing the way
///   the person should move. Convention: guidance is in viewfinder/frame coords as
///   the viewer sees the screen (x right, y down), so dx > 0 → "→" (move toward the
///   screen's right edge), dy > 0 → "↓". The arrow sits at the opposite edge,
///   "pushing" the person that way (like the mockup's side arrow).
/// - `.moveCloser`: the four edge arrows.
/// - `.hold`: none.
/// - anything else: the state's default, minus the mockup's hard-coded side arrow
///   (it always said "move right", which would contradict real data).
///
/// Without guidance (no matcher data / DEBUG override) it falls back to the state:
/// - `.edges` (none/far): four arrows at the frame edges.
/// - `.side` (close): one pulsing right-pointing arrow at the left edge.
/// Perfect → no arrows.
struct DirectionArrows: View {
    var state: MatchState
    var guidance: PoseGuidance? = nil

    var body: some View {
        let color = state.config.color
        ZStack {
            switch resolved {
            case .edges:
                GeometryReader { geo in
                    arrow(color)
                        .position(x: geo.size.width / 2, y: 54)
                    arrow(color)
                        .rotationEffect(.degrees(90))
                        .position(x: 24, y: geo.size.height / 2)
                    arrow(color)
                        .rotationEffect(.degrees(-90))
                        .position(x: geo.size.width - 24, y: geo.size.height / 2)
                    arrow(color)
                        .rotationEffect(.degrees(180))
                        .position(x: geo.size.width / 2, y: geo.size.height - 54)
                }
            case .single(let direction):
                GeometryReader { geo in
                    PulsingArrow(direction: direction, color: color)
                        .position(direction.position(in: geo.size))
                }
            case .none:
                EmptyView()
            }
        }
        .allowsHitTesting(false)
    }

    // MARK: - Resolution

    private enum Resolved: Equatable {
        case edges
        case single(ArrowDirection)
        case none
    }

    private var resolved: Resolved {
        if state == .perfect { return .none }
        // No person → the state's edge arrows, whatever stale guidance says.
        guard state != .none, let guidance else { return fromConfig(allowSide: true) }
        switch guidance.kind {
        case .shift(let dx, let dy):
            guard let direction = ArrowDirection(dx: dx, dy: dy) else { return .none }
            return .single(direction)
        case .moveCloser:
            return .edges
        case .hold:
            return .none
        default:
            return fromConfig(allowSide: false)
        }
    }

    private func fromConfig(allowSide: Bool) -> Resolved {
        switch state.config.arrows {
        case .edges:
            return Resolved.edges
        case .side:
            return allowSide ? Resolved.single(.right) : Resolved.none
        case .none:
            return Resolved.none
        }
    }

    private func arrow(_ color: Color) -> some View {
        Image(systemName: "arrow.left")
            .font(.system(size: 17, weight: .bold))
            .foregroundStyle(color)
    }
}

/// Screen direction of a single guide arrow.
private enum ArrowDirection: Equatable {
    case left, right, up, down

    /// Picks the dominant axis of (dx, dy) in frame coords (y down); nil if ~zero.
    init?(dx: Double, dy: Double) {
        guard max(abs(dx), abs(dy)) > 0.0001 else { return nil }
        if abs(dx) >= abs(dy) {
            self = dx > 0 ? .right : .left
        } else {
            self = dy > 0 ? .down : .up
        }
    }

    var symbolName: String {
        switch self {
        case .left: "arrow.left"
        case .right: "arrow.right"
        case .up: "arrow.up"
        case .down: "arrow.down"
        }
    }

    /// Unit vector for the "push" nudge.
    var unit: CGVector {
        switch self {
        case .left: CGVector(dx: -1, dy: 0)
        case .right: CGVector(dx: 1, dy: 0)
        case .up: CGVector(dx: 0, dy: -1)
        case .down: CGVector(dx: 0, dy: 1)
        }
    }

    /// Arrow sits at the edge OPPOSITE its direction, pushing the person that way.
    func position(in size: CGSize) -> CGPoint {
        switch self {
        case .right: CGPoint(x: 26, y: size.height / 2)
        case .left: CGPoint(x: size.width - 26, y: size.height / 2)
        case .down: CGPoint(x: size.width / 2, y: 54)
        case .up: CGPoint(x: size.width / 2, y: size.height - 54)
        }
    }
}

/// One arrow that fades and nudges in its direction on a loop.
private struct PulsingArrow: View {
    var direction: ArrowDirection
    var color: Color

    var body: some View {
        Image(systemName: direction.symbolName)
            .font(.system(size: 20, weight: .bold))
            .foregroundStyle(color)
            .phaseAnimator([false, true]) { content, phase in
                content
                    .opacity(phase ? 0.35 : 1)
                    .offset(x: phase ? direction.unit.dx * 6 : 0,
                            y: phase ? direction.unit.dy * 6 : 0)
            } animation: { _ in
                .easeInOut(duration: 0.5)
            }
    }
}

#Preview("Mũi tên") {
    VStack(spacing: 8) {
        DirectionArrows(state: .far)
            .frame(width: 240, height: 200)
        DirectionArrows(state: .close, guidance: PoseGuidance(kind: .shift(dx: -0.1, dy: 0.02),
                                                             hint: "Dịch sang trái một chút"))
            .frame(width: 240, height: 200)
    }
    .background(Tokens.viewfinderInner)
}
