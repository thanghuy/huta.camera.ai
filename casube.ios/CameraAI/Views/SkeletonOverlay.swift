import SwiftUI

/// Bones drawn by the overlay. Kept private to this file so it can't clash with
/// the engine's `PoseSkeleton.bones` (ML/PoseSkeleton.swift) — dedupe on merge.
private let overlayBones: [(PoseJoint, PoseJoint)] = [
    (.nose, .neck),
    (.neck, .leftShoulder), (.neck, .rightShoulder),
    (.leftShoulder, .leftElbow), (.leftElbow, .leftWrist),
    (.rightShoulder, .rightElbow), (.rightElbow, .rightWrist),
    (.leftShoulder, .leftHip), (.rightShoulder, .rightHip),
    (.leftHip, .rightHip),
    (.leftHip, .leftKnee), (.leftKnee, .leftAnkle),
    (.rightHip, .rightKnee), (.rightKnee, .rightAnkle),
]

/// How a skeleton's normalized keypoints are placed inside the view.
enum SkeletonPlacement: Equatable {
    /// True frame coords: (x, y) in 0…1 scaled straight to the view size.
    /// Used in the viewfinder, where the matcher works in the same coords.
    case frame
    /// Fit the pose's bounding box (head included) into the view, centered and
    /// aspect-preserving (pose-card thumbnails). `sourceAspect` is the
    /// width/height of the frame the keypoints were authored in, so the figure
    /// isn't stretched when x and y are rescaled uniformly.
    case fit(padding: CGFloat, sourceAspect: CGFloat)
}

/// Stick figure for a `PoseSnapshot`: round-capped bones, joint dots and a head
/// circle around `nose` (radius proportional to shoulder width). Joints missing
/// from the snapshot (or below `minConfidence`) are skipped, as are their bones.
/// Joints whose error exceeds `errorThreshold` — and bones touching them — are
/// drawn in `errorColor`.
struct SkeletonOverlay: View {
    var snapshot: PoseSnapshot
    var color: Color
    var lineWidth: CGFloat = 4
    /// Per-joint error from the matcher (0 = exact, 1+ = far off).
    var jointErrors: [PoseJoint: Double] = [:]
    var errorColor: Color = Tokens.matchFar
    var errorThreshold: Double = 0.5
    /// Joint dot radius. nil → derived from `lineWidth`; 0 → no dots.
    var jointRadius: CGFloat? = nil
    var minConfidence: Double = 0
    var placement: SkeletonPlacement = .frame

