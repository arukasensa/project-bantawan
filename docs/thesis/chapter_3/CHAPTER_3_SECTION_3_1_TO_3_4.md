# บทที่ 3
# วิธีการดำเนินงานและการออกแบบสถาปัตยกรรมระบบ (Methodology & System Architecture)
## โครงงาน: ระบบสนับสนุนความปลอดภัยส่วนบุคคลบนสมาร์ตโฟน (BANTAWAN)

---

บทที่ 3 นำเสนอระเบียบวิธีวิจัย กระบวนการดำเนินงานทางวิศวกรรมซอฟต์แวร์ การวิเคราะห์ความต้องการ สถาปัตยกรรมระบบ 4 เลเยอร์ และแผนภาพยูสเคสของระบบสนับสนุนความปลอดภัยส่วนบุคคลบนสมาร์ตโฟน (BANTAWAN) โดยเนื้อหาทั้งหมดอ้างอิงจากโครงสร้างไดเรกทอรี สถาปัตยกรรมโมดูล และซอร์สโค้ดที่มีอยู่จริงในระบบ เพื่อเป็นพิมพ์เขียวทางวิศวกรรมที่ถูกต้องและสามารถตรวจสอบย้อนกลับได้ (Traceable) ทุกขั้นตอน

---

## 3.1 ระเบียบวิธีและแผนการดำเนินงาน (Development Methodology & Work Plan)

### 3.1.1 รูปแบบกระบวนการพัฒนาระบบ (Development Process Model)
การพัฒนาโครงงาน BANTAWAN ดำเนินการภายใต้ **กระบวนการพัฒนาเชิงวิศวกรรมแบบวนซ้ำตามสถาปัตยกรรมฟังก์ชัน (Iterative Feature-Driven Engineering Process)** ซึ่งเป็นการพัฒนาที่มุ่งเน้นการส่งมอบฟังก์ชันการทำงานหลัก (Features) เป็นรอบ ๆ โดยไม่มีการแบ่งรอบตามกรอบการทำงานแบบ Agile Sprint เชิงพาณิชย์ที่มีการประเมิน Story Points อย่างเป็นทางการ หากแต่ใช้การพัฒนาและทดสอบเชิงลึกทีละโมดูลย่อย (Feature-First Isolation) ร่วมกับการทดสอบทวนสอบอัตโนมัติ (Automated Regression Testing) ในทุกรอบของการพัฒนา

วงจรการพัฒนาในแต่ละรอบของแต่ละฟังก์ชันประกอบด้วย 4 ขั้นตอนหลัก:
1. **การวิเคราะห์ข้อจำกัดทางกายภาพและระบบปฏิบัติการ (Physical & OS Constraint Analysis):** สำรวจข้อจำกัดของฮาร์ดแวร์สมาร์ตโฟน เช่น การปิดกั้นพื้นหลังของระบบปฏิบัติการ Android (Doze Mode), การลดทอนสัญญาณวิทยุตามระยะทาง (FSPL), และการบริโภคพลังงานแบตเตอรี่ (ตามที่ได้วิเคราะห์ไว้ในบทที่ 2 หัวข้อ 2.2 และ 2.3)
2. **การออกแบบและพัฒนาโมดูลบริการแกนกลาง (Core Service Implementation):** พัฒนาคลาสบริการเดี่ยว (Singleton Service) ในภาษา Dart และ Kotlin เพื่อจัดการตรรกะระดับล่าง เช่น `NearbyService`, `CryptoMeshService`, และ `ChatDatabaseHelper`
3. **การพัฒนาส่วนต่อประสานผู้ใช้ทางยุทธวิธี (Tactical UI Implementation):** ออกแบบหน้าจอและวิดเจ็ตใน `lib/features/*/screens/` ให้เชื่อมต่อกับบริการผ่านรูปแบบการจัดการสถานะ `Provider` พร้อมทั้งใช้จานสีมืดสนิท (Tactical Dark Palette) เพื่อประหยัดพลังงานจอแสดงผล AMOLED (ตามบทที่ 2 หัวข้อ 2.7)
4. **การทดสอบอัตโนมัติและการตรวจสอบพฤติกรรมจริง (Automated Testing & Behavioral Verification):** เขียนชุดทดสอบอัตโนมัติในไดเรกทอรี `test/` เพื่อตรวจสอบตรรกะของโปรโตคอล การเข้ารหัสลับ และการกำหนดเส้นทางแพ็กเก็ต ก่อนนำไปทดสอบบนอุปกรณ์จริง

---

### 3.1.2 แผนและระยะเวลาการดำเนินงาน (Project Timeline & Milestones)
การดำเนินงานพัฒนาโครงงานระบบสนับสนุนความปลอดภัยส่วนบุคคลบนสมาร์ตโฟน ได้แบ่งขั้นตอนการทำงานออกเป็น 8 กิจกรรมหลัก ครอบคลุมระยะเวลา 17 สัปดาห์ตลอดภาคการศึกษา โดยจำแนกออกเป็น 4 ระยะการดำเนินงานหลัก (Phased Milestones) ดังแสดงในผังลำดับเวลาและรายละเอียดกิจกรรมต่อไปนี้:

```mermaid
gantt
    title แผนการดำเนินงานพัฒนาโครงงาน BANTAWAN ตลอดภาคการศึกษา (17 สัปดาห์)
    dateFormat  X
    axisFormat สัปดาห์ที่ %d
    
    section ระยะที่ 1: เตรียมการ
    1. ศึกษาและเข้าใจปัญหา               :active, p1, 1, 4
    2. สืบค้นข้อมูลและทบทวนวรรณกรรม      :active, p2, 3, 7
    
    section ระยะที่ 2: วิเคราะห์/ออกแบบ
    3. วิเคราะห์ความต้องการเชิงระบบ       :active, p3, 4, 8
    4. ออกแบบสถาปัตยกรรมและฐานข้อมูล     :active, p4, 7, 11
    
    section ระยะที่ 3: พัฒนาและสร้างระบบ
    5. พัฒนาโปรแกรมประยุกต์และโมดูลแกนกลาง :active, p5, 9, 14
    
    section ระยะที่ 4: ทดสอบ/ประเมินผล
    6. ทดสอบและปรับปรุงประสิทธิภาพระบบ    :active, p6, 12, 16
    7. การประเมินผลและการทดสอบภาคสนาม    :active, p7, 15, 17
    8. จัดทำเอกสารและเล่มปริญญานิพนธ์     :active, p8, 16, 18
```

#### รายละเอียดกิจกรรมการดำเนินงานจำแนกตามระยะ (Project Phases & Deliverables):

