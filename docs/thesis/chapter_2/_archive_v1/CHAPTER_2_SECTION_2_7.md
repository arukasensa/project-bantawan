# 2.7 การประหยัดพลังงานและการจัดการทรัพยากรฮาร์ดแวร์บนสมาร์ตโฟน (Resource & Power Optimization)

ในสถานการณ์ภัยพิบัติหรือภาวะฉุกเฉิน ทรัพยากรที่มีค่าและจำกัดที่สุดของสมาร์ตโฟนคือพลังงานไฟฟ้าจากแบตเตอรี่ เนื่องจากโครงสร้างพื้นฐานด้านพลังงานไฟฟ้ามักถูกตัดขาด ผู้ประสบภัยอาจต้องดำรงชีพและรอคอยความช่วยเหลือเป็นเวลาหลายวัน การออกแบบสถาปัตยกรรมซอฟต์แวร์ระบบความปลอดภัยจึงจำเป็นต้องคำนึงถึงประสิทธิภาพการใช้พลังงาน (Energy Efficiency) และการบริหารจัดการทรัพยากรฮาร์ดแวร์อย่างเข้มงวด หัวข้อนี้อธิบายหลักการทางวิศวกรรมที่ระบบ BANTAWAN นำมาประยุกต์ใช้ในการลดอัตราการบริโภคพลังงาน การควบคุมเซ็นเซอร์ และการป้องกันการรั่วไหลของหน่วยความจำ

---

### 2.7.1 การประหยัดพลังงานจอแสดงผลบนแผงวงจร AMOLED (AMOLED Display Power Optimization)

#### (ก) นิยามและหลักการทำงาน
จอแสดงผลบนสมาร์ตโฟนจัดเป็นฮาร์ดแวร์ที่บริโภคพลังงานสูงสุดอันดับต้น ๆ ของตัวเครื่อง (คิดเป็นร้อยละ 30 ถึง 50 ของการใช้พลังงานรวมขณะหน้าจอเปิดทำงาน) [ต้องการอ้างอิง: แบบจำลองการบริโภคพลังงานของจอแสดงผล OLED และ LCD บนสมาร์ตโฟน 37] โดยในปัจจุบันเทคโนโลยีจอแสดงผลหลักแบ่งออกเป็น 2 ประเภท:

1. **จอแสดงผลคริสตัลเหลว (Liquid Crystal Display: LCD):** มีแผงไฟส่องสว่างด้านหลัง (Backlight Unit: BLU) เปล่งแสงสีขาวตลอดเวลา แล้วใช้ผลึกเหลวบิดเบนทิศทางเพื่อกั้นหรือปล่อยแสงผ่านฟิลเตอร์สี RGB แม้ว่าหน้าจอจะแสดงผลเป็นสีดำสนิท (RGB: 0, 0, 0) หลอดไฟส่องหลังก็ยังคงต้องเปิดสว่างเต็มที่ ทำให้การใช้พลังงานมีค่าคงที่และค่อนข้างสูง:
   $$P_{\text{LCD}} \approx P_{\text{backlight}} + P_{\text{logic}}$$

2. **จอแสดงผลไดโอดเปล่งแสงสารอินทรีย์เมทริกซ์แอกทิฟ (Active-Matrix Organic Light-Emitting Diode: AMOLED):** แต่ละซับพิกเซล (Red, Green, Blue Subpixels) ผลิตขึ้นจากสารกึ่งตัวนำสารอินทรีย์ที่สามารถเปล่งแสงได้ด้วยตัวเองเมื่อได้รับกระแสไฟฟ้ากระตุ้น (Electroluminescence) โดยไม่มีหลอดไฟส่องสว่างด้านหลัง เมื่อพิกเซลใดต้องการแสดงผลสีดำสนิท $(R=0, G=0, B=0)$ วงจรขับเคลื่อนจะตัดกระแสไฟฟ้าที่ไหลผ่านไดโอดพิกเซลนั้นโดยสมบูรณ์ ส่งผลให้พิกเซลไม่เปล่งแสงและใช้พลังงานไฟฟ้าเข้าใกล้ 0 มิลลิแอมป์ $(I_{\text{pixel}} \to 0\text{ mA})$

