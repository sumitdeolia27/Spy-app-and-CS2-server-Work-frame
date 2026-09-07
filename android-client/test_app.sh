#!/bin/bash

# Spyware Testing Script
# Tests the app for crashes and verifies all components are working

set -e

echo "🔧 SpyApp Crash Testing Script"
echo "================================"
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if device is connected
echo "📱 Checking for connected device..."
if ! adb devices | grep -q "device$"; then
    echo -e "${RED}❌ No Android device connected${NC}"
    echo "Please connect a device via USB and enable USB debugging"
    exit 1
fi
echo -e "${GREEN}✅ Device connected${NC}"
echo ""

# Get device info
DEVICE_MODEL=$(adb shell getprop ro.product.model)
ANDROID_VERSION=$(adb shell getprop ro.build.version.release)
API_LEVEL=$(adb shell getprop ro.build.version.sdk)

echo "Device: $DEVICE_MODEL"
echo "Android: $ANDROID_VERSION (API $API_LEVEL)"
echo ""

# Build the app
echo "🔨 Building APK..."
./gradlew assembleDebug

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Build failed${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Build successful${NC}"
echo ""

# Uninstall old version
echo "🗑️  Uninstalling old version..."
adb uninstall com.spyapp 2>/dev/null || echo "No previous installation found"
echo ""

# Install new APK
echo "📦 Installing new APK..."
adb install app/build/outputs/apk/debug/app-debug.apk

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Installation failed${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Installation successful${NC}"
echo ""

# Grant all permissions
echo "🔑 Granting permissions..."
adb shell pm grant com.spyapp android.permission.CAMERA
adb shell pm grant com.spyapp android.permission.RECORD_AUDIO
adb shell pm grant com.spyapp android.permission.ACCESS_FINE_LOCATION
adb shell pm grant com.spyapp android.permission.ACCESS_COARSE_LOCATION
adb shell pm grant com.spyapp android.permission.READ_SMS
adb shell pm grant com.spyapp android.permission.RECEIVE_SMS
adb shell pm grant com.spyapp android.permission.READ_CALL_LOG
adb shell pm grant com.spyapp android.permission.READ_CONTACTS
adb shell pm grant com.spyapp android.permission.READ_PHONE_STATE
adb shell pm grant com.spyapp android.permission.READ_EXTERNAL_STORAGE 2>/dev/null
adb shell pm grant com.spyapp android.permission.WRITE_EXTERNAL_STORAGE 2>/dev/null

# Grant background location for Android 10+
if [ "$API_LEVEL" -ge 29 ]; then
    echo "🌍 Granting background location (Android 10+)..."
    adb shell pm grant com.spyapp android.permission.ACCESS_BACKGROUND_LOCATION
fi

echo -e "${GREEN}✅ Permissions granted${NC}"
echo ""

# Disable battery optimization
echo "🔋 Disabling battery optimization..."
adb shell dumpsys deviceidle whitelist +com.spyapp
echo -e "${GREEN}✅ Battery optimization disabled${NC}"
echo ""

# Launch the app
echo "🚀 Launching app..."
adb shell am start -n com.spyapp/.MainActivity
sleep 2
echo ""

# Check if service is running
echo "🔍 Checking service status..."
sleep 3
SERVICE_STATUS=$(adb shell "dumpsys activity services | grep -A 5 'SpyService'")

if [ -z "$SERVICE_STATUS" ]; then
    echo -e "${RED}❌ SpyService is NOT running${NC}"
    echo ""
    echo "📋 Recent logs:"
    adb logcat -d -s SpyService:* MainActivity:* AndroidRuntime:E | tail -30
    exit 1
else
    echo -e "${GREEN}✅ SpyService is running${NC}"
fi
echo ""

# Monitor logs for crashes
echo "📊 Monitoring for crashes (30 seconds)..."
echo "Press Ctrl+C to stop"
echo ""

# Clear logcat first
adb logcat -c

# Monitor for 30 seconds
timeout 30 adb logcat -s SpyService:D GpsCollector:D CameraCollector:D MainActivity:D AndroidRuntime:E *:F | tee /tmp/spyapp_test.log &
LOGCAT_PID=$!

sleep 30

# Check for crashes in the log
if grep -q "FATAL EXCEPTION\|AndroidRuntime" /tmp/spyapp_test.log; then
    echo ""
    echo -e "${RED}❌ CRASH DETECTED${NC}"
    echo ""
    echo "Crash details:"
    grep -A 20 "FATAL EXCEPTION\|AndroidRuntime" /tmp/spyapp_test.log
    exit 1
fi

echo ""
echo -e "${GREEN}✅ No crashes detected in 30 seconds${NC}"
echo ""

# Verify collectors are running
echo "🔍 Checking collector logs..."
if grep -q "collection cycle completed\|Collection cycle completed" /tmp/spyapp_test.log; then
    echo -e "${GREEN}✅ Collection cycles are running${NC}"
else
    echo -e "${YELLOW}⚠️  No completed collection cycles detected yet (this is normal if C2 server is unreachable)${NC}"
fi

if grep -q "Location transmitted\|GPS collector completed" /tmp/spyapp_test.log; then
    echo -e "${GREEN}✅ GPS collector is working${NC}"
else
    echo -e "${YELLOW}⚠️  GPS collector not confirmed (may need location enabled)${NC}"
fi

echo ""
echo "================================"
echo "📊 Test Summary"
echo "================================"
echo -e "Build:        ${GREEN}PASS${NC}"
echo -e "Install:      ${GREEN}PASS${NC}"
echo -e "Service:      ${GREEN}RUNNING${NC}"

if grep -q "FATAL EXCEPTION" /tmp/spyapp_test.log; then
    echo -e "Stability:    ${RED}FAIL (Crashes detected)${NC}"
    exit 1
else
    echo -e "Stability:    ${GREEN}PASS (No crashes)${NC}"
fi

echo ""
echo "💡 Tips:"
echo "  - Full logs saved to: /tmp/spyapp_test.log"
echo "  - View live logs: adb logcat -s SpyService GpsCollector"
echo "  - Check service: adb shell dumpsys activity services com.spyapp"
echo "  - View all permissions: adb shell dumpsys package com.spyapp | grep permission"
echo ""
echo -e "${GREEN}✅ Testing complete!${NC}"
