# บทที่ 2 ทฤษฎีและงานวิจัยที่เกี่ยวข้อง
## 2.7 การประหยัดพลังงานและการจัดการทรัพยากรฮาร์ดแวร์บนสมาร์ตโฟน (Resource & Power Optimization)

ในสถานการณ์ภัยพิบัติหรือภาวะฉุกเฉิน ทรัพยากรที่มีค่าและจำกัดที่สุดของสมาร์ตโฟนคือพลังงานไฟฟ้าจากแบตเตอรี่ เนื่องจากโครงสร้างพื้นฐานด้านพลังงานไฟฟ้ามักถูกตัดขาด ผู้ประสบภัยอาจต้องดำรงชีพและรอคอยความช่วยเหลือเป็นเวลาหลายวัน การออกแบบสถาปัตยกรรมซอฟต์แวร์ระบบความปลอดภัยจึงจำเป็นต้องคำนึงถึงประสิทธิภาพการใช้พลังงาน (Energy Efficiency) และการบริหารจัดการทรัพยากรฮาร์ดแวร์อย่างเข้มงวด หัวข้อนี้อธิบายหลักการทางวิศวกรรมที่ระบบ BANTAWAN นำมาประยุกต์ใช้ในการลดอัตราการบริโภคพลังงาน การควบคุมเซ็นเซอร์ และการป้องกันการรั่วไหลของหน่วยความจำ

---

### 2.7.1 การประหยัดพลังงานจอแสดงผลบนแผงวงจร AMOLED (AMOLED Display Power Optimization)

#### (ก) นิยามและหลักการทำงาน
จอแสดงผลบนสมาร์ตโฟนจัดเป็นฮาร์ดแวร์ที่บริโภคพลังงานสูงสุดอันดับต้น ๆ ของตัวเครื่อง (คิดเป็นร้อยละ 30 ถึง 50 ของการใช้พลังงานรวมขณะหน้าจอเปิดทำงาน) [ต้องการอ้างอิง: Power Modeling and Optimization for OLED Displays on Mobile Devices] โดยในปัจจุบันเทคโนโลยีจอแสดงผลหลักที่ใช้งานบนอุปกรณ์เคลื่อนที่แบ่งออกเป็น 2 สถาปัตยกรรมหลัก:

1. **จอแสดงผลคริสตัลเหลว (Liquid Crystal Display: LCD):** ใช้แผงไฟส่องสว่างด้านหลัง (Backlight Unit: BLU) เปล่งแสงสีขาวอยู่ตลอดเวลาทั่วทั้งหน้าจอ แล้วอาศัยการบิดตัวของผลึกเหลวเพื่อกั้นหรือปล่อยให้แสงทะลุผ่านฟิลเตอร์สี แม้ว่าหน้าจอจะแสดงภาพพื้นหลังเป็นสีดำสนิท หลอดไฟส่องหลังก็ยังคงต้องเปิดทำงานสว่างเต็มที่เพื่อเลี้ยงระบบ ส่งผลให้อัตราการสิ้นเปลืองพลังงานไฟฟ้าของจอ LCD มีค่าคงที่และอยู่ในระดับสูงตลอดเวลา ไม่ว่าจะแสดงผลโทนสีสว่างหรือโทนสีมืดก็ตาม
2. **จอแสดงผลไดโอดเปล่งแสงสารอินทรีย์เมทริกซ์แอกทิฟ (Active-Matrix OLED / AMOLED):** เม็ดพิกเซลย่อย (Sub-pixels) แต่ละเม็ดผลิตจากสารกึ่งตัวนำอินทรีย์ที่เปล่งแสงได้ด้วยตัวเองเมื่อได้รับกระแสไฟฟ้ากระตุ้น โดยไม่มีการใช้แผงไฟส่องสว่างด้านหลัง จุดเด่นสำคัญคือเมื่อพิกเซลใดต้องการแสดงผลเป็นสีดำสนิท วงจรควบคุมจะตัดการจ่ายกระแสไฟฟ้าไปยังเม็ดพิกเซลนั้นโดยสมบูรณ์ ส่งผลให้พิกเซลดับสนิทและไม่กินพลังงานไฟฟ้าจากแบตเตอรี่เลย

