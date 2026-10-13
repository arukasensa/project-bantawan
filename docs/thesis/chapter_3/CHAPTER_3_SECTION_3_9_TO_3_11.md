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
      recipientCallsign TEXT NOT NULL DEFAULT '',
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
