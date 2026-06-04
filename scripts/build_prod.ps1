# Local release APK/AAB with production-like compile-time flags. Does NOT run Firebase deploy.
# Usage: .\scripts\build_prod.ps1
# Requires: Android signing configured in `android/app/build.gradle.kts` for store builds.

$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)

if ([string]::IsNullOrWhiteSpace($env:FIREBASE_ANDROID_API_KEY)) {
  throw "Missing FIREBASE_ANDROID_API_KEY environment variable."
}

New-Item -ItemType Directory -Path "build/symbols/android" -Force | Out-Null

flutter build appbundle --release `
  --obfuscate `
  --split-debug-info=build/symbols/android `
  --dart-define=APP_ENV=prod `
  --dart-define=API_BASE_URL=https://api.worknow.example `
  --dart-define=VERBOSE_LOGS=false `
  --dart-define=FIREBASE_ANDROID_API_KEY=$env:FIREBASE_ANDROID_API_KEY
