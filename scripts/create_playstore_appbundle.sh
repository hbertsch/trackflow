#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT_DIR="$(dirname "$0")"
PUBSPEC="$ROOT_DIR/pubspec.yaml"

# Ensure signing keys are set up
"$SCRIPT_DIR/setup_signing_keys.sh"
echo ""

if [ ! -f "$PUBSPEC" ]; then
  echo "Could not find pubspec.yaml at $PUBSPEC" >&2
  exit 1
fi

VERSION_OUTPUT=$(python3 - "$PUBSPEC" <<'PYCODE'
import re
import sys
from pathlib import Path

pubspec_path = Path(sys.argv[1])
text = pubspec_path.read_text()
match = re.search(r'^(version:\s*)(\d+)\.(\d+)\.(\d+)\+(\d+)\s*$', text, re.MULTILINE)
if not match:
    sys.stderr.write("Unable to find version line in pubspec.yaml\n")
    sys.exit(1)

prefix, major, minor, patch, build = match.groups()
major, minor, patch, build = map(int, (major, minor, patch, build))
patch += 1
build += 1

new_line = f"{prefix}{major}.{minor}.{patch}+{build}"
updated = text[:match.start()] + new_line + text[match.end():]
pubspec_path.write_text(updated)
print(f"{major}.{minor}.{patch}+{build}")
PYCODE
)

echo "Updated version to $VERSION_OUTPUT"

cd "$ROOT_DIR"
flutter pub get
flutter build appbundle --release

BUNDLE_PATH="$ROOT_DIR/build/app/outputs/bundle/release/app-release.aab"
if [ -f "$BUNDLE_PATH" ]; then
  echo ""
  echo "✅ Success! App Bundle created at:"
  echo "$BUNDLE_PATH"
  echo ""
  echo "Upload this file to Google Play Console."
else
  echo "⚠️  Bundle file not found at expected location" >&2
  exit 1
fi
