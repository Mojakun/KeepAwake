#!/bin/zsh
# Draws the app icon and puts it into an app bundle as Contents/Resources/AppIcon.icns
# (the name Info.plist's CFBundleIconFile gives). Used by build.sh and package.sh, before codesign.
# Usage: scripts/icon/build-icns.sh <KeepAwake.app>
set -euo pipefail
cd "$(dirname "$0")/../.."
APP=$1
mkdir -p build/icon "$APP/Contents/Resources"
swift scripts/icon/make-icon.swift build/icon
iconutil -c icns build/icon/AppIcon.iconset -o "$APP/Contents/Resources/AppIcon.icns"