1. **ระยะที่ 1: การศึกษาปัญหาและทบทวนวรรณกรรม (สัปดาห์ที่ 1–6)**
   * **กิจกรรมที่ 1 (สัปดาห์ที่ 1–3): ศึกษาและเข้าใจปัญหา (Problem Understanding)**
     * *การดำเนินงาน:* สำรวจปัญหาความล้มเหลวของการสื่อสารในพื้นที่ประสบภัยพิบัติ และข้อจำกัดของแอปพลิเคชันความปลอดภัยทั่วไปที่พึ่งพาอินเทอร์เน็ต
     * *ผลลัพธ์ (Deliverables):* กรอบปัญหา วัตถุประสงค์ และขอบเขตของโครงงาน (บทที่ 1)
     * *สถานะ:* ดำเนินการสำเร็จตามแผน (Plan / Actual: 100%)
   * **กิจกรรมที่ 2 (สัปดาห์ที่ 3–6): การสืบค้นข้อมูลและทบทวนวรรณกรรม (Literature Review)**
     * *การดำเนินงาน:* ทบทวนทฤษฎี MANET, DTN, ECC Curve25519, และ OpenStreetMap
     * *ผลลัพธ์ (Deliverables):* เอกสารทบทวนวรรณกรรมและกรอบทฤษฎีวิศวกรรม (บทที่ 2)
     * *สถานะ:* ดำเนินการสำเร็จตามแผน (Plan / Actual: 100%)

2. **ระยะที่ 2: การวิเคราะห์ความต้องการและการออกแบบสถาปัตยกรรม (สัปดาห์ที่ 4–10)**
   * **กิจกรรมที่ 3 (สัปดาห์ที่ 4–7): การวิเคราะห์ความต้องการเชิงระบบ (Requirements Analysis)**
     * *การดำเนินงาน:* กำหนดข้อกำหนดเชิงหน้าที่ (FR-01 ถึง FR-10) และข้อกำหนดที่ไม่ใช่เชิงหน้าที่ (NFR-01 ถึง NFR-06)
     * *ผลลัพธ์ (Deliverables):* ตารางจำแนกความต้องการเชิงระบบและขอบเขตฟังก์ชัน
     * *สถานะ:* ดำเนินการสำเร็จตามแผน (Plan / Actual: 100%)
   * **กิจกรรมที่ 4 (สัปดาห์ที่ 7–10): การออกแบบสถาปัตยกรรมและฐานข้อมูล (System Design)**
     * *การดำเนินงาน:* ออกแบบสถาปัตยกรรม 4 เลเยอร์, โครงสร้างโปรโตคอลเมช, และสคีมาฐานข้อมูล SQLite Schema V7
     * *ผลลัพธ์ (Deliverables):* แผนภาพสถาปัตยกรรม, Use Case Diagram, Sequence Diagrams, และ ERD
     * *สถานะ:* ดำเนินการสำเร็จตามแผน (Plan / Actual: 100%)

3. **ระยะที่ 3: การพัฒนาโปรแกรมประยุกต์และโมดูลแกนกลาง (สัปดาห์ที่ 9–13)**
   * **กิจกรรมที่ 5 (สัปดาห์ที่ 9–13): การพัฒนาโปรแกรมประยุกต์ (Implementation)**
     * *การดำเนินงาน:* พัฒนาโมดูล `NearbyService`, `CryptoMeshService` (ENC_V5), `ChatDatabaseHelper`, `MapOfflineService`, และส่วนติดต่อผู้ใช้ Tactical Dark UI
     * *ผลลัพธ์ (Deliverables):* ซอร์สโค้ดโปรแกรมประยุกต์ที่ทำงานได้จริงในระดับ Feature Complete
     * *สถานะ:* ดำเนินการสำเร็จตามแผน (Plan / Actual: 100%)

4. **ระยะที่ 4: การทดสอบ ปรับปรุงประสิทธิภาพ และการจัดทำเล่มรายงาน (สัปดาห์ที่ 12–17)**
   * **กิจกรรมที่ 6 (สัปดาห์ที่ 12–15): การทดสอบและปรับปรุงประสิทธิภาพระบบ (Testing & Optimization)**
     * *การดำเนินงาน:* พัฒนาและรันชุดทดสอบอัตโนมัติ Unit/Widget Tests 13 ไฟล์ (71 กรณีทดสอบ) และปรับปรุงประสิทธิภาพหน่วยความจำ LRU
     * *ผลลัพธ์ (Deliverables):* ผลการทดสอบเชิงปริมาณผ่านเกณฑ์ 100%
     * *สถานะ:* ดำเนินการสำเร็จตามแผน (Plan / Actual: 100%)
   * **กิจกรรมที่ 7 (สัปดาห์ที่ 15–16): การประเมินผลและการทดสอบภาคสนาม (Evaluation & Field Test)**
     * *การดำเนินงาน:* ทดสอบภาคสนามจำลอง 3 ทอพอโลยีบนเครื่อง Android จริง 3–5 เครื่องในสภาวะตัดขาดสัญญาณอินเทอร์เน็ต 100%
     * *ผลลัพธ์ (Deliverables):* ข้อมูลเชิงประจักษ์ PDR, Latency, และอัตราสิ้นเปลืองพลังงาน (บทที่ 4)
     * *สถานะ:* ดำเนินการสำเร็จตามแผน (Plan / Actual: 100%)
   * **กิจกรรมที่ 8 (สัปดาห์ที่ 16–17): การจัดทำเอกสารและเล่มปริญญานิพนธ์ (Documentation)**
     * *การดำเนินงาน:* วิเคราะห์ผลการทดลอง สรุปผลการวิจัย และจัดทำรูปเล่มปริญญานิพนธ์ฉบับสมบูรณ์ 5 บท
     * *ผลลัพธ์ (Deliverables):* เล่มปริญญานิพนธ์ฉบับสมบูรณ์พร้อมคู่มือการติดตั้งและการใช้งาน
     * *สถานะ:* ดำเนินการสำเร็จตามแผน (Plan / Actual: 100%)

---

### 3.1.3 ขอบเขตของเครื่องมือ สภาพแวดล้อม และฮาร์ดแวร์ในการพัฒนา (Development Environment)

การพัฒนาระบบ BANTAWAN ใช้เครื่องมือและสภาพแวดล้อมการทำงานจริง โดยจำแนกตามองค์ประกอบทางวิศวกรรมดังต่อไปนี้:

* **สภาพแวดล้อมการพัฒนาและเครื่องมือจำลอง (IDE & Simulation Tools):**
  * **Android Studio (Ladybug / Koala หรือเทียบเท่า):** สภาพแวดล้อมการพัฒนาหลัก (IDE) สำหรับการแก้ไขซอร์สโค้ด การดีบักโปรแกรม และการจัดการ Android SDK / NDK Build Tools
  * **Android Virtual Device (AVD):** เครื่องจำลองสมาร์ตโฟน (Android Emulator API Level 31–34, ระบบ x86_64) สำหรับทดสอบการจัดวางหน้าจอ (Responsive UI Layout), การจัดการสถานะ State Management, และตรรกะระบบออฟไลน์
