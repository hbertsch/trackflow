#!/bin/bash

# Build, Install, and Debug Script for Medi Tracker
# This script builds the APK, installs it on connected device, and starts log monitoring

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🔨 Medi Tracker - Build, Install & Debug${NC}"
echo "=============================================="

# Check if we're in the right directory
if [ ! -f "../pubspec.yaml" ]; then
    echo -e "${RED}❌ Error: pubspec.yaml not found. Please run this script from the scripts directory.${NC}"
    exit 1
fi

# Check if device is connected
echo -e "${YELLOW}📱 Checking connected devices...${NC}"
if ! adb devices | grep -q "device$"; then
    echo -e "${RED}❌ No Android device connected. Please connect a device and enable USB debugging.${NC}"
    exit 1
fi

DEVICE_NAME=$(adb devices | grep "device$" | head -1 | cut -f1)
echo -e "${GREEN}✅ Device connected: ${DEVICE_NAME}${NC}"

# Navigate to project root
cd ..

# Clean previous builds
echo -e "${YELLOW}🧹 Cleaning previous builds...${NC}"
flutter clean > /dev/null 2>&1

# Get dependencies
echo -e "${YELLOW}📦 Getting dependencies...${NC}"
flutter pub get > /dev/null 2>&1

# Build APK
echo -e "${YELLOW}🔨 Building APK...${NC}"
flutter build apk --debug

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Build failed!${NC}"
    exit 1
fi

echo -e "${GREEN}✅ APK built successfully${NC}"

# Install APK
echo -e "${YELLOW}📲 Installing APK on device...${NC}"
adb install -r build/app/outputs/flutter-apk/app-debug.apk

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Installation failed!${NC}"
    exit 1
fi

echo -e "${GREEN}✅ APK installed successfully${NC}"

# Launch the app
echo -e "${YELLOW}🚀 Launching app...${NC}"
adb shell am start -n com.example.medi_tracker/com.example.medi_tracker.MainActivity

# Wait a moment for app to start
sleep 2

# Start log monitoring
echo -e "${BLUE}📋 Starting log monitoring...${NC}"
echo -e "${YELLOW}Press Ctrl+C to stop monitoring${NC}"
echo "=============================================="

# Get the app PID for filtering
APP_PID=$(adb shell ps | grep com.example.medi_tracker | awk '{print $2}' | head -1)

if [ -n "$APP_PID" ]; then
    echo -e "${GREEN}📱 App running with PID: ${APP_PID}${NC}"
    echo "=============================================="
    # Filter logs by PID and include notification-related logs
    adb logcat --pid=$APP_PID -v time | grep -E "(flutter|NotificationManager|scheduling|notification|due|alarm|permission|🔔|📅|⏰|🎯)"
else
    echo -e "${YELLOW}⚠️  Could not find app PID, showing all medi_tracker logs${NC}"
    echo "=============================================="
    # Fallback to package name filtering
    adb logcat -v time | grep -E "(medi_tracker|flutter|NotificationManager|scheduling|notification|due|alarm|permission|🔔|📅|⏰|🎯)"
fi