#!/bin/zsh
# Build the release KeepAwake.dmg (universal: Intel and Apple silicon, ad-hoc signed).
# Opening it shows KeepAwake.app next to an Applications link, so it can be installed by dragging.
# Output: build/KeepAwake.dmg
set -euo pipefail
cd "$(dirname "$0")/.."

# Build for the minimum macOS the app declares. When changing it, also update Package.swift's platforms
# and the requirement stated in README.md and .github/release-header.md
MIN_MACOS=$(/usr/libexec/PlistBuddy -c 'Print :LSMinimumSystemVersion' Resources/Info.plist)
APP=build/KeepAwake.app
bins=()
# Build each architecture separately and merge them with lipo; a single
# `swift build --arch arm64 --arch x86_64` needs a full Xcode install.
for arch in arm64 x86_64; do
  triple="$arch-apple-macosx$MIN_MACOS"
  swift build -c release --triple "$triple" --product KeepAwake
  bins+=("$(swift build -c release --triple "$triple" --show-bin-path)/KeepAwake")
done

rm -rf build && mkdir -p "$APP/Contents/MacOS"
lipo -create "${bins[@]}" -output "$APP/Contents/MacOS/KeepAwake"
# The release must run on both Intel and Apple silicon
for arch in arm64 x86_64; do
  lipo "$APP/Contents/MacOS/KeepAwake" -verify_arch "$arch"
done
cp Resources/Info.plist "$APP/Contents/Info.plist"
# The translations (<language>.lproj); the app reads them from Contents/Resources
mkdir -p "$APP/Contents/Resources"
cp -R Resources/*.lproj "$APP/Contents/Resources/"
codesign --force --sign - "$APP"
codesign --verify --strict "$APP"

DMG_ROOT=build/dmg
mkdir -p "$DMG_ROOT"
cp -R "$APP" "$DMG_ROOT/"
ln -s /Applications "$DMG_ROOT/Applications"
# hdiutil sometimes fails with "Resource busy" while something (e.g. Spotlight) holds the files, so retry
for i in {1..5}; do
  hdiutil create -volname KeepAwake -srcfolder "$DMG_ROOT" -fs HFS+ -format UDZO -ov build/KeepAwake.dmg && break
  if [ "$i" = 5 ]; then exit 1; fi
  sleep 3
done
rm -rf "$DMG_ROOT"

echo "Architectures: $(lipo -archs "$APP/Contents/MacOS/KeepAwake")"
echo "Created: build/KeepAwake.dmg"
