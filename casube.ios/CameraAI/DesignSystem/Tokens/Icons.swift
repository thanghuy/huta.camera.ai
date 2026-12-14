/// SF Symbol names, by role. Views use `Image(systemName: Icon.flipCamera)`.
enum Icon {
    // MARK: Camera top bar
    static let flashOn = "bolt.fill"
    static let flashOff = "bolt.slash"
    static let timer = "timer"
    static let more = "ellipsis"
    static let chevronDown = "chevron.down"

    // MARK: "…" menu
    static let grid = "grid"
    static let voice = "speaker.wave.2"
    static let language = "globe"
    static let replayGuide = "questionmark.circle"

    // MARK: Camera bottom row
    static let photoLibrary = "photo.on.rectangle"
    static let flipCamera = "arrow.triangle.2.circlepath.camera"

    // MARK: Match states (status pill, onboarding samples)
    static let matchNone = "exclamationmark"
    static let matchFar = "xmark"
    static let matchPerfect = "checkmark"
    static let lowLight = "sun.max"

    // MARK: Guide arrows
    static let arrowUp = "arrow.up"
    static let arrowDown = "arrow.down"
    static let arrowLeft = "arrow.left"
    static let arrowRight = "arrow.right"
    /// Close state when the subject should come closer / step back.
    static let moveCloser = "arrow.up.left.and.arrow.down.right"
    static let moveBack = "arrow.down.right.and.arrow.up.left"

    // MARK: Onboarding & permission
    static let camera = "camera"
    static let cameraDenied = "video.slash"
    static let next = "arrow.right"
    static let voiceGuide = "waveform"

    // MARK: Review & dialogs
    static let close = "xmark"
    static let share = "square.and.arrow.up"
    static let checkmark = "checkmark"
    /// Save-error dialog, both storage full and no permission (D12: same look).
    static let saveError = "exclamationmark.triangle"
    /// Lost-subject sheet: nobody found in the frame.
    static let personMissing = "person.fill.questionmark"

    // MARK: - LEGACY (v1) – xoá ở GĐ 8
    static let flash = "bolt"
    static let gridToggle = "grid"
    static let layers = "square.3.layers.3d"
    static let poseLibrary = "square.grid.2x2"
    static let settings = "gearshape"
    static let photo = "photo"
}
