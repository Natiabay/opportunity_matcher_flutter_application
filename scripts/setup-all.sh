#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
source "$ROOT/scripts/setup-env.sh"

echo "=== ScholarPath automated setup ==="

# Linux desktop deps (requires sudo — run once)
if ! command -v cmake >/dev/null 2>&1; then
  echo "Installing Linux desktop build tools (sudo required)..."
  sudo apt-get update -qq
  sudo apt-get install -y cmake ninja-build libgtk-3-dev mesa-utils pkg-config
fi

# Flutter Android SDK path
flutter config --android-sdk "$ANDROID_HOME"

# Project dependencies
cd "$ROOT"
flutter pub get
(cd functions && npm install && npm run build)
npm install

# Web build
flutter build web --release

echo ""
echo "=== Firebase login (browser) ==="
echo "If not logged in, run: cd \"$ROOT\" && npm run login"
echo ""
echo "=== Deploy ==="
echo "  npm run deploy          # full deploy"
echo "  npm run deploy:hosting  # web only"
echo ""
echo "Live URL: https://opportunities-sites.web.app"
