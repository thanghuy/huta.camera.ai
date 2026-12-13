---
name: camera-ai-overview
description: >
  Project context for the Camera.AI native iOS app (SwiftUI, under casube.ios/) — an
  AI pose-guided camera. Read this FIRST whenever you start working anywhere in this repo —
  before editing screens, camera/capture code, the pose-matching pipeline (Vision →
  FrameMapping → PoseMatcher → MatchSmoother → auto-capture), the CameraStore, the pose
  library, the aspect-ratio selector, the viewfinder/skeleton overlay, onboarding, or
  "% khớp"/match state/guidance hints. It captures scope, architecture, conventions and
  status that are NOT obvious from a single file, so you don't re-derive decisions or
  reintroduce things that were deliberately cut. Consult it even if the request seems small.
---

# Camera.AI — Project Overview

Camera.AI is a Vietnamese-market camera app that helps users pose for photos. The user
picks a reference pose; the app draws the reference skeleton plus the live skeleton on
the viewfinder, scores the match in real time ("% khớp"), gives a concrete hint
("Dịch sang trái một chút", "Nâng tay phải lên"…), colors the frame/shutter by match
quality, and can auto-capture when the pose is held. The shot is center-cropped to the
chosen aspect ratio and saved straight to the photo library.

**All user-facing strings are Vietnamese.**

> History: the app started as Expo/React Native; it was replaced by the native SwiftUI
> app in `casube.ios/`. There is no JS code anymore — ignore any old Expo references.

## Scope

In scope: **Onboarding** (shown only until "Bắt đầu" is tapped once) and the **Camera**
screen (viewfinder + AI overlay, zoom / aspect / mode / flash / grid / auto-capture
controls, pose library sheet, shutter, flip camera, last-photo button that opens Photos).

Deliberately cut (don't build unless asked): separate countdown screen, "AI đang xử lý"
screen, result screen, share/retake. Auto-capture is a hold-timer ring on the shutter,
not a countdown screen.

**Group mode (`nhom`) is unavailable**: the chip is dimmed with a "Sắp có" tag and shows a
toast; it does not switch mode. Real multi-person matching is future work (Vision can
return multiple observations).

## Tech

SwiftUI, iOS 18, Swift 5 language mode, `@Observable` `CameraStore` injected via
`.environment`. AVFoundation (`CameraController`), Apple Vision
`VNDetectHumanBodyPoseRequest` (`PoseDetector`, ~8 fps), PhotoKit add-only save.
No third-party dependencies. Xcode project uses filesystem-synchronized groups —
never edit the `.pbxproj` to add files. Build/test: see the `casube-ios-testing` skill.

## Directory map (`casube.ios/CameraAI/`)

```
App/        CameraAIApp, RootView (onboarding ↔ camera root switch, @AppStorage flag)
Screens/    OnboardingScreen, CameraScreen (permission gate, chrome, capture/save, toasts)
Camera/     CameraController (session, zoom, flip, flash, photo + video outputs),
            CameraPreview, PhotoSaver (crop + save, returns thumbnail),
            FramePipeline (video-queue AI pipeline, LockedValue), FrameMapping (pure),
            AutoCaptureTimer (pure)
ML/         PoseDetector (Vision glue), PoseMatcher (PURE scoring + guidance),
            PoseGuidance (guidance types, GuidanceText strings, MatchSmoother), PoseSkeleton
Models/     MatchState, AspectRatio, Zoom, CameraMode, ReferencePose (6 seed poses)
Views/      Viewfinder, SkeletonOverlay, MatchBadge, DirectionArrows, ShutterButton,
            CameraTopBar, ModeSelector, ZoomSelector, AspectRatioMenu, SavedToast, …
PoseLibrary/ PoseLibrarySheet, PoseCard (draws each pose's own skeleton)
Store/      CameraStore
Theme/      Tokens (colors/gradients), Fonts (Inter)
CameraAITests/  PoseMatcherTests, PoseGuidanceTests, FrameMappingTests, AutoCaptureTimerTests
```

## Pipeline & conventions

- **Coordinates**: everything the matcher and overlay see is **viewfinder-normalized**
  (0…1 of the visible preview box, origin top-left, y down, mirrored like the preview on
  the front camera). `FrameMapping` converts Vision's buffer coords using the real buffer
  size and `AspectRatio.previewRatio` (aspect-fill center crop). Reference poses are
  authored in the same space. The saved photo uses the same center crop.
- **Threading**: `FramePipeline.process` runs on the video queue and owns detector,
  smoother and timer. Main-actor state reaches it only via `FramePipeline.Config` (pushed
  with `.onChange(of: pipelineConfig)`, stored under a lock with a generation counter).
  Results hop back with `Task { @MainActor }`; stale generations are dropped. Never read
  `CameraStore` from the video queue.
- **Match state is a 4-value enum** `none | far | close | perfect` → grey/red/yellow/green
  (`Tokens.match*`). Every match-colored visual keys off `store.displayMatchState`.
  The real number is `store.matchResult.percent`; the actionable hint is
  `store.matchResult.guidance` (`PoseGuidance.Kind`: notDetected, moveCloser, moveBack,
  shift(dx,dy), adjustJoint, hold). "Wrong pose" vs "too far" are told apart by guidance,
  not by state.
- **Smoothing**: `MatchSmoother` (EMA + hysteresis, 2-frame debounce for `.none` and hint
  changes). Tune constants there, not in views.
- **Hint strings** live only in `GuidanceText`. Shift hints are screen left/right; joint
  names use the person's own side.
- **Auto-capture**: hold smoothed `.perfect` 0.8 s → shot, 2.5 s cooldown;
  `store.autoCaptureProgress` drives the shutter ring. DEBUG dev switch
  (`manualMatchState`) overrides visuals only and never triggers auto-capture.
- Keep `ML/PoseMatcher.swift`, `ML/PoseGuidance.swift`, `Camera/FrameMapping.swift`,
  `Camera/AutoCaptureTimer.swift` **pure** (no UIKit/Vision/AVFoundation) — they are the
  unit-test surface.
- Colors/spacing from `Theme/Tokens.swift`, text via `AppFont`, icons are SF Symbols.
- Aspect ratio (`4:3 | 16:9 | 1:1`) is persisted and drives preview box, mapping and
  crop; the switcher follows the `camera-aspect-ratio-feature` skill.

## Status

- P0 "make it usable" pass done (reference + live skeleton, real %/hints, smoothing,
  coordinate mapping, thread safety, auto-capture, flash, grid toggle, real photo button,
  onboarding once). Written without a compiler in a Linux container — **must be built and
  tested in Xcode and checked on a real device**.
- Next ideas: "Chụp theo ảnh mẫu" (extract a pose from a user photo with Vision and save
  custom poses), ghost overlay of the reference photo, voice guidance for self-shooting,
  photographer composition tips (level, camera height), burst-and-pick-best, a larger
  Vietnamese-situation pose library with real thumbnails, real group matching, 3D pose.