ด้วยคุณสมบัติดังกล่าว การบริโภคพลังงานรวมของจอ AMOLED จึงแปรผันตรงกับจำนวนพิกเซลที่สว่างและระดับความเข้มของแสงในแต่ละพิกเซล หากระบบแสดงผลส่วนติดต่อผู้ใช้ด้วยธีมสีสว่าง เม็ดพิกเซลนับล้านจะต้องส่องสว่างพร้อมกัน ทำให้สิ้นเปลืองพลังงานไฟฟ้าอย่างมาก ในทางตรงกันข้าม หากเปลี่ยนมาใช้ธีมสีมืดสนิท (Pure Black) เม็ดพิกเซลส่วนใหญ่บนหน้าจอจะถูกปิดการทำงาน คงเหลือเพียงกระแสไฟฟ้าพื้นฐานสำหรับเลี้ยงวงจรควบคุมการแสดงผล (Display Driver IC) เท่านั้น ซึ่งผลการศึกษาพบว่าสามารถลดอัตราการบริโภคพลังงานของหน้าจอลงได้ถึงร้อยละ 40 ถึง 63 ในระดับความสว่างปกติ

```mermaid
flowchart TD
    subgraph LCD_Architecture ["สถาปัตยกรรม LCD (Liquid Crystal Display)"]
        BL[หลอดไฟ Backlight ส่องสว่างตลอดเวลา\nกินกระแสไฟฟ้า 80 - 150 mA] --> LC[ชั้นผลึกเหลว Liquid Crystal\nบิดขวางแสงเพื่อสร้างสีดำ]
        LC --> ScreenLCD[หน้าจอแสดงผล\nสิ้นเปลืองพลังงานแม้ฉากหลังเป็นสีดำ]
    end

    subgraph AMOLED_Architecture ["สถาปัตยกรรม AMOLED (Active-Matrix OLED)"]
        SubRGB[ซับพิกเซลเปล่งแสงอิสระ RGB\nขับด้วยวงจร Thin-Film Transistor]
        SubRGB -->|สีดำสนิท RGB 0,0,0| OffPixel[ปิดวงจรกระแสไฟฟ้าพิกเซล\nกินกระแสไฟฟ้าเข้าใกล้ 0 mA]
        SubRGB -->|สีอื่น ๆ| LightPixel[จ่ายกระแสไฟฟ้าตามระดับความสว่าง]
        OffPixel --> ScreenOLED[หน้าจอแสดงผล\nลดการใช้พลังงานแบตเตอรี่สูงสุด 63%]
    end
```
<div align="center"><b>รูปที่ 2.22: การเปรียบเทียบสถาปัตยกรรมการใช้พลังงานระหว่างจอแสดงผล LCD และ AMOLED</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ระบบ BANTAWAN นำทฤษฎีการเปล่งแสงของจอ AMOLED มาประยุกต์ใช้ผ่านแนวทางการออกแบบส่วนต่อประสานผู้ใช้ทางยุทธวิธี (Tactical UI Engineering):
1. **จานสีมืดสนิททางยุทธวิธี (Tactical Dark Palette):** กำหนดค่าสีพื้นหลังหลักของทุกหน้าจอในระบบให้เป็นสีดำสนิทหรือเกือบสนิท เช่น `Colors.black` (`0xFF000000`), `Color(0xFF050510)`, และ `Color(0xFF0F0F23)` ในหน้าจอ `SurvivalToolsScreen`, `NearbyChatScreen`, `SosScreen`, และ `SafetyCheckScreen`
2. **การระงับการเปลี่ยนหน้าจอแบบเคลื่อนไหว (Zero-Animation Page Transition):** กำหนด `pageTransitionsTheme` ด้วย `_NoAnimationPageTransitionsBuilder()` บนทุกแพลตฟอร์ม เพื่อปิดแอนิเมชันการสไลด์หรือการเฟดข้ามหน้าจอทั้งหมด ช่วยลดรอบการเรนเดอร์ภาพของ GPU ที่อัตรา 60 ถึง 120 เฟรมต่อวินาที ช่วยรักษาประจุไฟฟ้าของแบตเตอรี่ในสถานการณ์ฉุกเฉิน

---

### 2.7.2 การบริหารจัดการพลังงานเซ็นเซอร์ (Adaptive Location Tracking & Sensor Throttling)

