import Foundation

// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested).
// The clock is passed in (`now`, seconds).

/// Rolling pipeline timings for the DEBUG `--perf` overlay (plan section 2b): average and
/// p95 of the last `window` pipeline runs, detections per second over the last second,
/// and camera frames dropped because the video queue was busy.
struct PerfStats {
    static let window = 120
    /// How far back "detections per second" looks.
    static let rateWindow: TimeInterval = 1

    private var durations: [Double] = []
    private var nextSlot = 0
    private var runTimes: [TimeInterval] = []
    private(set) var droppedFrames = 0

    /// One pipeline run (detect + map + match) that took `milliseconds`, finished at `now`.
    mutating func record(milliseconds: Double, now: TimeInterval) {
        if durations.count < Self.window {
            durations.append(milliseconds)
        } else {
            durations[nextSlot] = milliseconds
        }
        nextSlot = (nextSlot + 1) % Self.window
        runTimes.append(now)
        runTimes.removeAll { now - $0 > Self.rateWindow }
    }

    mutating func recordDroppedFrame() {
        droppedFrames += 1
    }

    var sampleCount: Int { durations.count }

    var averageMilliseconds: Double {
        durations.isEmpty ? 0 : durations.reduce(0, +) / Double(durations.count)
    }

    /// Nearest-rank 95th percentile.
    var p95Milliseconds: Double {
        guard !durations.isEmpty else { return 0 }
        let sorted = durations.sorted()
        let rank = Int((0.95 * Double(sorted.count)).rounded(.up))
        return sorted[max(0, rank - 1)]
    }

    /// Runs finished in the last `rateWindow` before `now`.
    func detectionsPerSecond(now: TimeInterval) -> Double {
        Double(runTimes.filter { now - $0 <= Self.rateWindow }.count) / Self.rateWindow
    }
}
