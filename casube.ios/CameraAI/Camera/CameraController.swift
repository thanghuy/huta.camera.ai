import AVFoundation
import UIKit

/// AVCaptureSession wrapper: configuration, camera switching, zoom, flash photo
/// capture, and a video-frame tap that feeds the pose pipeline.
///
/// Threading: session/device work runs on `sessionQueue`, frames arrive on
/// `videoQueue`. State read across queues (`frameGeometry`, pending photo
/// completions) lives in `LockedValue`s.
final class CameraController: NSObject, @unchecked Sendable {
    let session = AVCaptureSession()

    private let sessionQueue = DispatchQueue(label: "cameraai.session")
    private let videoQueue = DispatchQueue(label: "cameraai.video")
    private let photoOutput = AVCapturePhotoOutput()
    private let videoOutput = AVCaptureVideoDataOutput()
    // sessionQueue-only state.
    private var currentDevice: AVCaptureDevice?
    private var configured = false
    private var currentZoom: Zoom = .x1
    private var position: AVCaptureDevice.Position = .back

    /// How video frames must be interpreted (read on the video queue).
    private struct FrameGeometry {
        /// Orientation Vision applies to make the buffer upright (portrait).
        var orientation: CGImagePropertyOrientation
        /// True when the buffer is un-mirrored but the preview is mirrored, so
        /// mapped coordinates must be flipped horizontally.
        var needsMirror: Bool
    }
    private let frameGeometry = LockedValue(FrameGeometry(orientation: .right, needsMirror: false))
    private let photoCompletions = LockedValue([Int64: (UIImage?) -> Void]())

    /// Called on the VIDEO queue with every frame: buffer, Vision orientation,
    /// and whether the mapped pose must be mirrored to match the preview.
    /// Set it before `start()` and don't change it while running.
    var onFrame: ((CVPixelBuffer, CGImagePropertyOrientation, Bool) -> Void)?

    // MARK: Permission / lifecycle

