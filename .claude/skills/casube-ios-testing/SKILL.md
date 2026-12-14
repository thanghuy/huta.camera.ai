---
name: casube-ios-testing
description: How to build, test, and verify the native iOS Camera.AI app (SwiftUI, under casube.ios/). Use this skill whenever the task involves running or writing tests for the iOS app, verifying a Swift/SwiftUI change works, running xcodebuild, checking the build, smoke-testing on the iOS simulator, taking simulator screenshots, or validating camera/pose behavior — even if the user just says "chạy test", "kiểm tra app", "verify thay đổi", or "app còn build được không". Also use it before claiming any iOS change is done, and alongside camera-ai-overview when editing code under casube.ios/.
---

# Testing the Camera.AI iOS app

Everything below applies to the Xcode project at `casube.ios/CameraAI.xcodeproj`
(app target `CameraAI`, test target `CameraAITests`, shared scheme `CameraAI`).

## Where this can run

Building the app needs **macOS with Xcode**. Claude's cloud sessions run in a Linux
container with no Xcode/simulator: either do the work from a session on the user's Mac, or
hand the user the exact commands/checklist and say plainly that the change is not
build-verified yet. Never claim a Swift change builds without having run the build.

**What the Linux container CAN do:** compile and unit-test the PURE files with the official
Swift image — `casube.ios/scripts/test-pure-linux.sh` (needs Docker; in a cloud container start
the daemon first with `dockerd > /dev/null 2>&1 &`, then the first run pulls `swift:6.0-noble`).
It copies every app file whose header has `// PURE` plus the tests (minus the iOS-only ones
listed in the script) into a temporary SwiftPM package, with a `CoreGraphics` shim that
re-exports Foundation. It also runs the pure benchmarks (Linux debug numbers, not phone numbers).
Run it after touching any pure file — but it proves nothing about SwiftUI views, UIKit/Vision
code or the Xcode project: report those as "chưa build" until `verify.sh` runs on a Mac.

## Environment setup (required — commands fail without this)

On this machine `xcode-select` points at CommandLineTools, not Xcode, so bare
`xcodebuild` fails with "requires Xcode". Prefix every xcodebuild/simctl command:

```bash
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
```