กำลังงานไฟฟ้ารวมของจอแสดงผล AMOLED ($P_{\text{AMOLED}}$) สามารถอธิบายผ่านแบบจำลองทางคณิตศาสตร์เชิงเส้นตรงตามระดับความสว่างของแต่ละซับพิกเซล [ต้องการอ้างอิง: แบบจำลองการบริโภคพลังงานของจอแสดงผล OLED และ LCD บนสมาร์ตโฟน 37]:

$$P_{\text{AMOLED}} = P_{\text{base}} + \sum_{i=1}^{N} \left( w_r \cdot R_i^{\gamma} + w_g \cdot G_i^{\gamma} + w_b \cdot B_i^{\gamma} \right)$$

โดยที่:
- $P_{\text{base}}$ คือ กำลังงานพื้นฐานที่เลี้ยงวงจรรวมควบคุมการแสดงผล (Display Driver IC)
- $N$ คือ จำนวนพิกเซลทั้งหมดบนหน้าจอ
- $R_i, G_i, B_i \in [0, 1]$ คือ ค่าความสว่างของซับพิกเซลสีแดง เขียว และน้ำเงิน ที่ตำแหน่งพิกเซล $i$
- $\gamma$ คือ ค่าการแก้ไขแกมมาของการแสดงผล (Display Gamma Correction ค่าทั่วไป $\approx 2.2$)
- $w_r, w_g, w_b$ คือ ค่าสัมประสิทธิ์การบริโภคพลังงานของไดโอดแต่ละสี (โดยทั่วไปไดโอดสีน้ำเงินจะมีแถบพลังงานกว้างที่สุดและกินไฟสูงสุด $w_b > w_g > w_r$)

จากการคำนวณทางทฤษฎี เมื่อหน้าจอเปลี่ยนจากธีมสีสว่าง (Light Theme: $R=G=B=1$) ไปเป็นธีมสีมืดแบบดำสนิท (True Black Theme: $R=G=B=0$) ค่าในเครื่องหมายรวมจะกลายเป็นศูนย์ทั้งหมด คงเหลือเฉพาะ $P_{\text{base}}$ ซึ่งสามารถประหยัดพลังงานหน้าจอลงได้ถึง 40% ถึง 63% ในระดับความสว่างปกติ

