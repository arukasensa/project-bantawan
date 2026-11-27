# Setup & Configuration Guide — คู่มือการติดตั้ง ตั้งค่า และ Deployment

**โครงการ**: BANTAWAN (Personal Safety Support & Emergency Communication System)  
**ระบบปฏิบัติการเป้าหมาย**: Android 5.0 (API 21) ขึ้นไป *(แนะนำ Android 11–15 เพื่อเสถียรภาพสูงสุดของ Nearby Connections)*

---

## 1. ความต้องการของระบบ (Prerequisites)

| เครื่องมือ | เวอร์ชันที่แนะนำ | หน้าที่ |
| :--- | :--- | :--- |
| **Flutter SDK** | `^3.10.4` (ทดสอบผ่านบน `3.50.1` / Dart `3.14.0`) | เฟรมเวิร์กหลักสำหรับพัฒนาและคอมไพล์แอป |
| **Java JDK** | **JDK 17** (Temurin / OpenJDK 17) | ใช้คอมไพล์ Android Gradle (ตรงกับ `compileOptions` ของโปรเจกต์) |
| **Android Studio / Android SDK** | SDK Platform 34–35 + Build Tools | ใช้ Build APK/AAB และรันบนอุปกรณ์จริง/Emulator |
| **Git** | 2.40+ | จัดการเวอร์ชันซอร์สโค้ดและเชื่อมต่อ GitHub Actions |
| **Windows Developer Mode** *(เฉพาะ Windows)* | เปิดใช้งานใน Windows Settings | จำเป็นสำหรับการสร้าง Symlink ของ Flutter Plugins |

---

## 2. Environment Variables & Secrets Configuration

BANTAWAN ออกแบบให้ **ไม่ฝัง API Key ไว้ในซอร์สโค้ด** โดยอ่านค่ากำหนดลับผ่าน Compile-time Environment (`--dart-define`) ใน [`lib/core/config/app_secrets.dart`](../../lib/core/config/app_secrets.dart)

| ตัวแปร (Environment Key) | บังคับหรือไม่ | แหล่งอ่านค่า | การใช้งาน |
| :--- | :---: | :--- | :--- |
| `LONGDO_API_KEY` | ไม่บังคับ *(Optional)* | `config/secrets.json` หรือ GitHub Repository Secrets | เรียก Longdo POI Search, POI Details, Traffic Incidents และ Traffic Tile Layer |

### วิธีตั้งค่าบนเครื่องพัฒนา (Local Setup)
1. คัดลอกไฟล์แม่แบบ [`config/secrets.example.json`](../../config/secrets.example.json) เป็น `config/secrets.json` (ไฟล์นี้อยู่ใน `.gitignore` จะไม่ถูก Commit ขึ้น Git):
   ```powershell
   copy config\secrets.example.json config\secrets.json
   ```
2. เปิดไฟล์ `config/secrets.json` แล้วใส่ API Key ของคุณ:
   ```json
   {
     "LONGDO_API_KEY": "YOUR_LONGDO_API_KEY_HERE"
   }
   ```
3. ส่งไฟล์ Config เข้าไปตอนรันหรือบิลด์:
   ```bash
   flutter run --dart-define-from-file=config/secrets.json
   flutter build apk --release --dart-define-from-file=config/secrets.json
   ```

> **พฤติกรรมเมื่อไม่ได้ตั้งค่า `LONGDO_API_KEY`**: แอปยังคงทำงานและบิลด์ผ่าน 100% โดยเลเยอร์จราจรของ Longdo จะไม่แสดง และระบบค้นหาสถานพยาบาลจะสลับไปใช้ **OSM Overpass (4-Mirror First-Win Racing) + แคชในเครื่อง + ฐานข้อมูลฉุกเฉิน Pre-seeded 20 แห่ง** อัตโนมัติ

