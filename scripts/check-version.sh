#!/bin/bash
# Check that the version in Info.plist can be released:
#   - CFBundleShortVersionString is a MAJOR.MINOR.PATCH version (Semantic Versioning, e.g. 1.2.0)
#   - CFBundleVersion has the same value
#   - there is no v<version> tag yet, and it is newer than the latest tag (run this in a clone that has the tags)
# In GitHub Actions the result is also written to the job summary.
set -euo pipefail
cd "$(dirname "$0")/.."

plist=Resources/Info.plist
read_key() {
  python3 -c "import plistlib, sys; print(plistlib.load(open('$plist', 'rb')).get(sys.argv[1], ''))" "$1"
}
summary() {
  if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then echo "$1" >> "$GITHUB_STEP_SUMMARY"; fi
}
fail() {
  echo "::error file=$plist::$1"
  summary "check-version failed: $1"
  exit 1
}
version=$(read_key CFBundleShortVersionString)
build=$(read_key CFBundleVersion)

if ! [[ "$version" =~ ^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]]; then
  fail "CFBundleShortVersionString must be MAJOR.MINOR.PATCH without leading zeros (e.g. 1.2.0): $version"
fi
if [ "$build" != "$version" ]; then
  fail "Set CFBundleVersion ($build) to the same value as CFBundleShortVersionString ($version)"
fi
if git rev-parse -q --verify "refs/tags/v$version" >/dev/null; then
  fail "v$version has already been released. Bump CFBundleShortVersionString and CFBundleVersion"
fi
released=$(git tag -l 'v*' | sed 's/^v//' | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' || true)
if [ -n "$released" ]; then
  # Must be newer than the latest release, so the version never goes backwards
  latest=$(sort -V <<<"$released" | tail -1)
  if [ "$(printf '%s\n%s\n' "$latest" "$version" | sort -V | tail -1)" != "$version" ]; then
    fail "$version is older than the latest release v$latest. Use a newer version"
  fi
fi
echo "v$version can be released"
summary "v$version can be released"
