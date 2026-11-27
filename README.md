# BANTAWAN — ระบบสนับสนุนความปลอดภัยส่วนบุคคลและการสื่อสารฉุกเฉินบนสมาร์ตโฟน
### Offline-First Smart Survival, P2P Mesh Communication & Emergency Assistance Application

> **BANTAWAN** คือแอปพลิเคชันช่วยเหลือฉุกเฉินและเอาชีวิตรอดบนสมาร์ตโฟน พัฒนาด้วย **Flutter (Dart)** ภายใต้แนวคิด **Offline-First Architecture** และ **Zero-Knowledge End-to-End Encryption** เพื่อให้ประชาชนทั่วไป นักเดินทาง/เดินป่า อาสาสมัครกู้ภัย และผู้ประสบภัยยังคงสื่อสาร ระบุตำแหน่ง ดูแผนที่สถานพยาบาล และปฐมพยาบาลได้ **แม้ไม่มีสัญญาณอินเทอร์เน็ตหรือเครือข่ายโทรศัพท์ล่มระหว่างเกิดภัยพิบัติ**

---

## 📚 ศูนย์รวมเอกสารโครงการ (Complete Documentation Package)

เอกสารประกอบการพัฒนาและส่งงานทางวิชาการครบทั้ง 7 หมวด และคู่มือผู้ใช้:

| ลำดับ | เอกสาร | รายละเอียดหลัก | ไฟล์เอกสาร |
| :---: | :--- | :--- | :--- |
| **1** | **Project Overview (`README.md`)** | ภาพรวมโครงการ วิธีติดตั้ง รัน และตัวอย่างการใช้งานเบื้องต้น | [README.md](README.md) |
| **2** | **Architecture Document** | แผนภาพสถาปัตยกรรม, เหตุผลการเลือกเทคโนโลยี, โครงสร้างโฟลเดอร์ | [SYSTEM_ARCHITECTURE.md](docs/architecture/SYSTEM_ARCHITECTURE.md) |
| **3** | **API Documentation** | รายการ External API Endpoints, Request/Response JSON และตัวอย่างเรียกใช้ | [API_DOCUMENTATION.md](docs/api/API_DOCUMENTATION.md) |
| **4** | **Database Schema** | ER Diagram (SQLite V9 — 6 ตาราง), คอลัมน์, ความสัมพันธ์ และ Indexes | [DATABASE_SCHEMA.md](docs/architecture/DATABASE_SCHEMA.md) |
| **5** | **Setup & Configuration Guide** | Environment Variables, Dependencies, สิทธิ์ระบบ และ Deployment / CI-CD | [SETUP_AND_CONFIGURATION.md](docs/guides/SETUP_AND_CONFIGURATION.md) |
| **6** | **Code Comments & Standards** | มาตรฐานการเขียนโค้ด, การคอมเมนต์ส่วนซับซ้อน และ Best Practices | [CODING_STANDARDS.md](docs/rules/CODING_STANDARDS.md) |
| **7** | **Known Issues & Future Plans** | ข้อจำกัด/ปัญหาที่ทราบ, แผนพัฒนาฟีเจอร์ และแนวทางต่อยอดในอนาคต | [KNOWN_ISSUES_AND_FUTURE_PLANS.md](docs/modules/KNOWN_ISSUES_AND_FUTURE_PLANS.md) |
| **📘** | **System User Manual** | คู่มือการใช้งานระบบฉบับสมบูรณ์พร้อมภาพหน้าจอจริง 16 หน้า (Export PDF A4 ได้) | [index.html](docs/user_manual/index.html) \| [USER_MANUAL.md](docs/user_manual/USER_MANUAL.md) |

> 📌 ดูสารบัญเอกสารวิชาการและมอดูลทั้งหมดได้ที่ [docs/README.md](docs/README.md)

---

## 🌟 แอปพลิเคชันทำงานอย่างไร (How It Works & Core Features)

BANTAWAN แบ่งการทำงานออกเป็น **5 แท็บหลัก** และระบบเบื้องหลังที่พร้อมสลับการทำงานระหว่าง **Online** และ **100% Offline** โดยอัตโนมัติ:

