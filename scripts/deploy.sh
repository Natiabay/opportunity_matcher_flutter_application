#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
source "$ROOT/scripts/setup-env.sh"
cd "$ROOT"

if [ -z "${FIREBASE_TOKEN:-}" ] && [ ! -f "$HOME/.config/configstore/firebase-tools.json" ]; then
  echo "Firebase not logged in."
  echo "Run in your terminal:  cd \"$ROOT\" && npm run login"
  echo "Or set FIREBASE_TOKEN from: firebase login:ci"
  exit 1
fi

echo "Building web..."
flutter build web --release --no-web-resources-cdn --no-wasm-dry-run

echo "Deploying to opportunities-sites..."
if [ -n "${FIREBASE_TOKEN:-}" ]; then
  ./node_modules/.bin/firebase deploy --token "$FIREBASE_TOKEN" "$@"
else
  ./node_modules/.bin/firebase deploy "$@"
fi

echo "Done: https://opportunities-sites.web.app"
