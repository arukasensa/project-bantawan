## 3.12 แผนการทดสอบระบบ (System Test Plan)

เพื่อให้มั่นใจว่าระบบ BANTAWAN สามารถปฏิบัติการได้อย่างถูกต้อง มีเสถียรภาพ และมีความมั่นคงปลอดภัยสูงสุดในสถานการณ์วิกฤต คณะผู้จัดทำได้วางแผนการทดสอบระบบออกเป็น 3 มิติหลัก ได้แก่ การทดสอบอัตโนมัติระดับหน่วยและวิดเจ็ต (Automated Unit & Widget Testing), การทดสอบการต้านทานภัยคุกคามทางไซเบอร์ (Security Attack Resistance Testing), และการทดสอบภาคสนามจำลองในพื้นที่ตัดขาดสัญญาณ (Field Ad-hoc Mesh Simulation Methodology) โดยการประเมินผลและตัวเลขผลการทดสอบจริงจะถูกนำเสนอในบทที่ 4

---

### 3.12.1 แผนการทดสอบอัตโนมัติระดับหน่วยและวิดเจ็ต (Automated Unit & Widget Test Suites)

ระบบ BANTAWAN มีชุดทดสอบอัตโนมัติที่พัฒนาขึ้นด้วย Flutter Test Framework ทั้งหมด **13 ไฟล์ชุดทดสอบ (รวม 71 กรณีทดสอบ)** จัดเก็บไว้ในไดเรกทอรี `test/` โดยจำแนกตามกลุ่มเป้าหมายเชิงฟังก์ชันออกเป็น 5 กลุ่มหลัก:

#### กลุ่มที่ 1: การทดสอบระบบกู้ชีพ การแพทย์ และการเอาชีวิตรอด (Survival & Medical Test Suites)
* **1. `test/first_aid_service_test.dart` (โมดูล `FirstAidService`):**
  * *ขอบเขตและวัตถุประสงค์:* ทดสอบการค้นหาและดึงเนื้อหาคู่มือปฐมพยาบาลฉุกเฉิน 12 หมวดหมู่ออฟไลน์ ตรวจสอบความถูกต้องของการจัดหมวดหมู่และคีย์เวิร์ด
* **2. `test/medical_facility_classifier_test.dart` (โมดูล `MedicalFacilityClassifier`):**
  * *ขอบเขตและวัตถุประสงค์:* ทดสอบความถูกต้องของอัลกอริทึมจำแนกประเภทสถานพยาบาล (โรงพยาบาล, คลินิก, ร้านขายยา) จากข้อมูล Overpass OSM JSON
* **3. `test/hike_service_test.dart` (โมดูล `HikeService`):**
  * *ขอบเขตและวัตถุประสงค์:* ทดสอบการคำนวณระยะทางเดินสะสม การบันทึกรอยทางเดิน GPS (Breadcrumb Trail) และการคำนวณมุมทิศ Bearing กลับจุดเริ่มต้น

#### กลุ่มที่ 2: การทดสอบโครงข่ายเมชไร้สายและการค้นหาโหนด (Mesh Networking & Discovery Test Suites)
* **4. `test/mesh_peer_discovery_test.dart` (โมดูล `NearbyService`):**
  * *ขอบเขตและวัตถุประสงค์:* ทดสอบการจัดการสถานะโหนดเพื่อนบ้าน (Direct, Relayed, Offline) ตามช่วงเวลาและตัวชี้วัดความสดใหม่
* **5. `test/nearby_scan_optimization_test.dart` (โมดูล `NearbyService`):**
  * *ขอบเขตและวัตถุประสงค์:* ทดสอบรอบเวลาการสแกนค้นหาโหนด การสลับโหมดพลังงาน และการหน่วงเวลาเพื่อลดการกินแบตเตอรี่
* **6. `test/mesh_relay_routing_test.dart` (โมดูล `NearbyService` Relay Engine):**
  * *ขอบเขตและวัตถุประสงค์:* ทดสอบตรรกะการส่งต่อแบบ Multi-hop Silent Relay การลดทอนค่า Hop Count (`ttl - 1`) และการสกัดกั้นแพ็กเก็ตที่เคยส่งมาแล้ว

