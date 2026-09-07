#!/bin/bash

# Direct service starter (bypasses broken MainActivity)

echo "🚀 Starting SpyService directly..."

# Try to start service via broadcast to BootReceiver
adb shell am broadcast -a android.intent.action.BOOT_COMPLETED -p com.spyapp 2>/dev/null

# Wait a moment
sleep 3

# Check if running
if adb shell dumpsys activity services | grep -q "SpyService"; then
    echo "✅ SpyService is RUNNING!"
    echo ""
    echo "Monitor logs:"
    echo "  adb logcat -s SpyService GpsCollector"
else
    echo "❌ Service failed to start"
    echo ""
    echo "The app needs to be launched manually first."
    echo "Tap the app icon on your phone, even if it shows error."
    echo "This will allow BootReceiver to work on next reboot."
fi
