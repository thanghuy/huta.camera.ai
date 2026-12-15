import XCTest
@testable import CameraAI

final class ModeCarouselGeometryTests: XCTestCase {
    typealias Span = ModeCarouselGeometry.Span

    /// Chips of different lengths with 8pt gaps, starting at x = 100.
    private let spans = [
        Span(start: 100, length: 60), // mid 130
        Span(start: 168, length: 100), // mid 218
        Span(start: 276, length: 80), // mid 316
    ]

    func testMiddleIsStartPlusHalfLength() {
        XCTAssertEqual(Span(start: 10, length: 30).mid, 25)
    }

    func testNearestIndexPicksTheClosestMiddle() {
        XCTAssertEqual(ModeCarouselGeometry.nearestIndex(to: 0, in: spans), 0)
        XCTAssertEqual(ModeCarouselGeometry.nearestIndex(to: 130, in: spans), 0)
        XCTAssertEqual(ModeCarouselGeometry.nearestIndex(to: 200, in: spans), 1)
        XCTAssertEqual(ModeCarouselGeometry.nearestIndex(to: 290, in: spans), 2)
        XCTAssertEqual(ModeCarouselGeometry.nearestIndex(to: 5000, in: spans), 2)
    }

    /// A point just inside the long chip but nearer to the middle of its short neighbour
    /// belongs to the neighbour: the carousel follows middles, not edges.
    func testNearestFollowsMiddlesNotEdges() {
        // 170 is inside chip 1 (168...268), 40 from chip 0's middle (130) and 48 from its own (218).
        XCTAssertEqual(ModeCarouselGeometry.nearestIndex(to: 170, in: spans), 0)
    }

    func testTieGoesToTheEarlierItem() {
        let even = [Span(start: 0, length: 10), Span(start: 10, length: 10)] // mids 5 and 15
        XCTAssertEqual(ModeCarouselGeometry.nearestIndex(to: 10, in: even), 0)
    }

    func testNoItemsMeansNoAnswer() {
        XCTAssertNil(ModeCarouselGeometry.nearestIndex(to: 10, in: []))
        XCTAssertNil(ModeCarouselGeometry.snappedOrigin(proposed: 0, viewport: 390, spans: []))
    }

    func testOriginPutsTheMiddleInTheMiddle() {
        XCTAssertEqual(ModeCarouselGeometry.origin(centering: spans[1], viewport: 390), 218 - 195)
    }

    func testSnappedOriginCentersTheNearestItem() {
        // Heading for a rect whose middle (proposed + 195) is at 305 -> chip 2 (mid 316).
        let origin = ModeCarouselGeometry.snappedOrigin(proposed: 110, viewport: 390, spans: spans)
        XCTAssertEqual(origin, 316 - 195)
    }

    func testSnappingIsIdempotent() throws {
        let first = try XCTUnwrap(ModeCarouselGeometry.snappedOrigin(proposed: 37, viewport: 390, spans: spans))
        let second = try XCTUnwrap(ModeCarouselGeometry.snappedOrigin(proposed: first, viewport: 390, spans: spans))
        XCTAssertEqual(first, second)
    }

    func testEdgePaddingCentersTheFirstAndLastItems() {
        let padding = ModeCarouselGeometry.edgePadding(viewport: 390, first: 60, last: 100)
        XCTAssertEqual(padding.leading, 165)
        XCTAssertEqual(padding.trailing, 145)
    }

    func testEdgePaddingNeverGoesNegative() {
        let padding = ModeCarouselGeometry.edgePadding(viewport: 40, first: 60, last: 100)
        XCTAssertEqual(padding.leading, 0)
        XCTAssertEqual(padding.trailing, 0)
    }

    /// With that padding the first and last items can both be centered exactly: the origins
    /// are 0 and `contentLength - viewport`, so the scroll never needs to go past either end.
    func testFirstAndLastItemsCenterWithinTheContent() {
        let viewport: CGFloat = 390
        let lengths: [CGFloat] = [60, 100, 80]
        let gap: CGFloat = 8
        let padding = ModeCarouselGeometry.edgePadding(viewport: viewport, first: lengths[0], last: lengths[2])
        var x = padding.leading
        var built: [Span] = []
        for length in lengths {
            built.append(Span(start: x, length: length))
            x += length + gap
        }
        let content = x - gap + padding.trailing
        XCTAssertEqual(ModeCarouselGeometry.origin(centering: built[0], viewport: viewport), 0, accuracy: 0.001)
        XCTAssertEqual(
            ModeCarouselGeometry.origin(centering: built[2], viewport: viewport),
            content - viewport,
            accuracy: 0.001
        )
    }

    func testEqualLengthsBehaveLikeAFixedStrip() throws {
        let fixed = (0..<10).map { Span(start: CGFloat($0) * 44, length: 44) }
        for index in fixed.indices {
            let origin = ModeCarouselGeometry.origin(centering: fixed[index], viewport: 128)
            XCTAssertEqual(ModeCarouselGeometry.snappedOrigin(proposed: origin, viewport: 128, spans: fixed), origin)
        }
    }
}