Use a disposable derived-data path (it's gitignored) so builds don't fight over
the shared Xcode cache — especially when multiple agents/build jobs may run:

```bash
DD=/tmp/cameraai-dd-$$   # or a scratchpad path
```

## One-shot verification script

`casube.ios/scripts/verify.sh` does build + unit tests + simulator screenshots in one go.
Add `--before` to also build `origin/main` in a temporary worktree and capture "before" shots
for comparison. Output (screenshots + build logs) lands in `casube.ios/build/verify/`
(gitignored). Prefer this; the manual steps below are for one-off checks and troubleshooting.

`verify.sh` shoots the v2 screen list of section 3 of `docs/plan-new-flow-v2.md` (`after-*.png`): onboarding
1/2/3, permission, denied, camera × five match states, AUTO off + perfect, timer 10s, group 16:9,
countdown, review unsaved/saved, storage-full dialog, lost sheet, group suggestion, landscape left/right, English
(onboarding, camera, review) and Increase Contrast (via `simctl ui … increase_contrast`; skipped if that simctl
lacks it). Each shot reinstalls the app, so persisted settings from one launch never leak into the next.

### DEBUG launch arguments

Parsed in `App/RootView.swift` (DEBUG builds only). Each is added in the plan phase that
builds the screen — check `RootView` for what exists right now.

| Argument | Effect | Phase |
|---|---|---|
| `--camera` | Alias for `--phase camera` | v1 |
| `--phase onboarding\|permission\|denied\|camera` | Force the root phase | 3 |
| `--onboarding-page 1\|2\|3` | Open onboarding on that page | 3 |
| `--match-state none\|far\|close\|perfect\|lowlight` | Override the displayed match state | v1 (+lowlight in 2) |
| `--mode fullBody\|halfBody\|closeUp\|couple\|group`, `--ratio 4:3\|16:9\|1:1` | Shot mode / aspect ratio | 4 |
| `--more-sheet`, `--grid` | Open the landscape "…" sheet (with `--landscape`) / show the grid | 4 |
| `--auto on\|off`, `--timer 0\|3\|10` | AUTO pill / self-timer (persisted, like tapping them) | 8 |
| `--countdown auto\|timer` | Countdown overlay, held on its first number (never captures) | 5 |
| `--review unsaved\|saved`, `--save-error storage\|auth` | Open Review with a placeholder photo / error dialog | 5 |
| `--lost`, `--people <n>` | Lost-subject sheet / fake person count (group suggestion) | 6 |
| `--landscape [left\|right]` | Pin the landscape camera layout (`left` = top of the phone on the left, design 20) | 7 |
| `--perf` | Pipeline performance overlay: avg / p95 ms, detections/s, dropped frames (device) | 4 |

`--grid` writes the grid preference (it persists, like toggling it in the "…" menu); so does
`--countdown` for AUTO / timer. `--countdown`, `--review`, `--save-error`, `--lost`, `--people` and `--landscape`
open the camera on their own. A simulator does not rotate the layout for `--landscape` screenshots: the
screenshot is portrait-shaped with the layout turned (as on a phone held sideways). `--lost` shows the sheet at once (the flow is told 10 s have passed); `--people 3` shows the
group toast after 1.5 s in any non-group mode. Simulator
screenshots of the v2 camera: e.g. `--camera --match-state close --mode halfBody --ratio 16:9 --grid`.

Language and accessibility on the simulator: launch with `-AppleLanguages "(en)"` for English;
toggle Increase Contrast / Reduce Motion with
`xcrun simctl ui $SIM increase_contrast enabled` and Settings, or via Xcode's Environment Overrides.

## Build and unit tests

```bash
cd "$(git rev-parse --show-toplevel)/casube.ios"

# Pick a simulator (no code signing needed). Names/OS versions drift, so query:
xcodebuild -scheme CameraAI -showdestinations 2>/dev/null | grep "iOS Simulator" | head
# then use its id:
DEST='id=<simulator-udid>'          # e.g. an iPhone 17 Pro entry
# 'platform=iOS Simulator,name=iPhone 17 Pro' also works if you omit OS=.

# Build (must stay clean):
xcodebuild -scheme CameraAI -destination "$DEST" -derivedDataPath "$DD" build 2>&1 \
  | grep -E "error|warning: |BUILD" | head -30

# Unit tests (all pure-logic tests + AppLanguageTests):
xcodebuild -scheme CameraAI -destination "$DEST" -derivedDataPath "$DD" test 2>&1 \
  | grep -E "Test Case|Test Suite|error|failed|TEST" | tail -40
```

Expect `** BUILD SUCCEEDED **` / `** TEST SUCCEEDED **`. The first build takes a
couple of minutes; later ones are fast. An "appintentsmetadataprocessor" warning
is normal noise.

## Writing new tests

- Tests live in `casube.ios/CameraAITests/` and use XCTest with
  `@testable import CameraAI`. New `.swift` files there are picked up
  automatically (filesystem-synchronized groups — never edit the pbxproj).
- The prime test surface is the PURE files listed in rule 4 of `CLAUDE.md`
  (`FrameMatcher`, `PreviewMapping`, `MatchSmoother`, `LightMeter`, `SpeechPacer`, `CaptureFlow`,
  `AppPhase`, `SaveErrorClassifier`, `ShotMode`/`GuideFrame`/`BodyCoverage`, `AspectRatio`,
  `DeviceOrientation`, `PoseSnapshot`). Keep them free of UIKit/AVFoundation/Vision/SwiftUI imports and keep the
  `// PURE` header line (the Linux script finds them by it). Each pure type is covered by a
  `<Type>Tests.swift` (small models share `ShotModeTests`).
- Time-based logic (`CaptureFlow`, `MatchSmoother`, `LightMeter`) takes `now: TimeInterval`
  (seconds): feed frames at decimal steps (`Double(tenth) / 10`, see `CaptureFlowTests.feed`),
  never `sleep`. Differences like `1.5 − 1.1` are not exactly 0.4 in floating point — don't assert
  on a frame that lands exactly on a threshold that started at a non-zero time; feed one frame
  past it or compare with `accuracy:`.
- Synthetic people: `CameraAITests/Support/PoseFixtures.swift` — `person(centerX:top:height:…)`
  (a standing body, joints in preview space), `person(without:)`, and `frame(around:scale:dx:dy:)`
  to build a guide frame relative to `FrameMatcher.subjectBox`, so tests state "half size",
  "shifted right by 20 %" instead of magic coordinates.
- Style: descriptive `testXxx` names, `XCTAssertEqual(_:accuracy:)` for floating point.
- Until phase 8, the v1 `PoseMatcherTests.swift` still exists; don't extend it (its crop tests
  already moved to `AspectRatioCropTests`); it is deleted with `PoseMatcher`.
- Camera/Vision/UI behavior is NOT unit-testable here (no camera on
  simulators; no XCUITest target). Verify those via the smoke test + device
  checklist below instead of forcing brittle tests.

## Benchmarks (performance)

Plan: section 2b of `docs/plan-new-flow-v2.md` (added in plan phase 2, runtime signposts in phase 4).

- Live in `casube.ios/CameraAITests/Benchmarks/<Subject>Benchmarks.swift` (same test target — no pbxproj
  edit): `FrameMatcherBenchmarks`, `PreviewMappingBenchmarks`, `FrameGuidanceBenchmarks` (smoother +
  light meter + CaptureFlow over 10 000 frames), `PhotoCropBenchmarks`, `PoseDetectorBenchmarks`.
- Each has `testMeasure…` (`measureStandard`, i.e. `measure(metrics: [XCTClockMetric(), XCTCPUMetric(),
  XCTMemoryMetric()])`) for the Xcode report, and `testBudget…` using `assertAverage(_:under:iterations:
  operationsPerIteration:)` from `BenchmarkSupport.swift` (average per operation with `ContinuousClock`,
  prints a `[bench] …` line, fails over budget). Budgets are generous because simulators are slow and
  noisy; don't record Xcode baselines (they live inside the `.xcodeproj`).