#### กลุ่มที่ 3: การทดสอบระบบคนเดินสารและความทนทานต่อการตัดขาดสัญญาณ (Data Mule DTN Test Suites)
* **7. `test/mule_envelope_test.dart` (โมเดล `MuleEnvelope`):**
  * *ขอบเขตและวัตถุประสงค์:* ทดสอบการสร้างซองจดหมายคนเดินสาร การถอดรหัสเพย์โหลด และการตรวจสอบเงื่อนไขเวลาหมดอายุ 24 ชั่วโมง
* **8. `test/multi_carrier_mule_test.dart` (โมดูล `NearbyService` Mule Sync):**
  * *ขอบเขตและวัตถุประสงค์:* ทดสอบการส่งต่อซองจดหมายระหว่างคนเดินสารหลายทอด (Multi-Carrier) และการควบคุมเพดาน `maxHops <= 5`

#### กลุ่มที่ 4: การทดสอบเซสชันการสื่อสารและระบบฐานข้อมูล (Identity, Conversation & Notification Test Suites)
* **9. `test/mesh_identity_conversation_test.dart` (โมดูล `NearbyService` และ `ChatDatabaseHelper`):**
  * *ขอบเขตและวัตถุประสงค์:* ทดสอบการจัดการคู่สนทนา การสร้าง Session ID และการแยกแยะห้องแชทด้วย Node ID ถาวร
* **10. `test/notification_service_test.dart` (โมดูล `NotificationService`):**
  * *ขอบเขตและวัตถุประสงค์:* ทดสอบการสร้างและกำหนดคุณสมบัติของช่องทางการแจ้งเตือน (Notification Channels) ให้ถูกต้องตามข้อกำหนด Android 8.0+

#### กลุ่มที่ 5: การทดสอบส่วนต่อประสานผู้ใช้และการรองรับหลายภาษา (UI & Localization Test Suites)
* **11. `test/language_provider_test.dart` (โมดูล `LanguageProvider`):**
  * *ขอบเขตและวัตถุประสงค์:* ทดสอบการสลับภาษาของระบบ (ภาษาไทยและภาษาอังกฤษ) และการคงสถานะภาษาใน SharedPreferences
* **12. `test/localization_coverage_test.dart` (ระบบ l10n Localization):**
  * *ขอบเขตและวัตถุประสงค์:* ตรวจสอบความครอบคลุมของคีย์แปลภาษาในไฟล์ `app_th.arb` และ `app_en.arb` ให้ตรงกันครบ 100% ไม่มีข้อความตกหล่น
* **13. `test/widget_test.dart` (โมดูล `MyApp` / `HomeScreen`):**
  * *ขอบเขตและวัตถุประสงค์:* ทดสอบวงจรชีวิตการเรนเดอร์วิดเจ็ตเริ่มต้น และการตรวจสอบความถูกต้องของการโหลดโครงสร้างหน้าจอหลัก

---

### 3.12.2 แผนการทดสอบความมั่นคงปลอดภัยและการต้านทานการโจมตี (Security Attack Resistance Testing)

เพื่อพิสูจน์ความมั่นคงปลอดภัยของโปรโตคอล `ENC_V5` ระบบได้วางแผนการทดสอบจำลองการโจมตี 3 รูปแบบ:

```mermaid
flowchart TD
    subgraph Attack_Simulation ["แผนการทดสอบจำลองการโจมตีทางไซเบอร์ (Security Attack Test Cases)"]
        TC1["กรณีที่ 1: การโจมตีด้วยการส่งแพ็กเก็ตซ้ำ\n(Replay Attack Simulation)"]
        TC2["กรณีที่ 2: การดัดแปลงเนื้อหาและข้อมูลส่วนหัว\n(Tampering & Cut-and-paste Attack)"]
        TC3["กรณีที่ 3: การสวมรอยเป็นผู้รับปลายทาง\n(Recipient Spoofing Attack)"]
    end

    TC1 --> Expected1["ผลที่คาดหวัง:\nLruNonceCache ปฏิเสธแพ็กเก็ตทันที\nไม่ประมวลผลคำสั่งซ้ำ"]
    TC2 --> Expected2["ผลที่คาดหวัง:\nการตรวจสอบ HMAC-SHA256 ล้มเหลว\nปฏิเสธการถอดรหัสและแจ้งเตือน"]
    TC3 --> Expected3["ผลที่คาดหวัง:\nไม่สามารถสังเคราะห์ Shared Secret ได้\nไม่สามารถถอดรหัสข้อความได้"]
```

**รูปที่ 3.10:** แผนภาพผังกรณีทดสอบความมั่นคงปลอดภัยของระบบ BANTAWAN

