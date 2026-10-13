# บทที่ 2 ทฤษฎีและงานวิจัยที่เกี่ยวข้อง
## 2.2 สถาปัตยกรรมและข้อกำหนดการทำงานของระบบปฏิบัติการ Android (Android OS Architecture and System Constraints)

ระบบปฏิบัติการ Android เป็นแพลตฟอร์มแบบเปิดสำหรับอุปกรณ์เคลื่อนที่ที่ได้รับความนิยมสูงที่สุดในโลก และเป็นสภาพแวดล้อมหลักในการพัฒนาและทดสอบระบบ BANTAWAN การทำความเข้าใจโครงสร้างทางสถาปัตยกรรม สภาพแวดล้อมรันไทม์ และกลไกการบริหารจัดการทรัพยากรเบื้องหลังของระบบปฏิบัติการ Android มีความสำคัญอย่างยิ่งต่อการออกแบบระบบเครือข่ายเมชไร้สายและการสื่อสารยามฉุกเฉินให้สามารถทำงานได้อย่างต่อเนื่องและมีเสถียรภาพสูงสุด

---

### 2.2.1 สภาพแวดล้อมรันไทม์และวิวัฒนาการสิทธิ์ความปลอดภัย (Android Runtime and Security Permissions)

#### (ก) นิยามและหลักการทำงาน
ระบบปฏิบัติการ Android มีวิวัฒนาการทางสถาปัตยกรรมที่สำคัญซึ่งส่งผลต่อประสิทธิภาพและความมั่นคงปลอดภัยของแอปพลิเคชัน [ต้องการอ้างอิง: Dalvik to ART transition and Ahead-Of-Time compilation in Android]:
1. **Android Runtime (ART):** สภาพแวดล้อมการประมวลผลที่เข้ามาแทนที่ Dalvik VM ดั้งเดิม โดยใช้การคอมไพล์แบบ Ahead-Of-Time (AOT) ร่วมกับ Profile-Guided Optimization (PGO) แปลงโค้ดไบนารีเป็น Native Machine Code ส่งผลให้อัตราการตอบสนองเร็วขึ้นอย่างก้าวกระโดด และช่วยให้งานคำนวณคณิตศาสตร์หนักของการเข้ารหัสลับทำงานได้อย่างมีประสิทธิภาพ
2. **วิวัฒนาการด้านสิทธิ์ความปลอดภัยของเครือข่ายระยะใกล้:** ในระบบปฏิบัติการ Android 12 เป็นต้นมา (API 31+) มีการยกเลิกการผูกสิทธิ์บลูทูธเข้ากับสิทธิ์ตำแหน่งพิกัด (Location) โดยแยกสิทธิ์ออกเป็น `BLUETOOTH_SCAN`, `BLUETOOTH_ADVERTISE`, และ `BLUETOOTH_CONNECT` อย่างเป็นอิสระ พร้อมทั้งเพิ่มสิทธิ์ `NEARBY_WIFI_DEVICES` ใน Android 13 (API 33) และสิทธิ์การแจ้งเตือน `POST_NOTIFICATIONS`

#### (ข) ข้อดีและข้อจำกัดเชิงวิศวกรรม
* **ข้อดี:** สถาปัตยกรรม ART ทำให้การประมวลผลอัลกอริทึมการเข้ารหัสลับทำงานได้รวดเร็ว และการแยกสิทธิ์อย่างละเอียดช่วยปกป้องความเป็นส่วนตัวของผู้ใช้
* **ข้อจำกัดจากความหลากหลายของระบบปฏิบัติการ (OS Fragmentation):** ในสถานการณ์ภัยพิบัติ ผู้ประสบภัยจะใช้งานสมาร์ตโฟนที่มีเวอร์ชันระบบปฏิบัติการแตกต่างกันอย่างมาก ตั้งแต่อุปกรณ์รุ่นเก่าไปจนถึงรุ่นล่าสุด แอปพลิเคชันจึงต้องมีความยืดหยุ่นในการปรับตัวตามรันไทม์