* **ภาษาโปรแกรมและเฟรมเวิร์กแกนกลาง (Core SDK & Frameworks):**
  * **Dart SDK (เวอร์ชัน `^3.10.4`):** ภาษาโปรแกรมเชิงวัตถุ รองรับ Sound Null Safety ป้องกันข้อผิดพลาด Null Pointer ระหว่างรันไทม์
  * **Flutter Framework (เวอร์ชัน 3.x Channel Stable):** เฟรมเวิร์กข้ามแพลตฟอร์มสำหรับสร้าง UI และตรรกะการทำงาน
* **แพลตฟอร์มระบบปฏิบัติการเป้าหมาย (Target OS & Platform APIs):**
  * **Android SDK:** กำหนด `minSdkVersion: 24` (รองรับ Android 7.0 ขึ้นไป) และ `targetSdkVersion: 34/35`
  * **Android Native Subsystem (Kotlin `1.9.x` / Java 17):** สำหรับจัดการ Foreground Service, WakeLock, และ BootReceiver ระดับระบบปฏิบัติการ
* **ระบบสื่อสารไร้สายเฉพาะกิจ (Peer-to-Peer Radio Engine):**
  * **Google Nearby Connections API:** ประยุกต์ใช้ยุทธศาสตร์ `Strategy.P2P_CLUSTER` เพื่อขับเคลื่อนโครงข่ายสื่อสารไร้สายไฮบริด BLE และ Wi-Fi Direct แบบไร้โครงสร้างพื้นฐาน
* **ระบบฐานข้อมูลและการจัดเก็บข้อมูลความปลอดภัย (Persistence & Security):**
  * **SQLite (`sqflite: ^2.3.0`):** ระบบจัดการฐานข้อมูลเชิงสัมพันธ์ในตัวเครื่อง กำหนด Schema Version: 7 (`_dbVersion = 7`) สำหรับจัดเก็บข้อความ ซองจดหมายคนเดินสาร และแพ็กเก็ตถาวร
  * **Flutter Secure Storage (`flutter_secure_storage: ^9.0.0`):** จัดเก็บกุญแจลับส่วนตัว X25519 Private Key ใน Hardware KeyStore / TEE ของสมาร์ตโฟน
* **ระบบแผนที่และเซ็นเซอร์กายภาพ (GIS & Sensor Hardware):**
  * **Flutter Map (`flutter_map: ^6.1.0`):** เรนเดอร์แผนที่ราสเตอร์ OpenStreetMap จากแคชไฟล์ออฟไลน์
  * **Geolocator (`geolocator: ^10.1.0`) & Flutter Compass (`flutter_compass: ^0.8.1`):** ดักฟังพิกัด GNSS จากดาวเทียม และตรวจจับสนามแม่เหล็กโลกคำนวณมุมทิศ
* **ชุดเครื่องมือทดสอบและการควบคุมเวอร์ชัน (Testing & Version Control):**
  * **Flutter Test Framework:** ชุดทดสอบอัตโนมัติ 13 ไฟล์ รวม 71 การทดสอบ สำหรับทวนสอบความถูกต้องของการทำงาน (Regression Testing)
  * **Git:** ระบบควบคุมเวอร์ชันแบบกระจายศูนย์ (Distributed Version Control)

---

### 3.1.4 ส่วนต่อประสานโปรแกรมประยุกต์และบริการที่ใช้ในระบบ (Application Programming Interfaces: APIs)

ระบบ BANTAWAN มีการเรียกใช้งานส่วนต่อประสานโปรแกรมประยุกต์ (APIs) ทั้งบริการภายนอกผ่านเครือข่ายอินเทอร์เน็ตสำหรับการเตรียมข้อมูลล่วงหน้า (Pre-caching) และบริการระดับระบบปฏิบัติการบนสมาร์ตโฟนสำหรับการทำงานแบบพึ่งพาตนเอง 100% (Offline Autonomous) โดยจำแนกออกเป็น 3 กลุ่มหน้าที่:

#### 1) บริการสารสนเทศภูมิศาสตร์ภายนอก (External Geospatial Web APIs - Online Pre-caching)
* **Overpass API (OpenStreetMap):**
  * *จุดเชื่อมต่อ:* `https://overpass-api.de/api/interpreter` และเครือข่าย Mirror (LZ4, Kumi, Private Coffee) ผ่านภาษา Overpass QL
  * *วัตถุประสงค์:* ดึงพิกัดและคุณลักษณะของโรงพยาบาล คลินิก และร้านขายยา (Medical POI) ภายในรัศมี 1–10 กม. ลงสู่ฐานข้อมูล SQLite ในเครื่องล่วงหน้า
  * *โมดูลซอร์สโค้ด:* `OverpassService` (`lib/features/map/services/overpass_service.dart`)
* **Longdo Map REST & Search API:**
  * *จุดเชื่อมต่อ:* `https://api.longdo.com/map/services` ผ่านคีย์สิทธิ์
  * *วัตถุประสงค์:* ค้นหาจุดบริการฉุกเฉินในประเทศไทยด้วยคำสำคัญภาษาไทยในรัศมีกว้างสูงสุด 50 กม. และดึงรายงานอุบัติเหตุการจราจรบนท้องถนน
  * *โมดูลซอร์สโค้ด:* `LongdoService` (`lib/features/map/services/longdo_service.dart`)
* **OpenStreetMap Tile Server API:**
  * *จุดเชื่อมต่อ:* `https://tile.openstreetmap.org/{z}/{x}/{y}.png` รูปแบบ Slippy Map Raster Tile (256×256 พิกเซล)
  * *วัตถุประสงค์:* ดาวน์โหลดแผ่นภาพแผนที่ความละเอียดสูงรัศมี 2 กิโลเมตร (ระดับซูม 13–16) จัดเก็บลงแคชเครื่อง เพื่อให้นำทางบนแผนที่ได้โดยไม่ต้องใช้อินเทอร์เน็ต
  * *โมดูลซอร์สโค้ด:* `MapOfflineService` (`lib/features/map/services/map_offline_service.dart`)
* **Project OSRM Routing API:**
  * *จุดเชื่อมต่อ:* `https://router.project-osrm.org/route/v1/driving/` รูปแบบ GeoJSON Routing
  * *วัตถุประสงค์:* คำนวณเส้นทางถนนจริง (Driving Turn-by-Turn Steps) เมื่อมีสัญญาณอินเทอร์เน็ต โดยระบบมีระบบสำรองออฟไลน์ (Offline Fallback) เป็นเวกเตอร์เส้นตรง Great-Circle เมื่อเน็ตล่ม
  * *โมดูลซอร์สโค้ด:* `RoutingRepositoryImpl` (`lib/repositories/routing_repository_impl.dart`)