1. **กรณีทดสอบที่ 1: การโจมตีด้วยการส่งแพ็กเก็ตซ้ำ (Replay Attack Test):**
   * *วิธีการ:* บันทึกแพ็กเก็ต `ENC_V5` ที่ถูกต้องไว้ แล้วจำลองการส่งแพ็กเก็ตเดิมซ้ำเข้ามายังโหนดผู้รับผ่านเครือข่ายเมช
   * *เกณฑ์การประเมิน:* ระบบต้องตรวจพบว่า `nonceKey = '$ephemeralPubHex::$ivBase64'` มีอยู่แล้วใน `LruNonceCache` และต้องปฏิเสธการถอดรหัสทันที พร้อมแจ้งเตือน *"🚨 ตรวจพบการส่งแพ็กเก็ตซ้ำ (Replay Attack)"*
2. **กรณีทดสอบที่ 2: การดัดแปลงข้อมูลส่วนหัวและไซเฟอร์เท็กซ์ (Tampering & Integrity Test):**
   * *วิธีการ:* สุ่มแก้ไขบิตข้อมูลใน `cipherBase64`, สลับค่า `recipientId`, หรือดัดแปลงค่า `timestamp` ในเพย์โหลด
   * *เกณฑ์การประเมิน:* กลไก Full AAD Binding ต้องส่งผลให้ค่า `expectedMac` ที่คำนวณได้ไม่ตรงกับ `receivedMac` และระบบต้องทิ้งแพ็กเก็ตทันทีโดยไม่นำไปประมวลผล
3. **กรณีทดสอบที่ 3: การสวมรอยผู้รับ (Recipient Spoofing Test):**
   * *วิธีการ:* นำแพ็กเก็ตที่ส่งถึงโหนด A ไปเปิดบนโหนด B ซึ่งไม่มีกุญแจส่วนตัวคงที่ของโหนด A
   * *เกณฑ์การประเมิน:* โหนด B จะต้องไม่สามารถสังเคราะห์ Shared Secret ที่ถูกต้องได้ และกระบวนการตรวจสอบ MAC ต้องล้มเหลว ทำให้เนื้อหาได้รับการปกป้องเป็นความลับโดยสมบูรณ์

---

### 3.12.3 แผนการทดสอบภาคสนามจำลองในพื้นที่ตัดขาดสัญญาณ (Field Simulation Methodology)

เพื่อให้ได้ข้อมูลเชิงประจักษ์ในสภาพแวดล้อมทางกายภาพจริง คณะผู้จัดทำได้กำหนดระเบียบวิธีทดสอบภาคสนาม ดังนี้:

1. **สภาพแวดล้อมและอุปกรณ์ทดสอบ (Testbeds & Simulation Environments):**
   * **การจำลองผ่านอุปกรณ์เสมือน (Android Virtual Device: AVD):** ใช้ Android Emulator ใน Android Studio เพื่อทดสอบการทำงานของฟังก์ชันทั่วไป การจัดวางส่วนติดต่อผู้ใช้ (UI Layout & Responsive Design) บนความละเอียดหน้าจอที่หลากหลาย การสลับภาษา (Localization) และการตรวจสอบตรรกะฐานข้อมูล SQLite ออฟไลน์
   * **การทดสอบบนอุปกรณ์ฮาร์ดแวร์จริง (Physical Android Devices):** เนื่องจาก Android Emulator มีข้อจำกัดทางเทคนิคที่ไม่สามารถจำลองคลื่นวิทยุ Bluetooth Low Energy (BLE) Advertising/Scanning ระหว่างเครื่องเสมือนข้ามโฮสต์ และไม่รองรับการส่งผ่านข้อมูล Google Nearby Connections แบบไร้สายจริง การทดสอบโครงข่ายเมชไร้สาย การส่งต่อแบบ Multi-hop และระบบคนเดินสาร Data Mule จึงจำเป็นต้องใช้อุปกรณ์สมาร์ตโฟนระบบปฏิบัติการ Android จริงจำนวน 3 ถึง 5 เครื่อง (ต่างรุ่นและต่างผู้ผลิต) เพื่อทดสอบความเข้ากันได้
   * **การตัดขาดโครงสร้างพื้นฐาน:** ปิดการเชื่อมต่อเครือข่ายเซลลูลาร์ (Cellular Data) และอินเทอร์เน็ตผ่านซิมการ์ดบนอุปกรณ์จริงทั้งหมด โดยเปิดเฉพาะฮาร์ดแวร์ Bluetooth และ Wi-Fi เพื่อจำลองสภาวะตัดขาดจากโครงสร้างพื้นฐาน 100% ตามข้อกำหนด NFR-01
