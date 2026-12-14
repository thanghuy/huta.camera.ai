import CoreVideo
import ImageIO

/// One video frame handed to the guidance pipeline (on the camera's video queue).
struct CameraFrame {
    let pixelBuffer: CVPixelBuffer
    /// Vision orientation that makes the buffer upright for the portrait UI.
    let orientation: CGImagePropertyOrientation
    /// EXIF BrightnessValue (APEX Bv) for the light meter; nil when the frame has none.
    let brightness: Double?
}
