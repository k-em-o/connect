#!/usr/bin/env bash
#
# Build Connect.apk and publish it as a GitHub Release asset.
#
# One-time setup (on the maintainer's machine):
#   gh auth login
#
# Usage:
#   ./scripts/publish-apk.sh [v1.0.0]
#
# After publishing, anyone can download the APK from:
#   https://github.com/k-em-o/connect/releases/latest/download/Connect.apk
# (the repository must be Public for the link to work without logging in)
#
# Env options:
#   SKIP_BUILD=1   reuse the existing ./Connect.apk instead of rebuilding

set -euo pipefail

cd "$(dirname "$0")/.."

TAG="${1:-v$(date +%Y.%m.%d)}"
case "$TAG" in
  v*) ;;
  *) echo "Tag must start with 'v' (e.g. v1.0.0), got: $TAG" >&2; exit 1 ;;
esac

if ! command -v gh >/dev/null 2>&1; then
  echo "GitHub CLI (gh) is not installed. Install it, then run: gh auth login" >&2
  exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
  echo "You are not logged in to GitHub CLI. Run once: gh auth login" >&2
  exit 1
fi

if [ "${SKIP_BUILD:-0}" != "1" ]; then
  flutter pub get
  flutter build apk --release
  cp build/app/outputs/flutter-apk/app-release.apk Connect.apk
fi

if [ ! -f Connect.apk ]; then
  echo "Connect.apk not found. Run without SKIP_BUILD=1 first." >&2
  exit 1
fi

echo "APK SHA-256:"
sha256sum Connect.apk
ls -lh Connect.apk

if gh release view "$TAG" >/dev/null 2>&1; then
  echo "Release $TAG already exists — uploading the new APK over the old asset..."
  gh release upload "$TAG" Connect.apk --clobber
else
  gh release create "$TAG" Connect.apk \
    --title "Connect $TAG" \
    --generate-notes
fi

REPO_URL="$(gh repo view --json url -q .url)"
echo
echo "Published. Download links:"
echo "  Latest APK : $REPO_URL/releases/latest/download/Connect.apk"
echo "  All releases: $REPO_URL/releases"
