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
STATES=(none far close perfect)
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
echo "== After: screenshots"
shoot "$OUT/dd-after/$APP_SUBPATH" after-onboarding
for state in "${STATES[@]}"; do
    shoot "$OUT/dd-after/$APP_SUBPATH" "after-camera-$state" --camera --match-state "$state"
done
echo "Done. Screenshots in $OUT"
