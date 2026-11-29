#!/bin/zsh
# Draws the welcome window as a new Mac sees it (first open, allowing, ready; light and dark) into
# build/setup-pictures, so it can be checked without a fresh Mac.
set -euo pipefail
cd "$(dirname "$0")/.."

out="$PWD/build/setup-pictures"
rm -rf "$out"
xcodegen generate -q
TEST_RUNNER_MUMBLE_PICTURES="$out" xcodebuild test -project Mumble.xcodeproj -scheme Mumble \
  -destination 'platform=macOS,arch=arm64' -only-testing:MumbleTests/SetupPictures -quiet
echo "Pictures in $out"