```mermaid
flowchart TD
    subgraph LCD_Architecture ["สถาปัตยกรรม LCD (Liquid Crystal Display)"]
        BL[หลอดไฟ Backlight ส่องสว่างตลอดเวลา\nกินกระแสไฟฟ้า 80 - 150 mA] --> LC[ชั้นผลึกเหลว Liquid Crystal\nบิดขวางแสงเพื่อสร้างสีดำ]
        LC --> ScreenLCD[หน้าจอแสดงผล\nสิ้นเปลืองพลังงานแม้ฉากหลังเป็นสีดำ]
    end

    subgraph AMOLED_Architecture ["สถาปัตยกรรม AMOLED (Active-Matrix OLED)"]
        SubRGB[ซับพิกเซลเปล่งแสงอิสระ RGB\nขับด้วยวงจร Thin-Film Transistor]
        SubRGB -->|สีดำสนิท RGB 0,0,0| OffPixel[ปิดวงจรกระแสไฟฟ้าสมบูรณ์\nกินกระแสไฟฟ้า 0 mA]
        SubRGB -->|สีอื่น ๆ| LightPixel[จ่ายกระแสไฟฟ้าตามระดับความสว่าง]
        OffPixel --> ScreenOLED[หน้าจอแสดงผล\nประหยัดพลังงานแบตเตอรี่สูงสุด 63%]
    end
```

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ระบบ BANTAWAN นำทฤษฎีการเปล่งแสงของจอ AMOLED มาประยุกต์ใช้ผ่านแนวทางการออกแบบส่วนต่อประสานผู้ใช้ทางยุทธวิธี (Tactical UI Engineering):
1. **จานสีมืดสนิททางยุทธวิธี (Tactical Dark Palette):** กำหนดค่าสีพื้นหลังหลักของทุกหน้าจอในระบบให้เป็นสีดำสนิทหรือเกือบสนิท เช่น `Colors.black` (`0xFF000000`), `Color(0xFF050510)`, และ `Color(0xFF0F0F23)` ในหน้าจอ `SurvivalToolsScreen` (`lib/features/survival/screens/survival_tools_screen.dart`), `NearbyChatScreen` (`lib/features/chat/screens/nearby_chat_screen.dart`), `SosScreen` (`lib/features/emergency/screens/sos_screen.dart`), และ `SafetyCheckScreen` (`lib/features/emergency/screens/safety_check_screen.dart`)
2. **การระงับการเปลี่ยนหน้าจอแบบเคลื่อนไหว (Zero-Animation Page Transition):** ใน `lib/main.dart` ระบบได้กำหนด `pageTransitionsTheme` ด้วยคลาสปรับแต่ง `_NoAnimationPageTransitionsBuilder()` บนทุกแพลตฟอร์ม เพื่อปิดแอนิเมชันการสไลด์หรือการเฟดข้ามหน้าจอทั้งหมด ช่วยลดรอบการเรนเดอร์ภาพ (Render Passes) ของ GPU ลดการใช้คำนวณที่อัตรา 60 ถึง 120 เฟรมต่อวินาที ซึ่งช่วยรักษาประจุไฟฟ้าของแบตเตอรี่ในสถานการณ์ฉุกเฉิน

#### (ค) ข้อดีและข้อจำกัด
- **ข้อดี:** ยืดระยะเวลาการเปิดหน้าจอ (Screen-On Time) ของสมาร์ตโฟนได้อย่างมากบนหน้าจอชนิด OLED/AMOLED ซึ่งเป็นมาตรฐานของสมาร์ตโฟนส่วนใหญ่ในปัจจุบัน นอกจากนี้ยังให้อัตราความเปรียบต่างสูงยิ่งยวด (Infinite Contrast Ratio) ช่วยลดอาการระคายเคืองตาและรักษาการปรับสายตาในความมืด (Night-adapted vision) ของผู้ประสบภัย
- **ข้อจำกัด:** บนสมาร์ตโฟนรุ่นราคาประหยัดที่ยังใช้แผงหน้าจอแบบ IPS LCD การใช้ธีมสีดำจะไม่ส่งผลต่อการประหยัดกระแสไฟฟ้าของหลอดไฟ Backlight แต่ยังคงมีข้อได้เปรียบในแง่ของการลดภาระประมวลผลกราฟิกและลดการสะท้อนของแสงจ้าในที่มืด

---

### 2.7.2 การบริหารจัดการพลังงานเซ็นเซอร์ (Adaptive Location Tracking & Sensor Throttling)

#### (ก) นิยามและหลักการทำงาน
เซ็นเซอร์ตรวจวัดตำแหน่งผ่านระบบดาวเทียมนำทางสากล (GNSS เช่น GPS, GLONASS, BeiDou, Galileo) และเซ็นเซอร์เข็มทิศดิจิทัลวัดสนามแม่เหล็กโลก (Magnetometer) เป็นอุปกรณ์ต่อพ่วงที่สิ้นเปลืองกระแสไฟฟ้าสูง:
- ชิปเซต GNSS กินกระแสไฟฟ้าระหว่าง 50 ถึง 150 mA ขณะค้นหาและล็อกสัญญาณดาวเทียม (Satellite Acquisition State)
- การดักฟังข้อมูลเซ็นเซอร์ความถี่สูงต่อเนื่อง (High-Frequency Event Streaming เช่น $> 50\text{ Hz}$) จะขัดจังหวะการทำงานของหน่วยประมวลผลแอปพลิเคชัน (Application Processor: AP) ส่งผลให้ซีพียูไม่สามารถเข้าสู่โหมดหลับลึก (Deep Sleep State / C-states) ได้ เกิดปัญหาแบตเตอรี่หมดอย่างรวดเร็ว (Battery Drain) [ต้องการอ้างอิง: การวิเคราะห์การบริโภคพลังงานของเซ็นเซอร์และโมดูลนำทางบนอุปกรณ์เคลื่อนที่ 38]

