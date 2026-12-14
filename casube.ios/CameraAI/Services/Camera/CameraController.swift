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
    /// Read on the video queue for every frame, written on the session queue on flip.
    private let isFront = OSAllocatedUnfairLock(initialState: false)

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
        applyZoom(currentZoom)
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
        isFront.withLock { $0 = position == .front }
    }

    private func publishCapabilities() {
        let device = currentDevice
        let capabilities = CameraCapabilities(
            isFrontCamera: device?.position == .front,
            hasFlash: (device?.hasFlash ?? false) && photoOutput.supportedFlashModes.contains(.on),
            hasUltraWide: device?.constituentDevices.contains { $0.deviceType == .builtInUltraWideCamera } ?? false
        )
        DispatchQueue.main.async { self.onCapabilitiesChange?(capabilities) }
    }

    // MARK: Controls

    func flip() {
        sessionQueue.async {
            let next: AVCaptureDevice.Position = self.currentDevice?.position == .front ? .back : .front
            self.session.beginConfiguration()
            self.attachInput(position: next)
            self.session.commitConfiguration()
            self.applyZoom(self.currentZoom)
            self.publishCapabilities()
        }
    }

    func setZoom(_ zoom: Zoom) {
        sessionQueue.async { self.applyZoom(zoom) }
    }

    /// Fires the flash on the next capture (when the camera has one).
    func setFlash(_ enabled: Bool) {
        sessionQueue.async { self.flashEnabled = enabled }
    }

    /// `Zoom.displayFactor` is the user-facing multiplier where 1× = the main wide lens.
    /// On virtual devices videoZoomFactor is relative to the widest lens, so the wide lens
    /// sits at the first switch-over factor (e.g. 2.0 when an ultra-wide is present).
    private func applyZoom(_ zoom: Zoom) {
        currentZoom = zoom
        guard let device = currentDevice else { return }
        let wideBaseline = device.virtualDeviceSwitchOverVideoZoomFactors.first.map { CGFloat(truncating: $0) } ?? 1
        let target = zoom.displayFactor * wideBaseline
        let clamped = min(max(target, device.minAvailableVideoZoomFactor), device.maxAvailableVideoZoomFactor)
        do {
            try device.lockForConfiguration()
            device.ramp(toVideoZoomFactor: clamped, withRate: 8)
            device.unlockForConfiguration()
        } catch {
            // Zoom is cosmetic; ignore configuration failures.
        }
    }

    // MARK: Capture

    /// Takes a photo; `completion` runs on the main queue (nil on failure).
    func capturePhoto(completion: @escaping (UIImage?) -> Void) {
        sessionQueue.async {
            // No camera (simulator) or a stopped session: AVFoundation would throw.
            guard self.session.isRunning, self.photoOutput.connection(with: .video) != nil,
                  self.photoCompletion == nil else {
                DispatchQueue.main.async { completion(nil) }
                return
            }
            self.photoCompletion = completion
            let settings = AVCapturePhotoSettings()
            if self.flashEnabled, self.photoOutput.supportedFlashModes.contains(.on) {
                settings.flashMode = .on
            }
            self.photoOutput.capturePhoto(with: settings, delegate: self)
        }
    }

    /// Vision orientation for the current camera in the portrait UI. The front camera's
    /// `.leftMirrored` already mirrors the buffer like the preview.
    private var frameOrientation: CGImagePropertyOrientation {
        isFront.withLock { $0 } ? .leftMirrored : .right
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
