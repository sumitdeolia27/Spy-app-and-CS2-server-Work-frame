# SpyApp & C2 Server Framework (Public Overview & Architecture)

An advanced, dual-component mobile security auditing and Command & Control (C2) research framework consisting of a stealth Android background service client and an encrypted Python-based C2 orchestrator.

> **Note**: This directory contains the **public project overview, system architecture, technical specifications, and system requirements**. Functional source code, cryptographic keys, and compiled binaries are maintained separately in a private repository for security and compliance purposes.

---

## 📌 Executive Summary

Modern mobile security research and red teaming exercises require high-fidelity simulations of sophisticated ambient monitoring and telemetry-gathering software. This project was developed to examine:
- How background persistent services operate under modern Android power-saving restrictions (Doze mode, battery optimization).
- How device-level accessibility APIs and notification listeners can be leveraged in surveillance scenarios.
- How secure, authenticated, and encrypted reverse channels (AES-256-GCM) communicate with command-and-control infrastructure without triggering network heuristic alarms.
- How telemetry, media capture (audio, camera, screen), and device state can be parsed and presented in a real-time SOC-style dashboard.

---

## 🏛️ System Architecture

```
+-------------------------------------------------------------------------------+
|                               ANDROID CLIENT                                  |
|                                                                               |
|  +--------------------+   +---------------------+   +----------------------+  |
|  |  Event Receivers   |   |   Ambient Services  |   | 17 Telemetry Engines |  |
|  | (Boot, Admin, Auto)|   | (Accessibility,     |   | (GPS, Mic, Cam, SMS, |  |
|  |                    |   |  Notifications,     |   |  Calls, Files, Screen|  |
|  |                    |   |  Foreground Worker) |   |  WhatsApp, WiFi...)  |  |
|  +---------+----------+   +----------+----------+   +----------+-----------+  |
|            |                         |                         |              |
|            +-------------------------+-------------------------+              |
|                                      |                                        |
|                          +-----------v-----------+                            |
|                          |   C2Manager & Crypto  |                            |
|                          | (AES-256-GCM + OkHttp)|                            |
+--------------------------+-----------+-----------+----------------------------+
                                       |
                                       | Encrypted HTTPS/HTTP Beacons
                                       | & Multi-part Exfiltration
                                       v
+-------------------------------------------------------------------------------+
|                                  C2 SERVER                                    |
|                                                                               |
|   +-----------------------------------------------------------------------+   |
|   |                        Encrypted Gateway (/gate)                      |   |
|   |                  (Decryption, Authentication, Dispatch)               |   |
|   +-----------------------------------+-----------------------------------+   |
|                                       |                                       |
|             +-------------------------+-------------------------+             |
|             |                                                   |             |
|   +---------v-----------+                             +---------v---------+   |
|   | Command Dispatcher  |                             | Categorized Loot  |   |
|   | (Queue, Real-Time)  |                             | Engine (Storage)  |   |
|   +---------+-----------+                             +---------+---------+   |
|             |                                                   |             |
|   +---------v---------------------------------------------------v---------+   |
|   |               Real-Time Web Dashboard (Flask + Socket.IO)             |   |
|   |                 (Live Feeds, Terminal, File Explorer)                 |   |
|   +-----------------------------------------------------------------------+   |
+-------------------------------------------------------------------------------+
```

---

## 🔬 Core Components & Capabilities

### 1. Android Client Framework

* **Persistence & Lifecycle Orchestration**:
  * Self-recovering persistent foreground service (`SpyService`) with silent notification channels.
  * System boot listener triggering execution immediately after device reboot (`RECEIVE_BOOT_COMPLETED`).
  * Device Admin privileges to prevent unassisted removal and ensure service elevation.
  * Direct intent dispatch to request explicit whitelist exemptions from Android's Battery Optimization.
  * Translucent launcher bootstrap with automated component disablement (stealth launcher icon hiding).

