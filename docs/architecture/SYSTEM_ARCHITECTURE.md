    # Architecture Document — สถาปัตยกรรมระบบ BANTAWAN

**โครงการ**: BANTAWAN (Personal Safety Support & Emergency Communication System on Smartphones)  
**สถาบัน**: สาขาวิชาวิศวกรรมคอมพิวเตอร์ คณะวิศวกรรมศาสตร์ มหาวิทยาลัยเทคโนโลยีราชมงคลศรีวิชัย  
**เวอร์ชันเอกสาร**: 2.0 (อัปเดตตรงกับโค้ดล่าสุด: SQLite V9, 5-Hop Mesh, X25519/XEdDSA E2EE, Data Mule)

---

## 1. ภาพรวมสถาปัตยกรรมระบบ (System Architecture Overview)

**BANTAWAN** ออกแบบตามแนวคิด **Offline-First & Clean Feature-First Architecture** ผสานรูปแบบ **MVVM + Provider + Repository Pattern** เพื่อให้แอปพลิเคชันยังคงทำงานด้านความปลอดภัย การนำทาง และการสื่อสารฉุกเฉินได้ **100% แม้ไม่มีอินเทอร์เน็ตและโครงข่ายโทรศัพท์มือถือล่ม**

### 1.1 แผนภาพสถาปัตยกรรมแบบแบ่งชั้น (Layered System Architecture)

```mermaid
flowchart TB
    subgraph UI["Layer 1: Presentation / UI Layer (lib/features/*/screens, widgets)"]
        S1["Home Dashboard & Weather"]
        S2["SOS Hub & Safety Check-in"]
        S3["Offline Mesh Chat, QR & Data Mule"]
        S4["Offline GIS Map & Navigation"]
        S5["First Aid CPR, Survival & Profile"]
    end

    subgraph STATE["Layer 2: State Management Layer (Provider / ChangeNotifier)"]
        P1["MapProvider & ProfileProvider"]
        P2["LanguageProvider & HikeService"]
        P3["NearbyService & SafetyCheckService"]
        P4["MapOfflineService & ConnectivityService"]
    end

    subgraph DOMAIN["Layer 3: Domain, Security & Repository Layer"]
        R1["IPoiRepository / PoiRepositoryImpl"]
        R2["IRoutingRepository / RoutingRepositoryImpl"]
        SEC["CryptoMeshService (X25519 + AES-256-CTR + XEdDSA)\n& IdentityService (Trust Store / QR Verify)"]
        MESH["Mesh Routing Engine (5-Hop Relay, Reverse ACK,\nAnti-Storm Data Mule Store-Carry-Forward)"]
    end

    subgraph INFRA["Layer 4: Infrastructure, Storage & Hardware Layer"]
        DB1["SQLite V9 (bantawan_chat.db)\n6 Tables + 8 Indexes"]
        DB2["FlutterSecureStorage (Keystore/Keychain)\n& SharedPreferences (POI/Profile/Trust)"]
        FS["Local Tile Filesystem\nmap_tiles/{z}/{x}/{y}.png"]
        HW["Device Hardware & Radio\nBLE / Wi-Fi Direct / GPS / Compass / Torch / Audio"]
        API["External REST APIs (Online Only)\nLongdo / Overpass / OSRM / Open-Meteo / Photon"]
    end

    UI --> STATE
    STATE --> DOMAIN
    R1 --> API
    R1 --> DB2
    R2 --> API
    R2 --> HW
    MESH --> SEC
    MESH --> DB1
    MESH --> HW
    SEC --> DB2
    P4 --> FS
```

### 1.2 หน้าที่ความรับผิดชอบของแต่ละชั้น (Layer Responsibilities)
| ชั้นสถาปัตยกรรม | ตำแหน่งไฟล์ | หน้าที่หลัก |
| :--- | :--- | :--- |
| **1. Presentation (UI)** | `lib/features/*/screens/`, `widgets/`, `core/navigation/` | แสดงผลธีม Tactical Dark Mode, จัดการ Gesture (เช่น Hold-to-SOS) และรับฟังสถานะผ่าน `Provider`/`ListenableBuilder` โดยไม่ฝังตรรกะเครือข่าย/ฐานข้อมูลลงใน Widget |
| **2. State Management** | `lib/providers/`, `lib/main.dart` (`MultiProvider`) | จัดการสถานะแบบ Reactive ผ่าน `ChangeNotifier`; บริการแบบ Singleton (`NearbyService`, `EmergencyToolService`, `ConnectivityService`, `DeviceHealthService`, `MapOfflineService`, `NotificationService`) ลงทะเบียนด้วย `.value` เพื่อไม่ให้ Flutter ทำลายทรัพยากรฮาร์ดแวร์ |
| **3. Domain, Security & Repository** | `lib/repositories/`, `lib/features/chat/services/crypto_mesh_service.dart`, `identity_service.dart` | แยกแหล่งข้อมูลออนไลน์/ออฟไลน์ผ่าน Interface (`IPoiRepository`, `IRoutingRepository`) และควบคุมความปลอดภัย E2EE, การยืนยันตัวตน, และการหาเส้นทาง Mesh/Data Mule |
| **4. Infrastructure & Persistence** | `lib/features/chat/services/chat_database_helper.dart`, `lib/core/database/`, `lib/features/*/services/` | เชื่อมต่อ SQLite V9, Android Keystore, SharedPreferences, Local Tile Cache, REST APIs ภายนอก และเซนเซอร์ฮาร์ดแวร์ของอุปกรณ์ |

