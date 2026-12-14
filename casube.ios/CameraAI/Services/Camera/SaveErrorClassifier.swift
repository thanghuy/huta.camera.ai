import Foundation

// PURE — Foundation only (unit-tested). PhotoKit error codes are matched by domain
// string and number so this file doesn't import Photos.

/// Why saving a photo failed, as far as the save-error dialog cares.
enum SaveFailure: Error, Equatable {
    /// Out of storage → "THỬ LẠI" / "Để sau".
    case storageFull
    /// No permission to add photos (D12) → "MỞ CÀI ĐẶT" / "Để sau".
    case notAuthorized
    case other
}

enum SaveErrorClassifier {
    /// Below this much free space we don't even try (a full-size HEIC/JPEG plus headroom).
    static let minimumFreeBytes: Int64 = 50 * 1024 * 1024

    static let photosErrorDomain = "PHPhotosErrorDomain"
    /// `PHPhotosError.Code.notEnoughSpace`.
    static let photosNotEnoughSpace = 3305
    /// `PHPhotosError.Code.accessRestricted`, `.accessUserDenied`.
    static let photosAccessDenied: Set<Int> = [3310, 3311]
    /// `ENOSPC`.
    static let posixNoSpace = 28

    static func classify(_ error: Error) -> SaveFailure {
        if let failure = error as? SaveFailure { return failure }
        let nsError = error as NSError
        switch (nsError.domain, nsError.code) {
        case (NSCocoaErrorDomain, NSFileWriteOutOfSpaceError),
             (NSPOSIXErrorDomain, posixNoSpace),
             (photosErrorDomain, photosNotEnoughSpace):
            return .storageFull
        case (photosErrorDomain, let code) where photosAccessDenied.contains(code):
            return .notAuthorized
        default:
            if let underlying = nsError.userInfo[NSUnderlyingErrorKey] as? Error {
                return classify(underlying)
            }
            return .other
        }
    }

    /// nil when there is room to save; `.storageFull` otherwise.
    /// `availableBytes` is nil when the free space couldn't be read (then we just try).
    static func preflight(availableBytes: Int64?, photoBytes: Int64) -> SaveFailure? {
        guard let availableBytes else { return nil }
        return availableBytes < photoBytes + minimumFreeBytes ? .storageFull : nil
    }
}
