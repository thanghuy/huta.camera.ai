import SwiftUI
import Observation

/// App-wide camera UI state (the zustand equivalent). Aspect ratio persists
/// across launches via UserDefaults.
@Observable
final class CameraStore {
    private static let aspectRatioKey = "cameraai.aspectRatio"
    private static let autoCaptureKey = "cameraai.autoCapture"

    var mode: CameraMode = .nguoi
    var zoom: Zoom = .x1
    var aspectRatio: AspectRatio {
        didSet { UserDefaults.standard.set(aspectRatio.rawValue, forKey: Self.aspectRatioKey) }
    }

    var selectedPoseID: Int? = nil
    /// nil = "Tất cả"
    var libraryCategory: PoseCategory? = nil
    var isPoseLibraryOpen = false
    var isPhotoLibraryOpen = false
    var isAspectMenuOpen = false

    /// Live match state (= `matchResult?.state`), written by FramePipeline on
    /// main. The DEBUG dev switch acts as a manual override.
    var matchState: MatchState = .none
    /// Latest (smoothed) matcher output; nil when nothing has been scored.
    var matchResult: PoseMatchResult? = nil
    /// Latest live skeleton, in VIEWFINDER-normalized coords (0…1 of the
    /// visible preview box, origin top-left, y down) — already mapped by the
    /// pipeline: aspect-fill center crop applied, joints outside the box
    /// dropped, and mirrored like the preview for the front camera (i.e. draw
    /// it as-is over the preview). nil when nobody is detected.
    var livePose: PoseSnapshot? = nil

    // Camera controls
    var isGridVisible = true
    var flashMode: FlashMode = .off
    var autoCaptureEnabled: Bool {
        didSet { UserDefaults.standard.set(autoCaptureEnabled, forKey: Self.autoCaptureKey) }
    }
    /// 0…1 progress of the "hold the pose" auto-capture timer (drives shutter ring).
    var autoCaptureProgress: Double = 0
    /// Incremented by the frame pipeline when the hold timer completes;
    /// CameraScreen observes it and runs the normal shutter path.
    var autoCaptureRequest = 0
    #if DEBUG
    /// When set, overrides the AI-driven match state (dev switch).
    var manualMatchState: MatchState? = nil
    #endif

    /// The single value every match-driven visual reads.
    var displayMatchState: MatchState {
        #if DEBUG
        if let manualMatchState { return manualMatchState }
        #endif
        return matchState
    }

    var selectedPose: ReferencePose? { ReferencePose.pose(withID: selectedPoseID) }

    var filteredPoses: [ReferencePose] {
        guard let libraryCategory else { return ReferencePose.all }
        return ReferencePose.all.filter { $0.category == libraryCategory }
    }

    init() {
        autoCaptureEnabled = UserDefaults.standard.object(forKey: Self.autoCaptureKey) as? Bool ?? true
        if let raw = UserDefaults.standard.string(forKey: Self.aspectRatioKey),
           let saved = AspectRatio(rawValue: raw) {
            aspectRatio = saved
        } else {
            aspectRatio = .r4_3
        }
    }

    func selectPose(_ pose: ReferencePose) {
        selectedPoseID = pose.id
        isPoseLibraryOpen = false
    }
}

enum FlashMode: String, CaseIterable {
    case off, on, auto
}
