/// SF Symbol names, by role. Views use `Image(systemName: Icon.flipCamera)`.
enum Icon {
    /// Thumbnail of the free (no guide) shot mode.
    static let freeMode = "mountain.2.fill"

    // MARK: Shot-mode chips (`ModeGlyph`)
    static let glyphLandscape = freeMode
    static let glyphStanding = "figure.stand"
    static let glyphHalfBody = "person.fill"
    static let glyphFace = "person.crop.circle.fill"
    static let glyphSeated = "figure.seated.side"
    static let glyphLeftThird = "rectangle.lefthalf.inset.filled"
    static let glyphRightThird = "rectangle.righthalf.inset.filled"
    static let glyphPersonInScene = "person.and.background.dotted"
    static let glyphPair = "person.2.fill"
    static let glyphCrowd = "person.3.fill"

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

    // MARK: Review & dialogs
    static let close = "xmark"
    static let share = "square.and.arrow.up"
    static let checkmark = "checkmark"
    /// Save-error dialog, both storage full and no permission (D12: same look).
    static let saveError = "exclamationmark.triangle"
}
