# บทที่ 2 ทฤษฎีและงานวิจัยที่เกี่ยวข้อง
## 2.2 สถาปัตยกรรมและวิวัฒนาการของระบบปฏิบัติการ Android (Android OS Architecture and Evolution)

ระบบปฏิบัติการ Android เป็นแพลตฟอร์มแบบเปิดสำหรับอุปกรณ์เคลื่อนที่ที่ได้รับความนิยมสูงที่สุดในโลก และเป็นเป้าหมายหลักในการพัฒนาและทดสอบระบบสนับสนุนความปลอดภัยส่วนบุคคลบนสมาร์ตโฟน (BANTAWAN) การทำความเข้าใจโครงสร้างทางสถาปัตยกรรม วิวัฒนาการของระบบรันไทม์ และกลไกการบริหารจัดการทรัพยากรเบื้องหลังของระบบปฏิบัติการ Android มีความสำคัญอย่างยิ่งต่อการออกแบบระบบเครือข่ายเมชไร้สายและการสื่อสารยามฉุกเฉินให้สามารถทำงานได้อย่างต่อเนื่องและมีเสถียรภาพสูงสุด

---

### 2.2.1 วิวัฒนาการของระบบปฏิบัติการ Android

#### (ก) นิยามและหลักการทำงาน
ระบบปฏิบัติการ Android เริ่มต้นพัฒนาขึ้นโดยบริษัท Android Inc. ก่อนจะเข้าซื้อกิจการโดยบริษัท Google ในปี ค.ศ. 2005 เพื่อสร้างแพลตฟอร์มซอฟต์แวร์แบบเปิด (Open Handset Alliance) บนพื้นฐานของระบบเคอร์เนลลินุกซ์ (Linux Kernel) [ต้องการอ้างอิง: History and architectural evolution of the Android operating system] วิวัฒนาการที่สำคัญในประวัติศาสตร์ของระบบปฏิบัติการ Android ที่ส่งผลต่อการประมวลผลของแอปพลิเคชันแบ่งออกเป็น 4 ยุคสำคัญ:

1. **ยุคการเปลี่ยนผ่านสภาพแวดล้อมรันไทม์ (Dalvik VM สู่ Android Runtime: ART):**
   * *Dalvik Virtual Machine (Android 1.0 – 4.4):* ทำงานบนหลักการสถาปัตยกรรม Register-based เพื่อรันไฟล์ DEX (Dalvik Executable) โดยอาศัยคอมไพเลอร์ Just-In-Time (JIT) ที่แปลง Bytecode เป็นคำสั่งเครื่องในขณะที่กำลังรันโปรแกรม ส่งผลให้เกิดความล่าช้าในการเปิดแอปพลิเคชันและการบริโภคพลังงานแบตเตอรี่สูง
   * *Android Runtime หรือ ART (เริ่มทดสอบใน Android 4.4 และใช้งานเต็มรูปแบบตั้งแต่ Android 5.0 Lollipop เป็นต้นมา):* ปฏิวัติระบบด้วยการเปลี่ยนมาใช้คอมไพเลอร์แบบ Ahead-Of-Time (AOT) ผ่านยูทิลิตี `dex2oat` เพื่อแปลงไฟล์ DEX ให้เป็นรหัสไบนารีเครื่องแบบเนทีฟ (ELF Shared Objects) ตั้งแต่ขั้นตอนการติดตั้งแอปพลิเคชัน ส่งผลให้อัตราการตอบสนองเร็วขึ้นอย่างก้าวกระโดด [ต้องการอ้างอิง: Dalvik to ART transition and Ahead-Of-Time compilation in Android]
   * *Profile-Guided Compilation (เริ่มใช้ใน Android 7.0 Nougat):* ผสมผสานจุดเด่นของ JIT, AOT, และ Profile-Guided Optimization (PGO) โดยระบบจะรันโค้ดด้วย JIT ก่อนในเบื้องต้น และบันทึกประวัติการเรียกใช้งาน (Execution Profile) ในขณะที่ชาร์จแบตเตอรี่และเครื่องไม่ได้ถูกใช้งาน กลไก AOT จะนำประวัตินั้นมาคอมไพล์เฉพาะเมธอดที่ถูกเรียกใช้บ่อย (Hot Code) ให้เป็นรหัสเครื่องถาวร ช่วยประหยัดพื้นที่จัดเก็บและเพิ่มความเร็วสูงสุด
2. **การปฏิรูปสถาปัตยกรรมระดับล่างด้วย Project Treble (Android 8.0 Oreo):**
   การแก้ปัญหาความล่าช้าในการอัปเดตระบบปฏิบัติการ (Fragmentation) ด้วยการแยกชั้นระบบปฏิบัติการหลัก (Android OS Framework) ออกจากชั้นซอฟต์แวร์เฉพาะของผู้ผลิตชิปเซ็ตฮาร์ดแวร์ (Vendor Implementation) อย่างเด็ดขาด ผ่านอินเทอร์เฟซมาตรฐาน Vendor Interface (VINTF) และ Hardware Interface Definition Language (HIDL/AIDL) ทำให้การปรับปรุงระบบความปลอดภัยของ Android Framework ทำได้โดยไม่ต้องรอการคอมไพล์ไดรเวอร์ฮาร์ดแวร์ใหม่จากผู้ผลิต [ต้องการอ้างอิง: Project Treble architecture and vendor abstraction modularity]
