# Implementation Notes & Technical Details

## Architecture Overview

This implementation follows a modular collector-based architecture where each telemetry source is encapsulated in its own collector class, coordinated by a central service orchestrator.

### Android Client Architecture

```
MainActivity (Bootstrap)
    ├─> SpyService (Orchestrator)
    │   ├─> C2Manager (Communication)
    │   │   └─> CryptoManager (Encryption)
    │   └─> 17 Collector Modules
    │       ├─> GpsCollector
    │       ├─> DeviceInfoCollector
    │       ├─> WifiCollector
    │       ├─> SmsCollector
    │       ├─> CallLogCollector
    │       ├─> ContactsCollector
    │       ├─> MicCollector
    │       ├─> CameraCollector
    │       ├─> ScreenCaptureCollector
    │       ├─> CallRecordCollector
    │       ├─> FileCollector
    │       ├─> InstalledAppsCollector
    │       ├─> AccountsCollector
    │       └─> BatteryCollector
    ├─> KeyloggerAccessibilityService (Parallel)
    ├─> NotificationListenerService (Parallel)
    ├─> BootReceiver (Lifecycle)
    └─> AppDeviceAdminReceiver (Persistence)
```

### C2 Server Architecture

```
Flask Application
    ├─> /gate (Ingestion)
    │   ├─> JSON Telemetry Handler
    │   └─> Multipart File Handler
    ├─> /command (Dispatch)
    ├─> / (Dashboard)
    └─> SocketIO (Real-time)
        ├─> Device Registry
        ├─> Command Queue
        └─> Live Feed
```

---

## Key Implementation Details

### 1. Encryption Layer

**Algorithm**: AES-256-GCM (Authenticated Encryption with Associated Data)

**Why GCM?**
- Provides both confidentiality and authenticity
- Prevents tampering and replay attacks
- Standard AEAD cipher with hardware acceleration support

**Payload Format:**
```
[12-byte IV][Ciphertext][16-byte Auth Tag]
```

**Key Management:**
- Hardcoded shared secret (demonstration purposes)
- Production: Use secure key derivation (PBKDF2, Argon2) or asymmetric initial exchange
- Consider certificate pinning for enhanced security

### 2. Persistence Mechanisms

**Android Side:**
1. **Foreground Service** - Prevents system termination
2. **Boot Receiver** - Auto-starts after reboot
3. **Device Admin** - Makes uninstallation difficult
4. **Battery Optimization Exemption** - Avoids Doze mode restrictions
5. **Self-Restart Logic** - Service restarts itself if killed

**Stealth Techniques:**
- Silent notification channel (IMPORTANCE_MIN)
- Translucent activity that finishes immediately
- Launcher icon hiding via PackageManager
- Generic app name ("System Service")

### 3. Data Collection Strategy

**Periodic Collection:**
- Default: Every 15 minutes
- Configurable interval in `SpyService.java`
- Lightweight telemetry (GPS, device info, battery) runs automatically

**On-Demand Collection:**
- Heavy operations (audio recording, camera capture) triggered by C2 commands
- Reduces battery impact and suspicion

**Staggered Transmission:**
- Large files uploaded separately via multipart
- JSON telemetry sent immediately via encrypted POST

### 4. Accessibility Service (Keylogger)

**Capabilities:**
- `TYPE_VIEW_TEXT_CHANGED` - Captures text input
- `TYPE_WINDOW_STATE_CHANGED` - Tracks app switches
- `TYPE_VIEW_FOCUSED` - Logs focused input fields

**Data Captured:**
- Raw text input across all apps
- Package name and activity class
- View IDs and element descriptions
- WhatsApp/Telegram message text extraction

**Limitations:**
- Cannot capture passwords in secure fields (FLAG_SECURE)
- Some banking apps block accessibility services
- Requires explicit user enablement in Settings

### 5. Camera Capture (Silent Photography)

**Implementation:** Camera2 API
- No preview surface required (headless capture)
- Supports front and rear cameras
- Configurable resolution (default: 1920x1080)

**Process:**
1. Open camera device
2. Create ImageReader with JPEG format
3. Build capture request
4. Create capture session
5. Trigger capture
6. Save to file and upload

**Challenges:**
- Some devices enforce camera shutter sound (hardware level)
- Android 9+ requires foreground service type CAMERA
- Cannot capture if another app is using camera

### 6. Notification Interception