    static func requestPermission() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: return true
        case .notDetermined: return await AVCaptureDevice.requestAccess(for: .video)
        default: return false
        }
    }

    func start() {
        sessionQueue.async {
            self.configureIfNeeded()
            if !self.session.isRunning { self.session.startRunning() }
        }
    }

    func stop() {
        sessionQueue.async {
            if self.session.isRunning { self.session.stopRunning() }
        }
    }

    private func configureIfNeeded() {
        guard !configured else { return }
        configured = true
        session.beginConfiguration()
        session.sessionPreset = .photo
        attachInput(position: position)
        if session.canAddOutput(photoOutput) { session.addOutput(photoOutput) }
        videoOutput.alwaysDiscardsLateVideoFrames = true
        videoOutput.setSampleBufferDelegate(self, queue: videoQueue)
        if session.canAddOutput(videoOutput) { session.addOutput(videoOutput) }
        session.commitConfiguration()
        configureOutputsForCurrentInput()
        applyZoom(currentZoom)
    }

    private func attachInput(position: AVCaptureDevice.Position) {
        for input in session.inputs { session.removeInput(input) }
        // Prefer virtual multi-cam devices so 0.5x (ultra-wide) works.
        let types: [AVCaptureDevice.DeviceType] = position == .back
            ? [.builtInTripleCamera, .builtInDualWideCamera, .builtInDualCamera, .builtInWideAngleCamera]
            : [.builtInTrueDepthCamera, .builtInWideAngleCamera]
        let discovery = AVCaptureDevice.DiscoverySession(
            deviceTypes: types, mediaType: .video, position: position
        )
        guard let device = discovery.devices.first,
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input) else { return }
        session.addInput(input)
        currentDevice = device
        self.position = position
    }

    /// Connections are recreated whenever the input changes, so this runs after
    /// every (re)configuration.
    private func configureOutputsForCurrentInput() {
        let isFront = position == .front

        // Video frames: ask AVFoundation for upright portrait buffers mirrored
        // exactly like the preview layer (which auto-mirrors the front camera).
        // Vision then sees what the user sees → orientation `.up`, no extra flip.
        var geometry = FrameGeometry(orientation: isFront ? .leftMirrored : .right, needsMirror: false)
        if let connection = videoOutput.connection(with: .video),
           connection.isVideoRotationAngleSupported(90) {
            connection.videoRotationAngle = 90
            geometry = FrameGeometry(orientation: .up, needsMirror: isFront)
            if connection.isVideoMirroringSupported {
                connection.automaticallyAdjustsVideoMirroring = false
                connection.isVideoMirrored = isFront
                geometry.needsMirror = false
            }
        }
        frameGeometry.withLock { $0 = geometry }

        // Photos: portrait, and NOT mirrored for the front camera — same as the
        // iOS Camera app's default ("Mirror Front Camera" off). The center crop
        // is symmetric, so the framing still matches the viewfinder; only the
        // left/right flip differs from the mirrored selfie preview.
        if let connection = photoOutput.connection(with: .video) {
            if connection.isVideoRotationAngleSupported(90) {
                connection.videoRotationAngle = 90
            }
            if connection.isVideoMirroringSupported {
                connection.automaticallyAdjustsVideoMirroring = false
                connection.isVideoMirrored = false
            }
        }

        // Cap photos at ~12 MP: 48 MP frames are slow to crop/save and the
        // crop discards part of them anyway.
        if let device = currentDevice {
            let area: (CMVideoDimensions) -> Int64 = { Int64($0.width) * Int64($0.height) }
            let supported = device.activeFormat.supportedMaxPhotoDimensions
            let choice = supported.filter { area($0) <= 12_600_000 }.max { area($0) < area($1) }
                ?? supported.min { area($0) < area($1) }
            if let choice {
                photoOutput.maxPhotoDimensions = choice
            }
        }
    }

    // MARK: Controls

    func setPosition(_ newPosition: AVCaptureDevice.Position) {
        sessionQueue.async {
            guard self.configured else {
                // Session not built yet: configureIfNeeded() picks this up.
                self.position = newPosition
                return
            }
            guard newPosition != self.position else { return }
            self.session.beginConfiguration()
            self.attachInput(position: newPosition)
            self.session.commitConfiguration()
            self.configureOutputsForCurrentInput()
            self.applyZoom(self.currentZoom)
        }
    }

    func setZoom(_ zoom: Zoom) {
        sessionQueue.async {
            self.applyZoom(zoom)
        }
    }

    /// `Zoom.displayFactor` is the user-facing multiplier where 1x = the main wide
    /// lens. On virtual devices videoZoomFactor is relative to the widest lens, so
    /// the wide lens sits at the first switch-over factor (e.g. 2.0 when an
    /// ultra-wide is present).
    private func applyZoom(_ zoom: Zoom) {
        currentZoom = zoom
        guard let device = currentDevice else { return }
        let wideBaseline = device.virtualDeviceSwitchOverVideoZoomFactors.first
            .map { CGFloat(truncating: $0) } ?? 1
        let target = zoom.displayFactor * wideBaseline
        let clamped = min(max(target, device.minAvailableVideoZoomFactor),
                          device.maxAvailableVideoZoomFactor)
        do {
            try device.lockForConfiguration()
            device.ramp(toVideoZoomFactor: clamped, withRate: 8)
            device.unlockForConfiguration()
        } catch {
            // Zoom is cosmetic; ignore configuration failures.
        }
    }

    // MARK: Capture

    /// Captures a still. `completion` is called on the main queue with the
    /// upright (EXIF-oriented) image, or nil on failure.
    func capturePhoto(flash: FlashMode, completion: @escaping (UIImage?) -> Void) {
        sessionQueue.async {
            guard self.session.isRunning else {
                DispatchQueue.main.async { completion(nil) }
                return
            }
            let settings = AVCapturePhotoSettings()
            let avFlash = flash.avFlashMode
            if self.photoOutput.supportedFlashModes.contains(avFlash) {
                settings.flashMode = avFlash
            }
            // Must not exceed the output's max (default max is .balanced).
            if self.photoOutput.maxPhotoQualityPrioritization.rawValue >= AVCapturePhotoOutput.QualityPrioritization.balanced.rawValue {
                settings.photoQualityPrioritization = .balanced
            }
            settings.maxPhotoDimensions = self.photoOutput.maxPhotoDimensions
            self.photoCompletions.withLock { $0[settings.uniqueID] = completion }
            self.photoOutput.capturePhoto(with: settings, delegate: self)
        }
    }
}

extension FlashMode {
    var avFlashMode: AVCaptureDevice.FlashMode {
        switch self {
        case .off: .off
        case .on: .on
        case .auto: .auto
        }
    }
}

extension CameraController: AVCapturePhotoCaptureDelegate {
    func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?
    ) {
        let image = error == nil ? photo.fileDataRepresentation().flatMap(UIImage.init(data:)) : nil
        let completion = photoCompletions.withLock { $0.removeValue(forKey: photo.resolvedSettings.uniqueID) }
        DispatchQueue.main.async {
            completion?(image)
        }
    }

    /// Always the last callback; covers failures where no photo was delivered.
    func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishCaptureFor resolvedSettings: AVCaptureResolvedPhotoSettings,
        error: Error?
    ) {
        let completion = photoCompletions.withLock { $0.removeValue(forKey: resolvedSettings.uniqueID) }
        guard let completion else { return }
        DispatchQueue.main.async {
            completion(nil)
        }
    }
}

extension CameraController: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        let geometry = frameGeometry.current
        onFrame?(pixelBuffer, geometry.orientation, geometry.needsMirror)
    }
}