#### (ก) นิยามและหลักการทำงาน
เซ็นเซอร์ตรวจวัดตำแหน่งผ่านดาวเทียม (GNSS เช่น GPS) และเซ็นเซอร์เข็มทิศดิจิทัลวัดสนามแม่เหล็กโลก (Magnetometer) เป็นอุปกรณ์ต่อพ่วงที่สิ้นเปลืองกระแสไฟฟ้าสูง:
* ชิปเซ็ต GNSS กินกระแสไฟฟ้าระหว่าง 50 ถึง 150 mA ขณะค้นหาและล็อกสัญญาณดาวเทียม
* การอ่านค่าเซ็นเซอร์ความถี่สูงต่อเนื่อง (High-Frequency Event Streaming เช่น $> 50\text{ Hz}$) จะขัดจังหวะการทำงานของ CPU ส่งผลให้ CPU ไม่สามารถเข้าสู่โหมดหลับลึก (Deep Sleep State) ได้ เกิดปัญหาแบตเตอรี่หมดอย่างรวดเร็ว [ต้องการอ้างอิง: An Analysis of Power Consumption in a Smartphone]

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
<div align="center"><b>รูปที่ 2.23: แผนภาพสถานะการควบคุมพลังงานเซ็นเซอร์แบบปรับตัวตามระดับแบตเตอรี่ (Adaptive Sensor Throttling)</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ระบบ BANTAWAN บริหารจัดการพลังงานของเซ็นเซอร์และสถานะอุปกรณ์ผ่าน 2 โมดูลหลัก:
1. **บริการตรวจวัดสุขภาพและสถานะอุปกรณ์ (`DeviceHealthService`):**
   * ดักฟังสตรีมระดับแบตเตอรี่ผ่าน `battery_plus` แบบเรียลไทม์ เมื่อแบตเตอรี่ต่ำกว่าร้อยละ 15 (`level < 15`) ระบบจะสั่งส่งการแจ้งเตือนด่วนผ่าน `NotificationService`
   * ควบคุมการแจ้งเตือนด้วยธงบูลีน `_hasNotifiedLowBattery` เพื่อป้องกันปัญหาการแจ้งเตือนซ้ำซ้อน และรีเซ็ตเมื่อประจุกลับมาเกิน 15%
   * ดักฟังสตรีมสถานะ GPS ผ่าน `Geolocator.getServiceStatusStream()` เพื่อแจ้งเตือนหากโมดูล GPS ถูกปิด
2. **การปรับแต่งพารามิเตอร์ GPS และเข็มทิศ (`SurvivalToolsScreen`):**
   * กำหนด `accuracy: LocationAccuracy.high` (ลดทอนจาก `best` เพื่อประหยัดพลังงาน) และกำหนด `distanceFilter: 5` เมตร เพื่อให้โมดูล GPS ระงับการส่งพิกัดเมื่อผู้ประสบภัยหยุดนิ่ง ป้องกันการประมวลผลซ้ำซ้อนของ CPU
   * ตรวจสอบความพร้อมของ Magnetometer ก่อนเริ่มต้นใช้งาน หากอุปกรณ์ไม่รองรับหรือผู้ใช้ปฏิเสธสิทธิ์ ระบบจะระงับการทำงานของสตรีมทันที ไม่เปิดโพลลิงค้างไว้

---

### 2.7.3 การจัดการวงจรชีวิตหน่วยความจำและการป้องกันการรั่วไหล (Memory Lifecycle & Leak Prevention)

#### (ก) นิยามและหลักการทำงาน
Dart VM จัดการหน่วยความจำผ่านระบบจัดเก็บขยะอัตโนมัติ (Generational Garbage Collection: GC) แบ่งออกเป็น New Generation และ Old Generation [ต้องการอ้างอิง: Dart VM Memory Management and Generational Garbage Collection Specification]

ในระบบสื่อสาร Ad-hoc Mesh ความเสี่ยงสูงสุดต่อเสถียรภาพของหน่วยความจำเกิดจาก 2 สาเหตุ:
1. **การรั่วไหลของสตรีม (Unclosed Stream Subscriptions):** เมื่อเปิดรับฟังเหตุการณ์ (`StreamSubscription`) แต่ไม่ได้ยกเลิก (`cancel()`) เมื่อปิดหน้าจอ ออบเจกต์จะถูกถือครองการอ้างอิงค้างไว้ ทำให้ GC ไม่สามารถกวาดคืนพื้นที่หน่วยความจำได้ ส่งผลให้เกิด Memory Leak
2. **การเติบโตอย่างไร้ขีดจำกัดของข้อมูลในหน่วยความจำ (Unbounded Memory Collections):** ในการกระจายแพ็กเก็ตแบบ Controlled Flooding แอปพลิเคชันต้องจำรหัสข้อความที่เคยส่งต่อแล้ว หากจัดเก็บในคอลเลกชันธรรมดา ขนาดจะโตขึ้นตามจำนวนแพ็กเก็ต ($O(N)$) จนระบบปฏิบัติการ Android อาจส่งคำสั่ง Low Memory Killer (OOM Kill) บังคับปิดแอปพลิเคชัน

