import SwiftUI

/// Corner brackets around each prominent person the camera sees, so it is obvious who is
/// being looked at (the guide frame says where to stand; this says where you are).
/// The scored person is bright, anyone else is faint. Each bracket set follows one person
/// by their tracked id, so it never jumps to someone else. Boxes are normalized to the preview.
struct PeopleOutline: View {
    let people: [TrackedPerson]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geometry in
            ForEach(people) { person in
                let rect = GuideFrame(rect: person.outline).rect(in: geometry.size)
                CornerBracketsShape()
                    .stroke(
                        person.isSubject ? AppColor.Overlay.personOutline : AppColor.Overlay.personOutlineOther,
                        style: StrokeStyle(lineWidth: Sizes.Stroke.selected, lineCap: .round)
                    )
                    .frame(width: rect.width, height: rect.height)
                    .position(x: rect.midX, y: rect.midY)
                    .elevation(.arrow)
                    .transition(.opacity)
            }
        }
        .animation(Motion.resolve(Motion.track, reduceMotion: reduceMotion), value: people)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

private struct CornerBracketsShape: Shape {
    func path(in rect: CGRect) -> Path {
        let length = min(Sizes.Viewfinder.bracket, rect.width / 2, rect.height / 2)
        var path = Path()
        for (corner, dx, dy) in [
            (CGPoint(x: rect.minX, y: rect.minY), length, length),
            (CGPoint(x: rect.maxX, y: rect.minY), -length, length),
            (CGPoint(x: rect.minX, y: rect.maxY), length, -length),
            (CGPoint(x: rect.maxX, y: rect.maxY), -length, -length),
        ] {
            path.move(to: CGPoint(x: corner.x + dx, y: corner.y))
            path.addLine(to: corner)
            path.addLine(to: CGPoint(x: corner.x, y: corner.y + dy))
        }
        return path
    }
}
