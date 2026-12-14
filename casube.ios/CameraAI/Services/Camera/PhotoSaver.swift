import UIKit
import Photos

/// Crops a captured photo to the selected aspect ratio, and saves a reviewed photo to
/// the photo library (add-only permission).
enum PhotoSaver {
    /// JPEG quality of saved photos.
    static let jpegQuality: CGFloat = 0.92

    /// Saves an already-cropped photo. Throws a `SaveFailure`: `.storageFull` when the
    /// preflight finds too little space or Photos runs out of it, `.notAuthorized` without
    /// add-only access, `.other` otherwise.
    static func save(_ image: UIImage) async throws {
        let data = await Task.detached(priority: .userInitiated) {
            image.jpegData(compressionQuality: PhotoSaver.jpegQuality)
        }.value
        guard let data else { throw SaveFailure.other }

        if let failure = SaveErrorClassifier.preflight(
            availableBytes: StorageChecker.availableBytes(),
            photoBytes: Int64(data.count)
        ) {
            throw failure
        }

        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else {
            throw SaveFailure.notAuthorized
        }
        do {
            try await PHPhotoLibrary.shared().performChanges {
                PHAssetCreationRequest.forAsset().addResource(with: .photo, data: data, options: nil)
            }
        } catch {
            throw SaveErrorClassifier.classify(error)
        }
    }

    /// Center-crops to the ratio. Renders first to bake in EXIF orientation so
    /// CGImage cropping operates on upright pixels.
    static func crop(_ image: UIImage, to ratio: AspectRatio) -> UIImage {
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let upright = UIGraphicsImageRenderer(size: image.size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: image.size))
        }
        let rect = ratio.cropRect(for: upright.size)
        guard let cg = upright.cgImage?.cropping(to: rect) else { return upright }
        return UIImage(cgImage: cg)
    }
}
