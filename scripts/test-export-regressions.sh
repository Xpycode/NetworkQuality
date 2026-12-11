#!/bin/bash
# Headless: no app launch, UI, clipboard, network tests, or production preferences.
set -euo pipefail
project_root="$(cd "$(dirname "$0")/.." && pwd)"
fixture_dir="$(mktemp -d "${TMPDIR:-/tmp}/networkquality-export-tests.XXXXXX")"
trap 'rm -rf "$fixture_dir"' EXIT
swiftc -parse-as-library -module-cache-path "$fixture_dir/module-cache" \
  "$project_root/01_Project/NetworkQuality/Models/NetworkMetadata.swift" \
  "$project_root/01_Project/NetworkQuality/Models/NetworkQualityResult.swift" \
  "$project_root/01_Project/NetworkQuality/ViewModels/NetworkQualityViewModel.swift" \
  "$project_root/01_Project/NetworkQuality/Services/ExportFailurePresenter.swift" \
  "$project_root/scripts/ExportRegressionHarness.swift" \
  -o "$fixture_dir/export-tests"
"$fixture_dir/export-tests"
