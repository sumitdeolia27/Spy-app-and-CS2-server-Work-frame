#!/bin/bash

# APK Signing Script for Anti-Detection

echo "🔐 APK Signing Script"
echo "===================="
echo ""

KEYSTORE="spyapp.keystore"
ALIAS="spyapp"
PASSWORD="spyapp123"

# Check if keystore exists
if [ ! -f "$KEYSTORE" ]; then
    echo "Creating keystore..."
    keytool -genkey -v \
        -keystore "$KEYSTORE" \
        -alias "$ALIAS" \
        -keyalg RSA \
        -keysize 2048 \
        -validity 10000 \
        -storepass "$PASSWORD" \
        -keypass "$PASSWORD" \
        -dname "CN=Android, OU=System, O=Android, L=Mountain View, ST=California, C=US"
    echo "✅ Keystore created"
fi

# Find unsigned APK
UNSIGNED_APK="app/build/outputs/apk/release/app-release-unsigned.apk"
SIGNED_APK="app/build/outputs/apk/release/app-release-signed.apk"

if [ ! -f "$UNSIGNED_APK" ]; then
    echo "❌ No unsigned APK found. Build first with: ./gradlew assembleRelease"
    exit 1
fi

# Sign APK
echo "Signing APK..."
jarsigner -verbose \
    -sigalg SHA256withRSA \
    -digestalg SHA-256 \
    -keystore "$KEYSTORE" \
    -storepass "$PASSWORD" \
    -keypass "$PASSWORD" \
    "$UNSIGNED_APK" \
    "$ALIAS"

# Verify signature
echo ""
echo "Verifying signature..."
jarsigner -verify -verbose -certs "$UNSIGNED_APK"

# Align APK (optimize)
echo ""
echo "Aligning APK..."
zipalign -v 4 "$UNSIGNED_APK" "$SIGNED_APK"

echo ""
echo "✅ Signed APK ready: $SIGNED_APK"
echo ""
echo "Install with: adb install -r $SIGNED_APK"
