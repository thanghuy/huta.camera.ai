import UIKit
import XCTest
@testable import CameraAI

/// The chip icons: every `ModeGlyph` maps to a symbol that exists on this OS, and no two share one.
final class ShotModeStyleTests: XCTestCase {
    func testEveryGlyphHasAnExistingSymbol() {
        for glyph in ModeGlyph.allCases {
            XCTAssertNotNil(UIImage(systemName: glyph.symbol), "\(glyph) → \(glyph.symbol)")
        }
    }

    func testSymbolsAreUnique() {
        let symbols = ModeGlyph.allCases.map(\.symbol)
        XCTAssertEqual(Set(symbols).count, symbols.count)
    }
}