> **หมายเหตุด้านความปลอดภัย**: ค่าที่ส่งผ่าน `--dart-define` จะถูกฝังลงในไฟล์ไบนารี APK จึงช่วยป้องกันการหลุดใน Git Repository แต่ไม่สามารถซ่อนจากผู้ที่ทำ Reverse Engineering ไฟล์ APK ได้ ควรตั้งค่า Domain/Quota Restriction บนฝั่งผู้ให้บริการ API ควบคู่กัน

---

## 3. รายการ Dependencies ที่ต้องติดตั้ง (`pubspec.yaml`)

ติดตั้งทั้งหมดอัตโนมัติด้วยคำสั่ง `flutter pub get`:

| หมวดหมู่ | แพ็กเกจและเวอร์ชัน | หน้าที่หลักในระบบ |
| :--- | :--- | :--- |
| **State & Localization** | `provider: ^6.1.1`, `intl: ^0.20.2`, `flutter_localizations` | จัดการสถานะ Reactive State และระบบ 2 ภาษา (TH/EN) |
| **Offline P2P Mesh & QR** | `nearby_connections: ^4.3.0`, `qr_flutter: ^4.1.0`, `mobile_scanner: ^7.4.2` | สร้างเครือข่าย BLE + Wi-Fi Direct Mesh และยืนยันตัวตนผ่าน QR Code |
| **Database & Secure Storage** | `sqflite: ^2.3.3+1`, `path: ^1.9.0`, `path_provider: ^2.1.5`, `shared_preferences: ^2.2.2`, `flutter_secure_storage: ^9.2.2` | ฐานข้อมูล SQLite V9, Android Keystore/iOS Keychain และ Offline Tile Filesystem |
| **GIS Map & Routing** | `flutter_map: ^6.1.0`, `latlong2: ^0.9.0`, `flutter_map_animations: ^0.6.0`, `flutter_polyline_points: ^3.1.0`, `longdo_maps_api3_flutter: ^1.12.4`, `google_maps_flutter: ^2.14.0` | แสดงแผนที่ออฟไลน์/ออนไลน์ ถอดรหัสเส้นทาง Polyline และเชื่อมแผนที่ภายนอก |
| **Networking & Connectivity** | `http: ^1.2.0`, `dio: ^5.7.0`, `connectivity_plus: ^6.1.0` | เรียก REST APIs, ดาวน์โหลดแผ่นแผนที่ และตรวจจับสถานะออนไลน์/ออฟไลน์ |
| **Hardware, Sensors & Media** | `geolocator: ^13.0.2`, `geocoding: ^3.0.0`, `flutter_compass: ^0.8.1`, `torch_light: ^1.1.0`, `audioplayers: ^6.1.1`, `flutter_tts: ^4.2.2`, `battery_plus: ^7.0.0`, `image_picker: ^1.2.3`, `record: ^6.2.1` | GPS/Hike Tracking, เข็มทิศ, ไฟฉาย SOS, ไซเรน, เสียงอ่านปฐมพยาบาล TTS, สถานะแบต, ส่งรูป/เสียง |
| **Notifications & Permissions** | `flutter_local_notifications: ^19.5.0`, `permission_handler: ^11.3.1`, `url_launcher: ^6.3.2` | แจ้งเตือน SOS/Weather/Mesh, ขอสิทธิ์ Android 12–15 และเปิด SMS/โทรฉุกเฉิน |
| **UI & Charts** | `fl_chart: ^0.69.0`, `shimmer: ^3.0.0`, `cupertino_icons: ^1.0.8` | กราฟแนวโน้มสภาพอากาศ/PM2.5 และ Skeleton Loading |
| **Dev & Quality** | `flutter_test`, `flutter_lints: ^6.0.0`, `flutter_launcher_icons: ^0.13.1` | ชุดทดสอบอัตโนมัติ, Linter และสร้างไอคอนแอป |

---

## 4. การตั้งค่าสิทธิ์ระบบปฏิบัติการ (Android Permissions)

