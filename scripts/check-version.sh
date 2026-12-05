#!/bin/bash
# Check that the version in Info.plist can be released:
#   - CFBundleShortVersionString is a MAJOR.MINOR.PATCH version (Semantic Versioning, e.g. 1.2.0)
#   - CFBundleVersion has the same value
#   - there is no v<version> tag yet (run this in a clone that has the tags)
set -euo pipefail
cd "$(dirname "$0")/.."

plist=Resources/Info.plist
read_key() {
  python3 -c "import plistlib, sys; print(plistlib.load(open('$plist', 'rb')).get(sys.argv[1], ''))" "$1"
}
version=$(read_key CFBundleShortVersionString)
build=$(read_key CFBundleVersion)

if ! [[ "$version" =~ ^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]]; then
  echo "::error file=$plist::CFBundleShortVersionString must be MAJOR.MINOR.PATCH without leading zeros (e.g. 1.2.0): $version"
  exit 1
fi
if [ "$build" != "$version" ]; then
  echo "::error file=$plist::Set CFBundleVersion ($build) to the same value as CFBundleShortVersionString ($version)"
  exit 1
fi
if git rev-parse -q --verify "refs/tags/v$version" >/dev/null; then
  echo "::error file=$plist::v$version has already been released. Bump CFBundleShortVersionString and CFBundleVersion"
  exit 1
fi
released=$(git tag -l 'v*' | sed 's/^v//' | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' || true)
if [ -n "$released" ]; then
  # Must be newer than the latest release, so the version never goes backwards
  latest=$(sort -V <<<"$released" | tail -1)
  if [ "$(printf '%s\n%s\n' "$latest" "$version" | sort -V | tail -1)" != "$version" ]; then
    echo "::error file=$plist::$version is older than the latest release v$latest. Use a newer version"
    exit 1
  fi
fi
echo "v$version can be released"
