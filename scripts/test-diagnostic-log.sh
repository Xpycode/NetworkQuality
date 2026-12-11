#!/bin/bash
# Headless; writes only to disposable test directories.
set -euo pipefail
project_root="$(cd "$(dirname "$0")/.." && pwd)"
fixture_dir="$(mktemp -d "${TMPDIR:-/tmp}/networkquality-log-tests.XXXXXX")"
trap 'rm -rf "$fixture_dir"' EXIT
swiftc -parse-as-library -module-cache-path "$fixture_dir/module-cache" \
 "$project_root/01_Project/NetworkQuality/Services/DiagnosticLog.swift" \
 "$project_root/scripts/tests/diagnostic-log.swift" -o "$fixture_dir/log-tests"
"$fixture_dir/log-tests"