    var body: some View {
        Canvas { context, size in
            draw(in: &context, size: size)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // MARK: - Drawing

    private func draw(in context: inout GraphicsContext, size: CGSize) {
        let points = mappedPoints(in: size)
        guard !points.isEmpty else { return }

        let headRadius = Self.headRadius(for: points)
        let style = StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round)

        // Bones, batched into an "ok" and an "error" path.
        var okBones = Path()
        var badBones = Path()
        for (a, b) in overlayBones {
            guard var p = points[a], var q = points[b] else { continue }
            // Stop the neck bone at the head circle instead of crossing it.
            if let r = headRadius {
                if a == .nose {
                    guard let trimmed = Self.trim(p, toward: q, by: r) else { continue }
                    p = trimmed
                }
                if b == .nose {
                    guard let trimmed = Self.trim(q, toward: p, by: r) else { continue }
                    q = trimmed
                }
            }
            if isBad(a) || isBad(b) {
                badBones.move(to: p)
                badBones.addLine(to: q)
            } else {
                okBones.move(to: p)
                okBones.addLine(to: q)
            }
        }
        context.stroke(okBones, with: .color(color), style: style)
        context.stroke(badBones, with: .color(errorColor), style: style)

        // Head circle around the nose.
        if let r = headRadius, let nose = points[.nose] {
            let head = Path(ellipseIn: CGRect(x: nose.x - r, y: nose.y - r, width: r * 2, height: r * 2))
            context.stroke(head, with: .color(isBad(.nose) ? errorColor : color), style: style)
        }

        // Joint dots (error joints slightly larger so they stand out).
        let radius = jointRadius ?? max(lineWidth * 1.2, 3)
        guard radius > 0 else { return }
        for (joint, point) in points {
            if joint == .nose && headRadius != nil { continue }
            let bad = isBad(joint)
            let r = bad ? radius * 1.3 : radius
            let dot = Path(ellipseIn: CGRect(x: point.x - r, y: point.y - r, width: r * 2, height: r * 2))
            context.fill(dot, with: .color(bad ? errorColor : color))
        }
    }

    private func isBad(_ joint: PoseJoint) -> Bool {
        (jointErrors[joint] ?? 0) > errorThreshold
    }

    // MARK: - Geometry

    /// Keypoints (filtered by confidence) mapped into view coordinates.
    private func mappedPoints(in size: CGSize) -> [PoseJoint: CGPoint] {
        let raw = snapshot.points.filter { snapshot.confidence(of: $0.key) >= minConfidence }
        guard !raw.isEmpty else { return [:] }

        switch placement {
        case .frame:
            return raw.mapValues { CGPoint(x: $0.x * size.width, y: $0.y * size.height) }

        case .fit(let padding, let sourceAspect):
            // Source space: undo the frame's anisotropy (x spans `sourceAspect`, y spans 1).
            let src = raw.mapValues { CGPoint(x: $0.x * sourceAspect, y: $0.y) }
            let xs = src.values.map(\.x)
            let ys = src.values.map(\.y)
            let minX = xs.min() ?? 0, maxX = xs.max() ?? 0
            let minY = ys.min() ?? 0, maxY = ys.max() ?? 0
            var box = CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
            if let r = Self.headRadius(for: src), let nose = src[.nose] {
                box = box.union(CGRect(x: nose.x - r, y: nose.y - r, width: r * 2, height: r * 2))
            }

            let availW = max(size.width - padding * 2, 1)
            let availH = max(size.height - padding * 2, 1)
            let scale = min(availW / max(box.width, 0.0001), availH / max(box.height, 0.0001))
            let offsetX = size.width / 2 - box.midX * scale
            let offsetY = size.height / 2 - box.midY * scale
            return src.mapValues { CGPoint(x: $0.x * scale + offsetX, y: $0.y * scale + offsetY) }
        }
    }

    /// Head radius in the same space as `points`: ~0.42× shoulder width (or 0.6×
    /// nose→neck when the shoulders are narrow/turned), capped so the circle
    /// stays clear of the neck. nil when there is no nose or nothing to size it by.
    private static func headRadius(for points: [PoseJoint: CGPoint]) -> CGFloat? {
        guard let nose = points[.nose] else { return nil }
        var r: CGFloat = 0
        if let l = points[.leftShoulder], let rs = points[.rightShoulder] {
            r = distance(l, rs) * 0.42
        }
        if let neck = points[.neck] {
            let noseNeck = distance(nose, neck)
            r = min(max(r, noseNeck * 0.6), noseNeck * 0.85)
        }
        return r > 0.0001 ? r : nil
    }

    /// Point `by` units from `p` toward `q`; nil when `q` lies inside that distance.
    private static func trim(_ p: CGPoint, toward q: CGPoint, by distanceToTrim: CGFloat) -> CGPoint? {
        let d = distance(p, q)
        guard d > distanceToTrim else { return nil }
        let t = distanceToTrim / d
        return CGPoint(x: p.x + (q.x - p.x) * t, y: p.y + (q.y - p.y) * t)
    }

    private static func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat {
        hypot(a.x - b.x, a.y - b.y)
    }
}

#Preview("Khung xương") {
    HStack(spacing: 12) {
        SkeletonOverlay(snapshot: .warriorII, color: Tokens.matchClose, lineWidth: 8, jointRadius: 0)
            .frame(width: 150, height: 200)
            .background(Tokens.viewfinderInner)
        SkeletonOverlay(
            snapshot: .walking,
            color: .white,
            lineWidth: 3,
            jointErrors: [.leftWrist: 0.9, .leftElbow: 0.7],
            jointRadius: 4.5
        )
        .frame(width: 150, height: 200)
        .background(Tokens.viewfinderInner)
        SkeletonOverlay(
            snapshot: .handOnChin,
            color: Tokens.ink,
            lineWidth: 5,
            jointRadius: 0,
            placement: .fit(padding: 14, sourceAspect: 3.0 / 4.0)
        )
        .frame(width: 80, height: 100)
        .background(Tokens.cardThumbGradient)
    }
    .padding()
    .background(Tokens.cameraBackground)
}
