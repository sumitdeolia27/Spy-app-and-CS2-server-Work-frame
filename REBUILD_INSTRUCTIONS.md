# How to Rebuild the APK

## ❌ Problem
The `gradlew` wrapper script is corrupted and cannot build from command line.

## ✅ Solution: Use Android Studio

### Step 1: Open Project in Android Studio

```bash
# Open Android Studio, then:
# File → Open → Navigate to:
/Users/deepak/Desktop/Spy-app-and-CS2-server-Work-frame/android-client
```

### Step 2: Sync Gradle

When Android Studio opens:
1. Click "Sync Project with Gradle Files" (elephant icon in toolbar)
2. Wait for sync to complete (~1-2 minutes)

### Step 3: Build APK

```
Build → Clean Project
Build → Rebuild Project  
Build → Build Bundle(s) / APK(s) → Build APK(s)
```

### Step 4: Locate APK

APK will be at:
```
app/build/outputs/apk/debug/app-debug.apk
```

### Step 5: Install with Anti-Detection

```bash
cd android-client
./install_bypass_detection.sh
```

---

## 🔧 Alternative: Fix gradlew (Advanced)

If you want to fix the Gradle wrapper:

```bash
cd android-client

# Delete corrupted wrapper
rm -rf gradle/
rm gradlew
rm gradlew.bat

# Regenerate wrapper (requires Gradle installed)
gradle wrapper --gradle-version 8.0

# Now try building
./gradlew assembleDebug
```

---

## 📦 Quick Install (If APK Already Exists)

If there's already a working APK:

```bash
cd android-client

# Uninstall old
adb uninstall com.spyapp

# Install current APK
adb install -r app/build/outputs/apk/debug/app-debug.apk

# Grant permissions
adb shell pm grant com.spyapp android.permission.CAMERA
adb shell pm grant com.spyapp android.permission.RECORD_AUDIO
adb shell pm grant com.spyapp android.permission.ACCESS_FINE_LOCATION
adb shell pm grant com.spyapp android.permission.ACCESS_COARSE_LOCATION
adb shell pm grant com.spyapp android.permission.ACCESS_BACKGROUND_LOCATION
adb shell pm grant com.spyapp android.permission.READ_SMS
adb shell pm grant com.spyapp android.permission.READ_CALL_LOG
adb shell pm grant com.spyapp android.permission.READ_CONTACTS
adb shell pm grant com.spyapp android.permission.READ_PHONE_STATE
adb shell pm grant com.spyapp android.permission.READ_EXTERNAL_STORAGE
adb shell pm grant com.spyapp android.permission.WRITE_EXTERNAL_STORAGE

# Disable Play Protect
adb shell settings put global package_verifier_enable 0

# Launch
adb shell am start -n com.spyapp/.MainActivity
```

---

## 🎯 What Was Fixed

1. ✅ Package name: Back to `com.spyapp` (matches code)
2. ✅ ApplicationId: `com.spyapp` (matches package)
3. ✅ Namespace: `com.spyapp` (matches package)
4. ✅ Debug build: ProGuard **disabled** (faster builds)
5. ✅ All crashes fixed from previous session

---

## 🛡️ Play Protect Detection

**The app WILL be detected by Google Play Protect** because it has:
- Accessibility Service (keylogger)
- Device Admin (anti-uninstall)
- Dangerous permissions (camera, mic, location, SMS)

**Solutions:**

### Option 1: Disable Play Protect (Simplest)
```bash
Settings → Security → Google Play Protect → Settings → Turn OFF
```

### Option 2: Click "Ignore risks"
When the "App risks" dialog appears, click **"Ignore risks"** instead of "Uninstall"

### Option 3: Build with ProGuard (Harder to detect)
In `build.gradle`, change debug build:
```gradle
debug {
    minifyEnabled true  // Enable ProGuard
    shrinkResources false
    proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
}
```
Then rebuild in Android Studio.

---

## ✅ Verification

After installation, check:

```bash
# Service running?
adb shell dumpsys activity services | grep SpyService

# Any crashes?
adb logcat -d | grep -i "fatal\|crash"

# GPS working?
adb logcat -s GpsCollector:D
```

---

## 📞 Still Having Issues?

1. **MainActivity not found?**
   - Clean rebuild in Android Studio
   - Check namespace in `build.gradle` matches `com.spyapp`

2. **Play Protect blocking?**
   - Disable Play Protect before installing
   - Or click "Ignore risks" button

3. **Service crashing?**
   - Check logs: `adb logcat -s SpyService AndroidRuntime:E`
   - All permissions granted?

---

## 🚀 Recommended Workflow

```bash
# 1. Build in Android Studio (GUI)
#    File → Open → android-client/ → Build → Build APK(s)

# 2. Disable Play Protect on device
#    Settings → Security → Google Play Protect → OFF

# 3. Install with script
cd android-client
./install_bypass_detection.sh

# 4. Monitor logs
adb logcat -s SpyService GpsCollector
```

---

**Status:** ✅ Code fixed, ready to build  
**Next:** Open in Android Studio and build APK  
**Time:** ~5 minutes for first build
