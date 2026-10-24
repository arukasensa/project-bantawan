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
  * **Android SDK:** กำหนด `minSdkVersion: 21` (API Level 21 Android 5.0 Lollipop ขึ้นไป ผ่าน `flutter.minSdkVersion`) และ `targetSdkVersion: 36` (Android 16)
  * **Android Native Subsystem (Kotlin `1.9.x` / Java 17):** สำหรับจัดการ Foreground Service, WakeLock, และ BootReceiver ระดับระบบปฏิบัติการ
* **ระบบสื่อสารไร้สายเฉพาะกิจ (Peer-to-Peer Radio Engine):**
  * **Google Nearby Connections API:** ประยุกต์ใช้ยุทธศาสตร์ `Strategy.P2P_CLUSTER` เพื่อขับเคลื่อนโครงข่ายสื่อสารไร้สายไฮบริด BLE และ Wi-Fi Direct แบบไร้โครงสร้างพื้นฐาน
* **ระบบฐานข้อมูลและการจัดเก็บข้อมูลความปลอดภัย (Persistence & Security):**
  * **SQLite (`sqflite: ^2.3.3+1`):** ระบบจัดการฐานข้อมูลเชิงสัมพันธ์ในตัวเครื่อง กำหนด Schema Version: 8 (`_dbVersion = 8`) สำหรับจัดเก็บข้อความ ซองจดหมายคนเดินสาร (พร้อมฟิลด์ `recipientCallsign`) และแพ็กเก็ตถาวร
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

---

## 3.5 การออกแบบขั้นตอนการทำงานของระบบ (System Workflows & Sequence Diagrams)

