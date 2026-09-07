#!/bin/bash

# Build standalone APK with user-friendly setup flow
# This version can be installed on any device without USB debugging

echo "🔨 Building Standalone APK (No ADB Required)"
echo "=============================================="
echo ""

# Set JAVA_HOME
export JAVA_HOME="$(/usr/libexec/java_home)"

# Backup current manifest
cp app/src/main/AndroidManifest.xml app/src/main/AndroidManifest.xml.backup

# Update manifest to use SetupActivity as launcher
echo "📝 Updating manifest to use SetupActivity..."
# Replace LauncherActivity with SetupActivity in the LAUNCHER intent-filter section only
sed -i.tmp '/<activity/,/<\/activity>/ {
    /<action android:name="android.intent.action.MAIN"/,/<\/activity>/ {
        s/android:name="\.LauncherActivity"/android:name=".SetupActivity"/
    }
}' app/src/main/AndroidManifest.xml
rm -f app/src/main/AndroidManifest.xml.tmp

echo ""

# Clean and build
echo "🧹 Cleaning previous builds..."
./gradlew clean --no-daemon --quiet

echo ""
echo "🔧 Building standalone APK..."
./gradlew assembleDebug --no-daemon

BUILD_STATUS=$?

# Restore original manifest
mv app/src/main/AndroidManifest.xml.backup app/src/main/AndroidManifest.xml

if [ $BUILD_STATUS -eq 0 ]; then
    # Rename the APK to indicate it's standalone version
    cp app/build/outputs/apk/debug/app-debug.apk app/build/outputs/apk/debug/app-standalone.apk
    
    echo ""
    echo "=============================================="
    echo "✅ Standalone APK built successfully!"
    echo "=============================================="
    echo ""
    echo "📦 Location: app/build/outputs/apk/debug/app-standalone.apk"
    echo ""
    echo "📲 Installation Instructions:"
    echo "   1. Copy APK to target device (via email, cloud, etc.)"
    echo "   2. Enable 'Install from Unknown Sources' on device"
    echo "   3. Open APK and install"
    echo "   4. Follow setup wizard (grants all permissions)"
    echo "   5. App will hide and run in background"
    echo ""
    echo "✨ Features:"
    echo "   - User-friendly setup wizard"
    echo "   - Auto permission granting"
    echo "   - Background location access"
    echo "   - Battery optimization disabled"
    echo "   - Auto-hides after setup"
    echo "   - Works without USB debugging"
    echo ""
else
    echo ""
    echo "❌ Build failed!"
    exit 1
fi
