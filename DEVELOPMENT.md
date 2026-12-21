# TrackFlow

TrackFlow is a calm, data-forward tracker that answers one question: **How long has it been since I last did _this_?**  
Log events with a single tap, stay on top of overdue activities, and review beautifully structured history without streak pressure.

![Screenshot placeholder](docs/screenshot.png)

---

## Highlights

- **One-tap logging** from the home screen, optional notes in the detail view.
- **Live timers + due state** based on optional target intervals.
- **Dot timeline** visualises a week/month/year of activity per event.
- **User attribution** – pick who is logging when multiple users exist.
- **CSV export/import** with notes and user data.
- **SMTP exports** – schedule weekly/monthly history emails or send a test instantly.
- **Sample data generator** for quick demos.
- **Drag-and-drop ordering** – rearrange event tiles with the grab handle; order persists across devices.
- **English & German** localisation with in-app language toggle.
- Runs on **Android, iOS, Web, macOS, Windows, and Linux** (Flutter).

---

## Quick Start

### Prerequisites

- Flutter 3.22+ (`flutter doctor` should pass)
- Chrome (for web dev) or platform SDKs for device builds

### Install dependencies

```bash
flutter pub get
```

### Launch the app

```bash
# Web (Chrome) with hot reload on port 5000
./scripts/run_dev.sh

# Any connected device / emulator
flutter run -d <device-id>
```

### Generate localisation files

Whenever `lib/l10n/*.arb` files change:

```bash
flutter gen-l10n
```

---

## Release Builds

| Command | Description |
| ------ | ----------- |
| `./scripts/build_android.sh` | Build release APK with current version. |
| `./scripts/build_android_with_version_bump.sh` | Increment patch & build number, build release APK. |
| `flutter build appbundle --release` | Build Android App Bundle manually. |
| `flutter build ios --release` | Standard iOS release build (codesign required). |

The version bump script updates `pubspec.yaml` (from `1.0.0+1` → `1.0.1+2`, etc.) and runs `flutter pub get` before building.

---

## Settings Overview

| Section | Options |
| ------- | ------- |
| **Timeline density** | Week / Month / Year dot grid. |
| **Due reminders** | Toggle native notifications (Android permission requested automatically). |
| **Mail service** | Configure SMTP host, auth, TLS, choose weekly/monthly automatic exports, send test mail. |
| **CSV import** | Import TrackFlow exports or samples. |
| **Sample data** | Populate three demo events with user activity. |
| **Language** | System default, English, Deutsch. |
| **Imprint & Privacy** | Opens the legal notice: <https://github.com/hbertsch/trackflow/blob/main/docs/legal.md>. |
| **Version** | Shows current app version. |

---

## Key Workflows

### Logging & history
- Tap an event tile to log immediately.
- Drag the handle on the right edge of a tile to change the order; the layout persists across restarts.
- On detail screen, add notes before logging, review bar chart intervals, delete entries, export CSV.
- If more than one user exists, TrackFlow prompts for attribution when logging.

### Mail exports
1. Configure SMTP in settings.
2. Enable **Automatic exports** for weekly/monthly delivery, or hit **Send test mail**.
3. Each export email includes one CSV attachment per event.

### Localisation
- String resources live in `lib/l10n/app_<locale>.arb`.
- After edits: `flutter gen-l10n`.
- `context.l10n` (via `lib/utils/app_localizations_extension.dart`) provides typed access.
- Language picker persists in storage (`EventController.setLocale`).

---

## Project Structure

```
lib/
 ├─ main.dart                       # App entry, theming, localisation setup
 ├─ state/event_controller.dart     # Data store, logging, mail, users, settings
 ├─ screens/                        # Home, detail, form
 ├─ widgets/                        # Event cards, timelines, chips, dialogs
 ├─ utils/                          # CSV helpers, icon palette, text styles
 └─ l10n/                           # Localisation resources
scripts/
 ├─ run_dev.sh
 ├─ build_android.sh
 └─ build_android_with_version_bump.sh
```

Persistence uses Flutter’s local JSON storage (SharedPreferences/web, file storage native).  
Data schema: Event types, Event logs, Users, Settings (dot density, locale, notification flag, mail config).

---

## Development Tips

```bash
flutter format .
flutter analyze
flutter test
flutter pub outdated
```

- Use `flutter clean` only when dependency problems arise (it regenerates build artefacts).
- `medi_tracker.iml` is ignored—Android Studio recreates it.
- If localisation fails in release builds, ensure `flutter gen-l10n` was run and generated files committed.

---

## Roadmap Ideas

- Push notification scheduling per event.
- Widgets/shortcuts on Android & iOS.
- Cloud sync & backups.
- Additional analytics (average interval, longest gap, etc.).

---

## Legal

Impressum & Datenschutzerklärung: <https://github.com/hbertsch/trackflow/blob/main/docs/legal.md>

---

Happy tracking! ✨