หัวข้อนี้อธิบายขั้นตอนการทำงานและลำดับการแลกเปลี่ยนข้อความ (Execution Workflows) ของ 3 ฟังก์ชันแกนกลางในระบบ BANTAWAN ได้แก่ ระบบส่งสัญญาณขอความช่วยเหลือฉุกเฉิน (SOS Emergency), ระบบแชตสื่อสารออฟไลน์ผ่านโครงข่ายเมช (Multi-hop Mesh Chat), และระบบตรวจเช็กความปลอดภัยอัตโนมัติ (Safety Check-in / Dead Man's Switch) โดยเขียนขึ้นจากตรรกะและเงื่อนไขการทำงานในระบบจริง พร้อมทั้งวิเคราะห์พฤติกรรมของระบบภายใต้ภาวะสัญญาณเครือข่ายระดับต่าง ๆ

---

### 3.5.1 ขั้นตอนการส่งสัญญาณขอความช่วยเหลือฉุกเฉิน (SOS Emergency Flow)

#### 1) ลำดับการทำงานตามสถาปัตยกรรมระบบ
การส่งสัญญาณ SOS ถูกควบคุมโดยคลาส `_SosScreenState` ในไฟล์ `sos_screen.dart` ประสานงานร่วมกับ `NearbyService` และ `EmergencyContactService` โดยมีลำดับขั้นตอนดังนี้:
1. **การป้องกันการกดพลาด (Accidental Trigger Guard):** เมื่อผู้ใช้กดปุ่ม SOS ค้างไว้ ระบบจะเริ่มการทำงานของ `_holdController` ซึ่งกำหนดระยะเวลากดค้างไว้ **1.2 วินาที (`Duration(milliseconds: 1200)`)** พร้อมส่งสัญญาณสั่นเตือน `HapticFeedback.heavyImpact()` หากผู้ใช้ปล่อยมือก่อนครบ 1.2 วินาที ตัวนับเวลาจะถูกรีเซ็ตทันทีผ่าน `_resetAll()` เพื่อป้องกันสัญญาณเตือนภัยเท็จ
2. **การกระตุ้นสัญญาณเตือนภัย (SOS Activation):** เมื่อกดค้างครบ 1.2 วินาที (`_holdController.value >= 1.0`) เมธอด `_finalSOS()` จะทำงาน โดยส่งสัญญาณสั่นซ้ำสองครั้ง และโหลดรายชื่อผู้ติดต่อฉุกเฉินจาก `EmergencyContactService.getContacts()`
3. **การดึงข้อมูลตำแหน่งทางภูมิศาสตร์ (Position Acquisition):** ระบบจะดึงพิกัดล่าสุดที่ทราบ (`Geolocator.getLastKnownPosition()`) หากไม่มี จะทำการขอพิกัดใหม่จากชิปเซต GNSS ผ่าน `Geolocator.getCurrentPosition()` ภายใต้การตั้งค่า `LocationAccuracy.high` และจำกัดเวลาค้นหาไม่เกิน 30 วินาที
4. **การกระจายสัญญาณผ่านโครงข่ายเมช (Mesh Broadcast):** ระบบเรียกใช้ `NearbyService().sendLocalSOS(message)` เพื่อสร้างแพ็กเก็ต `NearbyMessage` ที่มีธง `isSOS: true` และกำหนดจำนวนทอดในการส่งต่อเป็นกรณีพิเศษ **`ttl: 5` (5 hops)** สูงกว่าข้อความทั่วไป เพื่อให้สัญญาณกระจายได้ไกลที่สุด
5. **การส่งข้อความสำรองผ่านเซลลูลาร์ (Cellular SMS Fallback):** หากอุปกรณ์มีรายชื่อผู้ติดต่อฉุกเฉินและสามารถเปิดใช้งาน URL Scheme ได้ ระบบจะเปิดระบบส่ง SMS ด้วย `sms:<recipients>?body=<message>` เพื่อส่งพิกัดและลิงก์แผนที่ Google Maps ไปยังผู้ติดต่อทันที

#### 2) แผนภาพลำดับการทำงาน (Sequence Diagram)
รูปที่ 3.3 แสดงลำดับการทำงานของการส่งสัญญาณ SOS โดยอ้างอิงจากคลาส `_SosScreenState` ใน `sos_screen.dart` และ `NearbyService` ใน `nearby_service.dart`:

```mermaid
sequenceDiagram
    autonumber
    actor User as ผู้ประสบภัย (Victim)
    participant UI as SOSScreen<br>(sos_screen.dart)
    participant GPS as Geolocator<br>(Hardware GNSS)
    participant Mesh as NearbyService<br>(nearby_service.dart)
    participant DB as ChatDatabaseHelper<br>(chat_database_helper.dart)
    participant SMS as OS SMS Intent<br>(url_launcher)

    User->>UI: กดปุ่ม SOS ค้างไว้ (_onHoldStart)
    UI->>UI: รันแอนิเมชันเกจวงกลม (1,200 ms) + Haptic Feedback
    alt ปล่อยมือก่อน 1.2 วินาที
        User-->>UI: ปล่อยมือ (_onHoldEnd)
        UI->>UI: ยกเลิกตัวนับเวลา (_resetAll)
    else กดค้างครบ 1.2 วินาที
        UI->>UI: ทริกเกอร์ _finalSOS()
        UI->>GPS: ดึงพิกัดตำแหน่ง (getCurrentPosition: High Accuracy)
        GPS-->>UI: คืนค่าตำแหน่ง (Latitude, Longitude)
        
        Note over UI,Mesh: ส่งสัญญาณผ่านโครงข่ายเมชแบบออฟไลน์
        UI->>Mesh: sendLocalSOS(content)
        Mesh->>Mesh: สร้าง NearbyMessage (isSOS=true, ttl=5 hops)
        Mesh->>DB: บันทึกลงตาราง messages (Status: SENDING)
        Mesh->>Mesh: กระจายแพ็กเก็ตไปยังทุกโหนดที่เชื่อมต่อ (sendBytesPayload)
        
        Note over UI,SMS: ส่งสัญญาณคู่ขนานผ่าน SMS หากมีโครงข่ายมือถือ
        UI->>SMS: launchUrl("sms:contacts?body=...")
        SMS-->>UI: ยืนยันการส่ง / เปิดแอป SMS
    end
```

**รูปที่ 3.3:** แผนภาพ Sequence Diagram การส่งสัญญาณขอความช่วยเหลือฉุกเฉิน (SOS Emergency Flow)

#### 3) พฤติกรรมการทำงานภายใต้สภาวะสัญญาณเครือข่ายต่าง ๆ
- **กรณีตัดขาด 100% (ไม่มีสัญญาณโทรศัพท์และอินเทอร์เน็ต):** ระบบจะพึ่งพาช่องทางเครือข่ายเมช `NearbyService` อย่างสมบูรณ์ แพ็กเก็ต SOS จะถูกส่งต่อแบบ Multi-hop Flooding ผ่านคลื่น BLE และ Wi-Fi Direct ไปยังอุปกรณ์ข้างเคียงในรัศมี โดยคำสั่งเปิด SMS จะไม่สามารถส่งออกไปยังโครงข่ายภายนอกได้ แต่ข้อความจะถูกค้างไว้ในระบบของแอปพลิเคชันส่งข้อความของเครื่อง
- **กรณีมีสัญญาณโทรศัพท์เคลื่อนที่บางส่วน (มีสัญญาณเซลลูลาร์แต่อินเทอร์เน็ตล่ม):** ระบบจะทำงานแบบช่องทางคู่ขนาน (Dual-Channel Dispatch) โดยส่งทั้งสัญญาณ SOS ผ่านโครงข่ายเมชในพื้นที่ทันที และส่ง SMS บรรจุพิกัดละติจูด/ลองจิจูดไปยังหมายเลขโทรศัพท์ของผู้ติดต่อฉุกเฉิน
- **กรณีโหนดเครือข่ายเมชอยู่โดดเดี่ยว (Isolated Node):** สัญญาณ SOS จะถูกบันทึกลงฐานข้อมูล SQLite ในเครื่อง และเมื่อมีโหนดอื่นเคลื่อนที่เข้ามาในระยะตรวจพบ ระบบจะทำการซิงโครไนซ์ส่งแพ็กเก็ตฉุกเฉินออกไปทันที

---

### 3.5.2 ขั้นตอนการสื่อสารแชตออฟไลน์ผ่านเมช (Multi-hop Mesh Chat Flow)

#### 1) ลำดับการทำงานตามสถาปัตยกรรมระบบ
การรับส่งข้อความแชตและการส่งต่อแบบหลายทอด ถูกจัดการโดยคลาส `NearbyService` ใน `nearby_service.dart` ซึ่งแบ่งออกเป็น 2 กรณี:

##### กรณี ก: การส่งข้อความสาธารณะ (Public Broadcast Chat)
1. ผู้ใช้พิมพ์ข้อความและกดส่งในหน้าจอ `NearbyChatScreen`
2. `NearbyService.sendMessage()` สร้างแพ็กเก็ต `NearbyMessage` บรรจุรหัส UUID v4 สุ่มทางวิทยาการรหัสลับ (`generateUuidV4()`) กำหนดอายุทอดของแพ็กเก็ตเริ่มต้น **`ttl = 3` (3 hops)** ตามค่าคงที่ `defaultTtl`
3. เพิ่มรหัสข้อความลงในแคชหน่วยความจำ `_processedMessageIds.add(msg.id)` และบันทึกลงตาราง `messages` ใน SQLite
4. แปลงแพ็กเก็ตเป็น JSON และไบต์ข้อมูล UTF-8 ส่งผ่าน `Nearby().sendBytesPayload()` ไปยังทุกโหนดที่เชื่อมต่อตรง (Connected Endpoints)
5. **การส่งต่อของโหนดกลางทาง (Relay Logic):** เมื่อโหนดกลางทางได้รับข้อมูลในฟังก์ชัน `_onPayloadReceived()`:
   - ตรวจสอบความสดใหม่ผ่าน `_processedMessageIds.contains(msg.id)` หากเคยประมวลผลแล้วจะทิ้งแพ็กเก็ตทันที
   - บันทึกเส้นทางย้อนกลับลงในตาราง `_reversePathTable[msg.id] = endpointId` และ `_reversePathTable[msg.senderId] = endpointId`
   - หาก `effectiveTtl > 1` โหนดจะทำการลดทอนจำนวนทอดลง 1 (`relayedMsg = msg.copyWith(ttl: effectiveTtl - 1, isRelayed: true)`) แล้วส่งต่อไปยังโหนดข้างเคียงตัวอื่น ยกเว้นโหนดที่เพิ่งส่งข้อมูลเข้ามา

##### กรณี ข: การส่งข้อความส่วนตัวและระบบตอบรับ (Encrypted Private Message & RPRT ACK)
1. เมื่อผู้ใช้ส่งข้อความถึงโหนดเป้าหมายเฉพาะเจาะจง (`recipientId`) ข้อความจะถูกส่งไปเข้ารหัสที่ `CryptoMeshService.encryptForPeer()` ผ่านโปรโตคอล `ENC_V5` (ตามบทที่ 2 หัวข้อ 2.4)
2. เมื่อข้อความเดินทางถึงโหนดปลายทาง (`isPrivateToMe == true`):
   - โหนดปลายทางจะถอดรหัสข้อความด้วยกุญแจลับ และบันทึกลงฐานข้อมูล
   - โหนดปลายทางจะเรียกใช้ฟังก์ชัน `sendAck(ackMessageId: msg.id, recipientId: msg.senderId, ackType: 'DELIVERY')`
3. **การส่งย้อนรอยแบบ RPRT (Reverse-Path Return Tracking):** แพ็กเก็ต ACK จะถูกส่งกลับแบบ Unicast ย้อนตามเส้นทางที่บันทึกไว้ใน `_reversePathTable[recipientId]` โดยไม่ต้องใช้วิธี Flooding ทั้งเครือข่าย เมื่อผู้ส่งต้นทางได้รับ ACK สถานะข้อความในตาราง `messages` จะถูกอัปเดตจาก `'SENDING'` เป็น `'DELIVERED'`

#### 2) แผนภาพลำดับการทำงาน (Sequence Diagram)
รูปที่ 3.4 แสดงลำดับการส่งข้อความส่วนตัวแบบเข้ารหัสและการตอบรับ ACK ผ่านโหนดรีเลย์ตัวกลาง อ้างอิงจาก `NearbyService` ใน `nearby_service.dart` และ `CryptoMeshService` ใน `crypto_mesh_service.dart`:

```mermaid
sequenceDiagram
    autonumber
    actor NodeA as โหนดต้นทาง A<br>(Sender)
    participant RelayB as โหนดกลางทาง B<br>(Relay Node)
    actor NodeC as โหนดปลายทาง C<br>(Recipient)

    Note over NodeA: 1. สร้างและเข้ารหัสข้อความ
    NodeA->>NodeA: เข้ารหัสด้วย CryptoMeshService (ENC_V5)
    NodeA->>NodeA: กำหนด NearbyMessage (ttl=3, recipientId=C)
    NodeA->>NodeA: บันทึกแคช _processedMessageIds (id)
    NodeA->>RelayB: ส่งเพย์โหลดไบต์ผ่าน Nearby API (sendBytesPayload)

    Note over RelayB: 2. การประมวลผลของโหนดกลางทาง (Silent Relay)
    RelayB->>RelayB: ตรวจสอบแคช _processedMessageIds (ผ่าน)
    RelayB->>RelayB: บันทึก RPRT: _reversePathTable[SenderA] = EndpointA
    RelayB->>RelayB: ลดทอน Hop: ttl = ttl - 1 (คงเหลือ 2)
    RelayB->>RelayB: ตรวจสอบ Recipient != B (ไม่ถอดรหัส / Silent Relay)
    RelayB->>NodeC: ส่งต่อเพย์โหลดที่ลดทอนแล้ว (Relay Forward)

    Note over NodeC: 3. การรับและถอดรหัสที่ปลายทาง
    NodeC->>NodeC: ตรวจสอบแคช _processedMessageIds (ผ่าน)
    NodeC->>NodeC: ถอดรหัสลับด้วย CryptoMeshService (ENC_V5)
    NodeC->>NodeC: บันทึกลง SQLite messages (สถานะ: READ/DELIVERED)
    
    Note over NodeC,NodeA: 4. การส่งใบตอบรับย้อนรอย (RPRT Unicast ACK)
    NodeC->>RelayB: ส่งแพ็กเก็ต ACK (isAck=true, ackMessageId=id)
    RelayB->>RelayB: ค้นหาเส้นทางย้อนกลับจาก _reversePathTable[SenderA]
    RelayB->>NodeA: ส่งต่อ ACK แบบ Unicast ตรงไปยังโหนด A
    NodeA->>NodeA: อัปเดตสถานะข้อความต้นทางเป็น 'DELIVERED'
```

**รูปที่ 3.4:** แผนภาพ Sequence Diagram การสื่อสารแชตออฟไลน์และการส่งตอบรับย้อนรอย (RPRT ACK Flow)

---

### 3.5.3 ขั้นตอนการตรวจเช็กความปลอดภัยอัตโนมัติ (Safety Check-in / Dead Man's Switch Flow)

#### 1) ลำดับการทำงานตามสถาปัตยกรรมระบบ
ระบบตรวจเช็กความปลอดภัยอัตโนมัติถูกควบคุมโดยคลาส `SafetyCheckService` ในไฟล์ `safety_check_service.dart` ซึ่งทำงานตามตรรกะสวิตช์บุคคลไร้ความสามารถ (Dead Man's Switch) ดังนี้:
1. **การเริ่มนับเวลา (Timer Initialization):** ผู้ใช้กำหนดระยะเวลาที่ต้องการเฝ้าระวัง (เช่น 15 นาที, 30 นาที, หรือ 1 ชั่วโมง) ในหน้าจอ `SafetyCheckScreen` แล้วกดเริ่มระบบ เมธอด `startCheck(duration, isRecurring)` จะทำการ:
   - คำนวณเวลาเป้าหมายในอนาคต (Target Timestamp Epoch) บันทึกลงใน `SharedPreferences` เพื่อให้ระบบฟื้นฟูตัวนับเวลาได้แม้แอปพลิเคชันจะถูกระบบปฏิบัติการปิดไป
   - เริ่มต้นตัวนับเวลา `Timer.periodic(Duration(seconds: 1))` ทำการลดค่า `_remainingSeconds` ลงทีละ 1 วินาที
   - แสดงการแจ้งเตือนถาวรบนแถบสถานะ (Ongoing Notification: ID 8801) ผ่านฟังก์ชัน `_updateNotification()`
2. **เฟสเตือนล่วงหน้า (Warning Phase):** เมื่อเวลานับถอยหลังลดลงจนถึงช่วงวิกฤต (เหลือเวลาน้อยกว่าเกณฑ์เตือนล่วงหน้า เช่น 60 วินาทีสุดท้าย) ระบบจะเข้าสู่ Warning Phase:
   - สั่งการมอเตอร์สั่นแรงพิเศษ `HapticFeedback.heavyImpact()`
   - ยิงการแจ้งเตือนฉุกเฉินระดับสูงสุดแบบเต็มจอ (Notification ID 8802: Priority Max, Full-screen Intent) พร้อมส่งเสียงเตือน เพื่อกระตุ้นให้ผู้ใช้ทราบว่าเวลากำลังจะหมด
3. **การตอบสนองของผู้ใช้ (User Confirmation):**
   - **กรณีผู้ใช้ปลอดภัย:** ผู้ใช้แตะปุ่ม "ฉันปลอดภัย" (I'm Safe) เมธอด `resetCheck()` จะถูกเรียกเพื่อรีเซ็ตเวลากลับไปเป็นระยะเวลาเริ่มต้น และยกเลิกการแจ้งเตือน Warning
   - **กรณีผู้ใช้ไม่ตอบสนองจนหมดเวลา (`_remainingSeconds <= 0`):** ระบบจะสันนิษฐานว่าผู้ใช้หมดสติ ได้รับบาดเจ็บ หรืออยู่ในอันตรายร้ายแรง และจะสั่งเรียกใช้งานเมธอด `_triggerSOS()` โดยอัตโนมัติทันที
4. **การปล่อยสัญญาณฉุกเฉินอัตโนมัติ (Autonomous SOS Dispatch):**
   - ขอพิกัด GPS ความแม่นยำสูงปัจจุบันและอ่านระดับเปอร์เซ็นต์แบตเตอรี่
   - ปลุกระบบเครือข่ายเมชให้ตื่นขึ้นผ่าน `NearbyService().startEmergencyNetwork()` หากยังไม่ได้เปิดทำงาน
   - ส่งสัญญาณฉุกเฉินผ่านเครือข่ายเมชด้วย `NearbyService().sendLocalSOS(message)`
   - ดึงรายชื่อผู้ติดต่อฉุกเฉินและสร้าง Intent ส่ง SMS พร้อมพิกัดลิงก์แผนที่ Google Maps โดยอัตโนมัติ

#### 2) แผนภาพลำดับการทำงาน (Sequence Diagram)
รูปที่ 3.5 แสดงลำดับการทำงานของระบบ Safety Check-in อ้างอิงจากคลาส `SafetyCheckService` ใน `safety_check_service.dart`:

```mermaid
sequenceDiagram
    autonumber
    actor User as ผู้ใช้งาน (User)
    participant SVC as SafetyCheckService<br>(safety_check_service.dart)
    participant Prefs as SharedPreferences<br>(Local Storage)
    participant Notif as Local Notifications<br>(Status/Warning Channel)
    participant Mesh as NearbyService<br>(nearby_service.dart)

    User->>SVC: กำหนดเวลาและเริ่มระบบ (startCheck)
    SVC->>Prefs: บันทึก Target Epoch Timestamp
    SVC->>Notif: แสดง Ongoing Notification (ID: 8801)
    
    loop นับถอยหลังทุก 1 วินาที (Timer.periodic)
        SVC->>SVC: ลดค่า _remainingSeconds
        SVC->>Notif: อัปเดตเวลาที่เหลือบนแถบแจ้งเตือน
    end

    alt ผู้ใช้ตอบสนองก่อนหมดเวลา (User Safe)
        User->>SVC: กดปุ่ม "ฉันปลอดภัย" (resetCheck)
        SVC->>SVC: รีเซ็ตเวลากลับสู่ค่าเริ่มต้น
        SVC->>Notif: ยกเลิก Warning Notification
    else หมดเวลาโดยไม่มีการตอบสนอง (Timer Expired <= 0)
        Note over SVC: เข้าสู่ Warning Phase (60 วินาทีสุดท้าย)
        SVC->>Notif: ส่งเสียงเตือน + สั่นแรง + Full-screen Intent (ID: 8802)
        Note over SVC,Mesh: หมดเวลาสมบูรณ์ -> ทริกเกอร์ _triggerSOS()
        SVC->>SVC: ดึงพิกัด GPS ปัจจุบันและระดับแบตเตอรี่
        SVC->>Mesh: startEmergencyNetwork() (หากปิดอยู่)
        SVC->>Mesh: sendLocalSOS("ฉุกเฉิน! ระบบเฝ้าระวังหมดเวลา...")
        Mesh->>Mesh: กระจายแพ็กเก็ต SOS แบบ Controlled Flooding
        SVC->>SVC: สร้าง SMS Intent ส่งพิกัดหาผู้ติดต่อฉุกเฉิน
    end
```

**รูปที่ 3.5:** แผนภาพ Sequence Diagram ระบบตรวจเช็กความปลอดภัยอัตโนมัติ (Safety Check-in Flow)

---

## 3.6 การออกแบบโปรโตคอลโครงข่ายเมช (Mesh Network Protocol Design)

เพื่อให้การสื่อสารระหว่างสมาร์ตโฟนหลายเครื่องสามารถปฏิบัติการได้อย่างมีเสถียรภาพโดยไม่ต้องมีเราเตอร์หรือโครงสร้างพื้นฐานอินเทอร์เน็ต ระบบ BANTAWAN ได้รับการออกแบบโปรโตคอลโครงข่ายสื่อสารเฉพาะกิจในระดับแอปพลิเคชัน (Application-Layer Ad-hoc Mesh Protocol) บนพื้นฐานของ Google Nearby Connections API กลยุทธ์ `P2P_CLUSTER` โดยมีรายละเอียดโครงสร้างและอัลกอริทึมดังนี้:

### 3.6.1 โครงสร้างแพ็กเก็ตข้อมูลและไบต์เพย์โหลด (Packet Schema)

แพ็กเก็ตข้อมูลทั้งหมดในระบบถูกนิยามผ่านคลาส `NearbyMessage` ใน `nearby_service.dart` ข้อมูลจะถูกแปลงเป็น JSON String และเข้ารหัสเป็นไบต์อาร์เรย์ (UTF-8 Bytes) ก่อนส่งผ่านฟังก์ชัน `Nearby().sendBytesPayload()` ซึ่งมีข้อจำกัดเพดานขนาดของเพย์โหลดประเภทไบต์บน Android ไม่เกิน 32 KB (ระบบจำกัดไฟล์สื่อแนบไว้ไม่เกิน 22 KB เพื่อความปลอดภัยของบัฟเฟอร์ BLE)

ตัวอย่างโครงสร้างเพย์โหลด JSON ของแพ็กเก็ต `NearbyMessage`:

```json
{
  "id": "e5b8d2a1-4f3c-4b8a-9e1d-6c8a7b9e0f1a",
  "senderId": "node_7a8b9c0d1e2f3a4b",
  "senderName": "RESCUE_ALPHA",
  "recipientId": "node_9f8e7d6c5b4a3f2e",
  "content": "ENC_V5::...",
  "timestamp": "2026-10-11T20:45:00.000Z",
  "latitude": 7.198342,
  "longitude": 100.596721,
  "isLocation": true,
  "isSOS": false,
  "isEncrypted": true,
  "ttl": 3,
  "isRelayed": false,
  "isAck": false,
  "ackMessageId": null,
  "ackType": null
}
```

#### คุณลักษณะฟิลด์ข้อมูลในแพ็กเก็ต (Packet Field Specifications):
* **`id` (String - 36 ตัวอักษร):** รหัสระบุแพ็กเก็ตแบบสากล สร้างด้วย UUID v4 สุ่มทางวิทยาการรหัสลับ (`Random.secure`) ใช้สำหรับตรวจจับแพ็กเก็ตซ้ำ (Deduplication)
* **`senderId` (String - 32 ตัวอักษร):** รหัสประจำตัวโหนดผู้ส่งต้นทาง (Node ID)
* **`senderName` (String):** ชื่ออุปกรณ์หรือ Callsign ของผู้ส่งสำหรับแสดงผลในห้องสนทนา
* **`recipientId` (String?):** รหัสประจำตัวโหนดผู้รับ (หากเป็น `null` หรือ `'ALL'` หมายถึงการบรอดแคสต์สาธารณะ)
* **`content` (String):** เนื้อหาข้อความ (หากเป็นการเข้ารหัสจะขึ้นต้นด้วย `ENC_V5::`)
* **`timestamp` (String - ISO-8601):** เวลาที่สร้างแพ็กเก็ตขึ้นที่โหนดต้นทาง
* **`latitude`, `longitude` (double?):** ค่าพิกัดทางภูมิศาสตร์ละติจูดและลองจิจูดของผู้ส่ง
* **`isLocation` (bool - ค่าเริ่มต้น false):** ธงระบุว่าเป็นแพ็กเก็ตแชร์พิกัดหมุดแผนที่
* **`isSOS` (bool - ค่าเริ่มต้น false):** ธงระบุว่าเป็นสัญญาณเตือนภัยฉุกเฉินระดับสูงสุด
* **`isEncrypted` (bool - ค่าเริ่มต้น false):** ธงระบุว่าเนื้อหาถูกเข้ารหัสลับแบบต้นทางถึงปลายทาง (E2EE)
* **`ttl` (int - ค่าเริ่มต้น 3 สำหรับข้อความทั่วไป, 5 สำหรับ SOS):** Time-To-Live ของแพ็กเก็ต (จำนวนทอดสูงสุดที่อนุญาตให้ส่งต่อข้ามโหนด: Hop Count)
* **`isRelayed` (bool - ค่าเริ่มต้น false):** ธงระบุว่าแพ็กเก็ตนี้เดินทางผ่านโหนดกลางทางมาแล้ว
* **`isAck` (bool - ค่าเริ่มต้น false):** ธงระบุว่าเป็นแพ็กเก็ตตอบรับสถานะ (ACK)
* **`ackMessageId` (String? - 36 ตัวอักษร):** รหัส UUID ของข้อความต้นทางที่ตอบรับ
* **`ackType` (String?):** ประเภทการตอบรับสถานะ (`'DELIVERY'` ยืนยันการส่งถึง หรือ `'READ'` ยืนยันการเปิดอ่าน)

---

### 3.6.2 การค้นหาและจับคู่โหนดเพื่อนบ้าน (Peer Discovery & Connection Lifecycle)

โปรโตคอลเมชของ BANTAWAN กำหนดให้สมาร์ตโฟนทุกเครื่องทำหน้าที่เป็นทั้งผู้ประกาศตัว (Advertiser) และผู้ค้นหา (Discoverer) พร้อมกันแบบไฮบริดผ่าน Google Nearby Connections:
1. **การประกาศและค้นหา (Simultaneous Advertising & Discovery):**
   - โหนดประกาศตัวด้วย Service ID ที่กำหนด และกระจาย Endpoint Name ซึ่งบรรจุ Node ID ของตน
   - โหนดเปิดการค้นหาแบบสตรีมมิ่งผ่าน `Nearby().startDiscovery()`
2. **การป้องกันปัญหาชนกันขณะร้องขอการเชื่อมต่อ (Dual-Initiator Collision Prevention):**
   - ในโครงข่าย P2P หากสองโหนดค้นพบกันในเสี้ยววินาทีเดียวกันและต่างฝ่ายต่างยิงคำขอเชื่อมต่อ (`requestConnection`) จะเกิดภาวะติดขัด (Deadlock หรือ Connection Collision)
   - BANTAWAN แก้ปัญหานี้ผ่านตัวแปร `_pendingConnectionEndpoints` ใน `NearbyService` ร่วมกับการเปรียบเทียบค่าพจนานุกรมของ Node ID (Lexicographical Node ID Tie-breaking): โหนดที่มีค่า Node ID สูงกว่าเท่านั้นจะเป็นผู้มีสิทธิ์ส่งคำขอเชื่อมต่อ หากตรวจพบคำขอซ้ำซ้อนระบบจะระงับคำขอฝั่งที่ค่าต่ำกว่าไว้
3. **การยอมรับการเชื่อมต่ออัตโนมัติ (Auto-Accept Connection Lifecycle):**
   - เมื่อได้รับการติดต่อใน callback `onConnectionInitiated` ระบบจะตรวจสอบความถูกต้องและเรียกคำสั่ง `acceptConnection()` โดยอัตโนมัติเพื่อเปิดช่องทางสื่อสารแบบไปป์ไลน์ (Bi-directional RFCOMM / Socket Channel) โดยไม่ต้องรอให้ผู้ใช้กดยืนยันด้วยมือ

---

### 3.6.3 อัลกอริทึมการกระจายแพ็กเก็ตแบบควบคุม (Controlled Flooding & Dynamic Hop Count)

เพื่อแก้ไขปัญหาคลื่นวิทยุแออัดจากการแพร่สัญญาณแบบพายุ (Broadcast Storm Problem) ตามหลักการในบทที่ 2 หัวข้อ 2.3 ระบบ BANTAWAN นำเสนอกลไกการควบคุม 3 ขั้นตอน:

#### 1) การแยกแยะความแตกต่างระหว่าง "Hop Count ของแพ็กเก็ต" กับ "อายุของรายการในแคช"
เพื่อป้องกันความสับสนทางวิชาการ ระบบกำหนดนิยามที่แยกขาดจากกันอย่างชัดเจน:
* **TTL ของแพ็กเก็ต (Packet TTL / Hop Limit):** คือ **"จำนวนทอดทางกายภาพ (Integer Hops)"** ที่แพ็กเก็ตสามารถเดินทางข้ามโหนดได้ โดยมีค่าเริ่มต้น 3 ทอดสำหรับข้อความทั่วไป (`defaultTtl = 3` ใน `NearbyService`) และ 5 ทอดสำหรับสัญญาณฉุกเฉิน (`ttl = 5`) ทุกครั้งที่โหนดกลางทางส่งต่อ ค่านี้จะถูกหักลบออก 1 (`ttl = effectiveTtl - 1`) เมื่อค่าลดลงเหลือ 1 หรือ 0 แพ็กเก็ตจะถูกยุติการส่งต่อทันที
* **อายุของรายการในแคช (Cache Entry Lifetime / TTL):** คือ **"ระยะเวลาตามนาฬิกาจริง (Duration / Real-world Time)"** ที่รายการไอดีจะคงอยู่ในหน่วยความจำแคชเพื่อป้องกันการรับซ้ำ โดยถูกกำหนดไว้ที่ **15 นาที (`Duration(minutes: 15)`)** ทั้งใน `LruMessageIdCache` และ `LruNonceCache`

#### 2) แคชควบคุมเพดานหน่วยความจำคงที่ (Bounded LRU Cache)
* ในคลาส `LruMessageIdCache` จำกัดขนาดสูงสุดไว้ที่ **1,000 รายการ (`_maxEntries = 1000`)**
* เมื่อมีแพ็กเก็ตใหม่เข้ามา เมธอด `add(id)` จะทำความสะอาดข้อมูลที่หมดอายุเกิน 15 นาทีทิ้งก่อน (`_cleanExpired()`) และหากขนาดแตะ 1,000 รายการ ระบบจะขับไอดีที่เก่าที่สุดออกทันทีผ่าน `_cache.remove(_cache.keys.first)` การันตีการใช้หน่วยความจำคงที่ O(1) Memory Footprint

#### 3) การปรับเปลี่ยนจำนวนทอดแบบแปรผันตามความหนาแน่น (Dynamic Hop Count Adjustment)
ใน `NearbyService` ระบบจะตรวจสอบความหนาแน่นของโหนดเพื่อนบ้านที่เชื่อมต่ออยู่ (`density = connectedDevices.length`):
- หากเครือข่ายหนาแน่นสูง (ตั้งแต่ 10 โหนดขึ้นไป): ระบบจะลดขอบเขตทอดลงเหลือ 2 hops เพื่อลดความแออัดของคลื่น
- หากเครือข่ายเบาบาง (น้อยกว่าหรือเท่ากับ 2 โหนด): ระบบจะขยายขอบเขตทอดเป็น 5 hops เพื่อพยายามส่งข้อมูลให้ข้ามพ้นช่องว่าง
- หากเป็นสัญญาณเตือนภัยฉุกเฉิน SOS: ระบบขยายขีดจำกัดการรีเลย์เป็น **5 hops** (`ttl = 5`) เพื่อเพิ่มโอกาสรอดชีวิตของผู้ประสบภัยให้กระจายสัญญาณได้กว้างขวางที่สุด

---

### 3.6.4 กลไกการตอบรับแบบย้อนรอย (Reverse-Path Return Tracking: RPRT Unicast ACK)

การส่งแพ็กเก็ตใบตอบรับ (Delivery & Read ACK) บนโครงข่ายไร้สายมักสร้างภาระอย่างมหาศาลหากใช้วิธี Flooding กลับคืน ระบบ BANTAWAN จึงนำเสนออัลกอริทึม **RPRT (Reverse-Path Return Tracking)**:
1. **การบันทึกรอยทางผ่าน (Path Footprint Recording):** เมื่อโหนดกลางทางใด ๆ ได้รับแพ็กเก็ตข้อมูลขาไป จะทำการบันทึกความสัมพันธ์ลงในตาราง `_reversePathTable` ใน `NearbyService`:
   ```dart
   _reversePathTable[msg.id] = endpointId;
   _reversePathTable[msg.senderId] = endpointId;
   if (_reversePathTable.length > 2000) {
     _reversePathTable.remove(_reversePathTable.keys.first); // จำกัดขนาดตารางไม่เกิน 2,000 รายการ
   }
   ```
2. **การส่งย้อนกลับแบบ Unicast (Targeted Reverse Traversal):** เมื่อโหนดปลายทางได้รับข้อความและสร้างแพ็กเก็ต ACK ขึ้นมา โหนดปลายทางจะส่งกลับไปยังโหนดข้างเคียงที่เพิ่งส่งข้อมูลมาให้ตน โหนดกลางทางจะเปิดดูตาราง `_reversePathTable[msg.recipientId]` และส่งต่อไปยัง Endpoint ที่บันทึกไว้ทีละทอดในลักษณะ Unicast ย้อนรอยต้นทาง 100% ทำให้ไม่สิ้นเปลืองแบนด์วิดท์ของโหนดอื่นในเครือข่าย

---

### 3.6.5 โครงสร้างระบบคนเดินสารส่งต่อข้อมูลแบบออฟไลน์ (Data Mule DTN Architecture)

ในสถานการณ์ภัยพิบัติที่เครือข่ายเมชถูกตัดขาดออกจากกันเป็นเกาะกลุ่ม (Network Partitioning) ข้อความไม่สามารถส่งผ่านคลื่นวิทยุไปถึงปลายทางได้ในทันที ระบบ BANTAWAN นำเสนอสถาปัตยกรรม **Data Mule (Store-Carry-and-Forward)** ผ่านโมเดล `MuleEnvelope` ใน `mule_envelope.dart` และตาราง `mule_envelopes` ใน `chat_database_helper.dart`:

1. **โครงสร้างซองจดหมายเสมือน (`MuleEnvelope`):**
   * บรรจุเพย์โหลดที่เข้ารหัสลับแล้ว (`encryptedPayload`, `payloadIv`, `payloadAuthTag`) ทำให้โหนดคนเดินสารไม่สามารถแอบอ่านเนื้อหาได้
   * กำหนดอายุขัยของซองจดหมาย (`expiresAt`) โดยมีอายุเริ่มต้น **48 ชั่วโมง (`Duration(hours: 48)`)** เพื่อป้องกันซองจดหมายค้างในระบบถาวร
   * กำหนดเพดานการส่งต่อของคนเดินสาร **`maxHops = 5` (ส่งต่อระหว่างคนเดินสารได้สูงสุด 5 ทอด)** เพื่อป้องกันปัญหาการสะสมซองจดหมายซ้ำซ้อนจนล้นพื้นที่จัดเก็บ
2. **กระบวนการนำพาและการส่งมอบ (Store, Carry, and Forward):**
   * **Store:** ซองจดหมายถูกบันทึกลงฐานข้อมูล SQLite ตาราง `mule_envelopes` สถานะ `'CARRIED'`
   * **Carry:** ผู้ใช้ที่ถือสมาร์ตโฟนเดินทางข้ามพื้นที่ตัดขาดสัญญาณ (เช่น เดินอพยพ หรือเดินทางไปศูนย์ช่วยเหลือ)
   * **Forward:** เมื่อสมาร์ตโฟนตรวจพบโหนดเพื่อนบ้านใหม่ผ่าน Nearby Connections ฟังก์ชัน `syncMuleEnvelopesWithPeer()` ใน `NearbyService` จะตรวจสอบว่าโหนดใหม่นั้นคือโหนดปลายทาง (`recipientNodeId`) หรือเป็นโหนดคนเดินสารตัวถัดไปหรือไม่ หากใช่ จะส่งมอบซองจดหมายให้ทันที และเมื่อผู้รับได้รับซองจดหมายสำเร็จ จะส่งสัญญาณลบซองจดหมายออกจากระบบเพื่อคืนพื้นที่หน่วยความจำ

---

## 3.7 การออกแบบความมั่นคงปลอดภัยและการเข้ารหัสลับ (Security & Cryptography Design)

เนื่องจากระบบ BANTAWAN ทำงานบนโครงข่ายสื่อสารเฉพาะกิจแบบเปิด (Open Ad-hoc Mesh) ที่คลื่นวิทยุกระจายไปในอากาศรอบทิศทางโดยไม่มีศูนย์กลางควบคุม ทำให้แพ็กเก็ตมีความเสี่ยงต่อการถูกดักฟัง (Eavesdropping), การปลอมแปลงข้อมูล (Tampering), การเปลี่ยนเส้นทางหรือสลับผู้รับ (Recipient Spoofing), และการโจมตีด้วยการส่งแพ็กเก็ตซ้ำ (Replay Attack) หัวข้อนี้อธิบายการออกแบบสถาปัตยกรรมความมั่นคงปลอดภัยของโปรโตคอล `ENC_V5` ซึ่งสร้างขึ้นจากวิทยาการรหัสลับเส้นโค้งวงรี และโครงสร้าง Encrypt-then-MAC ตามทฤษฎีที่ได้ปูพื้นฐานไว้ในบทที่ 2 หัวข้อ 2.4

---

### 3.7.1 โปรโตคอล `ENC_V5` และการแลกเปลี่ยนกุญแจแบบ Ephemeral-Static ECDH

โปรโตคอลการเข้ารหัสระดับแอปพลิเคชันเวอร์ชันล่าสุดของ BANTAWAN คือ **`ENC_V5`** นิยามและควบคุมการทำงานในคลาส `CryptoMeshService` ไฟล์ `crypto_mesh_service.dart` โดยกำหนดโครงสร้างข้อมูลเป็นสตริงที่คั่นด้วยสัญลักษณ์ `::` จำนวน 7 ส่วนหลัก ประกอบด้วย คำนำหน้าระบุโปรโตคอล (`ENC_V5`), กุญแจสาธารณะชั่วคราว (`ephemeralPubHex`), เวกเตอร์เริ่มต้น (`ivBase64`), รหัสประจำข้อความ (`msgId`), เวลาที่สร้าง (`timestamp`), เนื้อหาที่ถูกเข้ารหัสลับ (`cipherBase64`), และรหัสรับรองความถูกต้องของข้อความ (`mac`)

#### 1) วงจรกุญแจลับเฉพาะคู่โหนดแบบ Ephemeral-Static ECDH (Curve25519)
ระบบใช้เส้นโค้งวงรี **Curve25519 (X25519)** ในการสังเคราะห์กุญแจลับร่วมกัน (Shared Secret) โดยมีรายละเอียดทางเทคนิค:
* **ฝั่งผู้รับ (Recipient):** มีคู่กุญแจประจำเครื่องแบบคงที่ (Static Key Pair) โดยกุญแจส่วนตัวขนาด 32 ไบต์ถูกจัดเก็บอย่างมั่นคงปลอดภัยใน Android Hardware Keystore / TEE ผ่าน `FlutterSecureStorage` และนำกุญแจสาธารณะคงที่ขนาด 32 ไบต์ เผยแพร่ผ่าน QR Code หรือแพ็กเก็ตประกาศตัว
* **ฝั่งผู้ส่ง (Sender):** เมื่อต้องการส่งข้อความส่วนตัว ระบบจะสร้างคู่กุญแจชั่วคราวขึ้นมาใหม่สดทุกครั้งต่อหนึ่งแพ็กเก็ตข้อความ (Fresh Ephemeral Key Pair) โดยใช้ตัวสร้างตัวเลขสุ่มความปลอดภัยสูง (`Random.secure()`)
* **การคำนวณ Shared Secret:** ดำเนินการผ่านการคูณสเกลาร์บนเส้นโค้งวงรี X25519 ระหว่างกุญแจส่วนตัวชั่วคราวของผู้ส่งกับกุญแจสาธารณะคงที่ของผู้รับ ได้ผลลัพธ์เป็นค่าความลับร่วมขนาด 256 บิต (32 ไบต์) ที่มีเฉพาะคู่สนทนาเท่านั้นที่สามารถคำนวณได้ และเนื่องจากกุญแจส่วนตัวชั่วคราวถูกสร้างขึ้นใหม่ในทุกแพ็กเก็ต ค่าความลับร่วมจึงไม่ซ้ำกันในแต่ละข้อความ

#### 2) การสกัดกุญแจย่อยแบบคู่ด้วย HKDF-SHA256 (Dual-Key Derivation)
ใน `CryptoMeshService` ระบบไม่นำค่า Shared Secret ไปใช้เข้ารหัสโดยตรง แต่จะป้อนเข้าสู่ฟังก์ชันสกัดและขยายกุญแจ HKDF-SHA256 (RFC 5869) เพื่อสร้างกุญแจย่อยขนาดรวม **64 ไบต์**:
```dart
final keyMaterial = hkdfSha256(
  ikm: sharedSecret,
  info: utf8.encode('BantawanAES256GCM_v5::$senderId::$recipientId'),
  length: 64,
);
final aesKey  = keyMaterial.sublist(0, 32);  // 32 ไบต์ (256 บิต) สำหรับ AES-256
final hmacKey = keyMaterial.sublist(32, 64); // 32 ไบต์ (256 บิต) สำหรับ HMAC-SHA256
```
*(หมายเหตุเชิงเทคนิค: ค่าบริบท `info` ยังคงใช้สตริงที่ขึ้นต้นด้วย `'BantawanAES256GCM_v5'` เพื่อรักษาความเข้ากันได้ย้อนหลังของโปรโตคอล แม้ว่ากลไกการเข้ารหัสจริงจะทำงานด้วยสถาปัตยกรรม AES-256-CTR)*

---

### 3.7.2 ลำดับขั้นตอนการเข้ารหัสและการถอดรหัส (Sequence Diagrams)

#### 1) ลำดับการเข้ารหัสขาออก (Outbound Encryption Pipeline)
รูปที่ 3.6 แสดงขั้นตอนการประมวลผลเมื่อผู้ส่งเรียกใช้งาน `CryptoMeshService.encryptForPeer()`:

```mermaid
sequenceDiagram
    autonumber
    participant App as แอปพลิเคชันผู้ส่ง (Sender)
    participant Crypto as CryptoMeshService<br>(crypto_mesh_service.dart)
    participant CSPRNG as Random.secure()<br>(Hardware Entropy)
    participant ECC as X25519 Engine<br>(Curve25519)
    participant HKDF as HKDF-SHA256<br>(RFC 5869)
    participant AES as AES-256-CTR<br>(FIPS 197)
    participant HMAC as HMAC-SHA256<br>(FIPS 198-1)

    App->>Crypto: encryptForPeer(plainText, recipientPublicKey, senderId, recipientId)
    Crypto->>CSPRNG: สุ่มกุญแจชั่วคราว sk_eph (32 bytes) + IV (12 bytes)
    Crypto->>ECC: คำนวณ pk_eph = X25519(sk_eph, BasePoint)
    Crypto->>ECC: คำนวณ SharedSecret = X25519(sk_eph, recipientPublicKey)
    
    Crypto->>HKDF: ขยายกุญแจ 64 ไบต์ (info: '...::$senderId::$recipientId')
    HKDF-->>Crypto: aesKey (32 bytes) + hmacKey (32 bytes)
    
    Crypto->>Crypto: เติม Zero-Padding ให้ขนาดเต็มบล็อก 64 ไบต์ (_padToBlockSize)
    Crypto->>AES: เข้ารหัส Plaintext + Padding (aesKey, IV)
    AES-->>Crypto: cipherBytes
    
    Note over Crypto,HMAC: Full AAD Binding ประกอบด้วย 7 ฟิลด์
    Crypto->>HMAC: คำนวณ MAC(hmacKey, aad: "pk_eph::IV::cipher::sender::recipient::msgId::ts")
    HMAC-->>Crypto: mac (Hex String)
    
    Crypto-->>App: คืนค่าสตริง "ENC_V5::pk_eph::IV::msgId::ts::cipher::mac"
```

**รูปที่ 3.6:** แผนภาพ Sequence Diagram ขั้นตอนการเข้ารหัสข้อมูลขาออก (Outbound Encryption Flow)

#### 2) ลำดับการตรวจสอบและถอดรหัสขาเข้า (Inbound Decryption Pipeline)
รูปที่ 3.7 แสดงขั้นตอนการประมวลผลเมื่อผู้รับได้รับแพ็กเก็ตและเรียก `CryptoMeshService.decryptPayload()`:

```mermaid
sequenceDiagram
    autonumber
    participant App as แอปพลิเคชันผู้รับ (Recipient)
    participant Crypto as CryptoMeshService<br>(crypto_mesh_service.dart)
    participant Cache as LruNonceCache<br>(Anti-Replay Guard)
    participant ECC as X25519 Engine<br>(Curve25519)
    participant HKDF as HKDF-SHA256<br>(RFC 5869)
    participant HMAC as HMAC-SHA256<br>(FIPS 198-1)
    participant AES as AES-256-CTR<br>(FIPS 197)

    App->>Crypto: decryptPayload(cipherText, recipientId, senderId)
    Crypto->>Crypto: แยกส่วนสตริงด้วย '::' (7 ส่วน)
    
    Note over Crypto,Cache: ขั้นตอนที่ 1: ตรวจสอบความสดใหม่ (Anti-Replay Nonce Guard)
    Crypto->>Cache: ตรวจสอบ nonceKey = "pk_eph::IV"
    alt พบ Nonce ซ้ำในแคช (Replay Attack)
        Cache-->>Crypto: พบข้อมูลซ้ำ!
        Crypto-->>App: ปฏิเสธแพ็กเก็ต ("🚨 ตรวจพบการส่งแพ็กเก็ตซ้ำ")
    else ไม่พบข้อมูลซ้ำ
        Crypto->>Cache: บันทึก nonceKey ลงแคช
    end
    
    Note over Crypto,HKDF: ขั้นตอนที่ 2: สังเคราะห์กุญแจคู่ด้วย Static Private Key
    Crypto->>ECC: คำนวณ SharedSecret = X25519(myPrivateKey, pk_eph)
    Crypto->>HKDF: ขยายกุญแจ 64 ไบต์ (info: '...::$senderId::$recipientId')
    HKDF-->>Crypto: aesKey (32 bytes) + hmacKey (32 bytes)
    
    Note over Crypto,HMAC: ขั้นตอนที่ 3: ตรวจสอบบูรณภาพ (Encrypt-then-MAC Authentication)
    Crypto->>HMAC: คำนวณ expectedMac จาก Full AAD
    alt receivedMac != expectedMac
        Crypto-->>App: ปฏิเสธแพ็กเก็ต ("🚨 ข้อมูลหรือ Metadata ถูกดัดแปลง")
    else receivedMac == expectedMac (ผ่านการพิสูจน์)
        Note over Crypto,AES: ขั้นตอนที่ 4: ถอดรหัสลับและลบ Padding
        Crypto->>AES: ถอดรหัส cipherBytes ด้วย aesKey และ IV
        AES-->>Crypto: paddedBytes
        Crypto->>Crypto: ลบ Zero-Padding ออก (_unpadFromBlockSize)
        Crypto-->>App: คืนค่าข้อความดั้งเดิม (Plaintext UTF-8)
    end
```

**รูปที่ 3.7:** แผนภาพ Sequence Diagram ขั้นตอนการตรวจสอบและถอดรหัสข้อมูลขาเข้า (Inbound Decryption Flow)

---

### 3.7.3 โครงสร้าง Generic Encrypt-then-MAC และการผูกมัดส่วนหัว (Full AAD Binding)

ระบบ BANTAWAN ใช้รูปแบบความปลอดภัย **Generic Encrypt-then-MAC** ซึ่งเป็นรูปแบบที่ได้รับการพิสูจน์ทางวิทยาการรหัสลับว่ามีความมั่นคงปลอดภัยสูงสุดเมื่อเทียบกับ Mac-then-Encrypt โดยมีกลไกสำคัญ 2 ประการ:

#### 1) การเติมเต็มบล็อกแบบ Zero-Padding ป้องกันการรั่วไหลของความยาว
เนื่องจากโหมดสตรีมไซเฟอร์ (CTR Mode) จะสร้างขนาดข้อความเข้ารหัสเท่ากับข้อความต้นฉบับพอดี ซึ่งอาจเปิดช่องให้ผู้ดักฟังในเครือข่ายเมชคาดเดาประเภทของข้อความได้จากความยาว (Traffic Analysis) ระบบจึงใช้ฟังก์ชัน `_padToBlockSize(plainBytes, 64)` เติม Null Bytes ให้ความยาวของข้อมูลเต็มพหุคูณของ 64 ไบต์เสมอ โดยไบต์สุดท้ายจะเก็บจำนวนไบต์ที่ถูกเติมไว้เพื่อให้ฟังก์ชัน `_unpadFromBlockSize()` ปลดออกได้อย่างถูกต้องหลังถอดรหัส

#### 2) การผูกมัดข้อมูลส่วนหัวบริบท (Full AAD Binding)
การคำนวณค่ารับรองความถูกต้องของข้อความ (HMAC-SHA256) ไม่ได้กระทำต่อไซเฟอร์เท็กซ์เพียงอย่างเดียว หากแต่ทำการผูกมัดข้อมูลส่วนหัวบริบท (Additional Authenticated Data: AAD) ถึง 7 องค์ประกอบเข้าด้วยกัน ได้แก่ กุญแจสาธารณะชั่วคราว, เวกเตอร์เริ่มต้น IV, ไซเฟอร์เท็กซ์, รหัสผู้ส่ง, รหัสผู้รับ, รหัสข้อความ, และเวลาที่สร้าง (`ephemeralPubHex::ivBase64::cipherBase64::senderId::recipientId::msgId::timestamp`)

ผลลัพธ์ทางวิศวกรรมของการผูกมัด AAD:
- **ป้องกันการดัดแปลงไซเฟอร์เท็กซ์และเวกเตอร์เริ่มต้น:** หากบิตใดบิตหนึ่งของ `cipherBase64` หรือ `ivBase64` ถูกแก้ไข ค่า HMAC จะไม่ตรงกันทันที
- **ป้องกันการสลับผู้รับ (Recipient Tampering):** หากผู้โจมตีกลางทางแอบเปลี่ยนค่า `recipientId` ในแพ็กเก็ตเพื่อหลอกให้โหนดอื่นนำไปถอดรหัส ค่า HMAC จะล้มเหลวและระบบจะทิ้งแพ็กเก็ตทันที
- **ป้องกันการตัดต่อข้อความข้ามเซสชัน (Cut-and-paste Attack):** การผูก `msgId` และ `timestamp` รับประกันว่าข้อความแต่ละชิ้นมีบริบททางเวลาเฉพาะตัว ไม่สามารถนำไซเฟอร์เท็กซ์เก่าไปตัดแปะลงในแพ็กเก็ตใหม่ได้

---

### 3.7.4 กลไกการป้องกันการส่งซ้ำ (Anti-Replay Nonce Cache)

เพื่อป้องกันผู้โจมตีจากการดักจับแพ็กเก็ตข้อความที่ถูกต้อง แล้วนำมาส่งซ้ำบนเครือข่ายเมชเพื่อสร้างความสับสนหรือหลอกให้เครื่องรับประมวลผลคำสั่งซ้ำ (Replay Attack) คลาส `CryptoMeshService` ได้นำโครงสร้างข้อมูล `LruNonceCache` มาใช้งาน:

```dart
class LruNonceCache {
  static const int _maxEntries = 2000;
  static const Duration _ttl = Duration(minutes: 15);
  final Map<String, DateTime> _cache = {};
  ...
}
```

* **ค่าระบุความสดใหม่ (Nonce Key):** ใช้การนำกุญแจสาธารณะชั่วคราวและเวกเตอร์เริ่มต้นมารวมกัน `nonceKey = '$ephemeralPubHex::$ivBase64'` เนื่องจากทั้งกุญแจสาธารณะชั่วคราว (32 ไบต์) และ IV (12 ไบต์) ถูกสุ่มใหม่สดจาก CSPRNG ในทุกข้อความ ค่า Nonce Key จึงมีความน่าจะเป็นที่จะซ้ำกันในทางสถิติเข้าใกล้ศูนย์
* **การควบคุมขอบเขตหน่วยความจำคงที่:** แคชถูกจำกัดเพดานความจุสูงสุดคงที่ **2,000 รายการ (`_maxEntries = 2000`)** และกำหนดอายุของรายการในแคชไว้ที่ **15 นาที (`_ttl = Duration(minutes: 15)`)** หากผู้รับตรวจพบว่า Nonce Key เคยถูกบันทึกไว้ในแคชแล้ว ระบบจะปฏิเสธการถอดรหัสทันทีและส่งสัญญาณเตือนภัย *"🚨 [คำเตือน: ตรวจพบการส่งแพ็กเก็ตซ้ำ (Replay Attack)]"*

---

### 3.7.5 การวิเคราะห์ขอบเขตความปลอดภัยและข้อจำกัดของระบบ (Security Boundary & Limitations)

เพื่อให้เป็นไปตามหลักการทางวิชาการและสะท้อนพฤติกรรมจริงของโค้ดอย่างโปร่งใส ขอบเขตความปลอดภัยและข้อจำกัดของระบบ BANTAWAN สรุปได้ดังนี้:

1. **HMAC ยืนยันบูรณภาพและการผูกมัดผู้รับ (Integrity & Recipient Binding):**
   * รหัสรับรองความถูกต้อง HMAC-SHA256 ในโปรโตคอล `ENC_V5` สามารถพิสูจน์ได้อย่างสมบูรณ์ว่า **ข้อมูลไม่มีการถูกดัดแปลง (Integrity)** และข้อความถูกส่งมายัง **ผู้รับที่ถูกต้อง (`recipientId`)** เนื่องจากผู้รับเท่านั้นที่มีกุญแจส่วนตัวคงที่ในการคำนวณ Shared Secret เพื่อสกัด `hmacKey` มาตรวจสอบค่า MAC ได้สำเร็จ
2. **ข้อจำกัด: HMAC ไม่สามารถพิสูจน์ตัวตนของผู้ส่งได้ (Lack of Sender Authentication & Non-repudiation):**
   * เนื่องจากสถาปัตยกรรมใช้รูปแบบ **Ephemeral-Static ECDH** โดยที่ผู้ส่งสร้างกุญแจคู่ชั่วคราวสดใหม่ขึ้นมา และไม่มีการใช้กุญแจส่วนตัวถาวรของผู้ส่งเซ็นชื่อกำกับแบบดิจิทัล
   * ในทางทฤษฎี ผู้โจมตีใด ๆ ในเครือข่ายเมชสามารถสุ่มสร้างกุญแจชั่วคราวขึ้นมาใหม่ แล้วคำนวณ Shared Secret กับกุญแจสาธารณะของผู้รับ จากนั้นสร้าง HMAC ที่ถูกต้องโดยระบุชื่อ `senderId` เป็นบุคคลอื่นได้ ดังนั้น ระบบจึง**ไม่รองรับการปฏิเสธความรับผิดชอบของผู้ส่ง (Sender Non-repudiation)** และไม่สามารถยืนยันตัวตนของผู้ส่งได้จากตัวแพ็กเก็ตเพียงอย่างเดียว
3. **การแก้ปัญหาเชิงปฏิบัติด้วย Out-of-band QR Verification:**
   * เพื่อชดเชยข้อจำกัดดังกล่าว ระบบ BANTAWAN ได้จัดเตรียมฟังก์ชัน `computeIdentityFingerprint()` ซึ่งคำนวณค่าแฮช SHA-256 ของกุญแจสาธารณะประจำเครื่อง ตัดเป็น 32 ตัวอักษรและแบ่งเป็น 8 กลุ่ม ให้อยู่ในรูปแบบที่มนุษย์อ่านและตรวจสอบได้ (เช่น `"8B80 91A2 7C31 45F0"`) เพื่อให้ผู้ใช้สามารถสแกนคิวอาร์โค้ดยืนยันตัวตนแบบต่อหน้า (In-person Out-of-band Verification) ก่อนเริ่มการสนทนาส่วนตัว

---

## 3.8 การออกแบบฐานข้อมูลและพจนานุกรมข้อมูล (Database Schema & Data Dictionary)

ระบบ BANTAWAN ใช้ระบบจัดการฐานข้อมูลเชิงสัมพันธ์แบบฝังตัว **SQLite** ผ่านปลั๊กอิน `sqflite: ^2.3.0` โดยถูกบริหารจัดการแบบเบ็ดเสร็จผ่านคลาสซิงเกิลตัน `ChatDatabaseHelper` ในไฟล์ `chat_database_helper.dart` ฐานข้อมูลมีชื่อไฟล์ว่า **`bantawan_chat.db`** ทำงานภายใต้ **สคีมาเวอร์ชัน 7 (`_dbVersion = 7`)** ประกอบด้วย 5 ตารางหลัก

---

### 3.8.1 แผนภาพความสัมพันธ์ของข้อมูล (Entity-Relationship Diagram: ERD)

รูปที่ 3.8 แสดงโครงสร้างความสัมพันธ์ระหว่างเอนทิตีทั้ง 5 ตารางในฐานข้อมูล SQLite V7 ของระบบ BANTAWAN:

```mermaid
erDiagram
    MESSAGES {
        TEXT id PK "UUID v4 ข้อความ"
        TEXT senderId "Node ID ผู้ส่ง"
        TEXT senderName "ชื่อผู้ส่ง"
        TEXT recipientId "Node ID ผู้รับ / null"
        TEXT recipientName "ชื่อผู้รับ"
        TEXT content "เนื้อหาข้อความ / Ciphertext"
        TEXT timestamp "เวลาสร้าง (ISO-8601)"
        REAL latitude "พิกัดละติจูด"
        REAL longitude "พิกัดลองจิจูด"
        INTEGER isLocation "ธงแชร์ตำแหน่ง (0/1)"
        INTEGER isSOS "ธงสัญญาณเตือนภัย (0/1)"
        INTEGER isEncrypted "ธงการเข้ารหัสลับ (0/1)"
        INTEGER ttl "Time-To-Live (Hop Count)"
        INTEGER isRelayed "ธงผ่านโหนดรีเลย์ (0/1)"
        TEXT status "สถานะ: SENDING/DELIVERED/READ"
        TEXT conversationId "ห้องแชท (PUBLIC หรือ PEER_id)"
        TEXT mediaPath "พาธไฟล์สื่อในเครื่อง"
        TEXT mediaType "ประเภทสื่อ (IMAGE/AUDIO/NONE)"
        INTEGER durationSeconds "ความยาวเสียง (วินาที)"
    }

    PENDING_MESSAGES {
        TEXT id PK "UUID v4 ข้อความรอส่ง"
        TEXT recipientNodeId "Node ID ผู้รับเป้าหมาย"
        TEXT payload "เพย์โหลด JSON รอส่ง"
        TEXT createdAt "เวลาบันทึกเข้าระบบ"
        TEXT expireAt "เวลาหมดอายุการฝากส่ง"
    }

    PROCESSED_PACKETS {
        TEXT id PK "UUID v4 แพ็กเก็ตที่เคยผ่าน"
        INTEGER receivedAt "เวลาที่รับเข้า (Epoch ms)"
    }

    MESH_NOTICES {
        TEXT id PK "UUID v4 ประกาศฉุกเฉิน"
        TEXT authorId "Node ID ผู้เขียนประกาศ"
        TEXT authorName "ชื่อผู้เขียนประกาศ"
        TEXT content "เนื้อหาประกาศ"
        TEXT createdAt "เวลาสร้างประกาศ"
        TEXT expiresAt "เวลาหมดอายุประกาศ"
        INTEGER isUrgent "ธงประกาศด่วน (0/1)"
        REAL latitude "พิกัดสถานที่ประกาศ"
        REAL longitude "พิกัดสถานที่ประกาศ"
        INTEGER hopCount "จำนวนทอดที่กระจายมา"
    }

    MULE_ENVELOPES {
        TEXT envelopeId PK "UUID v4 ซองจดหมายคนเดินสาร"
        TEXT senderNodeId "Node ID ผู้ส่งต้นทาง"
        TEXT senderCallsign "ชื่อผู้ส่งต้นทาง"
        TEXT recipientNodeId "Node ID ผู้รับปลายทาง"
        TEXT recipientCallsign "ชื่อเรียก/นามเรียกขานผู้รับ"
        TEXT encryptedPayload "เนื้อหาที่เข้ารหัสลับ"
        TEXT payloadIv "Initialization Vector Base64"
        TEXT payloadAuthTag "HMAC Authentication Tag"
        TEXT senderSignature "ลายเซ็นดิจิทัลผู้ส่ง"
        INTEGER isUrgentSOS "ธงจดหมาย SOS ด่วน (0/1)"
        TEXT createdAt "เวลาสร้างซองจดหมาย"
        TEXT expiresAt "เวลาหมดอายุซองจดหมาย"
        INTEGER hopCarryCount "จำนวนทอดที่คนเดินสารส่งต่อ"
        INTEGER maxHops "เพดานทอดสูงสุด (ดีฟอลต์ 5)"
        TEXT status "สถานะ: CARRIED/DELIVERED"
    }

    MESSAGES ||--o{ PENDING_MESSAGES : "ฝากส่งเมื่อโหนดปลายทางออฟไลน์"
    MESSAGES ||--o{ MULE_ENVELOPES : "แปลงเป็นซองจดหมายคนเดินสารเมื่อขาดตอน"
```

**รูปที่ 3.8:** แผนภาพ Entity-Relationship Diagram (ERD) ของฐานข้อมูล SQLite `bantawan_chat.db` (Schema V7)

---

### 3.8.2 พจนานุกรมข้อมูลและนิยามสคีมา (Data Dictionary & Schema Definition)

รายละเอียดโครงสร้างคอลัมน์ ชนิดข้อมูล ข้อจำกัด และหน้าที่ของทั้ง 5 ตารางหลัก อ้างอิงตามคำสั่ง Data Definition Language (DDL) ใน `ChatDatabaseHelper._onCreate()`:

#### 1) ตาราง `messages` (ตารางจัดเก็บข้อความแชทถาวร)
ใช้จัดเก็บประวัติข้อความแชททั้งหมด ทั้งข้อความสาธารณะและข้อความส่วนตัวที่ถอดรหัสแล้ว:

```sql
CREATE TABLE messages (
    id TEXT PRIMARY KEY,                 -- รหัสระบุข้อความแบบ UUID v4 สากล (ห้ามว่าง)
    senderId TEXT NOT NULL,             -- รหัสประจำตัว Node ID ของผู้ส่งต้นทาง
    senderName TEXT NOT NULL,           -- ชื่อแสดงผลหรือ Callsign ของผู้ส่ง
    recipientId TEXT,                   -- รหัส Node ID ของผู้รับ (NULL หากเป็น Public Broadcast)
    recipientName TEXT,                 -- ชื่อแสดงผลหรือ Callsign ของผู้รับ
    content TEXT NOT NULL,              -- เนื้อหาข้อความแชท หรือรหัสลับเข้ารหัส ENC_V5
    timestamp TEXT NOT NULL,            -- วันที่และเวลาที่สร้างข้อความ (ISO-8601 String)
    latitude REAL,                      -- พิกัดละติจูดแนบกับข้อความ (ค่าว่างได้)
    longitude REAL,                     -- พิกัดลองจิจูดแนบกับข้อความ (ค่าว่างได้)
    isLocation INTEGER NOT NULL DEFAULT 0,  -- ธงระบุการแนบหมุดพิกัดแผนที่ (1 = จริง, 0 = เท็จ)
    isSOS INTEGER NOT NULL DEFAULT 0,       -- ธงระบุว่าเป็นสัญญาณเตือนภัยฉุกเฉิน SOS (1 = จริง, 0 = เท็จ)
    isEncrypted INTEGER NOT NULL DEFAULT 0, -- ธงระบุว่าข้อความถูกเข้ารหัสลับ (1 = จริง, 0 = เท็จ)
    ttl INTEGER NOT NULL DEFAULT 3,         -- จำนวนทอดสูงสุดของแพ็กเก็ต (Hop Count ดีฟอลต์ 3)
    isRelayed INTEGER NOT NULL DEFAULT 0,   -- ธงระบุว่าเดินทางผ่านโหนดกลางทางมารีเลย์ (1 = จริง, 0 = เท็จ)
    status TEXT NOT NULL DEFAULT 'SENDING', -- สถานะข้อความ: 'SENDING', 'DELIVERED', 'READ', 'FAILED'
    conversationId TEXT NOT NULL,       -- รหัสห้องแชท: 'PUBLIC' หรือ 'PEER_<nodeId>'
    mediaPath TEXT,                     -- ที่อยู่ไฟล์สื่อภาพหรือเสียงในไดเรกทอรีของเครื่อง (ถ้ามี)
    mediaType TEXT,                     -- ชนิดไฟล์สื่อ: 'IMAGE', 'AUDIO', 'NONE'
    durationSeconds INTEGER             -- ความยาวคลิปเสียงเป็นวินาที (ถ้ามี)
);
```
* **ดัชนีเพิ่มความเร็ว (Performance Indexes):**
  * `idx_conversation_timestamp`: กำหนดบน `(conversationId, timestamp DESC)` เพื่อเร่งความเร็วการดึงประวัติแชทเรียงตามเวลา
  * `idx_message_status`: กำหนดบน `(status)` เพื่อเร่งความเร็วการกรองข้อความรอส่งหรือสถานะค้าง

#### 2) ตาราง `pending_messages` (ตารางฝากข้อความรอส่งออฟไลน์)
ใช้จัดเก็บข้อความที่ส่งถึงโหนดปลายทางที่ยังไม่ออนไลน์ในระยะสัญญาณ เพื่อรอจังหวะส่งออกอัตโนมัติเมื่อพบการเชื่อมต่อ:

```sql
CREATE TABLE pending_messages (
    id TEXT PRIMARY KEY,                 -- รหัสข้อความรอส่ง (ตรงกับ id ในตาราง messages)
    recipientNodeId TEXT NOT NULL,      -- รหัส Node ID ของผู้รับเป้าหมายที่รอตรวจพบการเชื่อมต่อ
    payload TEXT NOT NULL,              -- เพย์โหลด JSON ของแพ็กเก็ต NearbyMessage ฉบับเต็ม
    createdAt TEXT NOT NULL,            -- วันที่และเวลาที่นำข้อความเข้าสู่คิวรอส่ง
    expireAt TEXT NOT NULL              -- วันที่และเวลาหมดอายุของการรอส่ง (ลบออกอัตโนมัติเมื่อหมดอายุ)
);
```
* **ดัชนีเพิ่มความเร็ว (Performance Indexes):**
  * `idx_pending_recipient`: กำหนดบน `(recipientNodeId)` เพื่อดึงข้อความที่ฝากไว้ส่งมอบทันทีที่จับคู่กับโหนดเป้าหมายสำเร็จ

#### 3) ตาราง `processed_packets` (ตารางประวัติแพ็กเก็ตป้องกัน Replay ข้ามเซสชัน)
ใช้บันทึกประวัติไอดีแพ็กเก็ตที่เคยประมวลผลแล้วลงหน่วยความจำถาวร เพื่อให้ระบบจดจำได้แม้ปิดแล้วเปิดแอปใหม่:

```sql
CREATE TABLE processed_packets (
    id TEXT PRIMARY KEY,                 -- รหัส UUID v4 ของแพ็กเก็ตที่เคยผ่านเข้ามาประมวลผล
    receivedAt INTEGER NOT NULL         -- เวลาที่ได้รับแพ็กเก็ตเข้าสู่ระบบ (หน่วย Epoch Milliseconds)
);
```
* **ดัชนีเพิ่มความเร็ว (Performance Indexes):**
  * `idx_processed_packets_received`: กำหนดบน `(receivedAt)` เพื่อรองรับการล้างข้อมูลไอดีแพ็กเก็ตเก่าที่หมดอายุขัย

#### 4) ตาราง `mesh_notices` (ตารางกระดานประกาศฉุกเฉินออฟไลน์)
ใช้จัดเก็บข่าวสารประกาศเตือนภัยสาธารณะระดับชุมชนที่กระจายผ่านเครือข่ายเมช:

```sql
CREATE TABLE mesh_notices (
    id TEXT PRIMARY KEY,                 -- รหัสประกาศฉุกเฉินแบบ UUID v4
    authorId TEXT NOT NULL,             -- รหัส Node ID ของผู้เขียนหรือหน่วยงานผู้ออกประกาศ
    authorName TEXT NOT NULL,           -- ชื่อแสดงผลหรือหน่วยงานที่ออกประกาศ
    content TEXT NOT NULL,              -- เนื้อหาข้อความประกาศเตือนภัย
    createdAt TEXT NOT NULL,            -- วันที่และเวลาที่ออกประกาศ
    expiresAt TEXT NOT NULL,            -- วันที่และเวลาที่ประกาศสิ้นผลบังคับใช้
    isUrgent INTEGER NOT NULL DEFAULT 0, -- ธงระบุประกาศด่วนวิกฤต (1 = ด่วนมาก, 0 = ทั่วไป)
    latitude REAL,                      -- พิกัดศูนย์กลางพื้นที่เกิดเหตุตามประกาศ
    longitude REAL,                     -- พิกัดศูนย์กลางพื้นที่เกิดเหตุตามประกาศ
    hopCount INTEGER NOT NULL DEFAULT 1 -- จำนวนทอดที่ประกาศนี้กระจายตัวมาถึงเครื่อง
);
```
* **ดัชนีเพิ่มความเร็ว (Performance Indexes):**
  * `idx_notices_expires`: กำหนดบน `(expiresAt)` เพื่อใช้คัดกรองเฉพาะประกาศที่ยังมีผลบังคับใช้และลบประกาศหมดอายุ

#### 5) ตาราง `mule_envelopes` (ตารางซองจดหมายคนเดินสาร Store-Carry-and-Forward)
ใช้จัดเก็บซองจดหมายที่เข้ารหัสลับเพื่อนำพาข้ามพื้นที่ตัดขาดสัญญาณตามสถาปัตยกรรม DTN:

```sql
CREATE TABLE mule_envelopes (
    envelopeId TEXT PRIMARY KEY,         -- รหัสประจำซองจดหมายแบบ UUID v4
    senderNodeId TEXT NOT NULL,         -- รหัส Node ID ของผู้ส่งต้นทาง
    senderCallsign TEXT NOT NULL,       -- ชื่อเรียกหรือ Callsign ของผู้ส่งต้นทาง
    recipientNodeId TEXT NOT NULL,      -- รหัส Node ID ของผู้รับปลายทาง
    recipientCallsign TEXT NOT NULL DEFAULT '', -- นามเรียกขานหรือชื่อจริงของผู้รับปลายทาง
    encryptedPayload TEXT NOT NULL,     -- เพย์โหลดข้อความที่เข้ารหัสลับสมบูรณ์
    payloadIv TEXT NOT NULL,            -- เวกเตอร์เริ่มต้น IV Base64 สำหรับการถอดรหัส
    payloadAuthTag TEXT NOT NULL,       -- รหัสรับรองความถูกต้อง HMAC Authentication Tag
    senderSignature TEXT NOT NULL,      -- ข้อมูลลายเซ็นดิจิทัลสำหรับยืนยันความถูกต้อง
    isUrgentSOS INTEGER NOT NULL DEFAULT 0, -- ธงระบุซองจดหมายขอความช่วยเหลือฉุกเฉินด่วน (1 = ด่วน)
    createdAt TEXT NOT NULL,            -- วันที่และเวลาที่สร้างซองจดหมายขึ้น
    expiresAt TEXT NOT NULL,            -- เวลาหมดอายุของซองจดหมาย (ดีฟอลต์ 48 ชั่วโมง)
    hopCarryCount INTEGER NOT NULL DEFAULT 0, -- จำนวนครั้งที่ซองจดหมายถูกส่งต่อระหว่างคนเดินสาร
    maxHops INTEGER NOT NULL DEFAULT 5, -- เพดานจำนวนครั้งสูงสุดที่อนุญาตให้คนเดินสารส่งต่อ (ดีฟอลต์ 5 ทอด)
    status TEXT NOT NULL DEFAULT 'CARRIED'   -- สถานะซองจดหมาย: 'CARRIED' (กำลังนำพา) หรือ 'DELIVERED'
);
```
* **ดัชนีเพิ่มความเร็ว (Performance Indexes):**
  * `idx_mule_recipient`: กำหนดบน `(recipientNodeId)` เพื่อค้นหาซองจดหมายที่ต้องส่งมอบเมื่อพบโหนดปลายทาง
  * `idx_mule_expires`: กำหนดบน `(expiresAt)` เพื่อตรวจสอบและลบซองจดหมายที่หมดอายุเกิน 48 ชั่วโมง

---

## 3.9 การออกแบบสายการประมวลผลแผนที่และตำแหน่งออฟไลน์ (Offline GIS & Location Pipeline)

การนำทางและการแสดงข้อมูลเชิงพื้นที่ในภาวะตัดขาดจากเครือข่ายอินเทอร์เน็ต เป็นหนึ่งในเสาหลักสำคัญของระบบ BANTAWAN เพื่อให้ผู้ประสบภัยสามารถระบุตำแหน่งของตนเอง ค้นหาสถานพยาบาลที่ใกล้ที่สุด และเดินทางไปยังจุดปลอดภัยได้อย่างถูกต้อง หัวข้อนี้อธิบายการออกแบบสายการประมวลผลแผนที่ออฟไลน์ การจัดเก็บแผ่นแผนที่ (Tile Caching) และการคำนวณเส้นทางทางภูมิศาสตร์

---

### 3.9.1 โครงสร้างไดเรกทอรีและการคำนวณแคชแผ่นแผนที่ (Tile XYZ Caching Pipeline)

การจัดการแผนที่ออฟไลน์ถูกควบคุมโดยคลาส `MapOfflineService` ในไฟล์ `map_offline_service.dart` ซึ่งทำงานร่วมกับวิดเจ็ต `FlutterMap` ภายใต้ระบบพิกัดระนาบ Slippy Map (EPSG:3857 Web Mercator) ตามทฤษฎีในบทที่ 2 หัวข้อ 2.5

#### 1) โครงสร้างไดเรกทอรีจัดเก็บในอุปกรณ์
เมื่อผู้ใช้ดาวน์โหลดแผนที่ แผ่นภาพไทล์ชนิด PNG จะถูกจัดเก็บไว้ในหน่วยความจำถาวรของสมาร์ตโฟนผ่านคลาส `Directory` ตามโครงสร้างแบบลำดับชั้น:
```text
${ApplicationDocumentsDirectory}/map_tiles/{z}/{x}/{y}.png
```
โดยที่ `{z}` คือ ระดับการซูม (Zoom Level: กำหนดช่วงระดับซูม 12 ถึง 16 ใน `MapOfflineService`), `{x}` คือ ดัชนีคอลัมน์ของแผ่นแผนที่ตามแนวแกนลองจิจูด, และ `{y}` คือ ดัชนีแถวตามแนวแกนละติจูด

#### 2) อัลกอริทึมการคำนวณแผ่นแผนที่รอบจุดศูนย์กลาง
ในฟังก์ชัน `downloadAreaTiles(LatLng center)` ของ `MapOfflineService` ระบบจะคำนวณพื้นที่ครอบคลุมในรัศมี 2,000 เมตร (ครอบคลุมพื้นที่ประมาณ 10 ตารางกิโลเมตร) โดยแปลงพิกัดละติจูดและลองจิจูดไปเป็นหมายเลขไทล์ (X, Y) ที่แต่ละระดับการซูม z อาศัยสมการเส้นโครงแผนที่ Web Mercator:
* **ดัชนีแกน X:** แปลงพิกัดลองจิจูดให้อยู่ในช่วงอัตราส่วนของ 360 องศา แล้วคูณด้วย 2 ยกกำลังระดับการซูม ปัดเศษลงเป็นจำนวนเต็ม
* **ดัชนีแกน Y:** แปลงพิกัดละติจูดผ่านฟังก์ชันตรีโกณมิติและลอการิทึมธรรมชาติ เพื่อปรับสัดส่วนความโค้งของโลกบนระนาบ แล้วคูณด้วย 2 ยกกำลังระดับการซูมลบหนึ่ง ปัดเศษลงเป็นจำนวนเต็ม

จำนวนไทล์ตามแนวรัศมีคำนวณจากระยะทางบนพื้นโลกเทียบกับความละเอียดของพิกเซลที่ละติจูดนั้น ๆ ทำให้ระบบสามารถวนลูปดาวน์โหลดเฉพาะแผ่นภาพที่จำเป็นผ่านไลบรารี `Dio` และบันทึกลงดิสก์ ช่วยประหยัดพื้นที่จัดเก็บข้อมูลของสมาร์ตโฟนให้อยู่ในระดับเพียงไม่กี่สิบเมกะไบต์

---

### 3.9.2 การดึงและกรองข้อมูลจุดสำคัญทางการแพทย์ (Overpass POI Extraction Pipeline)

การค้นหาโรงพยาบาลและสถานพยาบาลฉุกเฉินแบบออฟไลน์ ถูกจัดการผ่าน `OverpassService` ใน `overpass_service.dart` ซึ่งทำงานตามขั้นตอน:
1. **การสืบค้นข้อมูลเชิงพื้นที่ (Spatial Query Execution):** ยิงคำสอบถาม Overpass QL ไปยัง OpenStreetMap Overpass API โดยกำหนดขอบเขต Bounding Box รอบพิกัดผู้ใช้ เพื่อค้นหาโหนดและขอบเขตที่มีแท็ก:
   - `amenity=hospital` (โรงพยาบาลทั่วไป)
   - `amenity=clinic` (คลินิกเวชกรรม)
   - `amenity=pharmacy` (ร้านขายยา)
   - `emergency=ambulance_station` (สถานีรถพยาบาลกู้ชีพ)
2. **การแปลงข้อมูลและจัดเก็บลงฐานข้อมูลเครื่อง (Local Persistence):** แปลงผลลัพธ์ JSON เป็นโมเดล `MedicalFacility` และบันทึกลงฐานข้อมูล SQLite ในเครื่อง เพื่อให้สามารถค้นหา คัดกรอง และจัดเรียงตามระยะทางได้ทันทีแม้อยู่ในโหมดตัดขาดอินเทอร์เน็ต

---

### 3.9.3 การนำทางและคำนวณระยะทางแบบออฟไลน์ (Haversine & Direct Vector Fallback)

การคำนวณเส้นทางและเวลาประเมิน (ETA) ถูกควบคุมโดยคลาส `RoutingRepositoryImpl` ในไฟล์ `routing_repository_impl.dart`:
* **โหมดออนไลน์:** ร้องขอข้อมูลเส้นทางถนนจริง (Driving Route) จาก Project OSRM API พร้อมจำกัดเวลา Timeout ไว้ไม่เกิน 8 วินาที และถอดรหัสเรขาคณิตด้วย `PolylinePoints.decodePolyline()`
* **โหมดออฟไลน์ (Offline Direct Vector Fallback):** หากไม่มีอินเทอร์เน็ตหรือการเชื่อมต่อ OSRM ล้มเหลว ระบบจะตัดเข้าสู่เมธอด `_buildOfflineFallback()` ทันที โดยใช้สูตรตรีโกณมิติทรงกลม Haversine ผ่านคำสั่ง `Geolocator.distanceBetween(start, end)` เพื่อหาระยะทางขจัดตามแนวเส้นโค้งโลก และประเมินเวลาเดินเท้าด้วยความเร็วเฉลี่ย 5 กิโลเมตรต่อชั่วโมง (ระยะทางกิโลเมตรหารด้วย 5.0 คูณด้วย 60 นาที แล้วปัดเศษเป็นจำนวนเต็ม)

---

## 3.10 การออกแบบส่วนต่อประสานผู้ใช้ทางยุทธวิธี (Tactical User Interface Design)

### 3.10.1 ผังการนำทางหน้าจอ (Screen Flow Navigation Hierarchy)
รูปที่ 3.9 แสดงแผนผังโครงสร้างการนำทางระหว่างหน้าจอหลักในระบบ BANTAWAN ซึ่งออกแบบตามแนวคิดลำดับชั้นแบนราบ (Flat Hierarchy) เพื่อให้ผู้ใช้เข้าถึงเครื่องมือกู้ภัยได้ภายใน 1 ถึง 2 การสัมผัส:

```mermaid
graph TD
    Splash[SplashScreen<br>splash_screen.dart] --> Home[Home Dashboard Screen<br>home_screen.dart]
    
    Home --> SOS[SOS Emergency Screen<br>sos_screen.dart]
    Home --> Chat[Nearby Mesh Chat Screen<br>nearby_chat_screen.dart]
    Home --> Map[Tactical Map Screen<br>map_screen.dart]
    Home --> Tools[Survival Tools Hub<br>survival_tools_screen.dart]
    Home --> FirstAid[First Aid & CPR Hub<br>first_aid_list_screen.dart]
    
    SOS --> SafetyCheck[Safety Check-in Setup<br>safety_check_screen.dart]
    SOS --> Contacts[Emergency Contacts Screen<br>emergency_contact_screen.dart]
    
    Tools --> Compass[Radar Compass & Altimeter<br>survival_tools_screen.dart]
    Tools --> Hike[Hike Tracking Dashboard<br>hike_dashboard_screen.dart]
    Tools --> Strobe[Strobe Light & Morse SOS<br>strobe_tool_screen.dart]
    
    FirstAid --> CPR[CPR Metronome & Thai Voice<br>cpr_screen.dart]
    
    Map --> HospitalDetail[Medical Facility Detail<br>hospital_detail_screen.dart]
```

**รูปที่ 3.9:** แผนผังการนำทางระหว่างหน้าจอของระบบ BANTAWAN (Screen Flow Navigation Hierarchy)

---

### 3.10.2 การออกแบบ Tactical Dark Theme เพื่อการประหยัดพลังงานและลดภาระทางปัญญา
การออกแบบส่วนต่อประสานผู้ใช้ยึดหลักเกณฑ์ทางวิศวกรรม 3 ประการ:
1. **จานสีมืดสนิทเพื่อ AMOLED (Tactical True Black):** ใช้ค่าสีพื้นหลังหลัก `Colors.black` (`#000000`), `Color(0xFF050510)`, และ `Color(0xFF0F0F23)` ตัดกระแสไฟฟ้าของซับพิกเซล OLED เป็น 0 mA ช่วยยืดอายุแบตเตอรี่ในสถานการณ์ฉุกเฉินได้สูงสุด 63% (ตามบทที่ 2 หัวข้อ 2.7)
2. **การลดภาระทางปัญญาในภาวะตื่นตระหนก (Cognitive Load Reduction):** ปุ่มฉุกเฉิน SOS มีขนาดใหญ่พิเศษ มองเห็นเด่นชัดด้วยสีแดงสว่าง `#FF1744` พร้อมเกจวงกลมแสดงความคืบหน้าการกดค้าง เพื่อป้องกันความสับสน
3. **การปิดอนิเมชันการเปลี่ยนหน้าจอ (Zero-Animation Page Transition):** ใน `main.dart` มีการกำหนด `_NoAnimationPageTransitionsBuilder()` บนทุกแพลตฟอร์ม เพื่อปิดแอนิเมชันสลับหน้าจอทั้งหมด ช่วยประหยัดรอบการเรนเดอร์ของ GPU และทำให้แอปพลิเคชันตอบสนองได้อย่างฉับไว

---

## 3.11 ซอร์สโค้ดส่วนแกนของระบบ (Core Implementation Code Snippets)

หัวข้อนี้คัดเลือกซอร์สโค้ดส่วนที่เป็นแกนกลางทางวิศวกรรมจากระบบจริง โดยสรุปท่อนคำสั่งสำคัญพร้อมคำอธิบายตรรกะการทำงาน

---

### 3.11.1 การส่งต่อแพ็กเก็ตแบบ Controlled Flooding และการลดทอน Hop Count
* **ไฟล์:** `lib/features/chat/services/nearby_service.dart`
* **ฟังก์ชัน:** `_onPayloadReceived` (ตรรกะ Silent Relay Engine)
* **หน้าที่:** ตรวจสอบแพ็กเก็ตที่ได้รับ หากไม่ใช่ข้อความถึงตนเอง จะลดทอนค่า TTL ลง 1 และส่งต่อผ่านเส้นทางที่เหมาะสม

```dart
if (!isPrivateToMe) {
  final effectiveTtl = min(msg.ttl, 5);
  if (effectiveTtl > 1) {
    final relayedMsg = msg.copyWith(
      ttl: effectiveTtl - 1,
      isRelayed: true,
    );
    final relayBytes = utf8.encode(jsonEncode(relayedMsg.toJson()));

    // ตรวจสอบเส้นทางส่งต่อ: Direct Endpoint หรือ Reverse Path Table
    final isTargetDesignated = msg.recipientId != null && msg.recipientId != 'ALL';
    String? nextHopForRecipient;

    if (isTargetDesignated) {
      final targetPeer = discoveredMeshPeers[msg.recipientId];
      final directEp = targetPeer?.directEndpoint;
      if (directEp != null && connectedDevices.containsKey(directEp) && directEp != endpointId) {
        nextHopForRecipient = directEp;
      }
      nextHopForRecipient ??= _reversePathTable[msg.recipientId];
    }
```

* **คำอธิบายการทำงาน:**
  * ตรวจสอบว่าโหนดปัจจุบันไม่ใช่ผู้รับปลายทาง (`!isPrivateToMe`) จึงเข้าสู่ตรรกะการรีเลย์
  * จำกัดเพดาน Hop Count ไม่เกิน 5 ทอด (`min(msg.ttl, 5)`) เพื่อควบคุมขอบเขตการแพร่กระจายคลื่น
  * ลดค่า `ttl` ลง 1 พร้อมตั้งธง `isRelayed: true` เพื่อระบุว่าแพ็กเก็ตผ่านการส่งต่อมาแล้ว
  * หากระบุผู้รับปลายทาง จะค้นหาโหนดส่งต่อจากอุปกรณ์ที่เชื่อมต่อตรง หรือจากตารางย้อนรอย `_reversePathTable` เพื่อส่งต่อแบบ Unicast

---

### 3.11.2 การสังเคราะห์กุญแจ Ephemeral-Static ECDH และการสกัดกุญแจคู่ด้วย HKDF
* **ไฟล์:** `lib/features/chat/services/crypto_mesh_service.dart`
* **ฟังก์ชัน:** `encryptForPeer`
* **หน้าที่:** สุ่มสร้างกุญแจส่วนตัวชั่วคราว คำนวณ Shared Secret บน Curve25519 และสกัดกุญแจคู่ขนาด 64 ไบต์สำหรับ AES-256 และ HMAC-SHA256

```dart
// 1. สุ่มสร้าง Ephemeral Key Pair ใหม่สดสำหรับทุกแพ็กเก็ต
final ephemeralPriv = List<int>.generate(32, (_) => _secureRandom.nextInt(256));
final ephemeralPub = x25519(ephemeralPriv, _basePoint);

// 2. X25519 ECDH — สังเคราะห์ Shared Secret
final recipientPub = _hexToBytes(recipientPublicKeyHex);
final sharedSecret = x25519(ephemeralPriv, recipientPub);

// 3. สุ่ม IV ขนาด 12 ไบต์ (96-bit) จาก CSPRNG
final iv = List<int>.generate(12, (_) => _secureRandom.nextInt(256));

// 4. HKDF Dual Key Derivation (64 bytes): 32 bytes AESKey + 32 bytes HMACKey
final keyMaterial = hkdfSha256(
  ikm: sharedSecret,
  info: utf8.encode('BantawanAES256GCM_v5::$senderId::$recipientId'),
  length: 64,
);
final aesKey  = keyMaterial.sublist(0, 32);
final hmacKey = keyMaterial.sublist(32, 64);
```

* **คำอธิบายการทำงาน:**
  * สุ่มสร้างกุญแจชั่วคราว 32 ไบต์และคำนวณกุญแจสาธารณะชั่วคราวด้านผู้ส่ง
  * สังเคราะห์ค่า Shared Secret ด้วยอัลกอริทึม X25519 ร่วมกับกุญแจสาธารณะของผู้รับ
  * สุ่มเวกเตอร์เริ่มต้น IV ขนาด 12 ไบต์จากระบบสร้างตัวเลขสุ่มปลอดภัย CSPRNG
  * ใช้ HKDF-SHA256 สกัดกุญแจรวม 64 ไบต์ โดยแบ่ง 32 ไบต์แรกสำหรับ AES-256-CTR และ 32 ไบต์หลังสำหรับ HMAC-SHA256

---

### 3.11.3 การตรวจสอบและสกัดกั้นการส่งแพ็กเก็ตซ้ำ (Anti-Replay Nonce Guard)
* **ไฟล์:** `lib/features/chat/services/crypto_mesh_service.dart`
* **ฟังก์ชัน:** `_decryptV5`
* **หน้าที่:** ตรวจสอบความสดใหม่ของค่า Nonce Key ในแคชหน่วยความจำ เพื่อปฏิเสธการโจมตีแบบ Replay Attack

```dart
// Anti-Replay Nonce Guard: ตรวจสอบว่า ephemeralPub + IV คู่นี้เคยถูกใช้แล้วหรือยัง
final nonceKey = '$ephemeralPubHex::$ivBase64';
if (_usedNonces.contains(nonceKey)) {
  debugPrint('[E2EE V5 Anti-Replay Guard] Detected replayed nonce/ephemeral key! Packet rejected.');
  return '🚨 [คำเตือน: ตรวจพบการส่งแพ็กเก็ตซ้ำ (Replay Attack)]';
}
_usedNonces.add(nonceKey);
```

* **คำอธิบายการทำงาน:**
  * รวมค่ากุญแจสาธารณะชั่วคราวและ IV เข้าด้วยกันเป็น `nonceKey`
  * ตรวจสอบกับแคชหน่วยความจำ `_usedNonces` (คลาส `LruNonceCache` ขนาด 2,000 รายการ อายุ 15 นาที)
  * หากพบว่าเคยประมวลผลแล้ว จะปฏิเสธแพ็กเก็ตทันทีโดยไม่ถอดรหัส พร้อมแจ้งเตือนตรวจพบการส่งซ้ำ
  * หากเป็นค่าใหม่ จะบันทึกลงแคชเพื่อป้องกันการส่งซ้ำในอนาคต

---

### 3.11.4 การควบคุมปุ่มกดค้าง SOS ป้องกันการกดพลาดและการส่งสัญญาณ
* **ไฟล์:** `lib/features/emergency/screens/sos_screen.dart`
* **ฟังก์ชัน:** `_onHoldStart`, `_onHoldEnd`, และ `_finalSOS`
* **หน้าที่:** หน่วงเวลาการกดปุ่มขอความช่วยเหลือฉุกเฉิน 1.2 วินาที (1,200 ms) ด้วย AnimationController และทริกเกอร์ส่งสัญญาณเมื่อครบเวลา

```dart
_holdController = AnimationController(
  vsync: this,
  duration: const Duration(milliseconds: 1200),
)..addListener(() {
    setState(() { _progress = _holdController.value; });
    if (_holdController.value >= 1.0) { _finalSOS(); }
  });

void _onHoldStart() {
  setState(() { _isHolding = true; });
  HapticFeedback.heavyImpact();
  _holdController.forward();
}

void _onHoldEnd() {
  if (_isHolding) { _resetAll(); }
}
```

* **คำอธิบายการทำงาน:**
  * กำหนดตัวควบคุมแอนิเมชันให้มีระยะเวลานับ 1.2 วินาที (1,200 ms)
  * เมื่อผู้ใช้เริ่มกดปุ่ม จะส่งสัญญาณสั่นเตือนและเริ่มนับเวลาไปข้างหน้า
  * หากผู้ใช้ปล่อยมือก่อนครบเวลา ระบบจะรีเซ็ตสถานะกลับเป็นศูนย์ทันที ป้องกันสัญญาณเตือนภัยเท็จ
  * เมื่อค่าความคืบหน้าแตะ 1.0 จะเรียกเมธอด `_finalSOS()` เพื่อส่งสัญญาณฉุกเฉินพร้อมพิกัด GPS

---

### 3.11.5 การคำนวณระยะห่าง Haversine และการนำทางแนวตรงออฟไลน์
* **ไฟล์:** `lib/repositories/routing_repository_impl.dart`
* **ฟังก์ชัน:** `_buildOfflineFallback`
* **หน้าที่:** คำนวณระยะทางทรงกลมระหว่างพิกัดเริ่มต้นและปลายทาง พร้อมประเมินเวลาเดินเท้าเมื่อขาดสัญญาณอินเทอร์เน็ต

```dart
RouteResult _buildOfflineFallback(LatLng start, LatLng end) {
  // คำนวณระยะห่างระหว่างจุด 2 จุดด้วยสูตรทางภูมิศาสตร์ (ผลลัพธ์เป็นเมตร)
  final distanceMeters = Geolocator.distanceBetween(
    start.latitude,
    start.longitude,
    end.latitude,
    end.longitude,
  );
  final distanceKm = distanceMeters / 1000.0;
  
  // ประเมินเวลาเดินเท้า: กำหนดอัตราความเร็วเฉลี่ยเดินเท้า 5 กม./ชั่วโมง
  final minutes = (distanceKm / 5.0 * 60).round();
  
  return RouteResult(
    points: [start, end], // เวกเตอร์เส้นตรงเชื่อมพิกัดเริ่มต้นไปยังเป้าหมาย
    distanceKm: distanceKm,
    eta: '~$minutes นาที (เดินเท้า)',
    instructions: [
      {'maneuver': {'instruction': 'มุ่งหน้าไปในทิศทางพิกัดเป้าหมาย (โหมดนำทางออฟไลน์แนวตรง)'}}
    ],
    error: 'ทำงานในโหมดออฟไลน์: แสดงเส้นทางนำร่องแนวตรง',
  );
}
```

* **คำอธิบายการทำงาน:**
  * คำนวณระยะทางแนวเส้นโค้งโลก (Great-Circle Distance) ด้วย `Geolocator.distanceBetween()`
  * แปลงระยะทางเป็นกิโลเมตร และประเมินเวลาเดินเท้าด้วยความเร็ว 5 กิโลเมตรต่อชั่วโมง
  * ส่งคืนเส้นทางเวกเตอร์ตรงสองจุด พร้อมคำแนะนำมุ่งหน้าสู่เป้าหมายในโหมดออฟไลน์

---

### 3.11.6 การเริ่มต้นโครงสร้างฐานข้อมูล SQLite V7 และการสร้างตาราง
* **ไฟล์:** `lib/features/chat/services/chat_database_helper.dart`
* **ฟังก์ชัน:** `_onCreate`
* **หน้าที่:** สร้างโครงสร้างตาราง `messages` และตารางคนเดินสาร `mule_envelopes` ในสคีมาเวอร์ชัน 7

```dart
Future<void> _onCreate(Database db, int version) async {
  await db.execute('''
    CREATE TABLE $tableMessages (
      $colId TEXT PRIMARY KEY,
      $colSenderId TEXT NOT NULL,
      $colSenderName TEXT NOT NULL,
      $colRecipientId TEXT,
      $colRecipientName TEXT,
      $colContent TEXT NOT NULL,
      $colTimestamp TEXT NOT NULL,
      $colLatitude REAL,
      $colLongitude REAL,
      $colIsLocation INTEGER NOT NULL DEFAULT 0,
      $colIsSOS INTEGER NOT NULL DEFAULT 0,
      $colIsEncrypted INTEGER NOT NULL DEFAULT 0,
      $colTtl INTEGER NOT NULL DEFAULT 3,
      $colIsRelayed INTEGER NOT NULL DEFAULT 0,
      $colStatus TEXT NOT NULL DEFAULT 'SENDING',
      $colConversationId TEXT NOT NULL,
      $colMediaPath TEXT,
      $colMediaType TEXT,
      $colDurationSeconds INTEGER
    )
  ''');

  // ตาราง Mule Envelopes สำหรับระบบคนเดินสาร (Store-Carry-and-Forward)
  await db.execute('''
    CREATE TABLE $tableMuleEnvelopes (
      envelopeId TEXT PRIMARY KEY,
      senderNodeId TEXT NOT NULL,
      senderCallsign TEXT NOT NULL,
      recipientNodeId TEXT NOT NULL,
      encryptedPayload TEXT NOT NULL,
      payloadIv TEXT NOT NULL,
      payloadAuthTag TEXT NOT NULL,
      senderSignature TEXT NOT NULL,
      isUrgentSOS INTEGER NOT NULL DEFAULT 0,
      createdAt TEXT NOT NULL,
      expiresAt TEXT NOT NULL,
      hopCarryCount INTEGER NOT NULL DEFAULT 0,
      maxHops INTEGER NOT NULL DEFAULT 5,
      status TEXT NOT NULL DEFAULT 'CARRIED'
    )
  ''');
```

* **คำอธิบายการทำงาน:**
  * สร้างตาราง `messages` กำหนด `id` เป็น Primary Key และกำหนดค่าเริ่มต้น `colTtl = 3` และ `colStatus = 'SENDING'`
  * สร้างตาราง `mule_envelopes` สำหรับระบบคนเดินสาร จัดเก็บข้อมูลที่เข้ารหัสลับ พร้อมกำหนดเพดานการส่งต่อของคนเดินสาร `maxHops = 5` เพื่อป้องกันข้อมูลล้นหน่วยความจำ

---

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