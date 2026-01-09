#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."

# Generate localizations before running
echo "Generating localizations..."
flutter gen-l10n

flutter run -d chrome --web-port=5001 --track-widget-creation
