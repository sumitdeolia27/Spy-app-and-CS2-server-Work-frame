# Project Requirements & Specifications

## 1. System Requirements

### 1.1 Android Client Environment
- **Minimum Android SDK**: API Level 26 (Android 8.0 Oreo)
- **Target Android SDK**: API Level 33 (Android 13 Tiramisu) / API Level 34 (Android 14)
- **Java Compatibility**: Java 11+
- **Build System**: Gradle 8.0+ with Android Gradle Plugin (AGP) 8.1+
- **Hardware Prerequisites**:
  - Front & Rear Camera modules
  - Microphone hardware
  - GPS / GNSS receiver chip
  - WiFi / Cellular data network interface

### 1.2 Command & Control (C2) Server Environment
- **Operating System**: Linux (Ubuntu 20.04+, Debian 11+), macOS, or Windows 10/11
- **Runtime Environment**: Python 3.9 through Python 3.12
- **Networking**:
  - Dedicated static IP or Dynamic DNS domain
  - Open inbound TCP port for Gateway / Dashboard (Default: `5051`)
  - Optional reverse proxy (Nginx / Caddy / Cloudflare Tunnel) for SSL/TLS termination

---

## 2. Dependencies & Libraries

### 2.1 Python Server (`requirements.txt`)
- `Flask>=2.3.0`: Lightweight WSGI web framework powering REST and dashboard endpoints.
- `Flask-SocketIO>=5.3.0`: Real-time bidirectional event-based communication between dashboard and server.
- `cryptography>=41.0.0`: Industry-standard cryptographic library providing low-level AES-GCM primitives.
- `gevent` / `eventlet` (Optional production WSGI runners).

### 2.2 Android Client Libraries
- `com.squareup.okhttp3:okhttp:4.12.0`: Modern HTTP client supporting connection pooling, transparent GZIP, and multipart uploads.
- `org.json:json`: Lightweight JSON serialization and parsing engine.
- Android Core Jetpack libraries (`androidx.core:core`, `androidx.appcompat:appcompat`).

---

## 3. Permissions Specification Matrix

The Android client incorporates specialized Android permissions mapped to individual subsystem modules:

| Permission Name | Category | Associated Collector / Module |
|---|---|---|
| `android.permission.INTERNET` | Normal | Core network egress (`C2Manager`) |
| `android.permission.ACCESS_NETWORK_STATE` | Normal | Connectivity telemetry (`DeviceInfoCollector`) |
| `android.permission.ACCESS_WIFI_STATE` | Normal | Nearby WiFi & SSID analysis (`WifiCollector`) |
| `android.permission.CHANGE_WIFI_STATE` | Normal | Network interface control (`WifiCollector`) |
| `android.permission.RECEIVE_BOOT_COMPLETED` | Normal | System boot auto-restart (`BootReceiver`) |
| `android.permission.FOREGROUND_SERVICE` | Normal | Persistent background execution (`SpyService`) |
| `android.permission.FOREGROUND_SERVICE_CAMERA` | Special (API 34+) | Background optical capture (`CameraCollector`) |
| `android.permission.FOREGROUND_SERVICE_MICROPHONE`| Special (API 34+) | Background audio capture (`MicCollector`) |
| `android.permission.FOREGROUND_SERVICE_LOCATION` | Special (API 34+) | Background GPS polling (`GpsCollector`) |
| `android.permission.FOREGROUND_SERVICE_MEDIA_PROJECTION`| Special (API 34+)| Real-time display streaming (`ScreenCaptureCollector`)|
| `android.permission.REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`| Special | Exemption from power saving and Doze modes |
| `android.permission.CAMERA` | Dangerous | Front and rear optical capture (`CameraCollector`) |
| `android.permission.RECORD_AUDIO` | Dangerous | Ambient and call recording (`MicCollector`, `CallRecordCollector`) |
| `android.permission.ACCESS_FINE_LOCATION` | Dangerous | Precise GPS satellite coordinates (`GpsCollector`) |
| `android.permission.ACCESS_COARSE_LOCATION` | Dangerous | Cell tower & WiFi triangulation (`GpsCollector`) |
| `android.permission.ACCESS_BACKGROUND_LOCATION` | Dangerous (API 29+)| Continuous location tracking when screen is off |
| `android.permission.READ_SMS` | Dangerous | SMS database harvesting (`SmsCollector`) |
| `android.permission.RECEIVE_SMS` | Dangerous | Live inbound SMS interception (`SmsCollector`) |
| `android.permission.READ_CALL_LOG` | Dangerous | Call history records (`CallLogCollector`) |
| `android.permission.READ_CONTACTS` | Dangerous | Complete address book extraction (`ContactsCollector`) |
| `android.permission.READ_PHONE_STATE` | Dangerous | Telephony state, SIM details, IMEI (`DeviceInfoCollector`) |
| `android.permission.READ_PHONE_NUMBERS` | Dangerous | Target phone number lookup (`DeviceInfoCollector`) |
| `android.permission.READ_EXTERNAL_STORAGE` | Dangerous | Media and file harvesting (`FileCollector`) |
| `android.permission.WRITE_EXTERNAL_STORAGE` | Dangerous | Local storage staging cache |
| `android.permission.BIND_ACCESSIBILITY_SERVICE` | Privileged | Keylogging & UI inspection (`KeyloggerAccessibilityService`) |
| `android.permission.BIND_NOTIFICATION_LISTENER_SERVICE`| Privileged | Live notifications intercept (`NotificationListenerService`)|
| `android.permission.BIND_DEVICE_ADMIN` | Privileged | Device management & anti-uninstall (`AppDeviceAdminReceiver`)|