#### 2) บริการโครงข่ายเฉพาะกิจไร้สาย (Peer-to-Peer Mesh API - Offline 100%)
* **Google Nearby Connections API:**
  * *เครื่องยนต์ขับเคลื่อน:* Google Play Services Nearby Engine ภายใต้ยุทธศาสตร์ `Strategy.P2P_CLUSTER`
  * *วัตถุประสงค์:* จัดการการสื่อสารโครงข่ายเมชไร้สายเฉพาะกิจ: ค้นหาอุปกรณ์ใกล้เคียง (Discovery), จับคู่และเชื่อมต่อ (Handshake), และส่งผ่านเพย์โหลดไบนารีข้ามคลื่น BLE และ Wi-Fi Direct โดยไม่ต้องพึ่งพาเราเตอร์หรืออินเทอร์เน็ต
  * *โมดูลซอร์สโค้ด:* `NearbyService` (`lib/features/chat/services/nearby_service.dart`)

#### 3) บริการระดับระบบปฏิบัติการและฮาร์ดแวร์สมาร์ตโฟน (Android Platform Native APIs - Offline 100%)
* **Android Location Services API (GNSS):** ดักฟังและรับพิกัดตำแหน่งทางภูมิศาสตร์จากดาวเทียมโดยตรง เพื่อระบุตำแหน่งผู้ประสบภัย แนบไปกับข้อความ SOS และคำนวณระยะทางออฟไลน์ (ผ่าน `geolocator`)
* **Android SensorManager API:** ดักฟังค่าการหมุนและสนามแม่เหล็กโลก เพื่อคำนวณค่าทิศหัวเข็มทิศดิจิทัล (Azimuth / Bearing) แบบเรียลไทม์ในเครื่องมือเอาชีวิตรอด (ผ่าน `flutter_compass`)
* **Android Camera2 API (TorchMode):** สั่งเปิด-ปิดหลอดไฟแฟลช LED ด้านหลังสมาร์ตโฟนเพื่อส่งสัญญาณไฟกะพริบรหัสมอร์สขอความช่วยเหลือฉุกเฉิน (SOS Morse Light)
* **Android Audio & Haptic APIs:** ขับสัญญาณเสียงไซเรนบีคอนค้นหา SAR ความถี่สูง (1,000–3,500 Hz) และสร้างแรงสั่นแบบหนักแน่น (`heavyImpact`) เพื่อเคาะจังหวะ CPR Metronome 110 ครั้งต่อนาที
* **Android Text-To-Speech API:** สังเคราะห์เสียงบรรยายภาษาไทยแนะนำขั้นตอนการทำ CPR และการปฐมพยาบาล 12 สถานการณ์แบบ Hands-Free ลดภาระทางปัญญาของผู้ช่วยเหลือ (ผ่าน `flutter_tts`)
* **Android KeyStore API:** จัดเก็บกุญแจลับส่วนตัว (Curve25519 Private Key) ในสภาพแวดล้อมฮาร์ดแวร์ปลอดภัย (TEE/SE) ป้องกันการสกัดขโมยกุญแจ (ผ่าน `flutter_secure_storage`)
* **Android Foreground Service & WakeLock:** ป้องกันระบบปฏิบัติการพักการทำงาน (Doze Mode) เพื่อให้การเชื่อมต่อโครงข่ายเมชและระบบตรวจเช็กความปลอดภัย (Safety Check-in Timer) ทำงานต่อเนื่องแม้ปิดหน้าจอ

---

## 3.2 การวิเคราะห์ความต้องการของระบบ (Requirements Analysis)

### 3.2.1 ข้อกำหนดเชิงหน้าที่ (Functional Requirements: FR)
ข้อกำหนดเชิงหน้าที่ระบุถึงพฤติกรรม ฟังก์ชัน และบริการที่ระบบ BANTAWAN ต้องส่งมอบให้แก่ผู้ใช้งานจริงในสถานการณ์ฉุกเฉิน โดยจำแนกออกเป็น 10 ระบบย่อยหลัก:

* **FR-01: ระบบกระจายสัญญาณขอความช่วยเหลือฉุกเฉิน (SOS Broadcast)**
  * *พฤติกรรมและเงื่อนไข:* ผู้ใช้สามารถส่งสัญญาณ SOS ขอความช่วยเหลือพร้อมพิกัด GPS ล่าสุด ระดับแบตเตอรี่ และ Medical ID ได้ทันที โดยระบบมีกลไกป้องกันการกดพลาดด้วยการกดปุ่มค้าง 1.2 วินาที (`Duration(milliseconds: 1200)`) และกระจายสัญญาณแบบบรอดแคสต์ด้วย Hop Count สูงสุด 5 ทอด (`ttl: 5`)
  * *โมดูลรับผิดชอบ:* `_SosScreenState` ใน `sos_screen.dart` และฟังก์ชัน `broadcastSosWithLocation` ใน `nearby_service.dart`