2. **การจัดวางทอพอโลยีการทดสอบ (Test Topologies):**
   * **Topology A (Linear Chain Multi-hop):** จัดวางโหนดเป็นแถวตรงระยะห่างโหนดละ 20–40 เมตร เพื่อทดสอบการส่งต่อข้อความ 2 ทอด (A -> B -> C) และ 3 ทอด (A -> B -> C -> D)
   * **Topology B (Clustered Star):** จัดวางโหนดรอบจุดศูนย์กลาง เพื่อทดสอบการกระจายสัญญาณเตือนภัย SOS แบบ Controlled Flooding และการรับมือสภาวะโหนดหนาแน่น
   * **Topology C (Partitioned Mesh with Data Mule):** จัดวางโหนด 2 กลุ่มให้อยู่ห่างกันเกินระยะสัญญาณวิทยุ (เช่น 200–500 เมตร หรือมีอาคารบดบัง) แล้วให้ผู้ทดสอบถือสมาร์ตโฟนที่เป็นโหนดคนเดินสารเดินข้ามระหว่างสองกลุ่ม เพื่อทดสอบการนำพาและส่งมอบซองจดหมาย `MuleEnvelope`
3. **ตัวชี้วัดสมรรถนะของระบบ (Key Performance Metrics):**
   * **อัตราการส่งสำเร็จของแพ็กเก็ต (Packet Delivery Ratio: PDR):** อัตราส่วนร้อยละของแพ็กเก็ตที่ส่งถึงปลายทางสำเร็จเทียบกับจำนวนแพ็กเก็ตทั้งหมดที่ส่งออก
   * **ความหน่วงเวลาในการส่งผ่านข้อมูล (End-to-End Latency):** เวลาที่ใช้ตั้งแต่ผู้ส่งกดส่ง จนกระทั่งผู้รับได้รับแพ็กเก็ต (หน่วยเป็นมิลลิวินาทีหรือวินาที)
   * **การสิ้นเปลืองพลังงานแบตเตอรี่ (Battery Drain Rate):** บันทึกอัตราร้อยละของประจุแบตเตอรี่ที่ลดลงต่อชั่วโมง เปรียบเทียบระหว่างสภาวะเปิดใช้งานเมชสแตนด์บาย, ขณะส่งข้อมูลต่อเนื่อง, และเปรียบเทียบระหว่างธีมสว่างกับ Tactical Dark Theme

---

## 3.13 สรุปบทที่ 3 (Chapter Summary)

บทที่ 3 ได้นำเสนอระเบียบวิธีวิจัยและสถาปัตยกรรมทางวิศวกรรมซอฟต์แวร์ของโครงงาน BANTAWAN อย่างเป็นรูปธรรมและเชื่อมโยงกับซอร์สโค้ดที่มีอยู่จริงในคลังโปรแกรม:
1. **กระบวนการดำเนินงาน:** ยึดถือแนวทาง Iterative Feature-Driven Engineering ที่พัฒนาเป็นรอบย่อยและทดสอบทวนสอบอัตโนมัติอย่างเข้มงวด ผ่านแผนการดำเนินงาน 4 ระยะ 17 สัปดาห์
2. **สถาปัตยกรรม 4 เลเยอร์:** แบ่งแยกหน้าที่อย่างชัดเจนระหว่าง Presentation Layer, State Management Layer (Provider), Domain Service Layer, และ Data Persistence Layer (SQLite Schema V7)
3. **โปรโตคอลโครงข่ายเมช:** กำหนดสถาปัตยกรรมแพ็กเก็ต `NearbyMessage`, อัลกอริทึม Multi-hop Flooding พร้อมการลดทอน Hop Count, แคชจำกัดขนาด `LruMessageIdCache` (1,000 รายการ), ระบบส่งตอบรับย้อนรอย RPRT Unicast ACK (`_reversePathTable` 2,000 รายการ), และระบบคนเดินสาร `MuleEnvelope` (`maxHops = 5`)
4. **ความมั่นคงปลอดภัย:** ใช้โปรโตคอล `ENC_V5` บนฐานของ Ephemeral-Static ECDH (Curve25519) + AES-256-CTR + HMAC-SHA256 พร้อม Full AAD Binding และยอมรับข้อจำกัดด้าน Sender Non-repudiation อย่างโปร่งใส โดยมีกลไก QR Fingerprint ชดเชยในทางปฏิบัติ
5. **แผนการทดสอบ:** วางกรอบการทดสอบอัตโนมัติ 13 ไฟล์ 71 กรณีทดสอบ, การทดสอบการต้านทานภัยคุกคามทางไซเบอร์, และการทดสอบภาคสนามจำลอง