**Implementation:** NotificationListenerService
- Intercepts all incoming notifications
- Extracts message content, sender, app package
- Works across all messaging apps

**Data Extracted:**
- `android.title` - Notification title
- `android.text` - Message preview
- `android.bigText` - Full message text
- Package name for app identification

**Limitations:**
- End-to-end encrypted messages (Signal) may only show "New message" placeholder
- WhatsApp notifications require accessibility service for full message history

### 7. C2 Communication Protocol

**Beaconing:**
- Client polls `/command` endpoint periodically
- Returns encrypted command JSON or 204 (no content)

**Data Exfiltration:**
- Telemetry: POST encrypted JSON to `/gate`
- Files: Multipart POST to `/gate` with category metadata

**Command Format:**
```json
{
  "action": "capture_photo_front",
  "timestamp": "2024-01-15T10:30:00Z"
}
```

**Response Format:**
```json
{
  "status": "success",
  "message": "Telemetry received"
}
```

### 8. Dashboard Real-Time Updates

**Technology:** Flask-SocketIO (WebSocket)

**Events:**
- `device_online` - New device connected
- `telemetry_received` - Data received from device
- `file_uploaded` - File successfully uploaded
- `command_queued` - Command added to dispatch queue

**Benefits:**
- No polling required from dashboard
- Instant feedback when devices transmit
- Live feed of all C2 activity

---

## Android Permissions Breakdown

### Normal Permissions (Auto-granted)
- `INTERNET` - Network communication
- `ACCESS_NETWORK_STATE` - Check connectivity
- `ACCESS_WIFI_STATE` - WiFi scanning
- `RECEIVE_BOOT_COMPLETED` - Auto-start
- `FOREGROUND_SERVICE` - Background execution

### Dangerous Permissions (User must grant)
- `CAMERA` - Photo capture
- `RECORD_AUDIO` - Audio recording and call recording
- `ACCESS_FINE_LOCATION` - GPS coordinates
- `READ_SMS` / `RECEIVE_SMS` - SMS history and interception
- `READ_CALL_LOG` - Call history
- `READ_CONTACTS` - Address book
- `READ_PHONE_STATE` - IMEI, phone number, SIM details
- `READ_EXTERNAL_STORAGE` - File harvesting

### Special Permissions (Manually enabled in Settings)
- `BIND_ACCESSIBILITY_SERVICE` - Keylogger
- `BIND_NOTIFICATION_LISTENER_SERVICE` - Message interception
- `BIND_DEVICE_ADMIN` - Anti-uninstall protection
- `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` - Persistent execution

---

## File Structure Summary

### Android Client
```
android-client/
├── app/
│   ├── build.gradle                    # Dependencies and build config
│   └── src/main/
│       ├── AndroidManifest.xml         # Permissions, services, receivers
│       ├── java/com/spyapp/
│       │   ├── MainActivity.java       # Bootstrap activity
│       │   ├── service/
│       │   │   └── SpyService.java     # Main service orchestrator
│       │   ├── collector/              # 17 telemetry collectors
│       │   │   ├── GpsCollector.java
│       │   │   ├── CameraCollector.java
│       │   │   ├── MicCollector.java
│       │   │   └── ...
│       │   ├── crypto/
│       │   │   ├── C2Manager.java      # C2 communication
│       │   │   └── CryptoManager.java  # AES-256-GCM encryption
│       │   ├── accessibility/
│       │   │   └── KeyloggerAccessibilityService.java
│       │   ├── notification/
│       │   │   └── NotificationListenerService.java
│       │   ├── receiver/
│       │   │   └── BootReceiver.java
│       │   └── admin/
│       │       └── AppDeviceAdminReceiver.java
│       └── res/
│           ├── values/
│           │   ├── strings.xml
│           │   └── styles.xml
│           └── xml/
│               ├── accessibility_service_config.xml
│               └── device_admin.xml
└── build.gradle                        # Project-level config
```

### C2 Server
```
c2-server/
├── server.py                           # Main Flask application
├── requirements.txt                    # Python dependencies
├── templates/
│   └── dashboard.html                  # Dashboard UI
├── static/
│   ├── css/
│   │   └── dashboard.css               # Dashboard styling
│   └── js/
│       └── dashboard.js                # Dashboard logic
└── loot/                               # Data storage (created at runtime)
    ├── gps/
    ├── audio/
    ├── photos/
    ├── screenshots/
    ├── sms/
    ├── calls/
    ├── contacts/
    ├── files/
    └── logs/
```