1. **📻 แชทออฟไลน์ไร้เน็ต (Offline P2P Mesh Network & Data Mule)**
   - เชื่อมต่อระหว่างสมาร์ตโฟนโดยตรงผ่าน **Bluetooth LE และ Wi-Fi Direct** (`Google Nearby Connections API` โหมด `P2P_CLUSTER`) โดยไม่ใช้ซิมหรืออินเทอร์เน็ต
   - **Multi-Hop Silent Relay สูงสุด 5 ทอด**: แชทสาธารณะ (`#mesh`) ส่งต่อได้ 3 ทอด, สัญญาณฉุกเฉิน SOS และแชทส่วนตัวส่งต่อได้ 5 ทอด พร้อมระบบ Reverse-Path Unicast ACK (`✓` / `✓✓`) และป้องกันการวนลูป (UUID Deduplication + SQLite Anti-Replay)
   - **End-to-End Encryption (E2EE)**: เข้ารหัสแชทส่วนตัวด้วย **Ephemeral-Static X25519 ECDH (RFC 7748) + HKDF-SHA256 + AES-256-CTR + HMAC-SHA256 AEAD** และลายเซ็นดิจิทัล **XEdDSA** พร้อมระบบยืนยันตัวตนผ่าน **QR Code Fingerprint**
   - **ระบบคนเดินสาร (Data Mule — Store-Carry-and-Forward)**: ฝากซองจดหมายเข้ารหัสติดตัวผู้ที่เชื่อมต่ออยู่ (1–3 คนพร้อมกัน) เพื่อหิ้วข้ามพื้นที่อับสัญญาณไปส่งมอบอัตโนมัติเมื่อเดินพบผู้รับเป้าหมาย พร้อมใบเสร็จยืนยัน `DELIVERY_RECEIPT` ถาวรใน SQLite V9
2. **🗺️ แผนที่ออฟไลน์และการนำทางไปยังสถานพยาบาล (Offline GIS Map & Navigation)**
   - ดึงพิกัดโรงพยาบาล คลินิก และร้านขายยาแบบคู่ขนานจาก **Longdo Map + OSM Overpass (4-Mirror True First-Win Racing)** พร้อมแคชลงเครื่อง (อายุ 24 ชม. / ล้างอัตโนมัติ 7 วัน) และฐานข้อมูลฉุกเฉิน Pre-seeded 20 แห่ง
   - ดาวน์โหลดแผ่นแผนที่ออฟไลน์ล่วงหน้าแบบ Atomic Write (`map_tiles/{z}/{x}/{y}.png`) เพื่อเปิดดูได้ทันทีแม้ไร้สัญญาณ
   - นำทางด้วยถนนจริงผ่าน **OSRM API** เมื่อออนไลน์ และสลับเป็น **Direct-Line Bearing** พร้อมประเมินเวลาเดินเท้าอัตโนมัติเมื่อออฟไลน์
