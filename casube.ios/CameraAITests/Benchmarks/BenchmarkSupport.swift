import Foundation
import XCTest

/// Shared helpers for the benchmarks (`docs/plan-new-flow-v2.md` §2b).
///
/// Each benchmark has two tests:
/// - `testMeasure…` — XCTest `measure` with clock / CPU / memory metrics, for the Xcode report;
/// - `testBudget…` — the average over many runs (`ContinuousClock`) must stay under a wide
///   budget, so a big slowdown fails the suite. No Xcode baselines (they live in the project).
/// Every budget check prints a `[bench]` line; `scripts/verify.sh --bench` collects them.
extension XCTestCase {
    /// `measure` with the standard metrics where XCTest supports them.
    func measureStandard(_ block: () -> Void) {
        #if canImport(Darwin)
        measure(metrics: [XCTClockMetric(), XCTCPUMetric(), XCTMemoryMetric()], block: block)
        #else
        measure(block: block)
        #endif
    }

    /// Runs `body` `iterations` times (after a short warm-up) and fails when the average
    /// time per operation exceeds `budget` milliseconds. `operationsPerIteration` is how many
    /// units of work (frames, calls) one run of `body` does.
    func assertAverage(
        _ name: String,
        under budget: Double,
        iterations: Int,
        operationsPerIteration: Int = 1,
        file: StaticString = #filePath,
        line: UInt = #line,
        _ body: () -> Void
    ) {
        for _ in 0..<min(iterations, 3) { body() }
        let elapsed = ContinuousClock().measure {
            for _ in 0..<iterations { body() }
        }
        let operations = iterations * operationsPerIteration
        let average = Benchmark.milliseconds(elapsed) / Double(operations)
        print("[bench] \(name): \(Benchmark.format(average)) ms avg over \(operations) (budget \(Benchmark.format(budget)) ms)")
        XCTAssertLessThan(average, budget, "\(name) is over budget", file: file, line: line)
    }
}

enum Benchmark {
    static func milliseconds(_ duration: Duration) -> Double {
        let parts = duration.components
        return Double(parts.seconds) * 1_000 + Double(parts.attoseconds) / 1e15
    }

    static func format(_ milliseconds: Double) -> String {
        String(format: "%.4f", milliseconds)
    }

    /// Keeps a result alive so the work producing it isn't optimized away.
    @inline(never)
    static func consume<T>(_ value: T) {
        withExtendedLifetime(value) {}
    }
}
