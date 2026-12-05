#!/bin/zsh
# Build KeepAwake.app and install it into ~/Applications
set -euo pipefail
cd "$(dirname "$0")/.."
APP=build/KeepAwake.app
swift build -c release --product KeepAwake
rm -rf build && mkdir -p "$APP/Contents/MacOS"
cp "$(swift build -c release --show-bin-path)/KeepAwake" "$APP/Contents/MacOS/KeepAwake"
cp Resources/Info.plist "$APP/Contents/Info.plist"
# The app icon, drawn by scripts/icon/make-icon.swift
mkdir -p build/icon "$APP/Contents/Resources"
swift scripts/icon/make-icon.swift build/icon
iconutil -c icns build/icon/AppIcon.iconset -o "$APP/Contents/Resources/AppIcon.icns"
codesign --force --sign - "$APP"
mkdir -p ~/Applications
pkill -x KeepAwake || true
# Without waiting, `open` may treat the old instance that is still quitting as running
for _ in {1..50}; do pgrep -x KeepAwake >/dev/null || break; sleep 0.1; done
if pgrep -x KeepAwake >/dev/null; then
  echo "The running KeepAwake did not quit. Quit it manually and run this again." >&2
  exit 1
fi
rm -rf ~/Applications/KeepAwake.app
cp -R "$APP" ~/Applications/
open ~/Applications/KeepAwake.app
echo "Installed: ~/Applications/KeepAwake.app"
# Ad-hoc signatures change on every build, so a registered login item may become disabled or need approval again
echo "Note: if you use Launch at Login, check it in the menu (re-register it if it needs approval)."