ทางออกทางวิศวกรรมคือการนำโครงสร้างข้อมูลแบบ **แคชจำกัดขนาดตามการเข้าถึงล่าสุด (Bounded Least Recently Used Cache: LRU Cache)** ร่วมกับ **อายุขัยของข้อมูล (Time-To-Live: TTL)** มาประยุกต์ใช้ [ต้องการอ้างอิง: Bounded Cache Eviction and Memory Safety in Mobile Wireless Networks]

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
<div align="center"><b>รูปที่ 2.24: ผังคลาสของโครงสร้างข้อมูล Bounded LRU Cache สำหรับควบคุมเพดานหน่วยความจำ</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
1. **โครงสร้างข้อมูล `LruMessageIdCache` ใน `NearbyService`:** จำกัดความจุสูงสุด `_maxEntries = 1000` รายการ และตั้งค่าอายุใช้งาน `_ttl = Duration(minutes: 15)` มีการขับระเบียนที่เก่าที่สุดออกทันที (FIFO/LRU Eviction) เมื่อแตะเพดาน ทำให้หน่วยความจำมีขนาดจำกัดคงที่ ($O(1)$ Memory Bound) ตลอดเวลา
2. **โครงสร้างข้อมูล `LruNonceCache` ใน `CryptoMeshService`:** เก็บค่า Nonce ทางวิทยาการรหัสลับ กำหนดเพดานขนาด 2,000 รายการ และอายุ TTL 15 นาที
3. **การปลดปล่อยทรัพยากรสตรีมและไทเมอร์:** ทุกคลาสที่มีการสร้างสตรีม (เช่น `DeviceHealthService` และ `SurvivalToolsScreen`) มีการเรียกคำสั่งปิดสตรีม (`cancel()`) และ `dispose()` ทันทีเมื่อผู้ใช้ออกจากหน้าจอ ป้องกันการเกิด Orphan Listeners
4. **การลงทะเบียนบริการ Singleton ด้วย `ChangeNotifierProvider.value` ใน `main.dart`:** บริการแกนกลาง (`NearbyService`, `EmergencyToolService`, `DeviceHealthService`, `MapOfflineService`) ถูกสร้างเป็น Singleton Object และลงทะเบียนด้วย `.value` เพื่อป้องกันไม่ให้ Flutter Framework สั่ง `dispose()` เมื่อ Widget Tree ถูก Rebuild ช่วยรักษาการทำงานของบริการเครือข่ายและ WakeLock ให้ต่อเนื่องตลอดเวลา

---

### ตารางรายการเอกสารอ้างอิงที่ต้องสืบค้นเพิ่มเติมสำหรับหัวข้อ 2.7

<div align="center"><b>ตารางที่ 2.9: รายการเอกสารอ้างอิงทางวิชาการที่ต้องสืบค้นสำหรับหัวข้อ 2.7</b></div>

| ลำดับ | ข้อความที่ใช้อ้างอิงในเนื้อหา | คำค้น / หัวข้อสำหรับสืบค้น (Search Query) | ประเภทแหล่งข้อมูลที่แนะนำ |
|:---:|:---|:---|:---|
| **[36]** | แบบจำลองการบริโภคพลังงานของจอแสดงผล OLED และ LCD บนอุปกรณ์เคลื่อนที่ | `Power Modeling and Optimization for OLED Displays on Mobile Devices` | วารสารวิชาการด้านการประมวลผลบนมือถือ (IEEE Transactions on Mobile Computing) |
| **[37]** | การวิเคราะห์การบริโภคพลังงานของเซ็นเซอร์และโมดูลนำทาง GPS บนสมาร์ตโฟน | `An Analysis of Power Consumption in a Smartphone` | การประชุมวิชาการระบบคอมพิวเตอร์ (USENIX ATC) |
| **[38]** | สถาปัตยกรรมการจัดการหน่วยความจำและการเก็บขยะใน Dart VM | `Dart VM Memory Management and Generational Garbage Collection Specification` | เอกสารทางเทคนิค Dart SDK Overview หรือการประชุม ACM VEE |
| **[39]** | การออกแบบโครงสร้างข้อมูล Bounded LRU Cache ในระบบเครือข่ายไร้สาย | `Bounded Cache Eviction and Memory Safety in Mobile Wireless Networks` | ตำราวิศวกรรมเครือข่ายคอมพิวเตอร์ (Computer Networks by Tanenbaum) |

---