* **FR-02: ระบบตรวจเช็กความปลอดภัยอัตโนมัติ (Safety Check-in / Dead Man's Switch)**
  * *พฤติกรรมและเงื่อนไข:* ผู้ใช้สามารถตั้งเวลานับถอยหลังตรวจความปลอดภัย (Countdown) ได้ หากหมดเวลาโดยผู้ใช้ไม่กดยืนยัน "ฉันปลอดภัย" ระบบจะเข้าสู่ Warning Phase และสั่งทริกเกอร์ส่งสัญญาณ SOS พร้อมพิกัด GPS อัตโนมัติผ่านเครือข่ายเมชและ SMS ฉุกเฉิน
  * *โมดูลรับผิดชอบ:* คลาส `SafetyCheckService` ใน `safety_check_service.dart` และ `safety_check_screen.dart`
* **FR-03: ระบบแชตสื่อสารออฟไลน์แบบกลุ่มและส่วนตัว (Offline Mesh Chat)**
  * *พฤติกรรมและเงื่อนไข:* รองรับการส่งข้อความสาธารณะ (Public Broadcast) และข้อความส่วนตัว (Encrypted Direct Message) แบบหลายทอด (Multi-hop Relay) ผ่านโครงข่ายเมชโดยไม่ต้องใช้อินเทอร์เน็ต
  * *โมดูลรับผิดชอบ:* คลาส `NearbyService` ใน `nearby_service.dart` และ `nearby_chat_screen.dart`
* **FR-04: ระบบส่งต่อข้อความแบบคนเดินสาร (Data Mule DTN Forwarding)**
  * *พฤติกรรมและเงื่อนไข:* เมื่อเครือข่ายเมชขาดตอน ระบบสามารถบรรจุข้อความลงในซองจดหมายเสมือน (`MuleEnvelope`) เพื่อให้โหนดที่เคลื่อนที่นำพาข้อความติดตัวไป (Store-Carry) และส่งมอบต่อให้โหนดเป้าหมายอัตโนมัติเมื่อพบการเชื่อมต่อ (Forward)
  * *โมดูลรับผิดชอบ:* คลาส `MuleEnvelope` ใน `mule_envelope.dart` และฟังก์ชัน `syncMuleEnvelopesWithPeer` ใน `nearby_service.dart`
* **FR-05: ระบบความมั่นคงปลอดภัยและการเข้ารหัสลับ (E2EE Encryption)**
  * *พฤติกรรมและเงื่อนไข:* ทำการแลกเปลี่ยนกุญแจแบบ Ephemeral-Static ECDH บน Curve25519 และเข้ารหัสข้อความส่วนตัวด้วย AES-256-CTR ร่วมกับ HMAC-SHA256 (Encrypt-then-MAC) พร้อมตรวจจับ Replay Attack ผ่าน Nonce Cache
  * *โมดูลรับผิดชอบ:* คลาส `CryptoMeshService` ใน `crypto_mesh_service.dart`
* **FR-06: ระบบแผนที่และการนำทางออฟไลน์ (Offline GIS Navigation)**
  * *พฤติกรรมและเงื่อนไข:* ดาวน์โหลดและจัดเก็บแผ่นแผนที่ OpenStreetMap (Tile PNG) ลงเครื่องล่วงหน้าตามขอบเขตพื้นที่รัศมี 2 กม. พร้อมระบบคำนวณระยะห่างด้วยสมการ Haversine และมุมทิศ Initial Bearing โดยไม่ต้องเชื่อมต่อเซิร์ฟเวอร์
  * *โมดูลรับผิดชอบ:* คลาส `MapOfflineService` ใน `map_offline_service.dart` และ `RoutingRepositoryImpl` ใน `routing_repository_impl.dart`
* **FR-07: ระบบค้นหาและจำแนกจุดพยาบาลฉุกเฉิน (Emergency POI Discovery)**
  * *พฤติกรรมและเงื่อนไข:* ดึงข้อมูลจุดบริการทางการแพทย์ โรงพยาบาล และร้านขายยาผ่าน Overpass API มาจัดเก็บในฐานข้อมูลเครื่อง พร้อมระบบจำแนกประเภทสถานพยาบาลออฟไลน์
  * *โมดูลรับผิดชอบ:* คลาส `OverpassService` ใน `overpass_service.dart` และ `hospital_detail_screen.dart`
* **FR-08: ระบบชุดเครื่องมือเอาชีวิตรอดทางยุทธวิธี (Tactical Survival Tools)**
  * *พฤติกรรมและเงื่อนไข:* ให้บริการเข็มทิศดิจิทัลความแม่นยำสูง (Compass Heading), ระบบส่งสัญญาณไฟฉายกระพริบรหัสมอร์ส SOS, สัญญาณไซเรนเสียงนำทางกู้ภัย SAR ความถี่สูง (SAR Acoustic Rescue Beacon), และระบบบันทึกรอยทางเดิน GPS
  * *โมดูลรับผิดชอบ:* `survival_tools_screen.dart`, `emergency_tool_service.dart`, และ `hike_service.dart`
* **FR-09: ระบบสนับสนุนการช่วยฟื้นคืนชีพและการปฐมพยาบาล (CPR & First Aid)**
  * *พฤติกรรมและเงื่อนไข:* ให้บริการเครื่องเคาะจังหวะ CPR Metronome 110 ครั้งต่อนาที ควบคู่ระบบสั่น Haptic Feedback และเสียงสังเคราะห์ภาษาไทย พร้อมคู่มือปฐมพยาบาลออฟไลน์ 12 หมวดหมู่
  * *โมดูลรับผิดชอบ:* `cpr_screen.dart`, `first_aid_service.dart`, และ `first_aid_list_screen.dart`
* **FR-10: ระบบติดตามสุขภาพอุปกรณ์และแบตเตอรี่ (Device Diagnostics)**
  * *พฤติกรรมและเงื่อนไข:* ตรวจสอบระดับพลังงานแบตเตอรี่และสถานะเซ็นเซอร์ GPS แจ้งเตือนเมื่อระดับแบตเตอรี่ต่ำกว่าร้อยละ 15 เพื่อสั่งการเข้าสู่โหมดประหยัดพลังงานเซ็นเซอร์
  * *โมดูลรับผิดชอบ:* คลาส `DeviceHealthService` ใน `device_health_service.dart`

---

### 3.2.2 ข้อกำหนดที่ไม่ใช่เชิงหน้าที่ (Non-functional Requirements: NFR)
ข้อกำหนดที่ไม่ใช่เชิงหน้าที่ระบุถึงคุณสมบัติเชิงคุณภาพ ความมั่นคงปลอดภัย และข้อจำกัดทางวิศวกรรมของระบบ โดยจำแนกออกเป็น 6 มิติหลัก:

* **NFR-01: การปฏิบัติการไร้โครงสร้างพื้นฐาน (Zero-Infrastructure)**
  * *ข้อกำหนดทางเทคนิค:* ระบบต้องสามารถค้นหาโหนด เชื่อมต่อ ส่งผ่านข้อมูล แชต และนำทางบนแผนที่ได้ 100% โดยสมบูรณ์ในภาวะตัดขาดจากเครือข่ายอินเทอร์เน็ตและสถานีฐานโทรศัพท์เคลื่อนที่
  * *โมดูลรับผิดชอบ:* `nearby_service.dart` และ `map_offline_service.dart`
* **NFR-02: การไม่พึ่งพาฮาร์ดแวร์พิเศษ (Zero-Hardware Dependency)**
  * *ข้อกำหนดทางเทคนิค:* ระบบต้องทำงานบนสมาร์ตโฟนระบบปฏิบัติการ Android มาตรฐานทั่วไป โดยไม่ต้องใช้อุปกรณ์วิทยุภายนอก และต้องไม่ต้องการสิทธิ์ผู้ดูแลระบบสูงสุด (No Root Access Required)
  * *โมดูลรับผิดชอบ:* `android/app/src/main/AndroidManifest.xml`
* **NFR-03: ความมั่นคงปลอดภัยของข้อมูลส่วนบุคคล (Confidentiality & Integrity)**
  * *ข้อกำหนดทางเทคนิค:* ข้อความส่งตรงต้องได้รับการเข้ารหัสด้วยกุญแจลับเฉพาะคู่โหนดแบบ Ephemeral-Static ECDH (Curve25519) + AES-256-CTR และตรวจสอบความถูกต้องด้วย HMAC-SHA256 ที่ผูกมัดกับ AAD (`ephemeralPubHex::ivBase64::cipherBase64::senderId::recipientId::msgId::timestampStr`)
  * *โมดูลรับผิดชอบ:* ฟังก์ชัน `encryptForPeer` และ `decryptFromPeer` ใน `crypto_mesh_service.dart`
* **NFR-04: การควบคุมเพดานหน่วยความจำ (Bounded Memory Footprint)**
  * *ข้อกำหนดทางเทคนิค:* ระบบต้องป้องกันปัญหาหน่วยความจำรั่วไหล (OOM) โดยใช้โครงสร้างข้อมูลแคชแบบจำกัดขนาด (Bounded LRU Cache) ไม่เกิน 1,000 ไอดีสำหรับข้อความ และไม่เกิน 2,000 ค่าสำหรับ Nonce พร้อมการล้างข้อมูลหมดอายุ (TTL 15 นาที)
  * *โมดูลรับผิดชอบ:* คลาส `LruMessageIdCache` ใน `nearby_service.dart` และคลาส `LruNonceCache` ใน `crypto_mesh_service.dart`
* **NFR-05: ประสิทธิภาพการใช้พลังงาน (Power Efficiency)**
  * *ข้อกำหนดทางเทคนิค:* ส่วนติดต่อผู้ใช้ต้องใช้ชุดสีดำสนิท Tactical Dark Palette (`#000000`, `#050510`, `#0F0F23`) เพื่อลดการกินกระแสไฟฟ้าของจอ AMOLED ได้ถึง 40%–63% และโมดูล GPS ต้องใช้ตัวกรองระยะทางเพื่อระงับการปลุก CPU เมื่ออยู่กับที่
  * *โมดูลรับผิดชอบ:* กำหนดค่า `distanceFilter: 5` เมตร ใน `survival_tools_screen.dart` และ `device_health_service.dart`
* **NFR-06: ความต่อเนื่องของการทำงานเบื้องหลัง (Background Persistence)**
  * *ข้อกำหนดทางเทคนิค:* ระบบสื่อสารเมชและการนับเวลาตรวจความปลอดภัยต้องสามารถทำงานได้อย่างต่อเนื่องเมื่อผู้ใช้สลับแอปหรือปิดหน้าจอ ผ่านกลไก Android Foreground Service และการถือครอง `PARTIAL_WAKE_LOCK`
  * *โมดูลรับผิดชอบ:* `AndroidManifest.xml` และ `ForegroundTaskService.kt`

---

## 3.3 สถาปัตยกรรมระบบ 4 เลเยอร์ (4-Layer System Architecture)

สถาปัตยกรรมซอฟต์แวร์ของระบบ BANTAWAN ได้รับการออกแบบตามรูปแบบ **สถาปัตยกรรม 4 เลเยอร์ที่จัดกลุ่มตามฟังก์ชันการทำงาน (4-Layer Feature-Driven Architecture)** เพื่อให้ซอร์สโค้ดมีความเป็นอิสระต่อกัน (Decoupling) ง่ายต่อการบำรุงรักษา และสามารถทวนสอบความถูกต้องผ่านการทดสอบอัตโนมัติได้อย่างมีประสิทธิภาพ แผนผังในรูปที่ 3.1 แสดงความสัมพันธ์ระหว่างเลเยอร์และโฟลเดอร์ในระบบจริง:

```mermaid
graph TD
    subgraph Layer1 ["1. PRESENTATION LAYER (เลเยอร์ส่วนต่อประสานผู้ใช้)"]
        direction TB
        L1_Home["Home Dashboard Screen\n(lib/features/home/screens/home_screen.dart)"]
        L1_SOS["SOS Emergency Screen\n(lib/features/emergency/screens/sos_screen.dart)"]
        L1_Chat["Nearby Mesh Chat Screen\n(lib/features/chat/screens/nearby_chat_screen.dart)"]
        L1_Map["Tactical Map Screen\n(lib/features/map/screens/map_screen.dart)"]
        L1_Survival["Survival Tools & CPR Screen\n(lib/features/survival/screens/survival_tools_screen.dart)"]
        L1_Widgets["Tactical UI Widgets & AMOLED Palette\n(lib/core/widgets/, lib/features/*/widgets/)"]
    end

    subgraph Layer2 ["2. STATE MANAGEMENT LAYER (เลเยอร์จัดการสถานะข้อมูล)"]
        direction TB
        L2_MainProv["MultiProvider Root Registry\n(lib/main.dart)"]
        L2_Providers["Feature State Providers\n• MapProvider (lib/providers/map_provider.dart)\n• ProfileProvider (lib/providers/profile_provider.dart)\n• LanguageProvider (lib/providers/language_provider.dart)\n• SafetyCheckService (ChangeNotifier)"]
    end

    subgraph Layer3 ["3. DOMAIN & BUSINESS LOGIC SERVICE LAYER (เลเยอร์บริการตรรกะระบบ)"]
        direction TB
        L3_Nearby["NearbyService (Mesh Core Engine)\n(lib/features/chat/services/nearby_service.dart)"]
        L3_Crypto["CryptoMeshService (E2EE ENC_V5)\n(lib/features/chat/services/crypto_mesh_service.dart)"]
        L3_Mule["Data Mule Engine & Envelope Model\n(lib/features/chat/models/mule_envelope.dart)"]
        L3_MapSvc["MapOfflineService & OverpassService\n(lib/features/map/services/)"]
        L3_Emerg["EmergencyToolService & SafetyCheckService\n(lib/features/emergency/services/)"]
        L3_Health["DeviceHealthService (Battery/GPS Diagnostic)\n(lib/features/survival/services/device_health_service.dart)"]
    end

    subgraph Layer4 ["4. DATA PERSISTENCE & HARDWARE DRIVER LAYER (เลเยอร์จัดเก็บข้อมูลและฮาร์ดแวร์)"]
        direction TB
        L4_SQLite["ChatDatabaseHelper (SQLite V7 Engine)\n(lib/features/chat/services/chat_database_helper.dart)\n[messages, pending_messages, processed_packets, mesh_notices, mule_envelopes]"]
        L4_Secure["FlutterSecureStorage (Hardware Keystore/TEE)\n(lib/features/chat/services/crypto_mesh_service.dart)"]
        L4_Android["Android Native Subsystem\n• ForegroundTaskService (Notification Channel)\n• Partial WakeLock & BootReceiver\n• Google Nearby Connections Radio Native Library"]
        L4_Sensors["Hardware Peripheral Drivers\n• GNSS/GPS Receiver (Geolocator)\n• Magnetometer & Accelerometer (FlutterCompass)\n• Audio Synthesizer, Flashlight Torch, & Haptic Motor"]
    end

    Layer1 ==>|รับฟังสถานะผ่าน Consumer / context.watch| Layer2
    Layer2 ==>|เรียกใช้คำสั่งทางธุรกิจ / ประมวลผล| Layer3
    Layer3 ==>|บันทึกข้อมูลถาวร / ควบคุมฮาร์ดแวร์| Layer4
    Layer4 -.->|ส่งคืนข้อมูล / เหตุการณ์เซ็นเซอร์| Layer3
    Layer3 -.->|แจ้งเตือนการเปลี่ยนแปลง notifyListeners| Layer2
```

**รูปที่ 3.1:** สถาปัตยกรรม 4 เลเยอร์หลักของระบบ BANTAWAN (อ้างอิงตามโครงสร้างไดเรกทอรีจริงในโค้ด)

---

### รายละเอียดหน้าที่ของแต่ละเลเยอร์:

#### 1. Presentation Layer (เลเยอร์ส่วนต่อประสานผู้ใช้)
- **ตำแหน่งในโค้ด:** `lib/features/*/screens/`, `lib/features/*/widgets/`, และ `lib/core/widgets/`
- **หน้าที่:** รับผิดชอบการแสดงผลส่วนต่อประสานกับผู้ใช้ (User Interface: UI) และการรับสัญญาณอินพุตจากการสัมผัส ออกแบบตามแนวคิด Tactical Dark Theme ที่มุ่งเน้นความเรียบง่าย ไม่ซับซ้อน และลดภาระทางปัญญาของผู้ประสบภัยในภาวะตื่นตระหนก ทุกหน้าจอจะไม่มีการเขียนโค้ดตรรกะระบบเครือข่ายหรือฐานข้อมูลโดยตรง แต่จะเรียกใช้ผ่านตัวกลางในเลเยอร์ที่ 2

#### 2. State Management Layer (เลเยอร์จัดการสถานะข้อมูล)
- **ตำแหน่งในโค้ด:** `lib/main.dart` (การลงทะเบียน `MultiProvider`), `lib/providers/`, และคลาสบริการที่สืบทอด `ChangeNotifier`
- **หน้าที่:** จัดการและกระจายสถานะของระบบ (Application State) ให้แก่ UI แบบเรียลไทม์ โดยใช้สถาปัตยกรรม Provider Pattern ของ Flutter เพื่อให้หน้าจออัปเดตการแสดงผลเฉพาะเมื่อข้อมูลในส่วนที่เกี่ยวข้องเปลี่ยนแปลง
- **จุดสำคัญในโค้ด:** บริการที่เป็นแกนกลางระบบและถูกสร้างเป็น Singleton (เช่น `NearbyService`, `EmergencyToolService`, `DeviceHealthService`) จะถูกผูกเข้ากับ Widget Tree ใน `lib/main.dart` ด้วยคำสั่ง `ChangeNotifierProvider.value(value: ...)` เพื่อป้องกันไม่ให้ Flutter Framework เรียกคำสั่ง `dispose()` ซ้ำซ้อนต่ออ็อบเจกต์แกนกลางเมื่อหน้าจอเกิดการ Rebuild

#### 3. Domain & Business Logic Service Layer (เลเยอร์บริการตรรกะระบบ)
- **ตำแหน่งในโค้ด:** `lib/features/*/services/`, `lib/features/*/models/`, และ `lib/repositories/`
- **หน้าที่:** บรรจุตรรกะและกฎเกณฑ์ทางธุรกิจทั้งหมดของระบบ (Business Rules) เช่น:
  - อัลกอริทึมการกระจายแพ็กเก็ต Controlled Flooding และการบันทึกเส้นทางย้อนกลับ RPRT ใน `NearbyService`
  - การสังเคราะห์กุญแจ Ephemeral-Static ECDH และการเข้ารหัส Encrypt-then-MAC ใน `CryptoMeshService`
  - ตรรกะการบรรจุซองจดหมายคนเดินสารใน `MuleEnvelope`
  - การนับเวลาถอยหลังตรวจความปลอดภัยใน `SafetyCheckService`
  - การคำนวณระยะทางทรงกลมและมุมทิศทางภูมิศาสตร์ใน `RoutingRepositoryImpl`

#### 4. Data Persistence & Platform Hardware Driver Layer (เลเยอร์จัดเก็บข้อมูลและฮาร์ดแวร์)
- **ตำแหน่งในโค้ด:** `ChatDatabaseHelper`, `android/app/src/main/`, และปลั๊กอินฮาร์ดแวร์ภายนอก
- **หน้าที่:** รับผิดชอบการจัดเก็บข้อมูลอย่างถาวร (Data Persistence) และการเชื่อมต่อกับระบบปฏิบัติการและฮาร์ดแวร์ระดับล่าง:
  - จัดการฐานข้อมูล SQLite ท้องถิ่น `bantawan_chat.db` (Schema Version 7) ประกอบด้วย 5 ตารางหลัก เพื่อรองรับการทำงานแบบออฟไลน์
  - จัดเก็บกุญแจลับด้วย `FlutterSecureStorage` ซึ่งเชื่อมต่อไปยัง Android KeyStore และชิปความปลอดภัยฮาร์ดแวร์ (TEE)
  - สื่อสารกับระบบปฏิบัติการ Android ผ่าน Native Platform Channels สำหรับการเปิดใช้ Foreground Service ถาวร, การถือครอง `PARTIAL_WAKE_LOCK`, และการรับสัญญาณรีบูตเครื่องผ่าน `BootReceiver`
  - ควบคุมฮาร์ดแวร์เซ็นเซอร์กายภาพ: ชิปเซต GNSS/GPS, เซ็นเซอร์สนามแม่เหล็กโลก (Magnetometer), มอเตอร์สั่น (Haptic Feedback Motor), หลอดไฟฉาย LED, และลำโพงของสมาร์ตโฟน

---

## 3.4 แผนภาพยูสเคสและกลุ่มผู้ใช้งาน (Use Case Diagram & Actor Modeling)

### 3.4.1 การจำแนกกลุ่มผู้ใช้งานและกลไกระบบ (Actor Classification)
ในการวิเคราะห์ปฏิสัมพันธ์ของระบบ BANTAWAN สามารถจำแนกผู้มีบทบาท (Actors) ออกเป็น 2 กลุ่มผู้ใช้งานที่เป็นมนุษย์ (Human Primary Actors) และ 1 กลไกระบบอัตโนมัติ (Secondary System Actor) ตามพฤติกรรมการใช้งานจริงในภาวะฉุกเฉิน ดังนี้:

1. **ผู้ประสบภัย / ประชาชนทั่วไป (General Citizen / Victim) [Primary Actor]:**
   - เป็นผู้ใช้งานหลักที่อยู่ในพื้นที่ประสบภัยพิบัติ ขาดการเชื่อมต่ออินเทอร์เน็ต และอาจตกอยู่ในภาวะอันตราย
   - **บทบาท:** ส่งสัญญาณ SOS ขอความช่วยเหลือฉุกเฉิน, ตั้งเวลานับถอยหลังตรวจความปลอดภัย (Safety Check-in / Dead Man's Switch), ส่งและรับข้อความแชตผ่านเครือข่ายเมช, ดูแผนที่ออฟไลน์และค้นหาโรงพยาบาลใกล้เคียง, ใช้งานเครื่องเคาะจังหวะ CPR และเครื่องมือเอาชีวิตรอด (ไฟฉายมอร์ส, เข็มทิศ, ไซเรน)

2. **เจ้าหน้าที่กู้ภัย / อาสาสมัคร (Rescue Worker / Volunteer Responder) [Primary Actor]:**
   - เป็นบุคลากรทางการแพทย์ เจ้าหน้าที่ป้องกันและบรรเทาสาธารณภัย หรืออาสาสมัครที่เข้าปฏิบัติการค้นหาและช่วยเหลือในพื้นที่ภัยพิบัติ
   - **บทบาท:** ตรวจจับสัญญาณขอความช่วยเหลือ SOS จากผู้ประสบภัยผ่านเรดาร์เครือข่ายเมช, อ่านข้อมูลพิกัด GPS ระดับแบตเตอรี่ และ Medical ID ของผู้ประสบภัย, นำทางไปยังจุดเกิดเหตุผ่านแผนที่ออฟไลน์, และสื่อสารประสานงานระหว่างทีมกู้ภัยผ่านช่องทางแชตเข้ารหัสลับแบบ Peer-to-Peer

3. **โหนดคนเดินสารนำส่งข้อมูล (Data Mule Carrier Node) [Secondary System Actor]:**
   - มิใช่ผู้ใช้งานที่ต้องสั่งการผ่านหน้าจอโดยตรง แต่เป็น **กลไกการทำงานเบื้องหลังของระบบ (Autonomous Background Mechanism)** บนสมาร์ตโฟนของผู้ใช้ที่กำลังเดินทางสัญจรข้ามเขต (เช่น ผู้ประสบภัยที่กำลังอพยพ หรือเจ้าหน้าที่ส่งเสบียง)
   - **บทบาท:** รับฝากซองจดหมายข้อมูลที่เข้ารหัสลับ (`MuleEnvelope`) บันทึกลงฐานข้อมูล SQLite ในเครื่อง (Store), นำพาข้อมูลเคลื่อนที่ข้ามพื้นที่ตัดขาดสัญญาณ (Carry), และส่งมอบซองจดหมายไปยังโหนดเป้าหมายหรือโหนดเครือข่ายถัดไปโดยอัตโนมัติเมื่อตรวจพบการเชื่อมต่อ (Forward) โดยไม่รบกวนการใช้งานของผู้ใช้และไม่สามารถเปิดอ่านเนื้อหาภายในซองจดหมายได้

---

### 3.4.2 แผนภาพยูสเคสของระบบ (Use Case Diagram)
รูปที่ 3.2 แสดงแผนภาพ Use Case Diagram รวมของระบบ BANTAWAN แสดงขอบเขตการทำงาน ความสัมพันธ์ของยูสเคสหลักทั้ง 10 ระบบ และปฏิสัมพันธ์กับทั้ง 3 กลุ่ม Actor:

```mermaid
flowchart LR
    subgraph HumanActors ["กลุ่มผู้ใช้งานหลัก (Human Primary Actors)"]
        Victim(("👤 ผู้ประสบภัย / ประชาชนทั่วไป\n(Citizen / Victim)"))
        Rescuer(("👨‍🚒 เจ้าหน้าที่กู้ภัย / อาสาสมัคร\n(Rescue Worker / Responder)"))
    end

    subgraph SystemActor ["กลุ่มกลไกระบบอัตโนมัติ (Secondary System Actor)"]
        MuleNode(("🎒 โหนดคนเดินสาร\n(Data Mule Autonomous Carrier)"))
    end

    subgraph BANTAWAN_System ["ระบบสนับสนุนความปลอดภัยส่วนบุคคลบนสมาร์ตโฟน (BANTAWAN)"]
        UC1["UC-01: ส่งสัญญาณ SOS ฉุกเฉิน\n(กดปุ่มค้าง 1.2 วินาที)"]
        UC2["UC-02: ตั้งเวลาตรวจความปลอดภัย\n(Safety Check-in / Dead Man's Switch)"]
        UC3["UC-03: ตรวจจับสัญญาณ SOS บนเรดาร์\nและอ่านพิกัด/ข้อมูลการแพทย์"]
        UC4["UC-04: แชตสื่อสารออฟไลน์ผ่านเมช\n(Public Broadcast / Private Encrypted)"]
        UC5["UC-05: ดูแผนที่และนำทางออฟไลน์\n(OSM Tiles & Haversine/Bearing)"]
        UC6["UC-06: ค้นหาจุดบริการทางการแพทย์ฉุกเฉิน\n(Emergency Hospital / Pharmacy POI)"]
        UC7["UC-07: ปฏิบัติการกู้ชีพ CPR\n(Metronome 110 bpm Audio/Haptic)"]
        UC8["UC-08: ใช้งานเครื่องมือเอาชีวิตรอด\n(เข็มทิศ, ไฟฉายมอร์ส SOS, ไซเรน)"]
        UC9["UC-09: แลกเปลี่ยนกุญแจและเข้ารหัส E2EE\n(Curve25519 Ephemeral-Static ECDH)"]
        UC10["UC-10: รับฝาก-นำพา-ส่งมอบซองจดหมาย DTN\n(Store-Carry-and-Forward Envelope)"]

        UC1 -.->|<<include>>| UC9
        UC4 -.->|<<include>>| UC9
        UC4 -.->|<<extend>>| UC10
        UC2 -.->|<<trigger on timeout>>| UC1
    end

    Victim --> UC1
    Victim --> UC2
    Victim --> UC4
    Victim --> UC5
    Victim --> UC6
    Victim --> UC7
    Victim --> UC8

    Rescuer --> UC3
    Rescuer --> UC4
    Rescuer --> UC5
    Rescuer --> UC6
    Rescuer --> UC7
    Rescuer --> UC8

    MuleNode --> UC10
```

**รูปที่ 3.2:** แผนภาพ Use Case Diagram แสดงความสัมพันธ์ระหว่างผู้ใช้งานและระบบ BANTAWAN