3. **การแปลงระบบเป็นโมดูลาร์ด้วย Project Mainline (Android 10 เป็นต้นมา):**
   การยกระดับความสามารถในการปรับปรุงระบบความปลอดภัย โดยการแยกองค์ประกอบหลักของระบบปฏิบัติการ (เช่น สภาพแวดล้อมรันไทม์ ART, โมดูลระบบเครือข่าย Wi-Fi/Bluetooth, และ Permission Controller) ออกเป็นโมดูลไฟล์แพ็กเกจระดับ APEX (Android Pony EXpress) ที่สามารถอัปเดตความปลอดภัยได้โดยตรงผ่าน Google Play System Updates
4. **การยกระดับความเป็นส่วนตัวและความปลอดภัยระดับเครือข่าย (Android 12 – 14):**
   การเพิ่มความเข้มงวดในการเข้าถึงฮาร์ดแวร์เครือข่ายระยะใกล้ โดยยกเลิกการบังคับผูกสิทธิ์ค้นหาอุปกรณ์บลูทูธเข้ากับสิทธิ์ตำแหน่งพิกัด (Location Permission) ใน Android 12 ด้วยการแนะนำสิทธิ์ `BLUETOOTH_SCAN`, `BLUETOOTH_ADVERTISE`, และ `BLUETOOTH_CONNECT` พร้อมทั้งสิทธิ์ `NEARBY_WIFI_DEVICES` ใน Android 13 (API 33) และการบังคับระบุประเภทวัตถุประสงค์ของการรันงานเบื้องหลัง (Foreground Service Types) อย่างเคร่งครัดใน Android 14 (API 34)

```mermaid
timeline
    title ลำดับวิวัฒนาการทางสถาปัตยกรรมของระบบปฏิบัติการ Android
    section ยุค Dalvik
        2008 : Android 1.0 : Dalvik VM (Register-based)
        2010 : Android 2.2 : Dalvik JIT Compiler
    section ยุค ART & 64-bit
        2014 : Android 5.0 (Lollipop) : ปรับใช้ ART (AOT dex2oat) อย่างเป็นทางการ
        2016 : Android 7.0 (Nougat) : Hybrid JIT/AOT + Profile-Guided Optimization
    section ยุค Modular Architecture
        2017 : Android 8.0 (Oreo) : Project Treble (แยก OS Framework ออกจาก Vendor HAL)
        2019 : Android 10 (Q) : Project Mainline (APEX Core OS Modules Updates)
    section ยุค Modern Privacy & BLE
        2021 : Android 12 (API 31) : Granular Bluetooth Permissions (SCAN, CONNECT)
        2022 : Android 13 (API 33) : สิทธิ์ NEARBY_WIFI_DEVICES และ POST_NOTIFICATIONS
        2023-2024 : Android 14/15 : บังคับระบุ Foreground Service Types สำหรับฮาร์ดแวร์ภายนอก
```
<div align="center"><b>รูปที่ 2.6: ลำดับเวลาวิวัฒนาการทางสถาปัตยกรรมและเทคโนโลยีสำคัญของระบบปฏิบัติการ Android</b></div>

#### (ข) ข้อดีและข้อจำกัดเชิงวิศวกรรม
* **ข้อดีของวิวัฒนาการระบบ:** การเปลี่ยนผ่านสู่ ART และสถาปัตยกรรม Profile-Guided Compilation ทำให้การประมวลผลตรรกะคณิตศาสตร์และการเข้ารหัสลับทำงานได้รวดเร็วขึ้นอย่างมีนัยสำคัญ อีกทั้งการมีระบบโมดูลาร์ช่วยให้มาตรฐานความปลอดภัยระดับล่างบนอุปกรณ์มีความสม่ำเสมอมากขึ้น
* **ข้อจำกัดจากความแตกแยกของระบบ (OS Fragmentation Limitations):** ในสถานการณ์ภัยพิบัติ ประชาชนและผู้ประสบภัยจะใช้งานสมาร์ตโฟนที่มีความหลากหลายของเวอร์ชันระบบปฏิบัติการสูงมาก (ตั้งแต่สมาร์ตโฟนรุ่นเก่าที่ใช้ Android 5.0 ไปจนถึงรุ่นใหม่ล่าสุดที่ใช้ Android 14) การเปลี่ยนแปลงข้อกำหนดด้านความปลอดภัยในแต่ละยุคทำให้แอปพลิเคชันต้องเผชิญกับเงื่อนไขการขอสิทธิ์ (Permission Model) และการควบคุมเบื้องหลังที่แตกต่างกันอย่างสิ้นเชิง ส่งผลให้สถาปัตยกรรมซอฟต์แวร์ต้องมีความยืดหยุ่นในการปรับตัวตามรันไทม์

