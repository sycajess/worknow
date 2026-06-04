#!/usr/bin/env bash
# Local release AAB/IPA flags only — does not deploy to Firebase or app stores.
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ -z "${FIREBASE_ANDROID_API_KEY:-}" ]]; then
  echo "Missing FIREBASE_ANDROID_API_KEY environment variable."
  exit 1
fi

mkdir -p build/symbols/android

flutter build appbundle --release \
  --obfuscate \
  --split-debug-info=build/symbols/android \
  --dart-define=APP_ENV=prod \
  --dart-define=API_BASE_URL=https://api.worknow.example \
  --dart-define=VERBOSE_LOGS=false \
  --dart-define=FIREBASE_ANDROID_API_KEY="${FIREBASE_ANDROID_API_KEY}"
