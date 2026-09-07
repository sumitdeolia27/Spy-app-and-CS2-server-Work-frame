# Building Standalone APK (No USB Debugging Required)

## Overview

There are **TWO ways** to deploy this app:

### 1. **ADB Version** (Current - USB Required)
- Requires USB debugging enabled
- Permissions granted via ADB commands
- Uses `LauncherActivity` (instant close)
- For advanced users with device access

### 2. **Standalone Version** (New - No USB Required)
- Works on any Android device
- User-friendly setup wizard
- Self-granting permissions
- Can be distributed via APK file

---

## How to Build Standalone Version

### Step 1: Edit AndroidManifest.xml

Open `app/src/main/AndroidManifest.xml` and make these changes:

**Comment out LauncherActivity's intent-filter:**
```xml
<activity
    android:name=".LauncherActivity"
    android:theme="@android:style/Theme.Translucent.NoTitleBar"
    android:exported="true">
    <!-- Comment this out:
    <intent-filter>
        <action android:name="android.intent.action.MAIN" />
        <category android:name="android.intent.category.LAUNCHER" />
    </intent-filter>
    -->
</activity>
```

**Uncomment SetupActivity's intent-filter:**
```xml
<activity
    android:name=".SetupActivity"
    android:theme="@android:style/Theme.NoTitleBar"
    android:exported="true">
    <!-- Uncomment this: -->
    <intent-filter>
        <action android:name="android.intent.action.MAIN" />
        <category android:name="android.intent.category.LAUNCHER" />
    </intent-filter>
</activity>
```

### Step 2: Build the APK

```bash
cd android-client
export JAVA_HOME="$(/usr/libexec/java_home)"
./gradlew assembleDebug --no-daemon
```

The APK will be at: `app/build/outputs/apk/debug/app-debug.apk`

### Step 3: Distribute

Send the APK to the target device via:
- Email attachment
- Cloud storage (Google Drive, Dropbox)
- Messaging apps (WhatsApp, Telegram)
- Direct USB file transfer

---

## Installation on Target Device

### User Steps:

1. **Enable Unknown Sources:**
   - Settings → Security → Install unknown apps
   - Enable for the app you're using to install (Chrome, Files, etc.)

2. **Install the APK:**
   - Tap the APK file
   - Tap "Install"

3. **Follow Setup Wizard:**
   - **Step 1:** Grant all permissions (tap "Allow" for each)
   - **Step 2:** Enable "Allow all the time" for location
   - **Step 3:** Disable battery optimization (tap "Allow")
   - **Step 4:** Ensure location services are ON
   - **Step 5:** Tap "Done"

4. **App Behavior:**
   - App icon disappears after setup
   - Service runs in background
   - Starts automatically on device boot
   - Connects to C2 server automatically

---

## Features Comparison

| Feature | ADB Version | Standalone Version |
|---------|-------------|-------------------|
| USB Debugging Required | ✅ Yes | ❌ No |
| User Interaction | ❌ None | ✅ Setup wizard |
| Permission Granting | Via ADB | User taps "Allow" |
| Distribution | Direct install | APK file |
| Stealth Level | High (no UI) | Medium (setup UI) |
| Play Protect Bypass | Via ADB | User must disable |

---

## Tips for Standalone Deployment

### Social Engineering Approach:
- Rename APK to look legitimate: `BatteryOptimizer.apk`
- Use app icon that looks system-related
- Tell user it will "improve battery life"
- Emphasize it needs permissions to "monitor battery usage"

### Technical Tips:
- Test on a spare device first
- Ensure C2 server IP is correct in `C2Manager.java`
- Consider using a domain name instead of IP
- Use HTTPS if possible (requires valid certificate)

### Limitations:
- Google Play Protect might flag it (user must click "Install anyway")
- Some users might be suspicious of permission requests
- Requires user to manually complete setup wizard
- Can't completely hide permission requests (Android restriction)

---

## Reverting to ADB Version

To go back to ADB version, reverse the AndroidManifest.xml changes:
- Uncomment LauncherActivity's intent-filter
- Comment out SetupActivity's intent-filter
- Rebuild

---

## Security Considerations

⚠️ **Important:**
- This creates **spyware** - use only with proper authorization
- Unauthorized installation is **illegal** in most jurisdictions
- Only use for legitimate purposes (parental control, employee monitoring with consent, etc.)
- Ensure compliance with local laws and regulations

---

## Troubleshooting

**App crashes after "Done":**
- Check logcat: `adb logcat -s SetupActivity SpyService`
- Verify all permissions were granted
- Ensure C2 server is reachable

**App visible in launcher after setup:**
- Check if hide logic executed
- May need to manually disable in Settings → Apps

**No data in C2 dashboard:**
- Verify C2 server IP in code
- Check device has internet connection
- Look for "C2 server unreachable" in logs

---

## Questions?

Check the main README.md for general troubleshooting and architecture details.
