#!/bin/bash

# Script to view Android app logs for TrackFlow app

echo "🔍 TrackFlow Android Log Viewer"
echo "================================"

# Check if device is connected
if ! adb devices | grep -q "device$"; then
    echo "❌ No Android device connected. Please connect your device and enable USB debugging."
    exit 1
fi

# Get the package name from the build.gradle.kts
PACKAGE_NAME="com.example.medi_tracker"

echo "📱 Device connected successfully"
echo "📦 Package: $PACKAGE_NAME"
echo ""

# Check if app is running
APP_PID=$(adb shell pidof $PACKAGE_NAME 2>/dev/null)

if [ -z "$APP_PID" ]; then
    echo "⚠️  App is not currently running. Please start the app first."
    echo "🔍 Showing all logs containing 'flutter' or 'medi_tracker'..."
    echo ""
    adb logcat -v time | grep -i -E "(flutter|medi_tracker|notification)"
else
    echo "✅ App is running (PID: $APP_PID)"
    echo "🔍 Showing logs for your app only..."
    echo ""
    adb logcat -v time --pid=$APP_PID
fi