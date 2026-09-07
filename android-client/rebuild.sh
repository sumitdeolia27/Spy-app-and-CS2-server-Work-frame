#!/bin/bash

# Simple rebuild script for macOS

echo "🔧 Rebuilding SpyApp..."
echo ""

# Set Java home
export JAVA_HOME="$(/usr/libexec/java_home 2>/dev/null)"

if [ -z "$JAVA_HOME" ]; then
    echo "❌ Java not found. Install Java 11 or higher."
    exit 1
fi

echo "Using Java: $JAVA_HOME"
echo ""

# Clean old builds
echo "🧹 Cleaning old builds..."
rm -rf app/build/outputs/apk/
rm -rf app/build/intermediates/
rm -rf .gradle/

# Make gradlew executable
chmod +x gradlew

# Build debug APK (without ProGuard for faster builds)
echo ""
echo "🔨 Building debug APK..."
./gradlew assembleDebug --no-daemon --warning-mode all 2>&1 | grep -v "Daemon will be stopped" || true

# Check if build succeeded
if [ -f "app/build/outputs/apk/debug/app-debug.apk" ]; then
    echo ""
    echo "✅ Build successful!"
    echo ""
    echo "📦 APK location:"
    ls -lh app/build/outputs/apk/debug/app-debug.apk
    echo ""
    echo "🚀 To install:"
    echo "   ./install_bypass_detection.sh"
    echo ""
    echo "   OR manually:"
    echo "   adb install -r app/build/outputs/apk/debug/app-debug.apk"
else
    echo ""
    echo "❌ Build failed!"
    echo ""
    echo "Try manually:"
    echo "1. Open android-client/ folder in Android Studio"
    echo "2. Build → Make Project"
    echo "3. Build → Build Bundle(s) / APK(s) → Build APK(s)"
    exit 1
fi