การควบคุมพลังงานเซ็นเซอร์ใช้วิธีการปรับอัตราการสุ่มข้อมูลแบบแปรผัน (Adaptive Sensor Throttling) และการกรองระยะทางขั้นต่ำ (Distance Filtering) เพื่อจำกัดจำนวนเหตุการณ์ที่ถูกส่งขึ้นมายังแอปพลิเคชัน

```mermaid
stateDiagram-v2
    [*] --> NormalState : ระดับแบตเตอรี่ >= 15%

    state NormalState {
        direction TB
        GPS_High : GPS ความแม่นยำสูง (High Accuracy)
        GPS_Filter : ตัวกรองระยะทาง 5 เมตร (DistanceFilter = 5m)
        Compass_Active : ตรวจจับเข็มทิศเฉพาะหน้าจอที่เปิดใช้งาน
    }

    NormalState --> CriticalLowBattery : แบตเตอรี่ < 15% (DeviceHealthService)
    
    state CriticalLowBattery {
        direction TB
        Notify_Alert : แจ้งเตือนด่วนผ่าน Local Notification
        Throttle_Beacon : ชะลออัตราการกระจายสัญญาณ Beacon
        Prevent_Spam : ธงป้องกันการแจ้งเตือนซ้ำ (_hasNotifiedLowBattery)
    }

    CriticalLowBattery --> NormalState : เสียบสายชาร์จ (แบตเตอรี่ >= 15%)
```

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ระบบ BANTAWAN มีการบริหารจัดการพลังงานของเซ็นเซอร์และสถานะอุปกรณ์ผ่าน 2 โมดูลหลัก:

1. **บริการตรวจวัดสุขภาพและสถานะอุปกรณ์ (`DeviceHealthService` ใน `lib/features/survival/services/device_health_service.dart`):**
   - ใช้งานแพ็กเกจ `battery_plus: ^7.0.0` ดักฟังสตรีม `_battery.onBatteryStateChanged` เพื่อตรวจสอบระดับแบตเตอรี่แบบเรียลไทม์
   - เมื่อระดับแบตเตอรี่ต่ำกว่าร้อยละ 15 (`level < 15`) ระบบจะสั่งยิงการแจ้งเตือนระดับสูงสุดผ่าน `flutter_local_notifications` ช่องทาง `device_health_channel` ด้วยข้อความแจ้งเตือน *"⚠️ แบตเตอรี่ต่ำ แบตเตอรี่เหลือน้อยกว่า 15% กรุณาชาร์จเพื่อความปลอดภัยในการใช้งาน SOS"*
   - ควบคุมการแจ้งเตือนด้วยธงบูลีน `_hasNotifiedLowBattery` เพื่อป้องกันปัญหาการแจ้งเตือนซ้ำซ้อน (Alert Spamming) และจะรีเซ็ตสถานะเมื่อระดับประจุกลับมาเกิน 15%
   - ดักฟังสตรีมสถานะ GPS ผ่าน `Geolocator.getServiceStatusStream()` เพื่อแจ้งเตือนผู้ใช้หากโมดูล GPS ถูกปิด (`_hasNotifiedGpsDisabled`)

