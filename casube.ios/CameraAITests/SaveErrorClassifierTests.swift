import XCTest
@testable import CameraAI
#if canImport(Photos)
import Photos
#endif

final class SaveErrorClassifierTests: XCTestCase {
    func testOutOfSpaceErrors() {
        XCTAssertEqual(SaveErrorClassifier.classify(NSError(domain: NSCocoaErrorDomain, code: NSFileWriteOutOfSpaceError)), .storageFull)
        XCTAssertEqual(SaveErrorClassifier.classify(NSError(domain: NSPOSIXErrorDomain, code: Int(ENOSPC))), .storageFull)
        XCTAssertEqual(SaveErrorClassifier.classify(NSError(domain: "PHPhotosErrorDomain", code: 3305)), .storageFull)
    }

    func testPermissionErrors() {
        XCTAssertEqual(SaveErrorClassifier.classify(NSError(domain: "PHPhotosErrorDomain", code: 3311)), .notAuthorized)
        XCTAssertEqual(SaveErrorClassifier.classify(NSError(domain: "PHPhotosErrorDomain", code: 3310)), .notAuthorized)
    }

    func testUnderlyingErrorIsInspected() {
        let inner = NSError(domain: NSPOSIXErrorDomain, code: Int(ENOSPC))
        let outer = NSError(domain: "PHPhotosErrorDomain", code: -1, userInfo: [NSUnderlyingErrorKey: inner])
        XCTAssertEqual(SaveErrorClassifier.classify(outer), .storageFull)
    }

    func testOtherErrors() {
        XCTAssertEqual(SaveErrorClassifier.classify(NSError(domain: NSCocoaErrorDomain, code: NSFileWriteUnknownError)), .other)
        XCTAssertEqual(SaveErrorClassifier.classify(SaveFailure.notAuthorized), .notAuthorized)
    }

    func testPreflight() {
        let photo: Int64 = 5_000_000
        XCTAssertNil(SaveErrorClassifier.preflight(availableBytes: nil, photoBytes: photo))
        XCTAssertNil(SaveErrorClassifier.preflight(availableBytes: 1_000_000_000, photoBytes: photo))
        XCTAssertEqual(SaveErrorClassifier.preflight(availableBytes: 40_000_000, photoBytes: photo), .storageFull)
    }

    #if canImport(Photos)
    /// The classifier hard-codes PhotoKit's codes so it stays pure — keep them in sync.
    func testPhotoKitCodesMatch() {
        XCTAssertEqual(PHPhotosErrorDomain, SaveErrorClassifier.photosErrorDomain)
        XCTAssertEqual(PHPhotosError.Code.notEnoughSpace.rawValue, SaveErrorClassifier.photosNotEnoughSpace)
        XCTAssertEqual(
            Set([PHPhotosError.Code.accessRestricted.rawValue, PHPhotosError.Code.accessUserDenied.rawValue]),
            SaveErrorClassifier.photosAccessDenied
        )
    }
    #endif
}
