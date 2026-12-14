#if DEBUG
import SwiftUI

/// DEBUG `--perf`: pipeline timings in the preview's top-left corner
/// (average / p95 ms, detections per second, dropped camera frames).
struct PerfOverlay: View {
    let stats: PerfStats

    var body: some View {
        // Re-reads the rate once a second; `systemUptime` shares the pipeline's clock
        // (`CACurrentMediaTime`).
        TimelineView(.periodic(from: .now, by: 1)) { _ in
            Text(verbatim: L10n.Camera.Dev.perf(
                average: stats.averageMilliseconds,
                p95: stats.p95Milliseconds,
                perSecond: stats.detectionsPerSecond(now: ProcessInfo.processInfo.systemUptime),
                dropped: stats.droppedFrames
            ))
        }
        .textStyle(.badge)
        .monospacedDigit()
        .foregroundStyle(AppColor.Text.primary)
        .padding(Spacing.s6)
        .background(AppColor.Surface.overlay, in: RoundedRectangle(cornerRadius: Radius.sm, style: .continuous))
        .allowsHitTesting(false)
    }
}
#endif
