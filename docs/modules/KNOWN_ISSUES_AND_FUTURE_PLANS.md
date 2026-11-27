# Known Issues & Future Plans — ข้อจำกัดที่ทราบและแผนการพัฒนาต่อ

**โครงการ**: BANTAWAN (Personal Safety Support & Emergency Communication System)  
**สถานะปัจจุบัน**: Production Candidate / Academic Thesis Ready (`v1.0.0` / `CHANGELOG v1.10.0`)

---

## 1. ปัญหาและข้อจำกัดที่ทราบอยู่ในปัจจุบัน (Known Issues & Limitations)

ตารางด้านล่างรวบรวมข้อจำกัดทางเทคนิค สภาพแวดล้อมฮาร์ดแวร์ และข้อจำกัดของแพลตฟอร์มที่ทราบอยู่จริง พร้อมแนวทางบรรเทาปัญหา (Mitigation / Workaround) ในเวอร์ชันปัจจุบัน:

| ลำดับ | ปัญหา / ข้อจำกัด | สาเหตุเชิงเทคนิค | แนวทางรับมือในปัจจุบัน (Mitigation) |
| :---: | :--- | :--- | :--- |
| **1** | **เพดานขนาดไฟล์สื่อในแชท Mesh (~32 KB)** | คลื่น BLE + Nearby Connections Byte Payload มีแบนด์วิดท์จำกัดและต้องส่งต่อข้ามโหนดสูงสุด 5 ทอด หากไฟล์ใหญ่เกินไปจะทำให้การรีเลย์ช้าหรือหลุด | บังคับ Guard ขนาดหลังเข้ารหัส E2EE ไม่เกิน `32 KB`, แนะนำส่งรูปความละเอียดย่อและคลิปเสียงสั้น (4–5 วินาที) |
| **2** | **ระบบประหยัดแบตเตอรี่ OEM ปิดการทำงานเบื้องหลัง (Android Doze Mode)** | ผู้ผลิตมือถือบางรุ่น (Xiaomi, Oppo, Vivo, Huawei) ตัดการทำงาน Background Service เมื่อจอล็อกนานๆ ทำให้ Safety Check-in หรือการสแกน Mesh หยุดชั่วคราว | แนะนำให้ผู้ใช้ตั้งค่า Battery Optimization ของแอปเป็น **Unrestricted (ไม่จำกัด)** และใช้ Android Foreground Notification ใน `HikeService` |
| **3** | **ฟีเจอร์ P2P Mesh (`nearby_connections`) รองรับเฉพาะ Android เป็นหลัก** | ปลั๊กอิน `nearby_connections` ใช้ Google Play Services Nearby API ของ Android ซึ่งไม่ทำงานร่วมข้ามแพลตฟอร์มกับ iOS โดยตรง | แพลตฟอร์มหลักของโครงงานเน้น Android 5.0+ (แนะนำ Android 11–15); วางแผนเชื่อม iOS MultipeerConnectivity / BLE GATT ในอนาคต |
| **4** | **สัญญาณ GPS ภายในอาคารหนาหรือใต้ดินจับช้า** | คลื่นดาวเทียม GNSS ถูกลดทอนในอาคาร ทำให้ `getCurrentPosition()` อาจค้างหรือ Timeout | เพิ่ม Timeout 10 วินาทีพร้อม Fallback ใช้ `getLastKnownPosition()` และยังคงยิง Mesh SOS / SMS ได้แม้ยังจับพิกัดใหม่ไม่ได้ |
| **5** | **ข้อจำกัด Rate Limit ของ OSRM Public Server** | เซิร์ฟเวอร์สาธารณะ `router.project-osrm.org` อาจจำกัดคำขอหรือตอบช้าในช่วงใช้งานหนาแน่น | ตั้ง Client Timeout 8 วินาที และสลับเป็นโหมด **Offline Direct-Line Bearing** + ปุ่มเปิดต่อใน Google Maps โดยอัตโนมัติ |
| **6** | **คีย์ API ใน `--dart-define` ฝังอยู่ในไบนารี APK** | แอปไม่มี Backend Proxy กลาง จึงต้องส่ง `LONGDO_API_KEY` เข้าไบนารีตอนคอมไพล์ ซึ่งผู้เชี่ยวชาญสามารถ Reverse Engineer ออกมาได้ | แยกคีย์ออกจาก Git ด้วย `config/secrets.json`, จำกัดสิทธิ์/โควตาคีย์ที่ฝั่ง Longdo และรองรับการทำงานสมบูรณ์แม้ไม่ใส่คีย์ (ใช้ OSM Overpass แทน) |
| **7** | **การรัน `flutter test` บน Windows 11 ที่มี Smart App Control** | นโยบาย Smart App Control ของ Windows 11 บางเครื่องบล็อกไบนารี `flutter_tester.exe` ที่ไม่ได้เซ็นชื่อแบบ EV | ยืนยัน Unit Tests อัตโนมัติบน Linux Runner ใน GitHub Actions CI/CD (`.github/workflows/android_build.yml`) ทุกครั้งที่ Push |
| **8** | **ขนาดไฟล์หน้าจอบางไฟล์ยังมีขนาดใหญ่** | หน้าจออย่าง `survival_tools_screen.dart` และ `home_screen.dart` รวมหลายวิดเจ็ตไว้ในไฟล์เดียว | ทำงานได้เสถียรและผ่าน `flutter analyze` 0 errors/warnings แล้ว และถูกจัดอยู่ในแผน Refactoring Phase 4 |

