import AVFoundation
import ImageIO
import UIKit
import os

/// AVCaptureSession wrapper: configuration, flip, zoom, flash, photo capture, and a
/// video-frame tap (with the frame's EXIF brightness) that feeds the guidance pipeline.
final class CameraController: NSObject {
    let session = AVCaptureSession()

    private let sessionQueue = DispatchQueue(label: "cameraai.session")
    private let videoQueue = DispatchQueue(label: "cameraai.video")
    private let photoOutput = AVCapturePhotoOutput()
    private let videoOutput = AVCaptureVideoDataOutput()
    // Session-queue state.
    private var currentDevice: AVCaptureDevice?
    private var configured = false
    private var currentZoom: Zoom = .x1
    private var flashEnabled = false
    private var photoCompletion: ((UIImage?) -> Void)?
    /// Which camera and how the phone is held: read on the video queue for every frame
    /// and at capture; written on flip and when the phone turns.
    private let lens = OSAllocatedUnfairLock(initialState: Lens())

    private struct Lens {
        var isFront = false
        var orientation: DeviceOrientation = .portrait
        var portraitAngle = CameraRotation.defaultPortraitAngle

        var rotationAngle: CGFloat {
            CameraRotation.angle(orientation: orientation, isFront: isFront, portraitAngle: portraitAngle)
        }
    }

    /// The layer showing the session: the system needs it to say which way is upright.
    var previewLayer: AVCaptureVideoPreviewLayer?

    /// Called on the video queue with every frame.
    var onFrame: ((CameraFrame) -> Void)?
    /// Called on the video queue when a frame is dropped because the previous one was still being processed.
    var onFrameDropped: (() -> Void)?
    /// Called on the main queue after the camera is configured or flipped.
    var onCapabilitiesChange: ((CameraCapabilities) -> Void)?

