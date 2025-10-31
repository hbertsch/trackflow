# SinceThen - Development Guide

This guide contains all the commands and instructions needed to develop, build, and deploy the SinceThen Flutter application.

## Prerequisites

- Flutter SDK (installed via Homebrew: `brew install --cask flutter`)
- Chrome browser (for web development)
- Android Studio (for Android development)
- Xcode (for iOS development - macOS only)

## Getting Started

### 1. Install Dependencies

```bash
cd /path/to/medi-tracker
flutter pub get
```

### 2. Check Flutter Installation

```bash
flutter doctor
```

This will show you what's installed and what might be missing for different platforms.

## Running the App Locally

### Web Development (Recommended for debugging)

```bash
# Run in Chrome browser
flutter run -d chrome

# Run with hot reload enabled (default)
flutter run -d chrome --hot

# Run in debug mode with verbose logging
flutter run -d chrome --debug --verbose
```

### Mobile Simulators

```bash
# List available devices
flutter devices

# Run on iOS Simulator (macOS only)
flutter run -d "iPhone 15 Pro"

# Run on Android Emulator
flutter run -d android
```

### Physical Devices

```bash
# Run on connected Android device
flutter run -d <device-id>

# Run on connected iOS device (requires developer account)
flutter run -d <device-id>
```

## Interactive Console Commands

When the app is running (`flutter run`), you can use these interactive commands in the terminal:

| Command | Description |
|---------|-------------|
| `r` | Hot reload - Apply code changes without restarting |
| `R` | Hot restart - Restart the app completely |
| `h` | Show help - List all available commands |
| `d` | Detach - Stop flutter run but keep app running |
| `c` | Clear screen - Clear the terminal output |
| `q` | Quit - Stop the app and flutter run |
| `w` | Print widget hierarchy (debug mode only) |
| `t` | Print render tree (debug mode only) |
| `L` | Dump layer tree (debug mode only) |
| `S` | Dump accessibility tree (debug mode only) |
| `U` | Dump semantics tree (debug mode only) |
| `i` | Toggle widget inspector |
| `p` | Toggle debug painting |
| `I` | Toggle platform override |
| `o` | Simulate different operating systems |
| `b` | Toggle platform brightness |
| `P` | Toggle performance overlay |
| `a` | Toggle timeline events for all widget build methods |
| `M` | Write SkSL shaders to a file |

## Building for Production

### Android APK

```bash
# Build debug APK
flutter build apk --debug

# Build release APK
flutter build apk --release

# Build APK for specific architecture
flutter build apk --target-platform android-arm64 --release

# Build app bundle (recommended for Play Store)
flutter build appbundle --release
```

### Android Setup Requirements

1. **Install Android Studio**
   ```bash
   # Install via Homebrew
   brew install --cask android-studio
   ```

2. **Configure Flutter Android SDK**
   ```bash
   # Set Android SDK path
   flutter config --android-sdk ~/Library/Android/sdk
   ```

3. **Accept Android licenses**
   ```bash
   flutter doctor --android-licenses
   ```

4. **Add environment variables to ~/.zshrc**
   ```bash
   export ANDROID_HOME=~/Library/Android/sdk
   export PATH=$PATH:$ANDROID_HOME/platform-tools:$ANDROID_HOME/cmdline-tools/latest/bin
   ```

5. **Set up Android device/emulator**
   - Enable Developer Options on physical device
   - Enable USB Debugging
   - Or create an Android Virtual Device (AVD) in Android Studio

### iOS (macOS only)

```bash
# Build for iOS Simulator
flutter build ios --simulator --debug

# Build for iOS device (requires Apple Developer account)
flutter build ios --release

# Build iOS app archive
flutter build ipa --release
```

### Web

```bash
# Build for web
flutter build web --release

# Build with specific renderer
flutter build web --web-renderer canvaskit --release
flutter build web --web-renderer html --release
```

### Desktop

```bash
# Build for macOS
flutter build macos --release

# Build for Windows (Windows only)
flutter build windows --release

# Build for Linux (Linux only)
flutter build linux --release
```

## Development Workflow

### 1. Daily Development

```bash
# Start development session
cd /path/to/medi-tracker
flutter pub get
flutter run -d chrome

# Or use the development script
./scripts/run_dev.sh
./scripts/run_dev.sh -d android
./scripts/run_dev.sh -d chrome -p 8080

# Make changes to code
# Press 'r' for hot reload
# Press 'R' for hot restart if needed
```

### 2. Building for Production

```bash
# Use the enhanced build script
./scripts/build_android.sh                    # Release APK
./scripts/build_android.sh --type debug       # Debug APK  
./scripts/build_android.sh --output appbundle # Release App Bundle
./scripts/build_android.sh --clean --verbose  # Clean, verbose build

# Manual Flutter commands
flutter build apk --release
flutter build appbundle --release
```

### 2. Testing

```bash
# Run all tests
flutter test

# Run tests with coverage
flutter test --coverage

# Run widget tests only
flutter test test/widget_test.dart

# Run integration tests
flutter drive --target=test_driver/app.dart
```

### 3. Code Quality

```bash
# Analyze code for issues
flutter analyze

# Format code
flutter format .

# Check for outdated dependencies
flutter pub outdated

# Update dependencies
flutter pub upgrade
```

## Platform-Specific Notes

### Web Limitations

- File system access is limited (affects `path_provider` plugin)
- Some native plugins may not work
- Use `kIsWeb` to conditionally handle web-specific code

### Android Permissions

Add required permissions to `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
```

### iOS Permissions

Add required permissions to `ios/Runner/Info.plist`:

```xml
<key>NSDocumentsFolderUsageDescription</key>
<string>This app needs access to documents folder to save data.</string>
```

## Troubleshooting

### Common Issues

1. **"No devices found"**
   ```bash
   flutter devices
   # Make sure simulators are running or devices are connected
   ```

2. **"Plugin not found" errors**
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

3. **Build errors**
   ```bash
   flutter clean
   flutter pub get
   flutter pub upgrade
   ```

4. **Android license issues**
   ```bash
   flutter doctor --android-licenses
   ```

### Performance Debugging

```bash
# Enable performance overlay
# Press 'P' in interactive console

# Profile app performance
flutter run --profile

# Trace performance
flutter run --trace-startup --profile
```

## Useful Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Flutter DevTools](https://docs.flutter.dev/development/tools/devtools/overview)
- [Flutter Inspector](https://docs.flutter.dev/development/tools/devtools/inspector)
- [Hot Reload](https://docs.flutter.dev/development/tools/hot-reload)

## Environment Variables

You can set these environment variables for development:

```bash
# Disable analytics
export FLUTTER_DISABLE_ANALYTICS=true

# Enable verbose logging
export FLUTTER_VERBOSE=true

# Set custom Android SDK path
export ANDROID_SDK_ROOT=/path/to/android-sdk
```

---

Happy coding! 🚀
