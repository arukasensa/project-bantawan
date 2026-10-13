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
* **TTL ของแพ็กเก็ต (Packet TTL / Hop Limit):** คือ **"จำนวนทอดทางกายภาพ (Integer Hops)"** ที่แพ็กเก็ตสามารถเดินทางข้ามโหนดได้ โดยมีค่าเริ่มต้น 3 ทอดสำหรับข้อความทั่วไป (`defaultTtl = 3` ใน `NearbyService`) และ 5 ทอดสำหรับสัญญาณฉุกเฉิน (`ttl = 5`), ข้อความส่วนตัว E2EE, และการประกาศตัวตน (`PEER_ANNOUNCE`) ทุกครั้งที่โหนดกลางทางส่งต่อ ค่านี้จะถูกหักลบออก 1 (`ttl = effectiveTtl - 1`) เมื่อค่าลดลงเหลือ 1 หรือ 0 แพ็กเก็ตจะถูกยุติการส่งต่อทันที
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
   * กำหนดอายุขัยของซองจดหมาย (`expiresAt`) โดยมีอายุเริ่มต้น **24 ชั่วโมง (`Duration(hours: 24)`)** เพื่อป้องกันซองจดหมายค้างในระบบถาวร
   * กำหนดเพดานการส่งต่อของคนเดินสาร **`maxHops = 5` (ส่งต่อระหว่างคนเดินสารได้สูงสุด 5 ทอด)** เพื่อป้องกันปัญหาการสะสมซองจดหมายซ้ำซ้อนจนล้นพื้นที่จัดเก็บ
2. **กระบวนการนำพาและการส่งมอบ (Store, Carry, and Forward):**
   * **Store:** ซองจดหมายถูกบันทึกลงฐานข้อมูล SQLite ตาราง `mule_envelopes` สถานะ `'CARRIED'`
   * **Carry:** ผู้ใช้ที่ถือสมาร์ตโฟนเดินทางข้ามพื้นที่ตัดขาดสัญญาณ (เช่น เดินอพยพ หรือเดินทางไปศูนย์ช่วยเหลือ)
   * **Forward:** เมื่อสมาร์ตโฟนตรวจพบโหนดเพื่อนบ้านใหม่ผ่าน Nearby Connections ฟังก์ชัน `syncMuleEnvelopesWithPeer()` ใน `NearbyService` จะตรวจสอบว่าโหนดใหม่นั้นคือโหนดปลายทาง (`recipientNodeId`) หรือเป็นโหนดคนเดินสารตัวถัดไปหรือไม่ หากใช่ จะส่งมอบซองจดหมายให้ทันที และเมื่อผู้รับได้รับซองจดหมายสำเร็จ จะส่งสัญญาณลบซองจดหมายออกจากระบบเพื่อคืนพื้นที่หน่วยความจำ
