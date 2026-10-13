# 2.9 สรุปบทที่ 2 (Chapter Summary)

บทที่ 2 ได้นำเสนอการทบทวนวรรณกรรม กรอบแนวคิดทางทฤษฎี และหลักการทางวิศวกรรมคอมพิวเตอร์ที่เกี่ยวข้องอย่างครอบคลุม ซึ่งเป็นรากฐานสำคัญในการออกแบบและพัฒนาระบบสนับสนุนความปลอดภัยส่วนบุคคลบนสมาร์ตโฟน (BANTAWAN) 

การทำความเข้าใจในคุณลักษณะเฉพาะของสถานการณ์ภัยพิบัติ ทำให้เห็นได้อย่างชัดเจนว่า การพัฒนาแอปพลิเคชันสำหรับภาวะฉุกเฉินไม่สามารถพึ่งพาสถาปัตยกรรมซอฟต์แวร์แบบดั้งเดิมที่สันนิษฐานว่ามีเครือข่ายอินเทอร์เน็ตและพลังงานไฟฟ้าพร้อมใช้งานได้ หากแต่ต้องอาศัยการผสานรวมวิทยาการหลากหลายสาขา ทั้งด้านวิศวกรรมเครือข่ายไร้สายเฉพาะกิจ (Ad-hoc Mesh Networking), วิทยาการรหัสลับแบบกระจายศูนย์ (Decentralized Cryptography), สถาปัตยกรรมระบบปฏิบัติการแบบฝังตัวและอุปกรณ์พกพา (Mobile Operating Systems), ระบบสารสนเทศภูมิศาสตร์แบบออฟไลน์ (Offline Geographic Information Systems), การแพทย์ฉุกเฉินเพื่อการกู้ชีพ (Emergency Medical Survival Protocols), และวิศวกรรมการประหยัดพลังงานระดับฮาร์ดแวร์ (Hardware Power & Memory Optimization)

เพื่อสังเคราะห์ความเชื่อมโยงระหว่างความท้าทายในสภาวะวิกฤตกับคำตอบเชิงวิศวกรรมที่ระบบ BANTAWAN ได้รับการออกแบบขึ้น ตารางที่ 2.9 สรุปความสัมพันธ์ระหว่างปัญหา กรอบทฤษฎี และการนำมาสร้างเป็นนวัตกรรมซอฟต์แวร์ในโครงงาน:

**ตารางที่ 2.9:** การสังเคราะห์ความท้าทายในภาวะภัยพิบัติ สู่แนวทางวิศวกรรมและการแก้ปัญหาในระบบ BANTAWAN