    // MARK: Lifecycle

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
        attachInput(position: .back)
        if session.canAddOutput(photoOutput) { session.addOutput(photoOutput) }
        videoOutput.alwaysDiscardsLateVideoFrames = true
        videoOutput.setSampleBufferDelegate(self, queue: videoQueue)
        if session.canAddOutput(videoOutput) { session.addOutput(videoOutput) }
        session.commitConfiguration()
        enableLargestPhotoDimensions()
        applyZoom(currentZoom, animated: false)
        publishCapabilities()
    }

    private func attachInput(position: AVCaptureDevice.Position) {
        for input in session.inputs { session.removeInput(input) }
        // Prefer virtual multi-cam devices so 0.5× (ultra-wide) works.
        let types: [AVCaptureDevice.DeviceType] = position == .back
            ? [.builtInTripleCamera, .builtInDualWideCamera, .builtInDualCamera, .builtInWideAngleCamera]
            : [.builtInTrueDepthCamera, .builtInWideAngleCamera]
        let discovery = AVCaptureDevice.DiscoverySession(deviceTypes: types, mediaType: .video, position: position)
        guard let device = discovery.devices.first,
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input) else { return }
        session.addInput(input)
        currentDevice = device
        lens.withLock { $0.isFront = position == .front }
    }

    private func publishCapabilities() {
        let device = currentDevice
        var capabilities = CameraCapabilities(
            isFrontCamera: device?.position == .front,
            hasFlash: (device?.hasFlash ?? false) && photoOutput.supportedFlashModes.contains(.on),
            hasUltraWide: device?.constituentDevices.contains { $0.deviceType == .builtInUltraWideCamera } ?? false
        )
        DispatchQueue.main.async {
            // The app is portrait-locked, so the preview angle is the portrait one.
            if let device {
                let coordinator = AVCaptureDevice.RotationCoordinator(device: device, previewLayer: self.previewLayer)
                capabilities.portraitAngle = coordinator.videoRotationAngleForHorizonLevelPreview
            }
            self.lens.withLock { $0.portraitAngle = capabilities.portraitAngle }
            self.onCapabilitiesChange?(capabilities)
        }
    }

    // MARK: Controls

    func flip() {
        sessionQueue.async {
            let next: AVCaptureDevice.Position = self.currentDevice?.position == .front ? .back : .front
            self.session.beginConfiguration()
            self.attachInput(position: next)
            self.session.commitConfiguration()
            self.enableLargestPhotoDimensions()
            self.applyZoom(self.currentZoom, animated: false)
            self.publishCapabilities()
        }
    }

    func setZoom(_ zoom: Zoom) {
        sessionQueue.async { self.applyZoom(zoom, animated: true) }
    }

    /// How the phone is held: Vision reads the frames and the next photo is taken upright
    /// for it.
    func setOrientation(_ orientation: DeviceOrientation) {
        lens.withLock { $0.orientation = orientation }
    }

    /// Fires the flash on the next capture (when the camera has one).
    func setFlash(_ enabled: Bool) {
        sessionQueue.async { self.flashEnabled = enabled }
    }

    /// `Zoom.displayFactor` is the user-facing multiplier where 1× = the main wide lens.
    /// On virtual devices videoZoomFactor is relative to the widest lens (see `ZoomBaseline`).
    /// Only a chip tap ramps; configuring and flipping set the factor at once.
    private func applyZoom(_ zoom: Zoom, animated: Bool) {
        currentZoom = zoom
        guard let device = currentDevice else { return }
        let baseline = ZoomBaseline.wide(
            firstLensIsUltraWide: device.constituentDevices.first?.deviceType == .builtInUltraWideCamera,
            firstSwitchOver: device.virtualDeviceSwitchOverVideoZoomFactors.first?.doubleValue
        )
        let factor = ZoomBaseline.videoZoomFactor(
            displayFactor: zoom.displayFactor, baseline: baseline,
            minimum: device.minAvailableVideoZoomFactor, maximum: device.maxAvailableVideoZoomFactor
        )
        do {
            try device.lockForConfiguration()
            if animated {
                device.ramp(toVideoZoomFactor: factor, withRate: 8)
            } else {
                device.cancelVideoZoomRamp()
                device.videoZoomFactor = factor
            }
            device.unlockForConfiguration()
        } catch {
            // Zoom is cosmetic; ignore configuration failures.
        }
    }

    /// Lets photos use the biggest size the current camera's format offers.
    private func enableLargestPhotoDimensions() {
        guard let device = currentDevice,
              let largest = device.activeFormat.supportedMaxPhotoDimensions
                  .max(by: { Int($0.width) * Int($0.height) < Int($1.width) * Int($1.height) })
        else { return }
        photoOutput.maxPhotoDimensions = largest
    }

    // MARK: Capture

    /// Takes a photo; `completion` runs on the main queue (nil on failure).
    func capturePhoto(completion: @escaping (UIImage?) -> Void) {
        sessionQueue.async {
            // No camera (simulator) or a stopped session: AVFoundation would throw.
            guard self.session.isRunning, let connection = self.photoOutput.connection(with: .video),
                  self.photoCompletion == nil else {
                DispatchQueue.main.async { completion(nil) }
                return
            }
            self.photoCompletion = completion
            let angle = self.lens.withLock { $0.rotationAngle }
            if connection.isVideoRotationAngleSupported(angle) {
                connection.videoRotationAngle = angle
            }
            let settings = AVCapturePhotoSettings()
            settings.maxPhotoDimensions = self.photoOutput.maxPhotoDimensions
            if self.flashEnabled, self.photoOutput.supportedFlashModes.contains(.on) {
                settings.flashMode = .on
            }
            self.photoOutput.capturePhoto(with: settings, delegate: self)
        }
    }

    /// Vision orientation of the (sensor-native) frames, so detected bodies come out
    /// upright as the user sees them; the front camera's are mirrored like the preview.
    private var frameOrientation: CGImagePropertyOrientation {
        let lens = self.lens.withLock { $0 }
        let raw = CameraRotation.exifOrientation(angle: lens.rotationAngle, isFront: lens.isFront)
        return CGImagePropertyOrientation(rawValue: raw) ?? .right
    }

    private static func brightness(of sampleBuffer: CMSampleBuffer) -> Double? {
        guard let attachments = CMCopyDictionaryOfAttachments(
            allocator: nil, target: sampleBuffer, attachmentMode: kCMAttachmentMode_ShouldPropagate
        ) as? [String: Any],
            let exif = attachments[kCGImagePropertyExifDictionary as String] as? [String: Any]
        else { return nil }
        return (exif[kCGImagePropertyExifBrightnessValue as String] as? NSNumber)?.doubleValue
    }
}

extension CameraController: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        let image = photo.fileDataRepresentation().flatMap(UIImage.init(data:))
        let completion = photoCompletion
        photoCompletion = nil
        DispatchQueue.main.async {
            completion?(error == nil ? image : nil)
        }
    }
}

extension CameraController: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        onFrame?(CameraFrame(
            pixelBuffer: pixelBuffer,
            orientation: frameOrientation,
            brightness: Self.brightness(of: sampleBuffer)
        ))
    }

    func captureOutput(_ output: AVCaptureOutput, didDrop sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        onFrameDropped?()
    }
}