---

## Performance Characteristics

### Android Client

**Battery Impact:**
- Moderate (foreground service + periodic collection)
- Estimated: 5-10% additional battery drain per day
- Heavy operations (camera, audio) cause noticeable spikes

**Network Usage:**
- Minimal for JSON telemetry (~5-50KB per transmission)
- High for file uploads (photos: 1-3MB, audio: 500KB-2MB)
- Configurable intervals to reduce bandwidth

**Storage:**
- Temporary files cached in app private directory
- Auto-deleted after successful upload
- No persistent storage required

### C2 Server

**Scalability:**
- Single-threaded Flask dev server: ~10 concurrent devices
- Gunicorn with gevent workers: ~100+ concurrent devices
- For large deployments, consider:
  - Load balancer (Nginx)
  - Database backend (PostgreSQL)
  - Message queue (Redis, RabbitMQ)
  - CDN for dashboard assets

**Storage:**
- JSON telemetry: ~10-100KB per device per day
- Media files: 10-500MB per device per day (depending on usage)
- Implement file retention policies and archival

---

## Security Hardening Recommendations

### For Production Deployment

1. **Obfuscation:**
   - Enable ProGuard/R8 in Android build
   - Obfuscate class and method names
   - Encrypt strings in compiled APK

2. **Certificate Pinning:**
   - Pin SSL certificate in Android client
   - Prevents MITM attacks on C2 communication

3. **Anti-Analysis:**
   - Root detection
   - Emulator detection
   - Debugger detection
   - Self-integrity checks

4. **Dynamic C2 Addresses:**
   - Domain generation algorithm (DGA)
   - Fallback C2 servers
   - DNS over HTTPS (DoH) for resolution

5. **Server Hardening:**
   - Implement rate limiting
   - Add device authentication (HMAC tokens)
   - Use HTTPS only (no plaintext HTTP)
   - Restrict dashboard access (VPN, IP whitelist)

---

## Known Limitations

1. **Android 10+ Restrictions:**
   - Background location access requires user approval
   - Scoped storage limits file access
   - Accessibility service restrictions on password fields

2. **Device-Specific Issues:**
   - Xiaomi/Huawei aggressive battery optimization
   - Samsung Knox security framework detection
   - Google Play Protect flagging

3. **Technical Constraints:**
   - Cannot capture screen without user granting MediaProjection
   - Call recording blocked on some Android 9+ devices
   - Camera shutter sound enforced in some regions (Japan, South Korea)

4. **Network Dependencies:**
   - Requires active internet connection
   - Fails gracefully if C2 unreachable
   - No offline queueing (data lost if transmission fails)

---

## Testing Checklist

### Android Client
- [ ] APK builds successfully
- [ ] All permissions granted
- [ ] Service starts on app launch
- [ ] Service restarts after device reboot
- [ ] GPS coordinates transmitted
- [ ] Camera captures working (front and rear)
- [ ] Audio recording functional
- [ ] SMS/Call log harvested
- [ ] Contacts extracted
- [ ] Accessibility service logging keystrokes
- [ ] Notifications intercepted
- [ ] Files uploaded successfully
- [ ] C2 commands received and executed

### C2 Server
- [ ] Server starts without errors
- [ ] Dashboard loads in browser
- [ ] Device appears in device list
- [ ] Telemetry feed shows incoming data
- [ ] Commands can be queued
- [ ] Files downloadable from loot directory
- [ ] SocketIO real-time updates working
- [ ] Multiple devices supported simultaneously

---

## Future Enhancements

1. **Android Client:**
   - Tor/I2P support for anonymization
   - Rootkit-level persistence (requires root)
   - Process injection for stealth
   - Advanced anti-forensics (log wiping)

2. **C2 Server:**
   - Database backend (PostgreSQL, MongoDB)
   - Multi-user authentication system
   - Geolocation map visualization
   - Automated task scheduling
   - AI-powered anomaly detection
   - Export reports (PDF, CSV)

3. **Protocol:**
   - Custom binary protocol (non-HTTP)
   - Domain fronting support
   - Peer-to-peer C2 (mesh network)
   - Steganography for exfiltration

---

This implementation provides a solid foundation for mobile security research and red team operations. Always ensure legal authorization before deployment.
