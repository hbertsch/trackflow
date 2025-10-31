#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."
flutter build apk --release
