import UIKit
import Photos

/// Crops a captured photo to the selected aspect ratio and saves it straight
/// to the photo library (add-only permission — no read access needed).
enum PhotoSaver {
    enum SaveError: Error {
        case notAuthorized
    }

    /// Saves the center-cropped photo and returns a small thumbnail of it for
    /// the in-app "last photo" button (the full image is not kept in memory).
    /// The crop is the same center crop the viewfinder shows (see FrameMapping).
    @discardableResult
    static func save(_ image: UIImage, croppedTo ratio: AspectRatio) async throws -> UIImage {
        let cropped = crop(image, to: ratio)
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else {
            throw SaveError.notAuthorized
        }
        try await PHPhotoLibrary.shared().performChanges {
            PHAssetChangeRequest.creationRequestForAsset(from: cropped)
        }
        return thumbnail(of: cropped, maxSide: 160)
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

    /// Aspect-preserving downscale so the longest side is `maxSide` pixels.
    static func thumbnail(of image: UIImage, maxSide: CGFloat) -> UIImage {
        let longest = max(image.size.width, image.size.height)
        guard longest > maxSide, longest > 0 else { return image }
        let scale = maxSide / longest
        let size = CGSize(width: (image.size.width * scale).rounded(), height: (image.size.height * scale).rounded())
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }
}