2. **การปรับแต่งพารามิเตอร์ GPS และเข็มทิศ (`SurvivalToolsScreen` ใน `lib/features/survival/screens/survival_tools_screen.dart`):**
   - ปรับแต่ง `AndroidSettings` ของการดึงพิกัดตำแหน่ง:
     ```dart
     locationSettings: AndroidSettings(
       accuracy: LocationAccuracy.high, // ลดทอนจาก best เพื่อประหยัดแบตเตอรี่
       distanceFilter: 5,               // ส่งพิกัดใหม่เมื่อเคลื่อนที่เกิน 5 เมตรเท่านั้น
       forceLocationManager: true,      // บังคับใช้งาน LocationManager เสถียรภาพสูง
     )
     ```
   - การกำหนด `distanceFilter: 5` เมตร ช่วยให้โมดูล GPS ระงับการส่งพิกัดเมื่อผู้ประสบภัยหยุดนิ่งหรือติดอยู่ใต้ซากอาคาร ป้องกันการประมวลผลซ้ำซ้อนของ CPU
   - มีการตรวจสอบความพร้อมของชิปเซต Magnetometer ก่อนเริ่มต้นใช้งานผ่าน `FlutterCompass.events == null` หากอุปกรณ์ไม่รองรับหรือผู้ใช้ปฏิเสธสิทธิ์ (`permission == LocationPermission.denied`) ระบบจะระงับการทำงานของสตรีมทันที ไม่เปิดโพลลิงค้างไว้

#### (ค) ข้อดีและข้อจำกัด
- **ข้อดี:** ลดการใช้พลังงานของชิปเซต GPS และ CPU ได้อย่างมีนัยสำคัญ ป้องกันปัญหาเครื่องร้อนและแบตเตอรี่หมดก่อนเวลาอันควรในขณะที่ผู้ใช้เปิดหน้าจอค้างไว้
- **ข้อจำกัด:** การตั้งค่า `distanceFilter` 5 เมตร อาจทำให้เส้นทางบันทึกการเดินทาง (Breadcrumb Track) มีความละเอียดลดลงเมื่อเดินด้วยความเร็วต่ำมาก แต่ถือเป็นข้อแลกเปลี่ยนที่คุ้มค่าอย่างยิ่งในภาวะฉุกเฉิน

---

### 2.7.3 การจัดการวงจรชีวิตหน่วยความจำและการป้องกันการรั่วไหล (Memory Lifecycle & Leak Prevention)

#### (ก) นิยามและหลักการทำงาน
Dart Virtual Machine (Dart VM) จัดการหน่วยความจำผ่านระบบจัดเก็บขยะอัตโนมัติ (Generational Garbage Collection: GC) แบ่งออกเป็น New Generation (สเปซขนาดเล็กสำหรับอ็อบเจกต์ที่สร้างขึ้นชั่วคราวและถูกทำลายเร็ว) และ Old Generation (สเปซสำหรับอ็อบเจกต์ที่มีอายุยาวนาน) [ต้องการอ้างอิง: สถาปัตยกรรมการจัดการหน่วยความจำและการเก็บกวาดขยะใน Dart VM 39]