---

## 2. ความสำเร็จที่พัฒนาเสร็จสมบูรณ์แล้ว (Completed Milestones: v1.0.0 – v1.10.0)

- ✅ **Core Offline-First Foundation**: ระบบหน้าหลัก, สภาพอากาศ/PM2.5/AQI 7 วัน, แผนที่ 3 สไตล์พร้อม Atomic Offline Tile Cache, คู่มือปฐมพยาบาล 12 หัวข้อ + TTS 2 ภาษา + จังหวะ CPR 110 BPM, เครื่องมือยังชีพ + Hike Backtrack
- ✅ **5-Hop Offline P2P Mesh Network**: เชื่อมต่อ BLE + Wi-Fi Direct (`P2P_CLUSTER`), รีเลย์อัตโนมัติสูงสุด 5 ทอด, Reverse-Path Unicast ACK (`✓`/`✓✓`), Route Poisoning (`PEER_UNREACHABLE`), และ Persistent Anti-Replay
- ✅ **Production Cryptography & Identity Verification**: Ephemeral-Static X25519 ECDH (RFC 7748), HKDF-SHA256, AES-256-CTR + Constant-Time HMAC-SHA256 AEAD, ลายเซ็นดิจิทัลอสมมาตร **XEdDSA (`DATA_SIG_V3`)**, และยืนยันตัวตนผ่าน **QR Code Fingerprint**
- ✅ **Data Mule Store-Carry-and-Forward**: ฝากซองจดหมาย E2EE กับคนเดินสาร 1–3 คนพร้อมกัน, ส่งต่อได้ 5 ทอด, Anti-Storm Per-Peer Cache + 15s Delivery Cooldown, และตารางใบเสร็จถาวร `mule_receipts` ใน **SQLite Schema V9**
- ✅ **Safety Check-in & CI/CD**: Dead Man's Switch พร้อม Concurrency Lock + GPS Fallback และ GitHub Actions Release APK Pipeline

---

## 3. ฟีเจอร์ที่วางแผนจะเพิ่ม (Planned Features)