#### (ค) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
เพื่อรองรับความหลากหลายของอุปกรณ์ในสถานการณ์ภัยพิบัติ ระบบ BANTAWAN วางกรอบการพัฒนาไว้ดังนี้:
1. **การกำหนดช่วงความเข้ากันได้กว้างเป็นพิเศษ (Broad Compatibility Range):**
   * กำหนด `minSdk = 21` (Android 5.0 Lollipop) เพื่อให้สมาร์ตโฟนรุ่นเก่าราคาประหยัดยังคงสามารถติดตั้งและใช้งานระบบส่งข้อความฉุกเฉินได้ในยามเกิดภัยพิบัติ
   * กำหนด `targetSdk = 36` เพื่อรองรับมาตรฐานความปลอดภัยและสถาปัตยกรรมล่าสุดของ Android
2. **การเปิดใช้งาน Core Library Desugaring:**
   เปิดใช้ `isCoreLibraryDesugaringEnabled = true` ร่วมกับไลบรารี `desugar_jdk_libs` ทำให้ระบบสามารถประมวลผลชุดคำสั่ง Java 8+ APIs (เช่น `java.time` และ Stream APIs) บนอุปกรณ์ Android รุ่นเก่า (Android 5.0–7.0) ได้อย่างสมบูรณ์
3. **การออกแบบสิทธิ์แบบปรับตัวตามเวอร์ชัน (Adaptive Permission Model):**
   ในไฟล์ `AndroidManifest.xml` มีการประกาศสิทธิ์ครอบคลุมทั้งสิทธิ์คลาสสิกสำหรับ Android 5.0 ถึง 11 (`BLUETOOTH`, `ACCESS_FINE_LOCATION`) สิทธิ์รันไทม์ยุคใหม่สำหรับ Android 12+ (`BLUETOOTH_SCAN`, `BLUETOOTH_CONNECT`) และสิทธิ์เครือข่ายสำหรับ Android 13+ (`NEARBY_WIFI_DEVICES` พร้อมแฟล็ก `usesPermissionFlags="neverForLocation"`)

---

### 2.2.2 การปฏิสัมพันธ์ระดับชั้นของระบบปฏิบัติการ Android กับระบบสื่อสารเฉพาะกิจ

สถาปัตยกรรมของ Android แบ่งออกเป็นระดับชั้น (Layered Software Stack) โดยระบบ BANTAWAN มีการเชื่อมต่อและส่งผ่านข้อมูลข้ามระดับชั้นหลักดังนี้ [ต้องการอ้างอิง: Android platform software stack architecture and IPC mechanisms]:
1. **Application Framework Layer:** ระบบส่งคำสั่งควบคุมข้าม Platform Channel ไปยัง Google Nearby Connections API เพื่อเปิดโหมดกระจายสัญญาณ (Advertising) และค้นหาโหนด (Discovering) ภายใต้โครงสร้าง `P2P_CLUSTER`
2. **Native Libraries & ART Layer:** ฐานข้อมูลใน `ChatDatabaseHelper` สื่อสารตรงกับ SQLite C-Library ที่ฝังอยู่ในระบบปฏิบัติการ ทำให้การบันทึกข้อมูลทำได้อย่างรวดเร็วและทนทานต่อการขัดข้อง
3. **Hardware Abstraction Layer (HAL) & Linux Kernel:** คำสั่งสื่อสารไร้สายถูกส่งผ่าน Binder IPC ลงสู่ Bluetooth HAL และ Wi-Fi Direct HAL เพื่อสั่งการชิปเซ็ตฮาร์ดแวร์ให้รับส่งคลื่นความถี่ 2.4 GHz ตามมาตรฐาน Physical Layer

---

### 2.2.3 กลไกการจัดการพลังงานและข้อจำกัดของระบบปฏิบัติการ (Doze Mode และ App Standby)

