#!/bin/zsh
# Build the release KeepAwake.dmg (universal: Intel and Apple silicon, ad-hoc signed).
# Opening it shows KeepAwake.app, an arrow and an Applications link, so it can be installed by dragging.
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
codesign --force --sign - "$APP"
codesign --verify --strict "$APP"

# The DMG window shows the app on the left, an arrow, and Applications on the right
# (layout in scripts/dmg/settings.py, background drawn by scripts/dmg/make-background.swift)
VENV=build/dmgbuild-venv
python3 -m venv "$VENV"
"$VENV/bin/pip" install --quiet --disable-pip-version-check --require-hashes --only-binary :all: \
  -r scripts/dmg/requirements.txt
mkdir -p build/dmg-background
swift scripts/dmg/make-background.swift build/dmg-background
# hdiutil sometimes fails with "Resource busy" while something (e.g. Spotlight) holds the files, so retry
for i in {1..5}; do
  "$VENV/bin/dmgbuild" -s scripts/dmg/settings.py -D app="$APP" \
    -D background=build/dmg-background/background.png KeepAwake build/KeepAwake.dmg && break
  if [ "$i" = 5 ]; then exit 1; fi
  sleep 3
done

echo "Architectures: $(lipo -archs "$APP/Contents/MacOS/KeepAwake")"
echo "Created: build/KeepAwake.dmg"
