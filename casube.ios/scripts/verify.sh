#!/usr/bin/env bash
# Build, unit-test and screenshot the app on an iOS simulator (macOS + Xcode only).
#
#   casube.ios/scripts/verify.sh            # current checkout ("after")
#   casube.ios/scripts/verify.sh --before   # also build `main` for "before" screenshots
#   casube.ios/scripts/verify.sh --bench    # only the benchmarks → build/verify/bench.txt
#
# Output goes to casube.ios/build/verify/ (gitignored). Override the simulator with SIM=<udid>.
set -euo pipefail

export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
ROOT="$(git rev-parse --show-toplevel)"
OUT="$ROOT/casube.ios/build/verify"
BUNDLE_ID="com.casube.cameraai"
STATES=(none far close perfect lowlight)
mkdir -p "$OUT"

SIM="${SIM:-$(xcrun simctl list devices available | grep -m1 -E 'iPhone' | grep -oE '[0-9A-F-]{36}')}"
[ -n "$SIM" ] || { echo "No available iPhone simulator found"; exit 1; }
echo "Simulator: $SIM"
xcrun simctl boot "$SIM" 2>/dev/null || true

build() { # <project dir> <derived data dir> <action...>
    local dir="$1" dd="$2"; shift 2
    (cd "$dir" && xcodebuild -scheme CameraAI -destination "id=$SIM" -derivedDataPath "$dd" "$@" 2>&1) \
        | tee "$dd.log" | grep -E "error:|warning: |Test Case .* failed|\*\* (BUILD|TEST)" || true
    grep -qE "\*\* (BUILD|TEST) SUCCEEDED" "$dd.log" || { echo "FAILED — see $dd.log"; exit 1; }
}

shoot() { # <app path> <file prefix> <extra launch args...>
    local app="$1" name="$2"; shift 2
    xcrun simctl terminate "$SIM" "$BUNDLE_ID" 2>/dev/null || true
    # Fresh install: launch arguments write persisted settings (AUTO, timer, grid).
    xcrun simctl uninstall "$SIM" "$BUNDLE_ID" 2>/dev/null || true
    xcrun simctl install "$SIM" "$app"
    xcrun simctl privacy "$SIM" grant camera "$BUNDLE_ID" 2>/dev/null || true
    xcrun simctl launch "$SIM" "$BUNDLE_ID" "$@" >/dev/null
    sleep 3
    xcrun simctl io "$SIM" screenshot "$OUT/$name.png" >/dev/null
    echo "  $OUT/$name.png"
}

APP_SUBPATH="Build/Products/Debug-iphonesimulator/CameraAI.app"
BENCHMARKS=(FrameMatcherBenchmarks PreviewMappingBenchmarks FrameGuidanceBenchmarks PhotoCropBenchmarks PoseDetectorBenchmarks)

if [ "${1:-}" = "--bench" ]; then
    echo "== Benchmarks (docs/plan-new-flow-v2.md §2b)"
    only=(); for b in "${BENCHMARKS[@]}"; do only+=("-only-testing:CameraAITests/$b"); done
    build "$ROOT/casube.ios" "$OUT/dd-bench" test "${only[@]}"
    {
        echo "# $(date '+%Y-%m-%d %H:%M') · $(git -C "$ROOT" rev-parse --short HEAD) · simulator $SIM"
        grep -E "\[bench\]|measured \[|skipped" "$OUT/dd-bench.log" || true
    } > "$OUT/bench.txt"
    grep -E "\[bench\]|skipped" "$OUT/bench.txt" || true
    echo "Done. Full numbers in $OUT/bench.txt"
    exit 0
fi

if [ "${1:-}" = "--before" ]; then
    echo "== Before (main)"
    git -C "$ROOT" fetch -q origin main || true
    rm -rf "$OUT/main-src"; git -C "$ROOT" worktree prune
    git -C "$ROOT" worktree add -q --detach "$OUT/main-src" origin/main
    build "$OUT/main-src/casube.ios" "$OUT/dd-before" build
    shoot "$OUT/dd-before/$APP_SUBPATH" before-onboarding
    shoot "$OUT/dd-before/$APP_SUBPATH" before-camera --camera
    git -C "$ROOT" worktree remove --force "$OUT/main-src"
fi

echo "== After (current checkout): build + unit tests"
build "$ROOT/casube.ios" "$OUT/dd-after" test
echo "== After: screenshots (docs/plan-new-flow-v2.md §3)"
APP="$OUT/dd-after/$APP_SUBPATH"
for page in 1 2 3; do shoot "$APP" "after-onboarding-$page" --onboarding-page "$page"; done
shoot "$APP" after-permission --phase permission
shoot "$APP" after-denied --phase denied
for state in "${STATES[@]}"; do
    shoot "$APP" "after-camera-$state" --camera --match-state "$state"
done
shoot "$APP" after-auto-off-perfect --camera --auto off --match-state perfect
shoot "$APP" after-timer-10 --camera --timer 10 --match-state close
shoot "$APP" after-group-16x9 --camera --mode group --ratio 16:9 --match-state close --grid
shoot "$APP" after-countdown --countdown auto
shoot "$APP" after-review-unsaved --review unsaved
shoot "$APP" after-review-saved --review saved
shoot "$APP" after-save-error-storage --save-error storage
shoot "$APP" after-free --camera --mode free
shoot "$APP" after-full-16x9 --camera --mode fullBody --ratio 16:9 --match-state far
shoot "$APP" after-suggest-group --people 3 --mode halfBody
shoot "$APP" after-landscape --landscape --mode group --ratio 16:9 --match-state close
shoot "$APP" after-landscape-right --landscape right --match-state far
shoot "$APP" after-landscape-more --landscape --more-sheet
shoot "$APP" after-en-onboarding-1 --onboarding-page 1 -AppleLanguages "(en)"
shoot "$APP" after-en-camera --camera --match-state close -AppleLanguages "(en)"
shoot "$APP" after-en-review --review unsaved -AppleLanguages "(en)"
echo "== After: Increase Contrast"
xcrun simctl ui "$SIM" increase_contrast enabled 2>/dev/null || echo "  (this simctl cannot set Increase Contrast — skipped)"
shoot "$APP" after-hc-camera --camera --match-state none
shoot "$APP" after-hc-onboarding-1 --onboarding-page 1
xcrun simctl ui "$SIM" increase_contrast disabled 2>/dev/null || true
echo "Done. Screenshots in $OUT"