#### (ก) นิยามและหลักการทำงาน
เพื่อยืดอายุการใช้งานแบตเตอรี่ ระบบปฏิบัติการ Android ได้กำหนดกลไกควบคุมและจำกัดการใช้พลังงานเบื้องหลังอย่างเข้มงวด [ต้องการอ้างอิง: Android power management, Doze Mode, and App Standby mechanisms]:
1. **โหมดพักลึก (Doze Mode):** เมื่อผู้ใช้ปิดหน้าจอและไม่ได้เสียบสายชาร์จ ระบบจะเข้าสู่ **Light Doze** (จำกัดการเข้าถึงเครือข่ายและเลื่อนเวลางานเบื้องหลัง) และหากเครื่องวางอยู่นิ่งสนิทโดยไม่มีการเคลื่อนไหว ระบบจะเข้าสู่ **Deep Doze**
   * ในสภาวะ Deep Doze: ระบบจะตัดการเข้าถึงเครือข่ายภายนอกทั้งหมด ระงับการทำงานของ WakeLock และไม่อนุญาตให้รันงานเบื้องหลัง โดยอนุญาตให้ทำงานได้เฉพาะในช่วง **หน้าต่างบำรุงรักษา (Maintenance Window)** สั้นๆ ซึ่งรอบการบำรุงรักษาจะทอดยาวออกไปเรื่อยๆ (Exponential Backoff)
2. **โหมดจำศีลของแอปพลิเคชัน (App Standby Buckets):** ระบบจัดกลุ่มแอปพลิเคชันตามความถี่ในการใช้งาน แอปที่ถูกจัดอยู่ในกลุ่มใช้งานน้อยจะถูกจำกัดสิทธิ์การเข้าถึงเครือข่ายอย่างเข้มงวด

```mermaid
stateDiagram-v2
    [*] --> ScreenOn: ผู้ใช้เปิดหน้าจอใช้งาน
    ScreenOn --> ScreenOff: ปิดหน้าจอ (ไม่ได้ชาร์จ)
    
    state "Light Doze Mode" as LightDoze {
        [*] --> LightRestrictions: ระงับการเชื่อมต่อเครือข่ายชั่วคราว
        LightRestrictions --> LightMaintenance: รอบบำรุงรักษาชั่วคราว
        LightMaintenance --> LightRestrictions: ปิดการเชื่อมต่ออีกครั้ง
    }
    
    ScreenOff --> LightDoze: ผ่านไประยะหนึ่ง
    LightDoze --> DeepDoze: เครื่องวางนิ่งสนิท (ไร้การสั่นสะเทือน)
    
    state "Deep Doze Mode (วิกฤติต่อเครือข่ายเมช)" as DeepDoze {
        [*] --> DeepSleep: ระงับ WakeLock และตัดคลื่นวิทยุทั้งหมด
        DeepSleep --> MaintenanceWindow: Maintenance Window (สั้นมาก)
        MaintenanceWindow --> DeepSleep: ยืดระยะเวลาพักลึกนานขึ้น (Exponential Backoff)
    }
    
    DeepDoze --> ScreenOn: ผู้ใช้ขยับเครื่องหรือเปิดหน้าจอ
    LightDoze --> ScreenOn: ผู้ใช้เปิดหน้าจอ
```
<div align="center"><b>รูปที่ 2.5: วงจรสถานะของระบบจัดการพลังงาน Doze Mode และผลกระทบต่อการทำงานเบื้องหลัง</b></div>

#### (ข) ผลกระทบวิกฤตต่อเครือข่ายเฉพาะกิจไร้สาย (Critical Impact on Ad-Hoc Mesh)
กลไก Doze Mode ถือเป็น **"ข้อจำกัดเชิงเทคนิคระดับวิกฤต"** ต่อระบบสื่อสารไร้สายเฉพาะกิจแบบ MANET:
* **ปัญหาการขาดตอนของเส้นทางเมช (Mesh Network Severance):** ในภาวะภัยพิบัติ หากผู้ใช้เก็บโทรศัพท์ไว้ในกระเป๋า เครื่องจะเข้าสู่ Deep Doze ส่งผลให้ระบบปฏิบัติการตัดการทำงานของชิปบลูทูธและ Wi-Fi Direct โหนดนั้นจะไม่สามารถทำหน้าที่เป็นโหนดส่งต่อข้อมูล (Relay Node) หรือรับส่งซองจดหมายคนเดินสาร (Data Mule Handover) ได้อีกต่อไป
* **ความล้มเหลวของการตรวจจับพิกัดฉุกเฉิน:** การตัดสิทธิ์การอ่านค่าพิกัด GNSS เบื้องหลัง ทำให้ไม่สามารถบันทึกตำแหน่งสุดท้ายของผู้ประสบภัยได้อย่างต่อเนื่อง