* **Telemetry & Ambient Monitoring Modules (17 Subsystems)**:
  * **Surrounding Audio Recording**: Scheduled and on-demand ambient audio recording via device microphone.
  * **Silent Optical Capture**: Background photo capture via front and back cameras without opening the native camera preview window.
  * **Display Streaming & Screen Capture**: Frame capture utilizing Android MediaProjection APIs.
  * **Call Recording & Telephony**: Dynamic call state monitoring with outgoing/incoming call audio recording.
  * **Accessibility Keystroke Logging**: Full text input monitoring and active window tracking using Android Accessibility Services.
  * **Notification Interception**: Live capture of incoming notifications, message previews, and sender credentials across messaging apps.
  * **Messaging Application Inspection**: Automated inspection of application UI nodes (including WhatsApp and Telegram message extraction).
  * **Communications History**: Deep extraction of SMS conversations, call records, and address book contacts.
  * **Location Engine**: Multi-provider location engine combining High-Accuracy GPS, cellular tower IDs, and WiFi triangulation.
  * **Network & Environment**: Nearby WiFi access point survey (BSSID, SSID, signal strength) and IP route analysis.
  * **Device & Hardware Intelligence**: Comprehensive extraction of IMEI/IMSI, battery thermals, OS build properties, accounts list, and installed application inventories.
  * **Filesystem Indexing**: Discovery and targeted exfiltration of documents, media, and download caches.

* **Cryptographic & Transport Security**:
  * **Symmetric AEAD Encryption**: End-to-end AES-256-GCM encryption with unique initialization vectors (12-byte IV) generated per payload.
  * **Integrity Authentication**: Cryptographic authentication tag verification prevents tampering or in-flight modification.
  * **Adaptive Network Routing**: Multi-tier gateway fallback resolving between live production addresses and local development endpoints.

---

### 2. Command & Control (C2) Server

* **Authenticated Ingestion Gateway (`/gate`)**:
  * Handles concurrent encrypted beaconing and high-bandwidth multipart binary uploads.
  * Zero-plaintext architecture: all inbound payloads are authenticated and decrypted directly in memory before storage.
* **Interactive Command Dispatching**:
  * Operators can queue synchronous or asynchronous actions:
    * Trigger immediate photo capture (front/rear).
    * Start audio recording sessions (custom duration).
    * Request fresh GPS coordinate fix.
    * Take instant screenshot.
    * Execute remote shell diagnostics.
    * Retrieve specific filesystem paths.
* **Real-Time SOC Dashboard**:
  * Built on Flask and Socket.IO with WebSocket telemetry streaming.
  * Visualizes online/offline target health, battery level, network type, and geographic coordinates on an interactive map.
  * Integrated multi-pane loot browser for media playback (audio recordings, captured images, screencasts, and text logs).

---

## 🛠️ Technology Stack & Dependencies

### Android Client
| Category | Technology |
|---|---|
| **Language** | Java 11 / Android SDK (Min API 26, Target API 33+) |
| **Networking** | OkHttp3 (HTTP/2, Connection Pooling, Multipart) |
| **Cryptography** | Java Cryptography Extension (JCE), AES/GCM/NoPadding |
| **Media & Audio** | Android MediaRecorder, Camera2 API, MediaProjection API |
| **System APIs** | AccessibilityService, NotificationListenerService, DeviceAdminReceiver |
| **Build System** | Gradle |

### C2 Server
| Category | Technology |
|---|---|
| **Language** | Python 3.9+ |
| **Web Framework** | Flask |
| **Real-Time WebSockets** | Flask-SocketIO / Gevent / Eventlet |
| **Cryptography** | Python `cryptography` library (AESGCM primitives) |
| **Data Formats** | JSON, Base64, Binary Streams |

---

## 📁 Repository Organization

```
Spy app and CS2 server Work frame/
├── README.md                 # Public framework introduction and system highlights
├── ARCHITECTURE.md           # In-depth architectural design, lifecycle, and threat model
├── REQUIREMENTS.md           # Hardware, software, and runtime permissions specification
└── API_SPECIFICATION.md      # Conceptual communications schema and gateway contracts
```

---

## 🔒 Security, Compliance & Ethical Use

This repository is maintained for:
1. **Academic Study**: Understanding Android permissions abuse and accessibility service exploitation vectors.
2. **Detection Engineering**: Assisting defensive teams and antivirus vendors in developing YARA rules, behavioral heuristics, and Mobile Threat Defense (MTD) signatures.
3. **Authorized Red Teaming**: Assessing organizational resilience against covert mobile monitoring.

Strict compliance with computer misuse laws (such as CFAA, GDPR, and regional cyber laws) is required.