3. **🚨 ศูนย์สั่งการฉุกเฉิน SOS & Safety Check-in (Dead Man's Switch)**
   - ปุ่ม SOS กดค้างเพื่อป้องกันการกดพลาด พร้อมส่ง SMS พิกัด GPS หาผู้ติดต่อฉุกเฉินที่บันทึกไว้
   - ระบบเช็กอินความปลอดภัยอัตโนมัติ (Auto Check-in) ตั้งเวลานับถอยหลัง + โหมดวนลูป หากไม่ตอบสนองจนหมดเวลาจะยิงสัญญาณ **Mesh SOS** และเตรียม SMS แจ้งพิกัด + ระดับแบตเตอรี่อัตโนมัติ
4. **🩺 คู่มือปฐมพยาบาลออฟไลน์ 100% (First Aid & CPR 110 BPM)**
   - ครอบคลุม 12 เหตุฉุกเฉิน พร้อมเสียงอ่านนำทาง **TTS 2 ภาษา (TH/EN)** ปรับความเร็วได้ (`0.7x / 1.0x / 1.3x`), จังหวะปั๊มหัวใจ **CPR 110 BPM** และปุ่มโทรด่วน **1669**
5. **🧭 เครื่องมือยังชีพ สภาพอากาศ/PM2.5 และบัตรการแพทย์ ICE**
   - เข็มทิศดิจิทัล, ไฟฉายรหัสมอร์ส SOS (`... --- ...`), เสียงไซเรนความถี่สูง, โหมดเดินป่า (**Hike Mode** บันทึกรอยทางทุก 50 เมตร + Backtrack), พยากรณ์อากาศ 7 วัน / PM2.5 / AQI จาก Open-Meteo, และบัตรการแพทย์ ICE เซ็นรับรองด้วย XEdDSA

---

## 🚀 วิธีติดตั้งและรันโปรเจกต์ (Installation & Quick Start)

### ความต้องการขั้นต่ำ
- **Flutter SDK**: `3.10.4` ขึ้นไป (ทดสอบล่าสุดบน Flutter `3.50.1` / Dart `3.14.0`)
- **Java JDK**: เวอร์ชัน `17`
- **Android SDK / Android Studio** (สำหรับรันบนอุปกรณ์ Android 5.0 / API 21 ขึ้นไป — แนะนำ Android 11+)

### ขั้นตอนการติดตั้งและรัน
```bash
# 1. โคลนโปรเจกต์จาก GitHub
git clone https://github.com/arukasensa/project-bantawan.git
cd project-bantawan

# 2. ตั้งค่า API Key สำหรับ Longdo Map (ไม่บังคับ หากไม่ใส่ระบบจะสลับใช้ OSM Overpass อัตโนมัติ)
copy config\secrets.example.json config\secrets.json
# แก้ไขไฟล์ config/secrets.json เพื่อใส่ LONGDO_API_KEY ของคุณ

# 3. ติดตั้ง Dependencies และสร้างไฟล์ Localization (TH/EN)
flutter pub get

# 4. ตรวจสอบความถูกต้องของโค้ดและชุดทดสอบ
flutter analyze --no-fatal-infos
flutter test

# 5. รันแอปพลิเคชันบนเครื่อง Android หรือ Emulator
flutter run --dart-define-from-file=config/secrets.json
# (หากไม่มีคีย์ Longdo สามารถรัน `flutter run` ได้ทันที)
```

> 📖 ดูขั้นตอนตั้งค่าทั้งหมด, การเซ็น Keystore และ CI/CD ผ่าน GitHub Actions ได้ที่ [SETUP_AND_CONFIGURATION.md](docs/guides/SETUP_AND_CONFIGURATION.md)

---

## 📱 ตัวอย่างการใช้งานเบื้องต้น (Basic Usage Examples)

### 1. ตั้งค่าตัวตนและบัตรการแพทย์ ICE ก่อนออกเดินทาง
1. เปิดแอปแล้วกด **อนุญาตสิทธิ์** (Location, Bluetooth/Nearby Devices, Notifications, Microphone/Camera)
2. ไปที่แท็บ **โปรไฟล์ (Profile)** → ตั้ง **ชื่อสัญญาณวิทยุ (Mesh Callsign)** และกรอกข้อมูลการแพทย์ฉุกเฉิน (กรุ๊ปเลือด, แพ้ยา, โรคประจำตัว)
3. ไปที่แท็บ **ฉุกเฉิน (SOS)** → **ผู้ติดต่อฉุกเฉิน** → เพิ่มเบอร์ครอบครัว/คนใกล้ชิดอย่างน้อย 1 รายชื่อ

### 2. การสื่อสารไร้เน็ตผ่าน Mesh & Data Mule
1. เปิด **Bluetooth + GPS + Wi-Fi** บนเครื่อง Android ทั้งสองเครื่อง (ไม่จำเป็นต้องต่ออินเทอร์เน็ต)
2. เปิดหน้า **`#mesh` ออฟไลน์** จากหน้าหลัก → แตะเปิดสวิตช์เครือข่ายเพื่อจับคู่โหนดรอบตัว
3. ส่งข้อความสาธารณะ/พิกัด/SOS ในห้อง `#mesh` หรือแตะไอคอน **people** เพื่อเปิดห้องแชทส่วนตัวเข้ารหัส **E2EE**, สแกน **QR Code** ยืนยันตัวตน, หรือฝากข้อความกับ **คนเดินสาร (Data Mule)** เมื่อปลายทางอยู่นอกระยะ

### 3. เตรียมแผนที่ออฟไลน์ก่อนเข้าพื้นที่อับสัญญาณ
1. ขณะมีอินเทอร์เน็ต ไปที่แท็บ **แผนที่ (Map)** → เลื่อนไปยังพื้นที่เป้าหมายแล้วกดปุ่ม **โหลด** ด้านขวา
2. เมื่อเข้าพื้นที่ไม่มีเน็ต แผนที่และพิกัดสถานพยาบาลจะยังแสดงผลได้ทันที และสามารถกดนำทางแบบแนวตรง (Direct-Line Bearing) ได้ตลอดเวลา

---

## 🛠️ สรุปเทคโนโลยีหลัก (Tech Stack)

| ด้าน | เทคโนโลยีที่ใช้ |
| :--- | :--- |
| **Framework & Language** | Flutter SDK (`^3.10.4`), Dart (Null-Safety) |
| **Architecture & State** | Clean Feature-First Architecture, MVVM + `provider` (`^6.1.1`) |
| **Offline P2P Mesh** | `nearby_connections` (`^4.3.0`) — BLE + Wi-Fi Direct (`P2P_CLUSTER`) |
| **Cryptography & Security** | Pure-Dart RFC 7748 X25519, Edwards25519 XEdDSA, HKDF-SHA256, AES-256-CTR, HMAC-SHA256, `flutter_secure_storage` |
| **Local Database & Cache** | SQLite (`sqflite ^2.3.3+1` Schema V9), `shared_preferences`, Atomic File Tile Cache |
| **GIS & External APIs** | `flutter_map`, Longdo Map API, OSM Overpass (4-Mirror Racing), OSRM, Open-Meteo, Photon/Nominatim |
| **Hardware & Sensors** | `geolocator`, `flutter_compass`, `torch_light`, `audioplayers`, `flutter_tts`, `record`, `mobile_scanner` |

---

## 🎓 ข้อมูลโครงการทางวิชาการ

- **หน่วยงาน**: สาขาวิชาวิศวกรรมคอมพิวเตอร์ คณะวิศวกรรมศาสตร์ มหาวิทยาลัยเทคโนโลยีราชมงคลศรีวิชัย
- **เวอร์ชันแอปพลิเคชัน**: `v1.0.0` (รหัสพัฒนาต่อเนื่องใน `CHANGELOG.md` ถึง `v1.10.0`)
- **ลิขสิทธิ์**: จัดทำขึ้นเพื่อการศึกษา การประเมินทางวิชาการ และการวิจัยระบบสื่อสารฉุกเฉิน