| ความท้าทายในภาวะวิกฤต (Crisis Challenges) | กรอบแนวคิดทางทฤษฎี (Theoretical Framework) | การนำมาประยุกต์ใช้ในระบบ BANTAWAN (Engineered Implementation) | หัวข้อย่อยที่เกี่ยวข้อง |
| :--- | :--- | :--- | :---: |
| **1. โครงสร้างพื้นฐานโทรคมนาคมล่มสลาย**<br>(Cellular & Internet Blackout) | ทฤษฎีเครือข่ายไร้สายเฉพาะกิจ (MANET), ทฤษฎีการลดทอนสัญญาณในอวกาศเสรี (FSPL), และเครือข่ายทนทานต่อการดีเลย์ (DTN) | ใช้งาน Google Nearby Connections บนสถาปัตยกรรม `P2P_CLUSTER` ไฮบริด BLE และ Wi-Fi Direct, อัลกอริทึม Multi-hop Controlled Flooding พร้อม Dynamic Hop Count และ RPRT ย้อนรอยส่ง ACK, เสริมด้วยโมเดล Asynchronous Data Mule (Store-Carry-and-Forward) | หัวข้อ 2.3 |
| **2. ความเสี่ยงด้านความมั่นคงปลอดภัยบนเครือข่ายเปิด**<br>(Eavesdropping, Tampering, Replay) | วิทยาการรหัสลับเส้นโค้งวงรี (ECC Curve25519), การแลกเปลี่ยนกุญแจ Ephemeral-Static ECDH, และสถาปัตยกรรม Generic Encrypt-then-MAC | ผูกมัดข้อมูลส่วนหัว (AAD Binding) บน AES-256-CTR ร่วมกับ HMAC-SHA256, แคชตรวจจับ Replay Attack (LRU Nonce), จัดเก็บกุญแจลับบน Android Keystore/TEE, และยืนยันตัวตนผ่าน Out-of-band QR Fingerprint | หัวข้อ 2.4 |
| **3. การควบคุมกระบวนการทำงานพื้นหลังของ Android**<br>(Doze Mode & App Standby Restrictions) | สถาปัตยกรรม Android OS, Linux Kernel Power Management, และระบบ Background Services | ยกระดับการประมวลผลเป็น Foreground Service พร้อมป้ายแจ้งเตือนถาวร, ถือครอง `PARTIAL_WAKE_LOCK`, ดักฟังการเปิดเครื่องผ่าน `BootReceiver`, และขอสิทธิ์ยกเว้นการประหยัดแบตเตอรี่ (`REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`) | หัวข้อ 2.2 |
| **4. การตัดขาดจากแผนที่และระบบนำทางออนไลน์**<br>(Cloud GIS & Map Tiles Unavailable) | ระบบพิกัดแผนที่โลก Slippy Map (EPSG:3857), สูตรตรีโกณมิติทรงกลม Haversine, และการเข้ารหัสเส้นทาง Polyline | ระบบดาวน์โหลดแผนที่เวกเตอร์ OpenStreetMap ล่วงหน้าตามขอบเขต Bounding Box เก็บลงฐานข้อมูล SQLite, นำทางออฟไลน์ด้วย Haversine Distance และ Initial Bearing, บันทึกรอยทางเดิน GPS (Breadcrumb Trail) | หัวข้อ 2.5 |
| **5. ภาวะหัวใจหยุดเต้นและการติดค้างในที่มืด**<br>(Cardiac Arrest & Entrapment) | มาตรฐานการกู้ชีพสากล AHA/ERC 2020, รหัสมอร์สสากล ITU-R M.1677-1, และดัชนีคุณภาพอากาศ AQI (คพ.) | ระบบเครื่องเคาะจังหวะ CPR Metronome 110 bpm ผสานคลื่นเสียงและระบบสั่น Haptic Feedback, ไฟฉายกระพริบสัญญาณ Morse SOS, เสียงไซเรนความถี่สูงขับไล่สัตว์มีพิษ, ระบบแจ้งเตือนสภาพอากาศและฝุ่น PM2.5 ออฟไลน์ | หัวข้อ 2.6 |
| **6. แบตเตอรี่และหน่วยความจำของเครื่องมีจำกัด**<br>(Severe Power & Memory Constraints) | ฟิสิกส์การเปล่งแสงของจอ AMOLED, การควบคุมเซ็นเซอร์แบบแปรผัน, และโครงสร้างข้อมูล Bounded LRU Cache | จานสีมืดสนิท Tactical Dark Palette ตัดกระแสไฟพิกเซลเป็น 0 mA, ปิดอนิเมชันสลับหน้าจอ, Adaptive GPS Throttling (`distanceFilter: 5m`), มอนิเตอร์แบตเตอรี่ใน `DeviceHealthService`, และแคชจำกัดหน่วยความจำ `LruMessageIdCache` (1,000 รายการ) | หัวข้อ 2.7 |
| **7. ข้อจำกัดด้านการเข้าถึงฮาร์ดแวร์พิเศษ**<br>(Mass Accessibility Barrier) | การประเมินระบบที่เกี่ยวข้อง (Briar, Bridgefy, Serval, goTenna, Meshtastic) และการวิเคราะห์ช่องว่างงานวิจัย | สถาปัตยกรรม Zero-Additional-Hardware บน Android มาตรฐาน ไม่ต้องรูทเครื่อง และพัฒนาด้วย Flutter บนโมเดล Feature-First ผสานการจัดการสถานะ Provider ทำให้ทำงานได้บนสมาร์ตโฟนหลากหลายระดับ | หัวข้อ 2.1, 2.8 |

```mermaid
graph TD
    subgraph Theoretical_Foundations ["รากฐานทางทฤษฎีและวิทยาการ (Chapter 2)"]
        T1["2.1 สถาปัตยกรรมซอฟต์แวร์<br>(Flutter / Dart / Provider)"]
        T2["2.2 สถาปัตยกรรมระบบปฏิบัติการ<br>(Android Lifecycle / Doze / Wavelock)"]
        T3["2.3 เครือข่ายไร้สายเฉพาะกิจ<br>(Nearby Mesh / Controlled Flooding / DTN)"]
        T4["2.4 วิทยาการรหัสลับและความปลอดภัย<br>(Curve25519 / CTR / HMAC / AAD)"]
        T5["2.5 ระบบสารสนเทศภูมิศาสตร์<br>(OSM Offline / Haversine / Bearing)"]
        T6["2.6 มาตรฐานการแพทย์และการเอาชีวิตรอด<br>(AHA CPR 110bpm / Morse SOS / AQI)"]
        T7["2.7 การบริหารทรัพยากรและพลังงาน<br>(AMOLED Math / Throttling / LRU Cache)"]
        T8["2.8 การวิเคราะห์ระบบและช่องว่างงานวิจัย<br>(Zero-Hardware / All-in-One Tactical)"]
    end

    Theoretical_Foundations ==> System_Architecture["บทที่ 3: ระเบียบวิธีวิจัยและการออกแบบระบบ<br>(System Methodology & Architecture Design)"]
```

องค์ความรู้ทั้งหมดที่ได้สรุปไว้ในบทที่ 2 นี้ จะถูกนำไปใช้เป็นข้อกำหนดทางวิศวกรรม (Engineering Specifications) และพิมพ์เขียวในการออกแบบสถาปัตยกรรมระบบจริง ซึ่งจะกล่าวถึงในรายละเอียดเชิงปฏิบัติการและระเบียบวิธีวิจัยใน **บทที่ 3: ระเบียบวิธีวิจัยและการออกแบบระบบ (Research Methodology & System Architecture)** ต่อไป
