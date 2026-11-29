#!/bin/zsh
# Builds a Release copy of Mumble and puts it in a disk image to send to someone: build/Mumble-<version>.dmg.
# It holds Mumble, a shortcut to Applications and "Read Me First.html" (scripts/dmg), which takes them through
# macOS's "can't verify" warning; the app's welcome window does the rest.
#
# It's signed with your Apple Development certificate (Xcode › Settings › Accounts), not Developer ID, so it
# isn't notarised. Keep using the same certificate for updates: macOS then keeps their microphone and
# Accessibility permissions. Without one it's signed to run locally, and they'll be asked again after each update.
set -euo pipefail
cd "$(dirname "$0")/.."

signing=()
cert=$(security find-certificate -c "Apple Development" -p 2>/dev/null || true)
team=$(print -r -- "$cert" | openssl x509 -noout -subject -nameopt multiline 2>/dev/null \
  | awk -F' = ' '/organizationalUnitName/ { print $2; exit }' || true)
if [[ -n "$team" ]]; then
  echo "Signing with Apple Development (team $team)"
  signing=(CODE_SIGN_IDENTITY="Apple Development" DEVELOPMENT_TEAM="$team")
else
  echo "No Apple Development certificate found, so signing to run locally"
fi

xcodegen generate -q
xcodebuild -project Mumble.xcodeproj -scheme Mumble -configuration Release \
  -destination 'platform=macOS,arch=arm64' -derivedDataPath build build -quiet "${signing[@]}"

app=build/Build/Products/Release/Mumble.app
codesign --verify --deep --strict "$app"
version=$(/usr/libexec/PlistBuddy -c "Print CFBundleShortVersionString" "$app/Contents/Info.plist")

stage=build/dmg
rm -rf "$stage"
mkdir -p "$stage"
ditto "$app" "$stage/Mumble.app"
ln -s /Applications "$stage/Applications"
cp "scripts/dmg/Read Me First.html" "$stage/"

dmg="build/Mumble-$version.dmg"
rm -f "$dmg"
hdiutil create -volname "Mumble" -srcfolder "$stage" -format UDZO -quiet "$dmg"
rm -rf "$stage"
echo "Made $dmg ($(du -h "$dmg" | cut -f1 | tr -d ' '))"