สิทธิ์สำคัญที่กำหนดไว้แล้วใน `android/app/src/main/AndroidManifest.xml`:
- **Location / GPS**: `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `ACCESS_BACKGROUND_LOCATION`
- **Bluetooth & Nearby P2P (Android 12–13+)**: `BLUETOOTH`, `BLUETOOTH_ADMIN`, `BLUETOOTH_SCAN`, `BLUETOOTH_ADVERTISE`, `BLUETOOTH_CONNECT`, `NEARBY_WIFI_DEVICES`, `ACCESS_WIFI_STATE`, `CHANGE_WIFI_STATE`
- **Hardware & Alerts**: `CAMERA`, `FLASHLIGHT`, `RECORD_AUDIO`, `POST_NOTIFICATIONS`, `FOREGROUND_SERVICE`

---

## 5. ขั้นตอนการรันและตรวจสอบคุณภาพก่อน Deploy (Local Verification)

```bash
# 1. ติดตั้งแพ็กเกจและสร้างไฟล์ภาษา (l10n)
flutter pub get

# 2. ตรวจสอบสภาพแวดล้อม
flutter doctor

# 3. ตรวจสอบ Static Analysis (ผ่าน 0 errors, 0 warnings)
flutter analyze --no-fatal-infos

# 4. รันชุดทดสอบ Unit Tests (E2EE, Identity, 5-Hop Relay, Multi-Carrier Mule)
flutter test

# 5. รันแอปในโหมดพัฒนา
flutter run --dart-define-from-file=config/secrets.json
```

---

## 6. ขั้นตอน Deployment (การสร้างไฟล์ติดตั้ง Release)

### วิธีที่ 1: Build อัตโนมัติผ่าน GitHub Actions CI/CD *(แนะนำ — ไม่ต้องติดตั้ง Android SDK ในเครื่อง)*
โปรเจกต์ติดตั้ง Workflow ไว้พร้อมใช้งานที่ [`.github/workflows/android_build.yml`](../../.github/workflows/android_build.yml):
1. *(ไม่บังคับ)* ตั้งค่า Secret บน GitHub: **Repository → Settings → Secrets and variables → Actions → New repository secret** ชื่อ `LONGDO_API_KEY`
2. Push โค้ดขึ้น Branch `main` หรือไปที่แท็บ **Actions → Build Android APK → Run workflow**
3. ระบบจะติดตั้ง Java 17 + Flutter Stable → รัน `flutter pub get` → `flutter analyze --no-fatal-infos` → `flutter test` → สร้างไฟล์ `Bantawan_Android.apk`
4. ดาวน์โหลดไฟล์ติดตั้งจากส่วน **Artifacts (`Bantawan-Android-APK`)** ไปติดตั้งบนมือถือ Android ได้ทันที

### วิธีที่ 2: Build บนเครื่องพัฒนา (Local Release Signing สำหรับ Google Play / แจกจ่ายตรง)
1. **สร้าง Keystore ลายเซ็นดิจิทัล** (ทำครั้งเดียว):
   ```bash
   keytool -genkey -v -keystore android/app/key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias key
   ```
2. **สร้างไฟล์ `android/key.properties`** *(ห้าม Commit ขึ้น Git)*:
   ```properties
   storePassword=<รหัสผ่าน Keystore>
   keyPassword=<รหัสผ่าน Key>
   keyAlias=key
   storeFile=key.jks
   ```
3. **คอมไพล์ไฟล์ติดตั้ง Release**:
   ```bash
   # สำหรับติดตั้งตรงบนมือถือ Android (.apk)
   flutter build apk --release --dart-define-from-file=config/secrets.json
   # ผลลัพธ์: build/app/outputs/flutter-apk/app-release.apk

   # สำหรับอัปโหลดขึ้น Google Play Console (.aab)
   flutter build appbundle --release --dart-define-from-file=config/secrets.json
   # ผลลัพธ์: build/app/outputs/bundle/release/app-release.aab
   ```

