// PURE — Foundation only (unit-tested). The clock is passed in (`now`, seconds).

import Foundation

/// Decides when voice guidance speaks, so it doesn't chatter while the match flickers.
///
/// Fed on every heartbeat with the line that should be heard now (a `SpokenText` key, or
/// nil for "say nothing": voice off, countdown running, a sheet open):
/// - a new line is spoken once at least `minimumGap` has passed since anything was last
///   spoken — the latest line wins, lines that came and went in between are skipped;
/// - the same line is not repeated while it stays current;
/// - nil forgets the last line, so it is spoken again when it comes back.
/// Countdown numbers bypass the gap; `didSpeak(now:)` records them so a hint can't talk
/// over the next number.
struct SpeechPacer {
    /// Minimum time between two spoken lines (plan GĐ 6: 2 s).
    static let minimumGap: TimeInterval = 2

    private(set) var lastLine: String?
    private var lastSpokenAt: TimeInterval?

    /// The line to speak now, or nil.
    mutating func next(_ line: String?, now: TimeInterval) -> String? {
        guard let line else {
            lastLine = nil
            return nil
        }
        guard line != lastLine else { return nil }
        if let lastSpokenAt, now - lastSpokenAt < Self.minimumGap { return nil }
        lastLine = line
        lastSpokenAt = now
        return line
    }

    /// Something else was spoken (a countdown number).
    mutating func didSpeak(now: TimeInterval) {
        lastSpokenAt = now
    }

    /// Voice turned off or the camera paused: start fresh.
    mutating func reset() {
        lastLine = nil
        lastSpokenAt = nil
    }
}