---

### 2.2.4 กลไกการประมวลผลเบื้องหลังระดับวิกฤต (Foreground Services และ WakeLock Management)

#### (ก) นิยามและหลักการทำงาน
เพื่อป้องกันไม่ให้แอปพลิเคชันถูกระบบปฏิบัติการยุติการทำงานเพื่อคืนหน่วยความจำ (Out-Of-Memory: OOM Killer) ระบบปฏิบัติการ Android ได้จัดเตรียมกลไก **Foreground Service** ซึ่งเป็นบริการที่มีลำดับความสำคัญเทียบเท่ากับแอปพลิเคชันที่กำลังแสดงผลบนหน้าจอ (`PROCESS_STATE_FOREGROUND_SERVICE`) [ต้องการอ้างอิง: Android Foreground Services and background execution architecture]

คุณลักษณะทางสถาปัตยกรรมประกอบด้วย:
1. **การแจ้งเตือนแบบถาวร (Persistent Notification):** ระบบบังคับให้ Foreground Service ต้องแสดงการแจ้งเตือนบนแถบสถานะตลอดเวลา เพื่อให้ผู้ใช้ทราบว่าแอปพลิเคชันกำลังใช้ทรัพยากรอยู่เบื้องหลัง และไม่สามารถถูกปัดทิ้งได้โดยง่าย
2. **การระบุประเภทของบริการเฉพาะทาง (Foreground Service Types ใน Android 14+):** นักพัฒนาต้องระบุประเภทของบริการให้ตรงกับวัตถุประสงค์จริง ได้แก่ `connectedDevice` สำหรับการเชื่อมต่ออุปกรณ์บลูทูธต่อเนื่อง และ `location` สำหรับการติดตามพิกัดฉุกเฉิน
3. **การจัดการ WakeLock ในระดับลินุกซ์เคอร์เนล:** WakeLock เป็นกลไกที่ส่งคำสั่งผ่าน Binder ไปยัง `PowerManagerService` เพื่อบันทึกคีย์ลงในเคอร์เนล (`/sys/power/wake_lock`) โดย Partial WakeLock จะบังคับให้ CPU ทำงานต่อเนื่องแม้หน้าจอปิดอยู่

```mermaid
flowchart TD
    subgraph AppProcess["BANTAWAN Application Process"]
        NearbySvc["NearbyService / EmergencyService"]
        NotifBuilder["NotificationService (Persistent Alert)"]
        WakeLockClient["WakeLock.acquire() (Partial WakeLock)"]
    end

    subgraph AndroidFramework["Android OS Framework Layer"]
        PMS["PowerManagerService\n(จัดการสิทธิ์พลังงาน)"]
        AMS["ActivityManagerService\n(กำหนดลำดับความสำคัญเป็น FOREGROUND)"]
        NMS["NotificationManagerService\n(แสดงผลแถบแจ้งเตือนถาวร)"]
    end

    subgraph LinuxKernel["Linux Kernel & Hardware"]
        SysPower["/sys/power/wake_lock\n(บล็อกคำสั่ง Deep Sleep ของ CPU)"]
        BTChipset["ชิปเซ็ตบลูทูธ & Wi-Fi\n(รักษาการรับส่งสัญญาณต่อเนื่อง)"]
    end

    NearbySvc --> NotifBuilder
    NearbySvc --> WakeLockClient
    NotifBuilder --> NMS
    NearbySvc --> AMS
    WakeLockClient --> PMS
    PMS --> SysPower
    AMS --> BTChipset
```
<div align="center"><b>รูปที่ 2.6: กลไกการทำงานของ Foreground Service และการควบคุม WakeLock ข้ามระดับชั้นระบบปฏิบัติการ</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในระบบ BANTAWAN กลไก Foreground Service และ WakeLock ถูกนำมาประยุกต์ใช้งานดังนี้:
1. **การประกาศสิทธิ์ Foreground Service เฉพาะทาง:**
   ในไฟล์ `AndroidManifest.xml` มีการระบุสิทธิ์ครบถ้วนตามข้อกำหนดของ Android 14+:
   * `FOREGROUND_SERVICE`
   * `FOREGROUND_SERVICE_LOCATION`
   * `FOREGROUND_SERVICE_CONNECTED_DEVICE`
