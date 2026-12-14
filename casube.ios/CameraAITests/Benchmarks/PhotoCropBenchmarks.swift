import UIKit
import XCTest
@testable import CameraAI

/// `PhotoSaver.crop` on a full-size 12 MP photo — budget < 250 ms per crop.
/// Peak memory (budget < 150 MB) is reported by `XCTMemoryMetric` in the measure test.
final class PhotoCropBenchmarks: XCTestCase {
    private static let photoSize = CGSize(width: 4032, height: 3024)

    /// A landscape 12 MP photo with some detail so rendering isn't trivially cheap.
    private static let photo: UIImage = {
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        return UIGraphicsImageRenderer(size: photoSize, format: format).image { context in
            let colors: [UIColor] = [.systemRed, .systemGreen, .systemBlue, .systemYellow]
            let tile = photoSize.width / 16
            for row in 0..<Int(photoSize.height / tile) {
                for column in 0..<16 {
                    colors[(row + column) % colors.count].setFill()
                    context.fill(CGRect(x: CGFloat(column) * tile, y: CGFloat(row) * tile, width: tile, height: tile))
                }
            }
        }
    }()

    func testMeasureCropToEveryRatio() {
        let photo = Self.photo
        measureStandard {
            for ratio in AspectRatio.allCases {
                Benchmark.consume(PhotoSaver.crop(photo, to: ratio))
            }
        }
    }

    func testBudgetPerCrop() {
        let photo = Self.photo
        for ratio in AspectRatio.allCases {
            assertAverage("PhotoSaver.crop 4032×3024 → \(ratio.rawValue)", under: 250, iterations: 3) {
                Benchmark.consume(PhotoSaver.crop(photo, to: ratio))
            }
        }
    }

    func testCropKeepsTheRatio() {
        let cropped = PhotoSaver.crop(Self.photo, to: .r16_9)
        XCTAssertEqual(cropped.size.width / cropped.size.height, 16.0 / 9.0, accuracy: 0.01)
    }
}
