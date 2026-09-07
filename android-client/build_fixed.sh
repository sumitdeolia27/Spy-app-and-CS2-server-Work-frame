#!/bin/bash

# Set Java home
export JAVA_HOME="$(/usr/libexec/java_home)"
export PATH="$JAVA_HOME/bin:$PATH"

echo "Using Java: $JAVA_HOME"
java -version

# Clean build
echo ""
echo "🧹 Cleaning..."
rm -rf app/build
rm -rf build
rm -rf .gradle

# Build debug APK
echo ""
echo "🔨 Building debug APK..."
./gradlew assembleDebug --stacktrace

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Build successful!"
    echo "APK location: app/build/outputs/apk/debug/app-debug.apk"
else
    echo ""
    echo "❌ Build failed!"
    exit 1
fi
