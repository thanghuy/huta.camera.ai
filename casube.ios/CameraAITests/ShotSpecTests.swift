import XCTest
@testable import CameraAI

/// The shot-mode table (`ShotSpec.all`): adding a mode is a row there, so these checks
/// make sure every row is complete.
final class ShotSpecTests: XCTestCase {
    func testEveryModeHasExactlyOneRow() {
        let modes = ShotSpec.all.map(\.mode)
        XCTAssertEqual(Set(modes).count, modes.count, "a mode has two rows")
        XCTAssertEqual(Set(modes), Set(ShotMode.allCases), "a mode has no row")
        for mode in ShotMode.allCases {
            XCTAssertEqual(ShotSpec.spec(for: mode).mode, mode)
        }
    }

    func testStripOrderIsTheTableOrder() {
        XCTAssertEqual(ShotMode.ordered, ShotSpec.all.map(\.mode))
        XCTAssertEqual(ShotMode.ordered.first, .free)
    }

    func testEveryRowHasANameAndADescription() {
        for spec in ShotSpec.all {
            XCTAssertFalse(spec.label.isEmpty, "\(spec.mode)")
            XCTAssertFalse(spec.detail.isEmpty, "\(spec.mode)")
            XCTAssertEqual(spec.label, spec.label.uppercased(), "\(spec.mode) name is uppercase")
        }
        XCTAssertEqual(Set(ShotSpec.all.map(\.label)).count, ShotSpec.all.count, "names are unique")
    }

    func testEveryModeHasItsOwnGlyph() {
        let glyphs = ShotSpec.all.map(\.glyph)
        XCTAssertEqual(Set(glyphs).count, glyphs.count, "two modes share a chip icon")
        XCTAssertEqual(ShotSpec.spec(for: .free).glyph, .landscape)
    }

    func testGuidedModesHaveAFrameACutAndFigures() {
        for spec in ShotSpec.all {
            XCTAssertEqual(spec.isGuided, spec.mode != .free, "\(spec.mode)")
            if spec.isGuided {
                XCTAssertNotNil(spec.cropPoint, "\(spec.mode)")
                XCTAssertGreaterThan(spec.requiredPeople, 0, "\(spec.mode)")
                XCTAssertGreaterThan(spec.thumbnail.height, 0, "\(spec.mode)")
                XCTAssertLessThanOrEqual(spec.thumbnail.height + spec.thumbnail.bottomGap, 1, "\(spec.mode) figure fits")
            } else {
                XCTAssertNil(spec.cropPoint)
                XCTAssertEqual(spec.thumbnail, .none)
            }
        }
    }

    func testOnePersonRowsSetAShapeAndGroupRowsASideMargin() {
        // The builder needs one of the two to size the frame's width.
        for spec in ShotSpec.all where spec.isGuided {
            let hasMargin = spec.layout(for: .r4_3)?.sideMargin != nil
            XCTAssertTrue(hasMargin || spec.subjectAspect != nil, "\(spec.mode)")
        }
    }

    /// Every name and description has an English translation. Reads the catalog from the
    /// source tree, so it runs where the sources are (Mac); skipped elsewhere.
    func testEveryNameAndDescriptionIsTranslated() throws {
        let catalog = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("CameraAI/Resources/Localizable.xcstrings")
        guard let data = try? Data(contentsOf: catalog) else {
            throw XCTSkip("Localizable.xcstrings not reachable from \(catalog.path)")
        }
        let json = try XCTUnwrap(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        let strings = try XCTUnwrap(json["strings"] as? [String: Any])
        for spec in ShotSpec.all {
            for key in [spec.label, spec.detail] {
                let entry = strings[key] as? [String: Any]
                let localizations = entry?["localizations"] as? [String: Any]
                XCTAssertNotNil(localizations?["en"], "no English for \"\(key)\" (\(spec.mode))")
            }
        }
    }
}
