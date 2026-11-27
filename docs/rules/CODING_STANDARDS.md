# Code Comments & Coding Standards — มาตรฐานการเขียนโค้ดและการคอมเมนต์

**โครงการ**: BANTAWAN (Personal Safety Support & Emergency Communication System)  
**กฎการวิเคราะห์โค้ด**: `flutter_lints: ^6.0.0` (`analysis_options.yaml`) — นโยบาย **Zero Errors, Zero Warnings**  
**เอกสารที่เกี่ยวข้อง**: [`CONTRIBUTING.md`](../../CONTRIBUTING.md), [`docs/rules/AI_RULES.md`](AI_RULES.md)

---

## 1. Coding Conventions (ข้อตกลงการตั้งชื่อและโครงสร้างโค้ด)

### 1.1 การตั้งชื่อ (Naming Conventions)
| องค์ประกอบ | รูปแบบ | ตัวอย่างจริงในโปรเจกต์ |
| :--- | :--- | :--- |
| **ชื่อไฟล์และโฟลเดอร์** | `snake_case` | `chat_database_helper.dart`, `crypto_mesh_service.dart`, `data_mule_bag_sheet.dart` |
| **ชื่อคลาส / Enum / Widget** | `UpperCamelCase` | `NearbyService`, `CryptoMeshService`, `MuleEnvelope`, `PeerTrustState` |
| **Interface (Abstract Class)** | นำหน้าด้วย `I` | `IPoiRepository`, `IRoutingRepository` |
| **Implementation Class** | ลงท้ายด้วย `Impl` | `PoiRepositoryImpl`, `RoutingRepositoryImpl` |
| **ฟังก์ชัน / เมธอด / ตัวแปร** | `lowerCamelCase` | `sendPrivateMessage()`, `getRecentMessages()`, `maxPendingPerPeer` |
| **สมาชิกส่วนบุคคล (Private)** | ขึ้นต้นด้วย `_` | `_secureStorage`, `_myPrivateKey`, `_processDeliveredEnvelope()` |
| **คอลัมน์ / คีย์คงที่** | `static const` | `static const String tableMuleReceipts = 'mule_receipts';` |

### 1.2 การจัดวางไฟล์ตาม Feature-First Architecture
เมื่อเพิ่มฟีเจอร์ใหม่ ให้จัดวางใน `lib/features/<feature_name>/` แยกตามชั้นหน้าที่ชัดเจน:
```text
lib/features/<feature_name>/
├── models/     # Immutable Data Models (มี toJson / fromJson / copyWith)
├── services/   # Business Logic, Hardware, Storage, API Calls
├── screens/    # หน้าจอหลัก (ผูกกับ Provider, ไม่มี HTTP/SQLite ใน build())
└── widgets/    # ชิ้นส่วน UI ย่อยที่ใช้ซ้ำ (ประกาศ const constructor เสมอ)
```

---

## 2. แนวทางการเขียน Comment ในส่วนที่ซับซ้อน (Code Commenting Standards)

ซอร์สโค้ดของ BANTAWAN ใช้มาตรฐานคอมเมนต์ **3 ระดับ** เพื่อให้นักพัฒนาใหม่และผู้ตรวจประเมินเข้าใจสถาปัตยกรรมและอัลกอริทึมเชิงลึกได้ทันที:

### ระดับที่ 1: File-Level Architecture Header Banner
ไฟล์ Service และ Entry Point สำคัญทุกไฟล์มีกล่อง ASCII Architecture Banner อธิบายตำแหน่งของไฟล์ในสถาปัตยกรรมและหน้าที่หลัก เช่นใน `lib/features/chat/services/crypto_mesh_service.dart`:
```dart
// ============================================================================
// 🔒 E2EE Security Layer: CryptoMeshService (Layer 3 of BANTAWAN Architecture)
//
// ┌─────────────────────────────────────────────────────────┐
// │                     BANTAWAN App                        │
// ├─────────────────────────────────────────────────────────┤
// │                   E2EE Security Layer                   │
// │ (CryptoMeshService: X25519 ECDH + HKDF + AES-256-CTR AEAD)│
// ├─────────────────────────────────────────────────────────┤
// │                BANTAWAN Mesh Routing Engine             │
// └─────────────────────────────────────────────────────────┘
// ผสาน X25519 ECDH Key Exchange + HKDF-SHA256 + AES-256-CTR + HMAC-SHA256 AEAD
// ============================================================================
```

### ระดับที่ 2: Section Dividers & Dartdoc (`///`)
แบ่งเมธอดออกเป็นหมวดชัดเจนด้วย Section Header (`// ==== Section N ====`) และเขียน Dartdoc (`///`) อธิบาย **พารามิเตอร์**, **ค่าที่คืนกลับ**, และ **เงื่อนไขความปลอดภัย (Preconditions/Invariants)**:
```dart
/// 🔄 อัปเดตสถานะการส่งข้อความ (เช่น เปลี่ยนเป็น 'DELIVERED' หรือ 'READ')
/// ป้องกันการลดระดับสถานะจาก 'READ' กลับไปเป็นสถานะก่อนหน้า
Future<void> updateMessageStatus(String messageId, String status) async { ... }
```