2. **การแจ้งเตือนเฝ้าระวังเครือข่ายเมชแบบถาวร:**
   ใน `NotificationService` มีการสร้างช่องทางการแจ้งเตือนฉุกเฉิน (`NotificationChannel`) กำหนดระดับความสำคัญเป็นระดับสูงสุด (`Importance.max`) พร้อมแสดงสถานะการเชื่อมต่อเครือข่ายเมชอย่างต่อเนื่อง
3. **การควบคุมสัญญาณขอความช่วยเหลือในสภาวะหน้าจอดับ:**
   ใน `EmergencyToolService` เมื่อเปิดใช้งานโหมดขอความช่วยเหลือฉุกเฉิน (SOS Siren หรือ สัญญาณไฟฉายรหัสมอร์ส) ระบบจะเข้าถือครอง WakeLock เพื่อให้เสียงไซเรนและไฟกระพริบทำงานต่อเนื่องแม้หน้าจอดับลง
4. **การบริหารจัดการพลังงานแบบปรับตัว (Adaptive Power Management):**
   ใน `DeviceHealthService` มีระบบตรวจสอบระดับแบตเตอรี่ หากพลังงานลดลงต่ำกว่า 15% ระบบจะปรับลดความถี่ในการบรอดแคสต์บีคอนเพื่อรักษาพลังงานสำรองให้ยาวนานที่สุด

---

### ตารางรายการเอกสารอ้างอิงที่ต้องสืบค้นเพิ่มเติมสำหรับหัวข้อ 2.2

<div align="center"><b>ตารางที่ 2.2: รายการเอกสารอ้างอิงทางวิชาการที่ต้องสืบค้นสำหรับหัวข้อ 2.2</b></div>

| ลำดับ | ข้อความที่ใช้อ้างอิงในเนื้อหา | คำค้น / หัวข้อสำหรับสืบค้น (Search Query) | ประเภทแหล่งข้อมูลที่แนะนำ |
|:---:|:---|:---|:---|
| **[8]** | การเปลี่ยนผ่านสภาพแวดล้อมรันไทม์จาก Dalvik สู่ Android Runtime (ART) และ AOT Compilation | `Dalvik to ART transition and Ahead-Of-Time compilation in Android` | บทความวิจัยการประชุมวิชาการระบบคอมพิวเตอร์ (USENIX ATC / ACM VEE) หรือ Android AOSP |
| **[9]** | สถาปัตยกรรมซอฟต์แวร์ระดับชั้นของแพลตฟอร์ม Android และกลไกการสื่อสาร Binder IPC | `Android platform software stack architecture and IPC mechanisms` | ตำราวิชาการสถาปัตยกรรม Android (Android Security Internals) หรือบทความ IEEE |
| **[10]** | กลไกการจัดการพลังงาน Doze Mode, App Standby, และข้อจำกัดการประมวลผลเบื้องหลังในระบบ Android | `Android power management, Doze Mode, and App Standby mechanisms` | บทความวิจัยด้านประสิทธิภาพพลังงานบนสมาร์ตโฟน (ACM MobiCom / IEEE TMC) |
| **[11]** | สถาปัตยกรรมบริการเบื้องหน้า Foreground Services และการจัดการ WakeLock ในระบบปฏิบัติการ Android | `Android Foreground Services and background execution architecture` | เอกสารทางการ Android Developers Guide หรือบทความวิชาการด้านความน่าเชื่อถือของระบบมือถือ |

---
