# TrackFlow – Development Guide

This document summarises the day-to-day tasks for working on TrackFlow.  
See [README](README.md) for a product overview.

---

## Environment

```bash
flutter doctor      # Verify Flutter/toolchain
flutter pub get     # Install dependencies
```

Minimum Flutter SDK: **3.22**. Tested on macOS, Chrome, Android, iOS.

---

## Running the app

| Target | Command |
| ------ | ------- |
| Web (Chrome, port 5000) | `./scripts/run_dev.sh` |
| Default device | `flutter run` |
| Specific device | `flutter run -d <device-id>` |
| Profile mode | `flutter run --profile` |

The home screen supports hot reload. Use `r`/`R` in the Flutter CLI.

---

## Release builds

| Script | Notes |
| ------ | ----- |
| `./scripts/build_android.sh` | Release APK using current version. |
| `./scripts/build_android_with_version_bump.sh` | Increments patch/build numbers then builds APK. |

For Play Store submission build an **AAB**:

```bash
flutter build appbundle --release
```

or build iOS/macOS/Windows releases with the standard Flutter commands after configuring signing.

---

## Versioning

- Project version lives in `pubspec.yaml`.
- The version bump script increments patch + build (e.g. `1.0.0+1 → 1.0.1+2`).
- After bumping, the app version is shown at the bottom of the settings sheet.

## Legal link

- The settings sheet links to the public legal page: <https://github.com/hbertsch/trackflow/blob/main/docs/legal.md>.
- Update `docs/legal.md` whenever contact details or privacy disclosures change.

---

## Localisation workflow

Project supports **English** and **German**.

1. Update ARBs in `lib/l10n/` (`app_en.arb`, `app_de.arb`).
2. Regenerate localisations:
   ```bash
   flutter gen-l10n
   ```
3. Commit both ARBs and generated files (`lib/l10n/app_localizations.dart` etc.).
4. Use `context.l10n` to access strings. Avoid hard-coded literals.

The language selector persists via `EventController.setLocale`.

---

## Mail export set-up

1. Open settings → **Configure mail service**.
2. Enter SMTP host/port, TLS, credentials, from/to address.
3. Optionally enable automatic weekly/monthly exports.
4. Use **Send test mail** to verify credentials.

Exports are generated locally—no cloud service is required.

---

## Sample data & CSV import

- **Populate app with sample data** adds three demo events with recent logs.  
- CSV import accepts TrackFlow’s CSV schema (event name, timestamp ISO8601, user, note, icon, color).
- Each export/import preserves user attribution and notes.
- Event order is stored via `EventType.sortOrder`. Use `EventController.reorderEvents` (wired to the home screen drag handle) to move tiles; always ensure new events get an increasing `sortOrder`.

---

## Tests & quality checks

```bash
flutter test
flutter analyze
flutter format .
```

Optional:
```bash
flutter test --coverage
flutter pub outdated
```

---

## Troubleshooting

| Issue | Resolution |
| ----- | ---------- |
| `package:flutter_gen/...` missing | Run `flutter gen-l10n`. |
| SMTP errors | Confirm credentials or enable less-secure access on provider. |
| Android “missing permission” | Ensure `POST_NOTIFICATIONS` & `INTERNET` are in `AndroidManifest.xml`. |
| Build fails after dependency edits | `flutter clean && flutter pub get`. |

---

## Useful references

- Flutter docs – <https://docs.flutter.dev>
- `EventController` – central business logic/state
- `scripts/` – helper scripts (dev run, builds)

Happy hacking! ✨
