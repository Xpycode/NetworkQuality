#!/bin/bash
# Sign a prepared distribution copy, inside-out, for Apple notarization.
# Usage: bash scripts/sign-release.sh /absolute/path/NetworkQuality.app CERTIFICATE_SHA1
set -euo pipefail
project_root="$(cd "$(dirname "$0")/.." && pwd)"
app_path="${1:?Pass the prepared NetworkQuality.app path}"
[[ "$app_path" = /* && "${app_path##*/}" = NetworkQuality.app && -d "$app_path" ]] || { echo 'Expected an absolute NetworkQuality.app bundle path' >&2; exit 1; }
identity="${2:?Pass the Developer ID Application certificate SHA-1 from security find-identity}"
framework="$app_path/Contents/Frameworks/Sparkle.framework"
# Sparkle 2.6+ manual distribution-signing procedure. Never sign with --deep.
for component in XPCServices/Installer.xpc XPCServices/Downloader.xpc Autoupdate Updater.app; do
  if [[ "$component" = XPCServices/Downloader.xpc ]]; then
    codesign --force --timestamp --options runtime --sign "$identity" \
      --preserve-metadata=entitlements "$framework/Versions/B/$component"
  else
    codesign --force --timestamp --options runtime --sign "$identity" "$framework/Versions/B/$component"
  fi
done
codesign --force --timestamp --options runtime --sign "$identity" "$framework"
# Explicit production entitlements prevent Xcode's injected get-task-allow.
codesign --force --timestamp --options runtime --sign "$identity" \
  --entitlements "$project_root/01_Project/NetworkQuality/NetworkQuality.entitlements" "$app_path"
codesign --verify --deep --strict --verbose=2 "$app_path"