ในระบบสื่อสาร Ad-hoc Mesh และแอปพลิเคชันฉุกเฉิน ความเสี่ยงสูงสุดต่อเสถียรภาพของหน่วยความจำเกิดจาก 2 สาเหตุ:
1. **การรั่วไหลของการอ้างอิงสตรีม (Unclosed Stream Subscriptions):** เมื่อวิดเจ็ตหรือบริการเปิดรับฟังเหตุการณ์ (`StreamSubscription`) แต่ไม่ได้ทำการยกเลิก (`cancel()`) เมื่อหน้าจอถูกปิด อ็อบเจกต์หน้าจอและคลาสที่เกี่ยวข้องจะยังคงถูกถือครองการอ้างอิง (Retained References) ทำให้ GC ไม่สามารถกวาดคืนพื้นที่หน่วยความจำได้ ส่งผลให้หน่วยความจำรั่วไหลสะสม (Memory Leak)
2. **การเติบโตอย่างไร้ขีดจำกัดของคอลเลกชันในหน่วยความจำ (Unbounded Memory Collections):** ในการกระจายแพ็กเก็ตแบบ Controlled Flooding แอปพลิเคชันต้องจำรหัสข้อความที่เคยส่งต่อแล้วเพื่อป้องกันการวนลูป หากจัดเก็บลงใน `List` หรือ `Map` ธรรมดา ขนาดของคอลเลกชันจะโตขึ้นตามจำนวนแพ็กเก็ตที่ได้รับ ($O(N)$ Memory Footprint) จนอาจนำไปสู่วิกฤตหน่วยความจำไม่เพียงพอ และระบบปฏิบัติการ Android จะส่งคำสั่ง Low Memory Killer (OOM Kill) บังคับปิดแอปพลิเคชัน

ทางออกทางวิศวกรรมคือการนำโครงสร้างข้อมูลแบบ **แคชที่มีขอบเขตจำกัดตามการเข้าถึงล่าสุด (Bounded Least Recently Used Cache: LRU Cache)** ร่วมกับ **อายุขัยของข้อมูล (Time-To-Live: TTL)** มาประยุกต์ใช้ [ต้องการอ้างอิง: การออกแบบโครงสร้างข้อมูล Bounded LRU Cache ในระบบเครือข่ายไร้สาย 40]

```mermaid
classDiagram
    class LruMessageIdCache {
        -int _maxEntries = 1000
        -Duration _ttl = 15 นาที
        -Map~String, DateTime~ _cache
        +bool contains(String id)
        +void add(String id)
        -void _cleanExpired()
        +void clear()
    }

    class LruNonceCache {
        -int _maxEntries = 2000
        -Duration _ttl = 15 นาที
        -Map~String, DateTime~ _cache
        +bool contains(String nonce)
        +void add(String nonce)
        -void _cleanExpired()
    }

    LruMessageIdCache --> "ควบคุมเพดานหน่วยความจำ" NearbyService : ตรวจจับแพ็กเก็ตซ้ำใน Mesh
    LruNonceCache --> "ควบคุมเพดานหน่วยความจำ" CryptoMeshService : ป้องกัน Replay Attack
```

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ระบบ BANTAWAN ออกแบบการจัดการวงจรชีวิตหน่วยความจำในระดับโครงสร้างข้อมูลและสถาปัตยกรรมแอปพลิเคชัน ดังนี้:

1. **โครงสร้างข้อมูล `LruMessageIdCache` (`lib/features/chat/services/nearby_service.dart`):**
   - มีการจำกัดความจุสูงสุดอย่างเข้มงวด `_maxEntries = 1000` รายการ และตั้งค่าอายุใช้งาน `_ttl = Duration(minutes: 15)`
   - เมื่อมีการเรียกเมธอด `add(id)` ระบบจะทำความสะอาดข้อมูลหมดอายุก่อน (`_cleanExpired()`) หากขนาดของแคชแตะเพดาน 1,000 รายการ ระบบจะขับระเบียนที่เก่าที่สุดออกทันทีผ่าน `_cache.remove(_cache.keys.first)` (FIFO/LRU Eviction)
   - การันตีว่าหน่วยความจำของ Mesh Router จะมีขอบเขตจำกัดคงที่ ($O(1)$ Bounded Memory) ไม่ว่าระบบจะทำงานติดต่อกันเป็นเวลานานหลายวันหรือได้รับแพ็กเก็ตนับแสนรายการ

2. **โครงสร้างข้อมูล `LruNonceCache` (`lib/features/chat/services/crypto_mesh_service.dart`):**
   - ใช้หลักการเดียวกันในการเก็บค่า Nonce สุ่มทางวิทยาการรหัสลับ เพื่อตรวจจับ Replay Attack โดยกำหนดเพดานขนาด 2,000 รายการ และอายุ TTL 15 นาที

