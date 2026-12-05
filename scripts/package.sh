#!/bin/zsh
# Build the release KeepAwake.dmg (universal: Intel and Apple silicon, ad-hoc signed).
# Opening it shows KeepAwake.app, an arrow and an Applications link, so it can be installed by dragging.
# Output: build/KeepAwake.dmg
# Needs Python 3.11 or later and macOS 14 or later for dmgbuild (installed offline from scripts/dmg/wheels)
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
# The app icon, drawn by scripts/icon/make-icon.swift
mkdir -p build/icon "$APP/Contents/Resources"
swift scripts/icon/make-icon.swift build/icon
iconutil -c icns build/icon/AppIcon.iconset -o "$APP/Contents/Resources/AppIcon.icns"
codesign --force --sign - "$APP"
codesign --verify --strict "$APP"

# The DMG window shows the app on the left, an arrow, and Applications on the right
# (layout in scripts/dmg/settings.py, background drawn by scripts/dmg/make-background.swift)
if ! python3 -c 'import sys; sys.exit(sys.version_info < (3, 11))'; then
  echo "package.sh needs Python 3.11 or later for dmgbuild (python3 is $(python3 --version 2>&1))" >&2
  exit 1
fi
if [ "$(sw_vers -productVersion | cut -d. -f1)" -lt 14 ]; then
  echo "package.sh needs macOS 14 or later for dmgbuild" >&2
  exit 1
fi
VENV=build/dmgbuild-venv
python3 -m venv "$VENV"
# From the wheels in the repository, so a release never depends on PyPI being reachable
"$VENV/bin/pip" install --quiet --disable-pip-version-check --no-index --find-links scripts/dmg/wheels \
  --require-hashes --only-binary :all: -r scripts/dmg/requirements.txt
mkdir -p build/dmg-background
swift scripts/dmg/make-background.swift build/dmg-background
# dmgbuild retries detaching the image itself when the disk is busy
"$VENV/bin/dmgbuild" -s scripts/dmg/settings.py -D app="$APP" \
  -D background=build/dmg-background/background.png -D icon="$APP/Contents/Resources/AppIcon.icns" \
  KeepAwake build/KeepAwake.dmg

echo "Architectures: $(lipo -archs "$APP/Contents/MacOS/KeepAwake")"
echo "Created: build/KeepAwake.dmg"