### ระยะสั้น (Short-Term — Phase 4: Architecture & Reliability Hardening)
1. **Android Foreground Service สำหรับ Mesh & Safety Check-in**: พัฒนา Native Foreground Service แยกเฉพาะ เพื่อให้เครือข่าย Mesh และตัวนับถอยหลังทำงานต่อเนื่องแม่นยำแม้จอล็อกเป็นเวลานาน
2. **Decouple State Management & Modular Widget Refactoring**: แยก `Provider` ออกจาก Singleton Services และแตกไฟล์หน้าจอขนาดใหญ่ (`home_screen.dart`, `survival_tools_screen.dart`) เป็น Sub-Widgets ย่อย พร้อมย้ายข้อมูลคู่มือปฐมพยาบาลไปเป็นไฟล์ JSON Asset (`assets/data/first_aid.json`)
3. **Offline Media Chunking**: แบ่งส่งไฟล์ภาพ/เสียงขนาดใหญ่กว่า 32 KB เป็น Chunk ย่อยพร้อม Checksum เพื่อรองรับการส่งภาพสถานที่เกิดเหตุที่คมชัดขึ้นในเครือข่าย Mesh
4. **Pre-bundled Regional Map Packs**: เพิ่มตัวจัดการดาวน์โหลดแผนที่ระดับอำเภอ/จังหวัดเป็นชุด (`.mbtiles` หรือ Zip Tile Pack) ล่วงหน้าในคลิกเดียว

### ระยะยาว (Long-Term — Phase 5: Next-Generation Emergency Connectivity)
1. **LoRa / Meshtastic Hardware Bridge**: เชื่อมต่ออุปกรณ์วิทยุ LoRa (433/915 MHz) ผ่าน Bluetooth เพื่อให้แอป BANTAWAN ส่งสัญญาณ SOS และพิกัดข้ามภูเขา/ป่าลึกได้ไกล **5–15+ กิโลเมตร** โดยไม่พึ่งเสาสัญญาณมือถือ
2. **Cross-Platform Mesh (iOS ↔ Android)**: พัฒนา Transport Layer เสริมบน **BLE GATT Mesh** เพื่อให้อุปกรณ์ iOS และ Android สื่อสารแชทออฟไลน์และแลกเปลี่ยนซอง Data Mule ข้ามระบบปฏิบัติการได้
3. **Emergency Rescue Center Gateway Mode**: โหมดโหนดศูนย์กู้ภัย (Gateway Node) ที่เมื่อโหนดใดเดินกลับเข้ามาในพื้นที่ที่มีสัญญาณอินเทอร์เน็ต จะช่วยซิงก์พิกัด SOS และข้อความฉุกเฉินจากพื้นที่ภัยพิบัติขึ้นสู่ศูนย์ประสานงานกู้ภัยโดยอัตโนมัติ (แบบ Opt-in เข้ารหัส)
4. **Low-Earth Orbit (LEO) Satellite SOS Integration**: รองรับการเชื่อมต่อ API ส่งข้อความฉุกเฉินผ่านดาวเทียมของระบบปฏิบัติการ Android/iOS รุ่นใหม่เมื่อเปิดให้แอปภายนอกเรียกใช้

---

## 4. แนวทางการพัฒนาต่อสำหรับผู้สืบทอดโครงงาน (Guidelines for Future Developers)

1. **รักษาหลัก Offline-First เป็นอันดับแรก**: ฟีเจอร์ใหม่ทุกตัวต้องออกแบบโหมด Fallback เมื่อไม่มีอินเทอร์เน็ตและไม่มี GPS ก่อนเสมอ
2. **เพิ่ม Automated Integration Tests**: ขยายชุดทดสอบจาก Unit Tests ปัจจุบัน (`test/mesh_*_test.dart`, `test/multi_carrier_mule_test.dart`) ไปสู่ Widget Tests และ Multi-Device Mesh Field Benchmark (วัด Latency, Delivery Ratio และ Battery Drain จริงที่ 1–5 Hops)
3. **ยึดมาตรฐานการเข้ารหัสและโค้ดเดิม**: ปฏิบัติตาม [`CODING_STANDARDS.md`](../rules/CODING_STANDARDS.md) และรักษาความเป็น Zero-Knowledge ของโหนดกลางทางในทุกฟีเจอร์ที่ต่อยอด