#### (ค) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
เพื่อรับมือกับวิวัฒนาการและความหลากหลายของระบบปฏิบัติการ Android ระบบ BANTAWAN ได้วางกรอบโครงสร้างไว้ดังนี้:
1. **การกำหนดช่วงการรองรับระบบปฏิบัติการที่กว้างเป็นพิเศษ (Broad Compatibility Range):**
   ตามการตั้งค่าใน [android/app/build.gradle.kts](file:///f:/flutter1/flutter1/android/app/build.gradle.kts) และ [pubspec.yaml](file:///f:/flutter1/flutter1/pubspec.yaml) บรรทัดที่ 88 ระบบได้กำหนดค่าเป้าหมาย:
   * `minSdk = 21` (สอดคล้องกับ Android 5.0 Lollipop): เพื่อให้โทรศัพท์สมาร์ตโฟนรุ่นเก่าที่มีราคาประหยัดยังคงสามารถติดตั้งและใช้งานระบบส่งข้อความฉุกเฉินได้ในยามเกิดภัยพิบัติ
   * `compileSdk = 36` และ `targetSdk = 36`: เพื่อให้แอปพลิเคชันรองรับมาตรฐานความปลอดภัยและสถาปัตยกรรมล่าสุดของระบบปฏิบัติการ Android ยุคใหม่ได้อย่างสมบูรณ์
2. **การเปิดใช้งาน Core Library Desugaring:**
   ใน [android/app/build.gradle.kts](file:///f:/flutter1/flutter1/android/app/build.gradle.kts) บรรทัดที่ 17 และ 45 มีการเปิดใช้ `isCoreLibraryDesugaringEnabled = true` ร่วมกับแพ็กเกจ `com.android.tools:desugar_jdk_libs:2.1.4` ทำให้ระบบสามารถประมวลผลชุดคำสั่ง Java 8+ APIs (เช่น `java.time` และ Stream APIs) บนอุปกรณ์ Android รุ่นเก่า (Android 5.0–7.0) ได้โดยไม่เกิดปัญหาข้อผิดพลาด `NoClassDefFoundError`
3. **การออกแบบสิทธิ์แบบแบ่งระดับตามเวอร์ชัน (Adaptive Permission Model):**
   ใน [android/app/src/main/AndroidManifest.xml](file:///f:/flutter1/flutter1/android/app/src/main/AndroidManifest.xml) ระบบได้ประกาศสิทธิ์ครอบคลุม 2 รูปแบบ:
   * สิทธิ์ระดับคลาสสิกสำหรับ Android 5.0 ถึง 11 (API 21–30): `BLUETOOTH`, `BLUETOOTH_ADMIN`, และ `ACCESS_FINE_LOCATION`
   * สิทธิ์ระดับรันไทม์ยุคใหม่สำหรับ Android 12+ (API 31+): `BLUETOOTH_SCAN`, `BLUETOOTH_ADVERTISE`, และ `BLUETOOTH_CONNECT`
   * สิทธิ์ระดับเครือข่ายและระบบสำหรับ Android 13+ (API 33+): `NEARBY_WIFI_DEVICES` (ระบุ `usesPermissionFlags="neverForLocation"` ในบรรทัด 23 เพื่อยืนยันว่าใช้สำหรับการเชื่อมต่อเครือข่ายระยะใกล้เท่านั้น) และสิทธิ์ `POST_NOTIFICATIONS`

---

### 2.2.2 สถาปัตยกรรม 5 ระดับชั้นของระบบปฏิบัติการ Android

#### (ก) นิยามและหลักการทำงาน
ระบบปฏิบัติการ Android ได้รับการออกแบบตามสถาปัตยกรรมแบบแบ่งระดับชั้น (Layered Software Stack) โดยแบ่งออกเป็น 5 ระดับชั้นหลัก [ต้องการอ้างอิง: Android platform software stack architecture and IPC mechanisms]:

1. **Linux Kernel Layer (ระดับแกนเคอร์เนลลินุกซ์):**
   เป็นรากฐานระดับล่างสุดของระบบปฏิบัติการ ทำหน้าที่จัดการทรัพยากรฮาร์ดแวร์ จัดการหน่วยความจำ (Virtual Memory Management), ควบคุมกระบวนการทำงานและเธรด (Process & Thread Scheduling), บริหารระบบความปลอดภัยระดับสิทธิ์ไฟล์ (Linux Discretionary Access Control: DAC), ระบบรักษาความปลอดภัย SELinux (Mandatory Access Control: MAC), และไดรเวอร์ฮาร์ดแวร์ เช่น Wi-Fi Driver, Bluetooth Driver, และ Binder IPC Driver
2. **Hardware Abstraction Layer หรือ HAL (ระดับนามธรรมฮาร์ดแวร์):**
   จัดเตรียมโครงสร้างอินเทอร์เฟซมาตรฐานในภาษา C/C++ ให้แก่ Framework เบื้องบน เพื่อให้สามารถเข้าถึงความสามารถของฮาร์ดแวร์ได้โดยไม่ต้องคำนึงถึงความแตกต่างของชิปเซ็ตผู้ผลิต ประกอบด้วยโมดูลสำคัญ เช่น Bluetooth HAL (`android.hardware.bluetooth`), Location HAL (GNSS), และ Audio HAL
3. **Android Runtime (ART) และ Native C/C++ Libraries (ระดับรันไทม์และไลบรารีพื้นฐาน):**
   * *Native Libraries:* ไลบรารีประสิทธิภาพสูงที่เขียนด้วยภาษา C/C++ เช่น Bionic libc, SQLite สำหรับระบบฐานข้อมูลเชิงสัมพันธ์, WebKit สำหรับเว็บวิว, และ OpenGL ES/Vulkan สำหรับการประมวลผลภาพ 2D/3D
   * *Android Runtime (ART):* สภาพแวดล้อมที่รับผิดชอบการโหลดและประมวลผลไฟล์ DEX, การบริหารหน่วยความจำ Heap, และกลไกเก็บขยะอัตโนมัติ (Garbage Collector)
4. **Java/Kotlin Application Framework Layer (ระดับโครงข่ายบริการแอปพลิเคชัน):**
   ชุดคลาส API ระดับสูงที่จัดเตรียมบริการพื้นฐานให้แก่นักพัฒนาแอปพลิเคชัน ได้แก่:
   * `ActivityManager`: ควบคุมวงจรชีวิตของหน้าต่างแอปพลิเคชันและสแต็กการนำทาง
   * `LocationManager`: ให้บริการพิกัดภูมิศาสตร์ผ่านดาวเทียม GPS และสัญญาณเครือข่าย
   * `NotificationManager`: ควบคุมการแสดงผลการแจ้งเตือนบนแถบสถานะ
   * `PowerManager`: ควบคุมสถานะการใช้พลังงานและการขอถือครอง WakeLock
   * `Nearby Connections Service`: บริการ P2P ระดับระบบที่ฝังอยู่ภายใน Google Play Services
5. **System and User Applications Layer (ระดับแอปพลิเคชันระบบและผู้ใช้):**
   ระดับบนสุดของสแต็ก ประกอบด้วยแอปพลิเคชันหลักของระบบ (เช่น Home Launcher, Settings, Phone Dialer) และแอปพลิเคชันที่ผู้ใช้ติดตั้งขึ้นเพิ่มเติม ซึ่งรวมถึงแอปพลิเคชัน BANTAWAN

```mermaid
flowchart TD
    subgraph AppLayer["5. Application Layer (ระดับแอปพลิเคชัน)"]
        BantawanApp["แอปพลิเคชัน BANTAWAN\n(Tactical Survival & Offline Mesh)"]
        SystemApps["แอปพลิเคชันระบบทั่วไป\n(Settings, Dialer, SMS)"]
    end

    subgraph FrameworkLayer["4. Application Framework Layer (ระดับเฟรมเวิร์กบริการ)"]
        NearbyMgr["Nearby Connections API\n(Google Play Services)"]
        LocMgr["LocationManager\n(FusedLocationProvider)"]
        NotifMgr["NotificationManager\n(Foreground Notification)"]
        PowerMgr["PowerManager\n(WakeLock Control)"]
    end

    subgraph RuntimeLayer["3. Android Runtime (ART) & Native Libraries"]
        ART["Android Runtime (ART)\n(AOT / Profile-Guided Engine)"]
        SQLiteLib["SQLite Native C-Engine\n(bantawan_chat.db)"]
        OpenGLLib["OpenGL ES / Vulkan\n(Skia Graphic Surface)"]
    end

    subgraph HALLayer["2. Hardware Abstraction Layer (HAL)"]
        BTHAL["Bluetooth HAL (HIDL/AIDL)\n(HCI Controller Interface)"]
        WiFiHAL["Wi-Fi Direct HAL\n(P2P Supplicant Interface)"]
        GNSSHAL["GNSS / Location HAL\n(GPS / GLONASS Sensor)"]
    end

    subgraph KernelLayer["1. Linux Kernel Layer (ระดับแกนระบบ)"]
        BTDriver["Bluetooth Driver & Stack\n(Fluoride / Gabeldorsche)"]
        WiFiDriver["Wi-Fi 802.11 Driver\n(mac80211 / cfg80211)"]
        BinderIPC["Binder IPC Driver\n(/dev/binder Inter-Process)"]
        PowerDriver["Linux Power Management\n(Wakelock Core / Deep Sleep)"]
    end

    AppLayer --> FrameworkLayer
    FrameworkLayer --> RuntimeLayer
    RuntimeLayer --> HALLayer
    HALLayer --> KernelLayer
```
<div align="center"><b>รูปที่ 2.7: สถาปัตยกรรม 5 ระดับชั้นของระบบปฏิบัติการ Android และตำแหน่งปฏิสัมพันธ์ของระบบ BANTAWAN</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
แอปพลิเคชัน BANTAWAN มีการเชื่อมต่อและส่งผ่านข้อมูลข้ามทุกระดับชั้นของระบบปฏิบัติการ Android ดังนี้:
1. **การปฏิสัมพันธ์ใน Application Framework Layer:**
   ในไฟล์ [lib/main.dart](file:///f:/flutter1/flutter1/lib/main.dart) และ [lib/features/chat/services/nearby_service.dart](file:///f:/flutter1/flutter1/lib/features/chat/services/nearby_service.dart) ระบบส่งคำสั่งควบคุมข้าม Platform Channel ไปยัง `Nearby Connections API` เพื่อสั่งให้ระบบเปิดโหมดกระจายสัญญาณ (Advertising) และค้นหาโหนด (Discovering) ผ่านโครงสร้างสถาปัตยกรรม `P2P_CLUSTER`
2. **การพึ่งพา Native Library และ ART Layer:**
   ฐานข้อมูล [lib/features/chat/services/chat_database_helper.dart](file:///f:/flutter1/flutter1/lib/features/chat/services/chat_database_helper.dart) อาศัยการประมวลผลของ `SQLite C-Library` ที่ฝังอยู่ในชั้น Native Library ของ Android ทำให้การทำธุรกรรม (Transaction) ข้อมูลแชทและซองจดหมายคนเดินสารทำงานได้รวดเร็วและทนทานต่อการขัดข้อง
3. **การเข้าถึง HAL และ Linux Kernel Layer:**
   การสื่อสารเมชไร้สายจะถูกส่งผ่าน Binder IPC ลงสู่ Bluetooth HAL และ Wi-Fi Direct HAL เพื่อสั่งการชิปเซ็ตบลูทูธระดับฮาร์ดแวร์ให้ปล่อยกำลังส่งสัญญาณและสแกนคลื่นความถี่ 2.4 GHz ตามมาตรฐาน Physical Layer

---

### 2.2.3 กลไกการจัดการพลังงานและข้อจำกัดของระบบปฏิบัติการ (Doze Mode, App Standby และ Background Limits)

#### (ก) นิยามและหลักการทำงาน
เพื่อยืดอายุการใช้งานแบตเตอรี่ของอุปกรณ์เคลื่อนที่ ระบบปฏิบัติการ Android ได้กำหนดกลไกควบคุมและจำกัดการใช้พลังงานเบื้องหลังอย่างเข้มงวด โดยมี 3 กลไกหลักที่สำคัญ [ต้องการอ้างอิง: Android power management, Doze Mode, and App Standby mechanisms]:

1. **โหมดพักลึก (Doze Mode):**
   เริ่มนำมาใช้ใน Android 6.0 (API 23) และขยายขีดความสามารถใน Android 7.0 โดยระบบจะตรวจจับสถานะของเครื่อง หากผู้ใช้ปิดหน้าจอและเครื่องไม่ได้เสียบสายชาร์จ ระบบจะเริ่มเข้าสู่ **Light Doze** (จำกัดการเข้าถึงอินเทอร์เน็ตและเลื่อนเวลางานเบื้องหลัง) และหากเครื่องวางอยู่นิ่งๆ โดยไม่มีการเคลื่อนไหวของเซ็นเซอร์ตรวจจับความเคลื่อนไหว (Significant Motion Sensor) ระบบจะเข้าสู่ **Deep Doze**
   * ในสภาวะ Deep Doze: ระบบจะตัดการเข้าถึงเครือข่ายภายนอกทั้งหมด, ระงับการทำงานของ WakeLock, ไม่อนุญาตให้รัน AlarmManager หรือ JobScheduler โดยจะอนุญาตให้ประมวลผลได้เฉพาะในช่วงเวลาสั้นๆ เรียกว่า **หน้าต่างบำรุงรักษา (Maintenance Window)** ซึ่งความถี่ของรอบการบำรุงรักษาจะทอดยาวออกไปเรื่อยๆ (Exponential Backoff)
2. **โหมดจำศีลของแอปพลิเคชัน (App Standby & App Standby Buckets):**
   ระบบจะจัดกลุ่มแอปพลิเคชันออกเป็นระดับตามความถี่ที่ผู้ใช้เปิดใช้งาน (Active, Working Set, Frequent, Rare, และ Restricted) แอปที่ถูกจัดอยู่ในกลุ่มต่ำจะถูกจำกัดจำนวนงานและเวลาในการเชื่อมต่อเครือข่ายอย่างรุนแรง
3. **ข้อจำกัดการประมวลผลเบื้องหลัง (Background Execution Limits):**
   เริ่มใช้ตั้งแต่ Android 8.0 (API 26) โดยระบบปฏิบัติการจะไม่อนุญาตให้แอปพลิเคชันที่ทำงานอยู่เบื้องหลังสร้างบริการพื้นหลังแบบดั้งเดิม (Background Service) ได้อย่างอิสระ หากแอปพลิเคชันหลุดจากหน้าจอเกิน 2–3 นาที บริการจะถูกยุติการทำงาน (Killed) ทันที

```mermaid
stateDiagram-v2
    [*] --> ScreenOn: ผู้ใช้เปิดหน้าจอใช้งาน
    ScreenOn --> ScreenOff: ผู้ใช้ปิดหน้าจอ (ไม่ได้ชาร์จ)
    
    state "Light Doze Mode" as LightDoze {
        [*] --> LightRestrictions: ระงับการเชื่อมต่อเครือข่าย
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
<div align="center"><b>รูปที่ 2.8: วงจรสถานะของระบบจัดการพลังงาน Doze Mode บนระบบปฏิบัติการ Android</b></div>

#### (ข) ข้อจำกัดที่ส่งผลกระทบต่อระบบเครือข่ายเมชจริง (Real-World Critical Limitations)
กลไก Doze Mode และ Background Limits ถือเป็น **"อุปสรรคและข้อจำกัดเชิงเทคนิคระดับวิกฤตสูงสุด"** ต่อระบบสื่อสารไร้สายเฉพาะกิจแบบ Ad-hoc Mesh บนสมาร์ตโฟน:
* **ปัญหาโหนดหลับลึกและเครือข่ายขาดตอน (Mesh Network Severance):** ในภาวะภัยพิบัติ หากผู้ใช้เก็บโทรศัพท์ไว้ในกระเป๋าและไม่ได้สัมผัสหน้าจอ เครื่องจะเข้าสู่สถานะ Deep Doze ภายในเวลาอันสั้น ส่งผลให้ระบบปฏิบัติการตัดการทำงานของชิปบลูทูธและ Wi-Fi Direct โหนดนั้นจะไม่สามารถทำหน้าที่เป็นโหนดส่งต่อข้อมูล (Relay Node) หรือรับส่งซองจดหมายคนเดินสาร (Data Mule Handover) ได้อีกต่อไป ส่งผลให้เส้นทางเมชพังทลายลง
* **ความล้มเหลวของการตรวจจับพิกัดฉุกเฉิน:** การตัดสิทธิ์การอ่านค่าพิกัด GNSS เบื้องหลัง ทำให้ระบบ Hike Tracker หรือ Safety Check Service ไม่สามารถบันทึกตำแหน่งสุดท้ายของผู้ประสบภัยได้อย่างต่อเนื่อง

#### (ค) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
เพื่อทลายข้อจำกัดของ Doze Mode และทำให้ระบบสามารถเฝ้าระวังภัยพิบัติได้ตลอดเวลา ระบบ BANTAWAN ได้วางมาตรการทางเทคนิคไว้ดังนี้:
1. **การประกาศใช้สิทธิ์รักษาสถานะการประมวลผล (WakeLock Permission):**
   ใน [android/app/src/main/AndroidManifest.xml](file:///f:/flutter1/flutter1/android/app/src/main/AndroidManifest.xml) บรรทัดที่ 35 มีการระบุสิทธิ์ `<uses-permission android:name="android.permission.WAKE_LOCK" />` เพื่อให้แอปพลิเคชันสามารถขอถือครอง Partial WakeLock ได้ในระหว่างขั้นตอนการส่งสัญญาณไซเรนฉุกเฉินและการเข้ารหัสลับแพ็กเก็ตที่สำคัญ
2. **การยกระดับบริการสู่ Foreground Service ระดับระบบ:**
   ระบบไม่พึ่งพา Background Service ทั่วไป แต่ใช้ **Foreground Service** ร่วมกับสิทธิ์ `FOREGROUND_SERVICE_CONNECTED_DEVICE` และ `FOREGROUND_SERVICE_LOCATION` (บรรทัด 38–40 ใน AndroidManifest.xml) ซึ่งได้รับการยกเว้นจากการถูก Doze Mode ระงับการทำงาน ทำให้ Google Nearby Connections API สามารถสแกนและส่งต่อแพ็กเก็ตข้อความฉุกเฉินได้ต่อเนื่องแม้หน้าจอปิดอยู่
3. **การปรับลดการใช้พลังงานแบบปรับตัว (Adaptive Battery Conservation):**
   ใน [lib/features/survival/services/device_health_service.dart](file:///f:/flutter1/flutter1/lib/features/survival/services/device_health_service.dart) ระบบมีกลไกตรวจสอบระดับแบตเตอรี่ หากพบว่าแบตเตอรี่ลดลงต่ำกว่า 15% ระบบจะปรับลดความถี่ในการบรอดแคสต์บีคอน (Beacon Advertising Frequency) และลดความสว่างของหน้าจอลงสู่อัตราต่ำสุดเพื่อรักษาพลังงานของเครื่องให้ยาวนานที่สุด

---

### 2.2.4 กลไกการประมวลผลเบื้องหลังระดับวิกฤต (Foreground Services, Service Types และ WakeLock Management)

#### (ก) นิยามและหลักการทำงาน
เพื่อป้องกันไม่ให้แอปพลิเคชันระดับวิกฤตถูกระบบปฏิบัติการทำลายทิ้งเพื่อคืนหน่วยความจำ (Out-Of-Memory หรือ OOM Killer) ระบบปฏิบัติการ Android ได้จัดเตรียมกลไก **Foreground Service** ซึ่งเป็นบริการที่มีลำดับความสำคัญของโปรเซสเทียบเท่ากับแอปพลิเคชันที่กำลังแสดงผลบนหน้าจอ (Process Priority Level: `PROCESS_STATE_FOREGROUND_SERVICE`) [ต้องการอ้างอิง: Android Foreground Services and background execution architecture]

คุณลักษณะทางสถาปัตยกรรมของ Foreground Service ประกอบด้วย:
1. **การแสดงการแจ้งเตือนแบบถาวร (Persistent Notification Requirement):**
   ตามข้อกำหนดของ Android ระบบบังคับว่า Foreground Service จะต้องผูกติดอยู่กับการแจ้งเตือนที่มีลำดับความสำคัญอย่างน้อยระดับต่ำ (`NotificationPriority.LOW`) บนแถบสถานะ (Status Bar) ตลอดเวลา เพื่อให้ผู้ใช้งานทราบอย่างโปร่งใสว่าแอปพลิเคชันกำลังใช้ทรัพยากรฮาร์ดแวร์อยู่เบื้องหลัง และการแจ้งเตือนนี้จะไม่สามารถถูกปัดทิ้ง (Non-dismissible) ได้โดยง่าย
2. **การระบุประเภทของบริการเฉพาะทาง (Foreground Service Types ใน Android 14+ / API 34+):**
   เพื่อป้องกันการนำบริการเบื้องหน้าไปใช้งานในทางที่ผิด Google ได้บังคับให้นักพัฒนาต้องระบุแอตทริบิวต์ `foregroundServiceType` ในไฟล์ Manifest และขอสิทธิ์เฉพาะทางตามการใช้งานจริง:
   * `connectedDevice`: สำหรับการเชื่อมต่อกับอุปกรณ์หรือเครือข่ายบลูทูธภายนอกอย่างต่อเนื่อง
   * `location`: สำหรับการติดตามพิกัดตำแหน่งทางภูมิศาสตร์อย่างต่อเนื่อง
   * `specialUse`: สำหรับภารกิจช่วยเหลือฉุกเฉินและการแพทย์
3. **การจัดการ WakeLock ในระดับลินุกซ์เคอร์เนล:**
   WakeLock ทำงานโดยการส่งการลงทะเบียนผ่าน Binder ไปยัง `PowerManagerService` เพื่อบันทึกคีย์ลงในเคอร์เนล (`/sys/power/wake_lock`) ซึ่งแบ่งออกเป็น 2 ประเภทหลัก:
   * *Partial WakeLock:* บังคับให้หน่วยประมวลผลกลาง (CPU) ทำงานต่อเนื่อง แต่ยอมให้หน้าจอแสดงผลดับลงได้ (เป็นโหมดที่ประหยัดพลังงานที่สุดสำหรับการรันเครือข่ายเมช)
   * *Screen Bright / Full WakeLock:* บังคับให้หน้าจอติดสว่างตลอดเวลา (ใช้สำหรับโหมดขอความช่วยเหลือและเข็มทิศนำทาง)

```mermaid
flowchart TD
    subgraph AppProcess["BANTAWAN Application Process"]
        NearbySvc["NearbyService / EmergencyService"]
        NotifBuilder["NotificationService (Persistent Alert)"]
        WakeLockClient["WakeLock.acquire() (Partial WakeLock)"]
    end

    subgraph AndroidFramework["Android OS Framework Layer"]
        PMS["PowerManagerService\n(จัดการสิทธิ์พลังงาน)"]
        AMS["ActivityManagerService\n(ปรับระดับความสำคัญของ Process เป็น FOREGROUND)"]
        NMS["NotificationManagerService\n(แสดงผลแถบแจ้งเตือนถาวรบนหน้าจอ)"]
    end

    subgraph LinuxKernel["Linux Kernel & Hardware"]
        SysPower["/sys/power/wake_lock\n(บล็อกคำสั่ง Deep Sleep ของ CPU)"]
        BTChipset["ชิปเซ็ตบลูทูธ & Wi-Fi\n(รับส่งสัญญาณวิทยุตลอดเวลา)"]
    end

    NearbySvc --> NotifBuilder
    NearbySvc --> WakeLockClient
    NotifBuilder --> NMS
    NearbySvc --> AMS
    WakeLockClient --> PMS
    PMS --> SysPower
    AMS --> BTChipset
```
<div align="center"><b>รูปที่ 2.9: กลไกการทำงานของ Foreground Service และการควบคุม WakeLock ข้ามระดับชั้นระบบปฏิบัติการ</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในระบบ BANTAWAN กลไก Foreground Service และ WakeLock ถูกนำมาประยุกต์ใช้งานในจุดสำคัญของระบบดังนี้:
1. **การประกาศสิทธิ์เฉพาะทางใน AndroidManifest:**
   ใน [android/app/src/main/AndroidManifest.xml](file:///f:/flutter1/flutter1/android/app/src/main/AndroidManifest.xml) บรรทัดที่ 38–40 มีการระบุสิทธิ์ครบถ้วนตามข้อกำหนดของ Android 14+:
   ```xml
   <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
   <uses-permission android:name="android.permission.FOREGROUND_SERVICE_LOCATION" />
   <uses-permission android:name="android.permission.FOREGROUND_SERVICE_CONNECTED_DEVICE" />
   ```
2. **การสร้างการแจ้งเตือนเฝ้าระวังเครือข่ายเมชแบบถาวร:**
   ใน [lib/features/notifications/services/notification_service.dart](file:///f:/flutter1/flutter1/lib/features/notifications/services/notification_service.dart) ระบบได้สร้างช่องทางการแจ้งเตือนฉุกเฉิน (Notification Channel ID: `bantawan_emergency_channel`) ที่กำหนดระดับความสำคัญเป็นระดับสูงสุด (`Importance.max`) พร้อมแสดงสถานะการเชื่อมต่อเครือข่ายเมช เช่น "BANTAWAN Mesh กำลังทำงาน: พร้อมส่งต่อสัญญาณฉุกเฉินและเชื่อมต่อโหนดใกล้เคียง"
3. **การควบคุมสัญญาณขอความช่วยเหลือในสภาวะหน้าจอดับ:**
   ใน [lib/features/emergency/services/emergency_tool_service.dart](file:///f:/flutter1/flutter1/lib/features/emergency/services/emergency_tool_service.dart) เมื่อผู้ประสบภัยเปิดใช้งานโหมดขอความช่วยเหลือ (SOS Siren หรือ สัญญาณไฟฉายรหัสมอร์ส) ระบบจะเข้าถือครอง WakeLock เพื่อให้เสียงไซเรนและไฟกระพริบทำงานต่อเนื่องอย่างไม่มีวันดับ แม้ผู้ประสบภัยจะทำสมาร์ตโฟนตกพื้น หน้าจอปิดลง หรืออุปกรณ์ตกอยู่ในสภาพแวดล้อมที่มืดมิด

---

### ตารางรายการเอกสารอ้างอิงที่ต้องสืบค้นเพิ่มเติมสำหรับหัวข้อ 2.2

<div align="center"><b>ตารางที่ 2.2: รายการเอกสารอ้างอิงทางวิชาการที่ต้องสืบค้นสำหรับหัวข้อ 2.2</b></div>

| ลำดับ | ข้อความที่ใช้อ้างอิงในเนื้อหา | คำค้น / หัวข้อสำหรับสืบค้น (Search Query) | ประเภทแหล่งข้อมูลที่แนะนำ |
|:---:|:---|:---|:---|
| **[8]** | ประวัติและวิวัฒนาการของระบบปฏิบัติการ Android จากจุดเริ่มต้นของ Open Handset Alliance บนเคอร์เนลลินุกซ์ | `History and architectural evolution of the Android operating system` | หนังสือวิชาการระบบปฏิบัติการเคลื่อนที่ หรือบทความสำรวจ (IEEE Communications Surveys / ACM Computing Surveys) |
| **[9]** | การเปลี่ยนผ่านสภาพแวดล้อมรันไทม์จาก Dalvik สู่ Android Runtime (ART) และ AOT dex2oat compilation | `Dalvik to ART transition and Ahead-Of-Time compilation in Android` | บทความวิจัยการประชุมวิชาการระบบคอมพิวเตอร์ (USENIX ATC / ACM VEE) หรือเอกสาร Google Android Source |
| **[10]** | สถาปัตยกรรม Project Treble และการแยกชั้น Vendor Implementation ผ่าน VINTF และ HIDL/AIDL | `Project Treble architecture and vendor abstraction modularity` | เอกสารทางการ Android Open Source Project (AOSP) หรือบทความวิศวกรรมซอฟต์แวร์ |
| **[11]** | สถาปัตยกรรมซอฟต์แวร์ 5 ระดับชั้นของแพลตฟอร์ม Android และกลไกการสื่อสารระหว่างโปรเซส Binder IPC | `Android platform software stack architecture and IPC mechanisms` | ตำราวิชาการสถาปัตยกรรมความปลอดภัย Android (Android Security Internals) หรือบทความ IEEE |
| **[12]** | กลไกการจัดการพลังงาน Doze Mode, App Standby, และข้อจำกัดการประมวลผลเบื้องหลังในระบบ Android | `Android power management, Doze Mode, and App Standby mechanisms` | บทความวิจัยด้านประสิทธิภาพพลังงานบนสมาร์ตโฟน (ACM MobiCom / IEEE Transactions on Mobile Computing) |
| **[13]** | สถาปัตยกรรมบริการเบื้องหน้า Foreground Services และการจัดการ WakeLock ในระบบปฏิบัติการ Android ยุคใหม่ | `Android Foreground Services and background execution architecture` | เอกสารทางการ Android Developers Guide หรือบทความวิชาการด้านความน่าเชื่อถือของระบบมือถือ |

---
