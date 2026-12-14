import UIKit

/// A photo just taken, already cropped to its aspect ratio, waiting on the review screen.
/// It lives only in memory (decision D2: nothing is saved until "LƯU ẢNH"); the gallery
/// button reopens the last one in whatever state it was left (Q6).
struct CapturedPhoto {
    let image: UIImage
    let mode: ShotMode
    let ratio: AspectRatio
    /// The match shown at the moment of capture.
    let matchState: MatchState
    let percent: Int
    /// Saved to Photos from the review screen.
    var isSaved = false

    /// The review pill shows "Chuẩn khung · N%" only when the shot was framed (D11).
    var framedPercent: Int? {
        matchState == .perfect ? percent : nil
    }
}