---

## 2. สถาปัตยกรรมสื่อสารไร้เน็ต (5-Hop E2EE Mesh & Data Mule)

### 2.1 การส่งข้อความส่วนตัวเข้ารหัสข้ามโหนดสูงสุด 5 ทอด (Silent Multi-Hop Relay)

```mermaid
sequenceDiagram
    autonumber
    participant A as โหนด A (ผู้ส่ง)
    participant B as โหนด B (Silent Relay)
    participant C as โหนด C (Silent Relay)
    participant E as โหนด E (ผู้รับปลายทาง)

    Note over A,E: Ephemeral-Static X25519 ECDH + HKDF-SHA256 + AES-256-CTR + HMAC-SHA256 (AEAD)
    A->>A: สร้าง Ephemeral Keypair + อนุพันธ์กุญแจเซสชัน + เข้ารหัส + ผูก AAD + HMAC
    A->>B: ส่งแพ็กเก็ต E2EE (recipientId = E, TTL = 5)
    Note over B: ตรวจ recipientId != B → ไม่ถอดรหัส ไม่แสดงบน UI<br/>บันทึก reverseRoute & processed_packets ลด TTL = 4
    B->>C: รีเลย์ส่งต่อแบบเงียบ (Silent Relay)
    Note over C: ตรวจ recipientId != C → ลด TTL = 3
    C->>E: ส่งต่อถึงเครื่องปลายทาง E
    Note over E: ตรวจ Constant-Time HMAC → ตรวจ Nonce Anti-Replay<br/>ถอดรหัส AES-256-CTR → บันทึก SQLite V9
    E-->>C: DELIVERY_ACK (Reverse-Path Unicast)
    C-->>B: ส่งย้อนกลับตามท่อเดิม
    B-->>A: อัปเดตสถานะข้อความเป็น ✓ (DELIVERED)
    Note over E: เมื่อ E เปิดห้องแชท
    E-->>A: READ_ACK → อัปเดตสถานะเป็น ✓✓ (READ)
```

### 2.2 การส่งฝากผ่านคนเดินสาร (Data Mule — Store-Carry-and-Forward)

เมื่อผู้รับปลายทางอยู่นอกระยะ Mesh (`Offline`) ระบบรองรับการฝากซองจดหมายเข้ารหัสติดตัวโหนดที่เชื่อมต่ออยู่ **1–3 คนพร้อมกัน (Multi-Carrier)**:

```mermaid
flowchart LR
    A["1. ผู้ส่งแพ็กซอง E2EE\n+ เซ็นลายเซ็น XEdDSA"] --> B["2. ฝากคนเดินสาร 1–3 คน\n(เก็บใน SQLite mule_envelopes)"]
    B --> C["3. คนเดินสารเคลื่อนที่\nส่งต่อข้ามคนเดินสารได้สูงสุด 5 ทอด\n(Anti-Storm Cache + 48h TTL)"]
    C --> D["4. พบเครื่องเป้าหมาย\nตรวจ XEdDSA + ถอดรหัสเข้าแชท"]
    D --> E["5. สร้าง DELIVERY_RECEIPT\nเก็บถาวรใน mule_receipts (3 วัน)\nล้างสำเนาซ้ำและแจ้งผู้ส่ง"]
```

### 2.3 กลยุทธ์สลับข้อมูลแผนที่ออฟไลน์ (Offline-First Map & Routing Strategy)