#### การสังเคราะห์ความเชื่อมโยงเชิงสถาปัตยกรรม (Architectural Traceability Matrix):
* **มิติการแจ้งเตือนภัยฉุกเฉิน (Emergency Alert):** ข้อกำหนด FR-01 (SOS Broadcast) เชื่อมโยงกับ `sos_screen.dart` (กลไกหน่วงเวลากดค้าง 1.2 วินาที) และ `nearby_service.dart` (`sendLocalSOS`, TTL 5) ทวนสอบความถูกต้องผ่าน Automated Widget Test และ Field SOS Broadcast Simulation
* **มิติการเฝ้าระวังอัตโนมัติ (Dead Man's Switch):** ข้อกำหนด FR-02 (Safety Check-in) เชื่อมโยงกับ `safety_check_service.dart` (ตัวนับเวลาถอยหลังและ Warning Phase) ทวนสอบความถูกต้องผ่าน Automated Timer Unit Test และ Expired Trigger Verification
* **มิติการสื่อสารเฉพาะกิจหลายทอด (Multi-hop Mesh):** ข้อกำหนด FR-03 (Mesh Chat) เชื่อมโยงกับ `nearby_service.dart` (Controlled Flooding + RPRT Unicast ACK) ทวนสอบความถูกต้องผ่าน `test/mesh_relay_routing_test.dart` และ Field Topology A Linear Test
* **มิติการสื่อสารทนทานต่อการตัดขาด (DTN):** ข้อกำหนด FR-04 (Data Mule DTN) เชื่อมโยงกับ `mule_envelope.dart` (`maxHops = 5`) และ `chat_database_helper.dart` V8 ทวนสอบความถูกต้องผ่าน `test/multi_carrier_mule_test.dart` และ Field Topology C Partitioned Test
* **มิติความมั่นคงปลอดภัย (Security & Cryptography):** ข้อกำหนด FR-05 (E2EE) เชื่อมโยงกับ `crypto_mesh_service.dart` (ENC_V5: Ephemeral-Static ECDH + CTR + HMAC) ทวนสอบความถูกต้องผ่าน Tampering Test, Replay Attack Test, และ QR Fingerprint Verification
* **มิติแผนที่และการนำทางออฟไลน์ (Offline GIS):** ข้อกำหนด FR-06 (Offline GIS Map) เชื่อมโยงกับ `map_offline_service.dart` (Tile Caching) และ `routing_repository_impl.dart` ทวนสอบความถูกต้องผ่าน Offline Tile Loading Test และ Geodesic Distance Math Verification
* **มิติการควบคุมทรัพยากรหน่วยความจำ (Memory Footprint):** ข้อกำหนด NFR-04 (Bounded Memory) เชื่อมโยงกับ `LruMessageIdCache` (1,000 IDs) และ `LruNonceCache` (2,000 Nonces, TTL 15m) ทวนสอบความถูกต้องผ่าน Long-run Ingress Packet Flooding และ Memory Profile Inspection
* **มิติประสิทธิภาพการใช้พลังงาน (Power Efficiency):** ข้อกำหนด NFR-05 (Power Efficiency) เชื่อมโยงกับ Tactical Dark Theme (`#000000`, AMOLED 0 mA) และ GPS `distanceFilter: 5m` ทวนสอบความถูกต้องผ่านการวัดอัตราการคายประจุแบตเตอรี่ (AMOLED vs Light Theme)

แผนการดำเนินงาน สถาปัตยกรรม และระเบียบวิธีการทดสอบที่ได้กำหนดขึ้นในบทนี้ จะถูกนำไปใช้ปฏิบัติการทดสอบจริงเพื่อเก็บรวบรวมข้อมูล วิเคราะห์ผลลัพธ์เชิงตัวเลข และประเมินประสิทธิภาพของระบบ ซึ่งจะรายงานอย่างละเอียดใน **บทที่ 4 ผลการทดลองและการประเมินประสิทธิภาพ (Experimental Results & Evaluation)** ต่อไป