### ระดับที่ 3: Inline Rationale Comments สำหรับอัลกอริทึมที่ซับซ้อน
**หลักการสำคัญ**: คอมเมนต์ต้องอธิบาย **"ทำไม (Why)"** ไม่ใช่แค่แปลโค้ดซ้ำ เช่น:
- **Cryptography (`crypto_mesh_service.dart`)**: อธิบาย Constant-Time MAC Comparison (ป้องกัน Timing Side-Channel Attack), Pre-Auth Nonce Verification (ตรวจ HMAC ก่อนบันทึก Nonce เพื่อกัน Pre-Auth Nonce Poisoning), และการ Mask Bit 255 ใน RFC 7748 X25519
- **Concurrent Racing (`overpass_service.dart`)**: อธิบายเหตุผลการใช้ `Completer` ใน True First-Win Racing ข้าม 4 Mirrors เพื่อลดเวลาตอบสนองโดยไม่ต้องรอ Mirror ที่ช้าที่สุด
- **Atomic File Write (`map_offline_service.dart`)**: อธิบายการดาวน์โหลดลงไฟล์ `.tmp` แล้วตรวจ `length > 0` ก่อน `rename()` เพื่อป้องกันไฟล์แผนที่ 0-byte เสียเมื่อสัญญาณเน็ตหลุดกลางคัน
- **Concurrency Lock (`safety_check_service.dart`)**: อธิบายการใช้ `_isTriggeringSos` lock + `timer.cancel()` ก่อนยิง SOS เพื่อป้องกัน Race Condition จาก Timer Tick ซ้ำ

---

## 3. Best Practices ประจำโปรเจกต์ BANTAWAN

### 3.1 การจัดการ Lifecycle ของ Singleton ใน `MultiProvider`
**ห้าม** ลงทะเบียน Singleton Service ด้วย `create:` เพราะเมื่อ Widget Tree ถูกทำลาย Flutter จะเรียก `dispose()` ทำลายทรัพยากรบลูทูธ/เสียงของทั้งระบบ — **ต้องใช้ `.value` เสมอ** (อ้างอิง `lib/main.dart`):
```dart
// ✅ ถูกต้อง: ใช้ .value สำหรับ Singleton Hardware/Mesh Services
ChangeNotifierProvider.value(value: NearbyService()),
ChangeNotifierProvider.value(value: EmergencyToolService()),
ChangeNotifierProvider.value(value: ConnectivityService()),
```

### 3.2 ความปลอดภัยของ `BuildContext` หลัง `await` (Async Gap Safety)
ทุกครั้งที่มี `await` ก่อนใช้ `context` (เช่น แสดง `SnackBar` หรือ `Navigator.pop`) ต้องตรวจสอบ `if (!mounted) return;` หรือ `if (!context.mounted) return;` เพื่อป้องกัน Runtime Exception

### 3.3 หลีกเลี่ยง Deprecated APIs
- ใช้ `.withValues(alpha: 0.25)` แทน `.withOpacity(0.25)` ที่ถูกยกเลิกใน Flutter รุ่นใหม่
- รัน `flutter analyze --no-fatal-infos` หลังแก้ไขโค้ดทุกครั้งให้ได้ **0 errors, 0 warnings**

### 3.4 Performance Guardrails สำหรับอุปกรณ์พกพา
- ห่อหุ้ม `CustomPaint` ที่วาดพื้นหลัง/แอนิเมชันซับซ้อนไว้ใน `RepaintBoundary` เพื่อลดภาระ GPU
- แยก UI ย่อยเป็น `StatelessWidget` พร้อม `const` constructor แทนการเขียน helper method เพื่อลดการ Rebuild เกินจำเป็น
- จำกัดขนาด Query จาก SQLite (`getRecentMessages(publicLimit: 100, privateLimit: 300)`) และมี Auto-Purge คุมขนาดดิสก์/RAM

### 3.5 Security & Offline Resilience Practices
- **Fail-Closed Encryption**: ห้ามส่งข้อความส่วนตัวเป็น Plaintext หากยังไม่มี X25519 Public Key ของผู้รับ
- **No Hardcoded Secrets**: อ่าน API Key ผ่าน `String.fromEnvironment` (`AppSecrets`) เท่านั้น และไม่ Commit `config/secrets.json` หรือ `android/key.properties`
- **Graceful Degradation**: ทุกการเรียกเครือข่าย/GPS ต้องมี `timeout(...)` และ Fallback (เช่น `Geolocator.getLastKnownPosition()`, `PoiCacheService`, `Direct-Line Bearing`)

### 3.6 มาตรฐาน Git Commit (Conventional Commits)
ใช้คำนำหน้า Commit ให้สอดคล้องกันเพื่อการไล่ประวัติใน `CHANGELOG.md`:
- `feat:` เพิ่มฟีเจอร์ใหม่ (เช่น `feat: add persistent SQLite V9 receipts for Data Mule`)
- `fix:` แก้ไขบั๊ก (เช่น `fix: guard SafetyCheckService against duplicate SOS triggers`)
- `perf:` ปรับปรุงความเร็ว/ลดการใช้แบตเตอรี่ (เช่น `perf: add 15s cooldown to Data Mule delivery`)
- `docs:` ปรับปรุงเอกสารและคู่มือ (เช่น `docs: add Database Schema and Coding Standards`)
- `test:` เพิ่มหรือปรับปรุง Unit Tests

