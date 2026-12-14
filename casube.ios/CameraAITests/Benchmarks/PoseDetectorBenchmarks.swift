import UIKit
import XCTest
@testable import CameraAI

/// Vision body-pose detection on sample photos in `CameraAITests/Fixtures/`.
/// Records numbers only (no budget): the simulator's Vision speed says little about a
/// phone. Skipped when there are no fixtures — see `Fixtures/README.md`.
final class PoseDetectorBenchmarks: XCTestCase {
    private static let extensions = ["jpg", "jpeg", "png", "heic"]

    private func fixtures() throws -> [(name: String, image: CGImage)] {
        let bundle = Bundle(for: Self.self)
        // Synchronized folders copy resources flat into the bundle; also look in a subfolder.
        let urls = Self.extensions.flatMap { ext in
            (bundle.urls(forResourcesWithExtension: ext, subdirectory: nil) ?? [])
                + (bundle.urls(forResourcesWithExtension: ext, subdirectory: "Fixtures") ?? [])
        }
        let images = urls.compactMap { url -> (String, CGImage)? in
            guard let image = UIImage(contentsOfFile: url.path)?.cgImage else { return nil }
            return (url.lastPathComponent, image)
        }
        if images.isEmpty {
            throw XCTSkip("No photos in CameraAITests/Fixtures — add a few to benchmark Vision (see README).")
        }
        return images
    }

    func testMeasureDetection() throws {
        let images = try fixtures()
        let detector = PoseDetector(minInterval: 0)
        measureStandard {
            for fixture in images {
                Benchmark.consume(detector.detectAll(in: fixture.image))
            }
        }
    }

    func testReportPerPhoto() throws {
        let detector = PoseDetector(minInterval: 0)
        for fixture in try fixtures() {
            var people = 0
            // Generous budget: this is a report, not a gate.
            assertAverage("PoseDetector \(fixture.name) \(fixture.image.width)×\(fixture.image.height)", under: 5_000, iterations: 5) {
                people = detector.detectAll(in: fixture.image).count
            }
            print("[bench] PoseDetector \(fixture.name): \(people) people")
        }
    }
}