```mermaid
flowchart TD
    REQ["ผู้ใช้เปิดแผนที่ / กดนำทาง"] --> NET{"มีสัญญาณอินเทอร์เน็ต?"}
    NET -- "มีเน็ต" --> CACHE{"แคช POI ยังสดใหม่?\n(< 24 ชม. & ครอบคลุมรัศมี)"}
    CACHE -- "ใช่" --> USE_CACHE["ดึงจาก PoiCacheService ทันที"]
    CACHE -- "ไม่" --> FETCH["ยิง API คู่ขนาน\nLongdo POI + OSM Overpass 4 Mirrors"]
    FETCH --> SAVE["กรอง & รวมผล → บันทึกแคช (Evict > 7 วัน)"]
    NET -- "ไม่มีเน็ต" --> OFFLINE["OfflineFallbackTileProvider (map_tiles/)\n+ PoiCacheService (Haversine) + 20 Pre-seeded\n+ Direct-Line Bearing (Walking 5 km/h)"]
```

---

## 3. เทคโนโลยีที่ใช้และเหตุผลที่เลือก (Technology Stack & Rationale)

| หมวดหมู่ | เทคโนโลยี / แพ็กเกจ | เหตุผลเชิงวิศวกรรมที่เลือกใช้ |
| :--- | :--- | :--- |
| **Mobile Framework** | **Flutter SDK (`^3.10.4`) + Dart** | พัฒนาครั้งเดียวรองรับข้ามแพลตฟอร์ม, คอมไพล์เป็น ARM Native Code ทำงานลื่น 60 FPS แม้บนสมาร์ตโฟนระดับกลาง, มีระบบ Null-Safety ลด Runtime Crash |
| **State Management** | **Provider (`^6.1.1`)** | เบา คาดเดาพฤติกรรมง่าย เป็นมาตรฐานทางการของ Flutter รองรับ `.value` สำหรับ Singleton Hardware Services โดยไม่สร้าง Boilerplate เกินจำเป็น |
| **P2P Mesh Radio** | **Google Nearby Connections (`^4.3.0`)** | ผสาน **Bluetooth LE (Discovery)** + **Wi-Fi Direct / High-Bandwidth Socket** อัตโนมัติภายใต้โหมด `P2P_CLUSTER` ให้เครื่องเดียวเป็นทั้งผู้ส่ง ผู้รับ และโหนดรีเลย์ได้พร้อมกันโดยไม่ใช้เน็ต |
| **Cryptography** | **Pure-Dart RFC 7748 X25519 + Edwards25519 XEdDSA + AES-256-CTR + HMAC-SHA256** | ควบคุมสเปกความปลอดภัยได้เต็มรูปแบบ (Ephemeral-Static ECDH Forward Secrecy, Constant-Time MAC, AAD Binding, Asymmetric Signatures) โดยไม่ต้องพึ่ง Native C++ NDK ที่สร้างปัญหาการ Build ข้ามสถาปัตยกรรม |
| **Key Storage** | **`flutter_secure_storage` (`^9.2.2`)** | จัดเก็บ X25519 Private Key ใน **Android Keystore / iOS Keychain** ป้องกันการอ่านคีย์จากระบบไฟล์ปกติ |
| **Local Database** | **SQLite (`sqflite ^2.3.3+1`)** | รองรับ Relational Queries, Indexing ความเร็วสูง, Schema Migration (V1→V9) และการจัดเก็บคิวออฟไลน์ (`pending_messages`, `mule_envelopes`, `mule_receipts`) ที่ทนทานต่อการปิด-เปิดแอป |
| **GIS Map Engine** | **`flutter_map` (`^6.1.0`) + `latlong2`** | ควบคุม Tile Provider เองได้ 100% ทำให้สร้าง `OfflineFallbackTileProvider` โหลดแผนที่จากดิสก์ได้ทันที (0ms) โดยไม่ติดข้อจำกัด Offline License ของ Google Maps SDK |
| **External Data APIs** | **Longdo Map + OSM Overpass + OSRM + Open-Meteo** | ผสานจุดแข็งข้อมูลไทยแม่นยำ (Longdo) กับข้อมูลเปิดสากลที่ไม่มีค่าใช้จ่าย (Overpass 4-Mirror First-Win Racing, OSRM, Open-Meteo) ทำให้ระบบมี Fallback หลายชั้น |

---

## 4. โครงสร้างโฟลเดอร์และมอดูล (Folder & Module Structure)

โค้ดทั้งหมดจัดเรียงตามหลัก **Feature-First Architecture** แยกแกนกลาง (`core/`) ออกจากแต่ละฟีเจอร์ (`features/`) อย่างชัดเจน:

```text
project-bantawan-main/
├── .github/workflows/
│   └── android_build.yml              # CI/CD: Analyze, Test & Build Release APK อัตโนมัติ
├── assets/
│   ├── audio/                         # เสียงไซเรนและจังหวะช่วยกู้ชีพ
│   ├── icon/                          # ไอคอนแอป BANTAWAN Radar
│   └── images/first_aid/              # ภาพประกอบคู่มือปฐมพยาบาลออฟไลน์ 12 หัวข้อ
├── config/
│   └── secrets.example.json           # แม่แบบไฟล์ตั้งค่า LONGDO_API_KEY
├── docs/                              # ศูนย์รวมเอกสารทางเทคนิค วิชาการ และคู่มือผู้ใช้
│   ├── architecture/                  # SYSTEM_ARCHITECTURE.md, DATABASE_SCHEMA.md, MESH_ROUTING.md, OFFLINE_DESIGN.md
│   ├── api/                           # API_DOCUMENTATION.md
│   ├── guides/                        # SETUP_AND_CONFIGURATION.md, INSTALL.md, DEPLOYMENT.md, TROUBLESHOOTING.md
│   ├── modules/                       # KNOWN_ISSUES_AND_FUTURE_PLANS.md, FEATURES.md, MAP_MODULE.md, ROADMAP.md
│   ├── rules/                         # CODING_STANDARDS.md, AI_RULES.md
│   └── user_manual/                   # index.html (A4 PDF-ready), USER_MANUAL.md, images/ (16 real screenshots)
├── lib/
│   ├── main.dart                      # Entry Point: Init Services, MultiProvider, Localization & Theme
│   ├── core/
│   │   ├── config/app_secrets.dart    # อ่าน --dart-define (LONGDO_API_KEY)
│   │   ├── database/poi_cache_service.dart  # แคชสถานพยาบาล JSON + Haversine + 20 Pre-seeded Hospitals
│   │   ├── navigation/                # Floating Bottom Navigation Bar (5 แท็บหลัก)
│   │   ├── utils/                     # MedicalFacilityClassifier ฯลฯ
│   │   └── widgets/                   # Shared Reusable UI Widgets
│   ├── features/
│   │   ├── chat/                      # Offline P2P Mesh, E2EE, QR Verify, Data Mule, SQLite V9
│   │   │   ├── models/                # MeshPeer, MeshNotice, MuleEnvelope, PeerTrust
│   │   │   ├── screens/               # NearbyChatScreen, PrivateChat, QRVerify
│   │   │   ├── services/              # NearbyService, CryptoMeshService, IdentityService, ChatDatabaseHelper
│   │   │   └── widgets/               # DataMuleBagSheet, RelayDiagnostics, MessageBubbles
│   │   ├── emergency/                 # SOS Command Hub, Emergency Contacts, Safety Check-in, Siren/Torch
│   │   ├── first_aid/                 # คู่มือปฐมพยาบาลออฟไลน์ 12 หัวข้อ, TTS 2 ภาษา, CPR 110 BPM
│   │   ├── home/                      # Home Dashboard, Splash, Profile/ICE ID, Connectivity & Language
│   │   ├── map/                       # Offline GIS Map, LongdoService, OverpassService, MapOfflineService
│   │   ├── notifications/             # Local Notification Center & Alert Channels
│   │   ├── survival/                  # Survival Tools, Compass, DeviceHealthService, HikeService (Backtrack)
│   │   └── weather/                   # Open-Meteo Weather 7-Day & PM2.5/AQI + Alert Notifications
│   ├── l10n/                          # ไฟล์แปลภาษาไทย/อังกฤษ (.arb & generated AppLocalizations)
│   ├── models/                        # Shared Domain Entities (MedicalFacility, RouteResult, CacheMetadata)
│   ├── providers/                     # Shared ViewModels (MapProvider, ProfileProvider)
│   └── repositories/                  # IPoiRepository, IRoutingRepository & Implementations
└── test/                              # Unit Tests (E2EE, Mesh Identity, 5-Hop Relay, Multi-Carrier Mule)
```

---

## 5. คุณสมบัติคุณภาพเชิงสถาปัตยกรรม (Quality Attributes)

| คุณสมบัติ | การออกแบบเพื่อรองรับใน BANTAWAN |
| :--- | :--- |
| **Offline Availability** | ฟังก์ชันช่วยชีวิตหลัก (Mesh, E2EE, Data Mule, First Aid, Compass/Siren/SOS, Pre-downloaded Map) ทำงานได้โดยไม่พึ่งอินเทอร์เน็ต 100% |
| **Security & Integrity** | Forward Secrecy (Ephemeral X25519), Encrypt-then-MAC (Constant-Time), Persistent Anti-Replay, Asymmetric XEdDSA Signatures และ QR MITM Prevention |
| **Fault Tolerance** | Overpass 4-Mirror First-Win Racing, OSRM → Offline Bearing Fallback, GPS 10s Timeout → LastKnownPosition Fallback, Atomic `.tmp` Tile Write |
| **Resource Efficiency** | Reverse-Path Unicast ACK, Data Mule Anti-Storm Per-Peer Cache + 15s Delivery Cooldown, SQLite Auto-Purge & Quota Caps |
