#!/usr/bin/env bash
# Compile and unit-test the PURE files (no UIKit / SwiftUI / AVFoundation / Vision) on Linux,
# e.g. in a cloud container without Xcode. Needs Docker; uses the official Swift image.
# NOT a substitute for verify.sh: the app, SwiftUI views and iOS-only tests are not built.
#
#   casube.ios/scripts/test-pure-linux.sh
#   SWIFT_IMAGE=swift:6.1-noble casube.ios/scripts/test-pure-linux.sh
#
# Sources: every app file whose header has `// PURE`. Tests: everything in CameraAITests except
# the iOS-only files below. `import CoreGraphics` resolves to a shim re-exporting Foundation
# (CGFloat/CGPoint/CGRect live there on Linux). Log: casube.ios/build/verify/linux-test.log.
set -euo pipefail

ROOT="$(git rev-parse --show-toplevel)/casube.ios"
IMAGE="${SWIFT_IMAGE:-swift:6.0-noble}"
OUT="$ROOT/build/verify"
LOG="$OUT/linux-test.log"
# Pure-marked sources that must not be compiled on Linux (none at the moment).
SKIP_SOURCES=" "
# Tests that need UIKit / Vision / the app's SwiftUI types.
SKIP_TESTS=" MatchStateStyleTests.swift MoreOptionTests.swift ShotModeStyleTests.swift PhotoCropBenchmarks.swift PoseDetectorBenchmarks.swift "

docker info >/dev/null 2>&1 || { echo "Docker daemon not running (in a cloud container: dockerd > /dev/null 2>&1 &)"; exit 1; }

PKG="$(mktemp -d)"
trap 'rm -rf "$PKG"' EXIT
mkdir -p "$OUT" "$PKG/Sources/CoreGraphics" "$PKG/Sources/CameraAI" "$PKG/Tests/CameraAITests"

cat > "$PKG/Package.swift" <<'SWIFT'
// swift-tools-version:5.10
import PackageDescription
let swift5: [SwiftSetting] = [.unsafeFlags(["-swift-version", "5"])]
let package = Package(
    name: "CameraAIPure",
    targets: [
        .target(name: "CoreGraphics"),
        .target(name: "CameraAI", dependencies: ["CoreGraphics"], swiftSettings: swift5),
        .testTarget(name: "CameraAITests", dependencies: ["CameraAI", "CoreGraphics"], swiftSettings: swift5),
    ]
)
SWIFT
echo '@_exported import Foundation' > "$PKG/Sources/CoreGraphics/Shim.swift"

while IFS= read -r file; do
    [[ "$SKIP_SOURCES" == *" $(basename "$file") "* ]] || cp "$file" "$PKG/Sources/CameraAI/"
done < <(grep -rl --include='*.swift' '^// PURE' "$ROOT/CameraAI")

while IFS= read -r file; do
    [[ "$SKIP_TESTS" == *" $(basename "$file") "* ]] || cp "$file" "$PKG/Tests/CameraAITests/"
done < <(find "$ROOT/CameraAITests" -name '*.swift')

echo "== $(ls "$PKG/Sources/CameraAI" | wc -l | tr -d ' ') pure sources, $(ls "$PKG/Tests/CameraAITests" | wc -l | tr -d ' ') test files, $IMAGE"
set +e
docker run --rm -v "$PKG:/pkg" -w /pkg "$IMAGE" swift test > "$LOG" 2>&1
status=$?
set -e
grep -E "error:|warning:|failed|\[bench\]|Executed [0-9]+ tests" "$LOG" | sort -u || true
if [ $status -eq 0 ]; then echo "PASS — log: $LOG"; else echo "FAIL ($status) — log: $LOG"; exit $status; fi
