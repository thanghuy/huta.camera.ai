// PURE — no UIKit / SwiftUI / AVFoundation / Vision imports (unit-tested, benchmarked).
import CoreGraphics
import Foundation

/// Follows people from one detection to the next, so the guidance doesn't jump around:
/// - Vision lists people in no fixed order, so each person is matched to the previous frame
///   by box overlap and keeps a stable `id`;
/// - boxes are smoothed, and a person missed for a frame or two is kept for a moment;
/// - only people about as big as the biggest one count (`prominentFraction`): strangers
///   in the background are neither outlined, counted, nor scored;
/// - the person being scored is locked: someone else takes over only when clearly bigger
///   for a while (`switchRatio`, `switchAfter`).
/// All boxes are in PREVIEW space (see `PreviewMapping`). Time is passed in (`now`).
struct PersonTracker {
    /// One detected person in one frame (from `FrameMatcher.observations`).
    struct Observation: Equatable {
        /// Loose box around the whole person.
        var outline: CGRect
        /// The box the shot mode scores, or nil when the body parts it needs aren't visible.
        var subject: CGRect?
        /// How the photo's edges cut this person, when they cut them badly.
        var cut: CutIssue?
    }

    /// What the matcher scores and the camera outlines.
    struct Frame: Equatable {
        /// Prominent people and the subjects, in id order.
        var people: [TrackedPerson] = []
        /// The subject box of every person being scored.
        var subjects: [CGRect] = []
        /// The bad cut of every scored person who has one, in id order.
        var cuts: [CutIssue] = []
    }

    /// Starting values — tune on a real device.
    enum Tuning {
        /// Box overlap (intersection ÷ union) needed to be the same person as last frame.
        static let minOverlap: CGFloat = 0.2
        /// Weight of the newest box in the smoothed box.
        static let smoothing: CGFloat = 0.5
        /// A person not seen for longer than this is gone.
        static let keepAlive: TimeInterval = 0.4
        /// A person whose scored body parts drop out keeps their last subject box this long.
        static let subjectGrace: TimeInterval = 0.5
        /// A person counts when at least this tall relative to the tallest person.
        static let prominentFraction: CGFloat = 0.6
        /// Someone else takes over as subject when their box area is this many times bigger…
        static let switchRatio: CGFloat = 1.5
        /// …for this long.
        static let switchAfter: TimeInterval = 0.6
    }

    private struct Track {
        let id: Int
        var outline: CGRect
        var subject: CGRect?
        var cut: CutIssue?
        var subjectSeenAt: TimeInterval
        var lastSeen: TimeInterval
    }

    private var tracks: [Track] = []
    private var nextID = 0
    private var subjectIDs: [Int] = []
    private var challenger: (id: Int, since: TimeInterval)?

    /// Feeds one detection and returns who is there and who is scored.
    mutating func update(_ observations: [Observation], for mode: ShotMode, now: TimeInterval) -> Frame {
        associate(observations, now: now)
        tracks.removeAll { now - $0.lastSeen > Tuning.keepAlive }
        for index in tracks.indices where now - tracks[index].subjectSeenAt > Tuning.subjectGrace {
            tracks[index].subject = nil
            tracks[index].cut = nil
        }

        let tallest = tracks.map(\.outline.height).max() ?? 0
        let prominent = Set(tracks.filter { $0.outline.height >= Tuning.prominentFraction * tallest }.map(\.id))
        let subjects = pickSubjects(for: mode, prominent: prominent, now: now)

        var frame = Frame()
        for track in tracks where prominent.contains(track.id) || subjects.contains(track.id) {
            frame.people.append(TrackedPerson(id: track.id, outline: track.outline, isSubject: subjects.contains(track.id)))
        }
        frame.subjects = subjects.compactMap { id in tracks.first { $0.id == id }?.subject }
        frame.cuts = subjects.compactMap { id in tracks.first { $0.id == id }?.cut }
        return frame
    }

    /// Forget everyone (new mode / ratio / orientation, camera restart).
    mutating func reset() {
        tracks = []
        subjectIDs = []
        challenger = nil
    }

    // MARK: - Private