- Inputs are built in code (`PoseFixtures`, a generated 4032×3024 image). The Vision benchmark needs real
  photos in `CameraAITests/Fixtures/` (see its README) and calls `XCTSkip` when there are none.
- Run only benchmarks: `casube.ios/scripts/verify.sh --bench` → `casube.ios/build/verify/bench.txt`
  (`[bench]` lines + Xcode "measured" lines), or `xcodebuild … test -only-testing:CameraAITests/<Name>`.
  The pure ones also run in `test-pure-linux.sh`. First numbers (Linux container, debug build): matcher
  0.010 / 0.019 / 0.045 ms for 1 / 2 / 5 people, mapping 0.004 ms, guidance chain 0.001 ms per frame.
- A benchmark that fails is a finding, not noise: the first run caught the matcher rebuilding joint
  sets per call (5 people took 0.53 ms); fix the code, don't raise the budget, unless the budget was
  clearly wrong — then say so and record why in the plan.
- On a device: DEBUG launch argument `--perf` shows a pipeline overlay (avg / p95 ms, detections per
  second, dropped frames); signposts (category `pipeline`) show up in Instruments › Points of Interest.
  Report the numbers to the user; the simulator can't measure camera/Vision performance.

## Simulator smoke test (visual verification)

Use this to prove UI changes render correctly — never ask the user to check
what you can screenshot yourself:

```bash
SIM=<simulator-udid>
xcrun simctl boot $SIM 2>/dev/null            # ok if already booted
xcodebuild -scheme CameraAI -destination "id=$SIM" -derivedDataPath "$DD" build 2>&1 | grep BUILD
xcrun simctl install $SIM "$DD/Build/Products/Debug-iphonesimulator/CameraAI.app"
xcrun simctl privacy $SIM grant camera com.casube.cameraai   # skip the permission alert
xcrun simctl launch $SIM com.casube.cameraai --camera        # DEBUG arg: jump straight to camera screen
sleep 3
xcrun simctl io $SIM screenshot /path/to/shot.png
```

Then **Read the screenshot** and check it against the design: the matching artboard
described in `docs/plan-new-flow-v2.md` (appendices A–C) and the tokens in
`DesignSystem/Tokens/`. Launch with `--phase onboarding|permission|denied` (or `--onboarding-page 2`)
for the screens before the camera; a forced phase is cleared by the first tap. Relaunch
between screens with `xcrun simctl terminate $SIM com.casube.cameraai` first.

Expected simulator quirks (not bugs):
- No camera hardware → preview is dark and match state stays `none` ("Chưa thấy bạn")
  unless forced with `--match-state`.
- The DEBUG-only dev switch strip (bottom) lets states be eyeballed on device;
  simctl can't tap, so on the simulator pass `--match-state <state>` at launch instead.

## What can only be verified on a real device

Give the user a concrete checklist instead of guessing — camera + Vision never
run on the simulator. The full v2 checklist is section 3 of `docs/plan-new-flow-v2.md`;
trim it to what changed. Core items:

1. First launch: 3 onboarding pages → permission → allow → camera. Deny → denied screen →
   "Mở Cài đặt" → enable → returning to the app lands on the camera.
2. Each shot mode × each ratio: guide frame in the right place, animates on change; far → red +
   4 arrows; off-centre → white + arrow pointing the right way; matched → green, ✓, glow.
3. AUTO on: match → 3s countdown → capture → Review. Moving away mid-countdown cancels;
   "HUỶ" doesn't restart until the match is lost and regained. AUTO off: tap to capture.
   Timer 3s/10s.
4. Review: "Lưu ảnh" → photo in Photos, cropped to the ratio; share sheet works; "Chụp lại" saves nothing.
5. Couple (2 people) / group (≥ 3) score; 3 people in another mode → group suggestion.
6. Dark room → low-light state; flash works on the back camera; front camera hides flash and 0.5.
7. Nobody in frame for 10s → lost sheet. Voice guidance speaks in the selected language.
8. Rotate left and right → landscape layout turns with the phone (status bar hidden, notch side padded); lying the
   phone flat keeps the layout. Preview upright on back and front camera (front mirrored), guide frame and % still
   work sideways, arrows point the right way; photo saved upright, landscape, cropped to the ratio; "…" opens the
   bottom sheet (upright it is the system menu: toggles keep it open, VoiceOver reads on/off); flip the camera while sideways and the preview stays upright.
9. English, Increase Contrast, Reduce Motion, large Dynamic Type don't break layouts.

The user runs from Xcode (needs their signing team; `DEVELOPMENT_TEAM` is
deliberately unset).

## Troubleshooting

- "xcodebuild requires Xcode" → the `DEVELOPER_DIR` export above is missing.
- "requested device could not be found" → OS version in the destination string
  is stale; re-query with `-showdestinations` and use `id=`.
- Concurrent builds erroring on locks → separate `-derivedDataPath` per job.
- Test target needs the app as host (`TEST_HOST`) — run tests via the scheme
  (as above), not by building the xctest bundle alone.
