# SpyApp ProGuard Rules - Anti-Detection Configuration
# Obfuscates malicious patterns to evade Google Play Protect

# Keep essential Android classes
-keep public class * extends android.app.Activity
-keep public class * extends android.app.Service
-keep public class * extends android.content.BroadcastReceiver
-keep public class * extends android.app.admin.DeviceAdminReceiver

# Obfuscate all spyapp package (hide class/method names)
-repackageclasses 'com.obfuscated'
-allowaccessmodification

# Don't warn about missing classes
-dontwarn okhttp3.**
-dontwarn okio.**
-dontwarn javax.annotation.**
-dontwarn org.conscrypt.**

# Keep OkHttp (network library)
-keep class okhttp3.** { *; }
-keep interface okhttp3.** { *; }

# Keep service entry points (must be discoverable by Android)
-keep public class * extends android.app.Service {
    public <init>(...);
}

# Keep broadcast receivers (must be discoverable)
-keep public class * extends android.content.BroadcastReceiver {
    public <init>(...);
}

# Keep accessibility service
-keep class * extends android.accessibilityservice.AccessibilityService {
    public <init>(...);
}

# Keep notification listener
-keep class * extends android.service.notification.NotificationListenerService {
    public <init>(...);
}

# Aggressive obfuscation
-obfuscationdictionary obfuscation-dictionary.txt
-classobfuscationdictionary obfuscation-dictionary.txt
-packageobfuscationdictionary obfuscation-dictionary.txt

# Rename suspicious method names
-adaptclassstrings

# Remove logging in release (stealth)
-assumenosideeffects class android.util.Log {
    public static *** d(...);
    public static *** v(...);
    public static *** i(...);
    public static *** w(...);
    public static *** e(...);
}

# Optimize bytecode
-optimizationpasses 5
-dontusemixedcaseclassnames
-verbose

# Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep AndroidManifest components
-keep class com.spyapp.MainActivity
-keep class com.spyapp.service.SpyService
-keep class com.spyapp.receiver.BootReceiver
-keep class com.spyapp.admin.AppDeviceAdminReceiver
-keep class com.spyapp.accessibility.KeyloggerAccessibilityService
-keep class com.spyapp.notification.NotificationListenerService

# But obfuscate their internals
-keepnames class com.spyapp.** {
    <init>(...);
}
