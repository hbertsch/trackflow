#!/bin/bash

# Script to view notification-specific logs

echo "🔔 TrackFlow Notification Logs"
echo "=============================="

# Check if device is connected
if ! adb devices | grep -q "device$"; then
    echo "❌ No Android device connected. Please connect your device and enable USB debugging."
    exit 1
fi

echo "📱 Filtering for notification-related logs..."
echo "🔍 Looking for: scheduling, notification, due, alarm, permission"
echo ""

# Filter for notification-related keywords
adb logcat -v time | grep -i -E "(schedul|notification|due|alarm|permission|LocalNotification|flutter.*notification)"