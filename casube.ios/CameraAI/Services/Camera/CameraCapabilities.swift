/// What the active camera can do; drives which controls the camera chrome shows
/// (flash button, 0.5 zoom chip).
struct CameraCapabilities: Equatable {
    var isFrontCamera = false
    var hasFlash = true
    var hasUltraWide = false
}