    /// Matches this frame's people to the known ones (greedy, biggest overlap first),
    /// smooths the matched boxes and starts a track for everyone new.
    private mutating func associate(_ observations: [Observation], now: TimeInterval) {
        var pairs: [(overlap: CGFloat, track: Int, observation: Int)] = []
        for (t, track) in tracks.enumerated() {
            for (o, observation) in observations.enumerated() {
                let overlap = track.outline.overlap(with: observation.outline)
                if overlap >= Tuning.minOverlap { pairs.append((overlap, t, o)) }
            }
        }
        pairs.sort { $0.overlap > $1.overlap }

        var matchedTracks = Set<Int>(), matchedObservations = Set<Int>()
        for pair in pairs where !matchedTracks.contains(pair.track) && !matchedObservations.contains(pair.observation) {
            matchedTracks.insert(pair.track)
            matchedObservations.insert(pair.observation)
            let observation = observations[pair.observation]
            tracks[pair.track].outline = tracks[pair.track].outline.blended(toward: observation.outline, by: Tuning.smoothing)
            if let subject = observation.subject {
                tracks[pair.track].subject = tracks[pair.track].subject?.blended(toward: subject, by: Tuning.smoothing) ?? subject
                tracks[pair.track].cut = observation.cut
                tracks[pair.track].subjectSeenAt = now
            }
            tracks[pair.track].lastSeen = now
        }

        for (o, observation) in observations.enumerated() where !matchedObservations.contains(o) {
            tracks.append(Track(
                id: nextID,
                outline: observation.outline,
                subject: observation.subject,
                cut: observation.cut,
                subjectSeenAt: observation.subject == nil ? -.infinity : now,
                lastSeen: now
            ))
            nextID += 1
        }
    }

    /// The ids of the people scored this frame, in id order.
    private mutating func pickSubjects(for mode: ShotMode, prominent: Set<Int>, now: TimeInterval) -> [Int] {
        guard mode.isGuided else {
            subjectIDs = []
            challenger = nil
            return []
        }
        let candidates = tracks.filter { $0.subject != nil }
        if mode.scoresEveryone {
            subjectIDs = candidates.map(\.id).filter(prominent.contains)
            return subjectIDs
        }

        var area: [Int: CGFloat] = [:]
        for track in candidates { area[track.id] = track.subject.map { $0.width * $0.height } ?? 0 }
        let ranked = candidates.map(\.id).sorted { area[$0, default: 0] > area[$1, default: 0] }

        // Keep whoever was scored before, then fill up with the biggest.
        var locked = subjectIDs.filter { area[$0] != nil }
        for id in ranked where locked.count < mode.requiredPeople && !locked.contains(id) {
            locked.append(id)
        }

        // Someone clearly bigger than the weakest subject for a while takes over.
        if let outsider = ranked.first(where: { !locked.contains($0) }),
           let weakest = locked.indices.min(by: { area[locked[$0], default: 0] < area[locked[$1], default: 0] }),
           area[outsider, default: 0] > Tuning.switchRatio * area[locked[weakest], default: 0] {
            if let challenger, challenger.id == outsider {
                if now - challenger.since >= Tuning.switchAfter {
                    locked[weakest] = outsider
                    self.challenger = nil
                }
            } else {
                challenger = (outsider, now)
            }
        } else {
            challenger = nil
        }

        subjectIDs = locked
        return locked.sorted()
    }
}

private extension CGRect {
    /// Intersection area ÷ union area (0 when apart, 1 when identical).
    func overlap(with other: CGRect) -> CGFloat {
        let common = intersection(other)
        guard !common.isNull else { return 0 }
        let shared = common.width * common.height
        let total = width * height + other.width * other.height - shared
        return total > 0 ? shared / total : 0
    }

    /// Each edge moved `weight` of the way toward `target`.
    func blended(toward target: CGRect, by weight: CGFloat) -> CGRect {
        let minX = self.minX + (target.minX - self.minX) * weight
        let minY = self.minY + (target.minY - self.minY) * weight
        let maxX = self.maxX + (target.maxX - self.maxX) * weight
        let maxY = self.maxY + (target.maxY - self.maxY) * weight
        return CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
    }
}