3. **การปลดปล่อยทรัพยากรสตรีมและไทเมอร์ (Explicit Stream & Resource Disposal):**
   - ในทุกคลาสที่มีการสร้างสตรีม เช่น `DeviceHealthService` จะมีการเรียกคำสั่งปิดสตรีมในเมธอด `dispose()` เสมอ:
     ```dart
     @override
     void dispose() {
       _batterySubscription?.cancel();
       _gpsSubscription?.cancel();
       super.dispose();
     }
     ```
   - ในหน้าจอ `SurvivalToolsScreen` มีการเรียก `_scanController.dispose()`, `_locationSubscription?.cancel()`, และ `_compassSubscription?.cancel()` ทันทีเมื่อผู้ใช้ออกจากหน้าจอ ป้องกันการเกิด Orphan Listeners

4. **การลงทะเบียนบริการแบบ Singleton ด้วย `ChangeNotifierProvider.value` (`lib/main.dart`):**
   - บริการที่เป็นแกนกลางของระบบ เช่น `NearbyService`, `EmergencyToolService`, `DeviceHealthService`, และ `MapOfflineService` ถูกสร้างเป็น Singleton Object
   - ในการผูกเข้ากับ Widget Tree ผ่าน `MultiProvider` ระบบเลือกใช้ตัวสร้างแบบ `ChangeNotifierProvider.value(value: ...)` แทนตัวสร้าง `create: (_) => ...` เพื่อป้องกันไม่ให้ Flutter Framework สั่งทำลายหรือเรียก `dispose()` ต่ออ็อบเจกต์บริการร่วมเหล่านี้โดยไม่ได้ตั้งใจเมื่อโครงสร้าง Widget มีการ Rebuild ช่วยรักษาการทำงานของสตรีมและสถานะเครือข่ายให้ทำงานต่อเนื่องตลอดเวลา

---

### รายการเอกสารอ้างอิงที่ต้องการ (Section 2.7)

| ลำดับอ้างอิง | คำค้น / รายละเอียดเอกสารทางวิชาการที่ต้องการ | บริบทที่นำมาใช้อ้างอิงในเนื้อหา |
| :---: | :--- | :--- |
| **[37]** | Dong, M. and Zhong, L., "Power Modeling and Optimization for OLED Displays on Mobile Devices," *IEEE Transactions on Mobile Computing*, vol. 11, no. 9, pp. 1587–1599, Sept. 2012. | แบบจำลองทางคณิตศาสตร์ของการบริโภคพลังงานตามระดับสีซับพิกเซลบนจอแสดงผล OLED/AMOLED เทียบกับ LCD |
| **[38]** | Carroll, A. and Heiser, G., "An Analysis of Power Consumption in a Smartphone," in *Proc. of the 2010 USENIX Annual Technical Conference (USENIX ATC)*, Boston, MA, 2010, pp. 21–34. | การวิเคราะห์ภาระการใช้พลังงานของชิปเซต GPS/GNSS และเทคนิคการควบคุมเซ็นเซอร์บนอุปกรณ์พกพา |
| **[39]** | Google Dart Team, "Dart VM Memory Management and Generational Garbage Collection Specification," Dart SDK Technical Documentation, 2023. [Online]. Available: https://dart.dev/overview | สถาปัตยกรรมการจัดการหน่วยความจำ การจัดสรร New/Old Generation และการเก็บกวาดขยะใน Dart VM |
| **[40]** | Tanenbaum, A. S. and Wetherall, D. J., *Computer Networks*, 5th ed. Boston: Pearson, 2011, pp. 430–435. (Bounded Cache Eviction and Memory Safety in Mobile Wireless Networks) | การออกแบบโครงสร้างข้อมูล Bounded Cache และนโยบาย Least Recently Used (LRU) ร่วมกับ TTL เพื่อความปลอดภัยของหน่วยความจำ |
