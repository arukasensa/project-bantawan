# ภาคผนวก (Appendices)
## ระบบสนับสนุนความปลอดภัยส่วนบุคคลและสื่อสารฉุกเฉินบนสมาร์ตโฟน (Project BANTAWAN)

---

## ภาคผนวก ก
### การเตรียมการสภาพแวดล้อมและการติดตั้งไลบรารี (Environment Setup & Dependencies)

#### ก.1 ความต้องการขั้นต่ำของระบบและเครื่องมือพัฒนา
* **ชุดพัฒนาซอฟต์แวร์:** Flutter SDK เวอร์ชัน 3.24.x ขึ้นไป และ Dart SDK เวอร์ชัน 3.5.x
* **สภาพแวดล้อมระบบปฏิบัติการ:** Android OS ขั้นต่ำ API Level 21 (Android 5.0 Lollipop) และคอมไพล์ที่เป้าหมาย API Level 36 (Android 16)
* **โปรแกรมแก้ไขโค้ด:** Visual Studio Code หรือ Android Studio

#### ก.2 การกำหนดค่าไลบรารีในไฟล์ `pubspec.yaml`
```yaml
name: flutter1
description: "BANTAWAN - Personal Safety Support & Tactical Mesh"
publish_to: "none"
version: 1.0.0+1

environment:
  sdk: ">=3.5.0 <4.0.0"

dependencies:
  flutter:
    sdk: flutter
  nearby_connections: ^4.1.3
  flutter_map: ^7.0.2
  latlong2: ^0.9.1
  sqflite: ^2.4.1
  flutter_secure_storage: ^9.2.2
  geolocator: ^13.0.1
  sensors_plus: ^6.1.1
  provider: ^6.1.2
  shared_preferences: ^2.3.2
  url_launcher: ^6.3.0
  torch_light: ^1.1.0
  audioplayers: ^6.0.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0
```

#### ก.3 การกำหนดสิทธิ์การเข้าถึงในไฟล์ `android/app/src/main/AndroidManifest.xml`
```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- สิทธิ์สำหรับสัญญาณบลูทูธและ Nearby Connections -->
    <uses-permission android:name="android.permission.BLUETOOTH" android:maxSdkVersion="30" />
    <uses-permission android:name="android.permission.BLUETOOTH_ADMIN" android:maxSdkVersion="30" />
    <uses-permission android:name="android.permission.BLUETOOTH_SCAN" android:usesPermissionFlags="neverForLocation" />
    <uses-permission android:name="android.permission.BLUETOOTH_ADVERTISE" />
    <uses-permission android:name="android.permission.BLUETOOTH_CONNECT" />

    <!-- สิทธิ์สำหรับ Wi-Fi Direct และการเชื่อมต่อเครือข่ายระดับอุปกรณ์ -->
    <uses-permission android:name="android.permission.ACCESS_WIFI_STATE" />
    <uses-permission android:name="android.permission.CHANGE_WIFI_STATE" />
    <uses-permission android:name="android.permission.NEARBY_WIFI_DEVICES" />

    <!-- สิทธิ์สำหรับพิกัดตำแหน่ง GNSS -->
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />

    <!-- สิทธิ์สำหรับฮาร์ดแวร์ช่วยชีวิต (ไฟฉายฉุกเฉินและการสั่น) -->
    <uses-permission android:name="android.permission.CAMERA" />
    <uses-permission android:name="android.permission.VIBRATE" />
    <uses-permission android:name="android.permission.WAKE_LOCK" />
</manifest>
```

---

## ภาคผนวก ข
### แบบฟอร์มการบันทึกผลการทดลองภาคสนาม (Field Experiment Data Sheets)

#### ข.1 แบบฟอร์มบันทึกการส่งผ่านข้อมูลหลายทอด ($A \rightarrow B \rightarrow C$)
* **วันที่ทดสอบ:** .................................................... **เวลา:** ....................................................
* **สถานที่ทดสอบ:** .................................................... **สภาพอากาศ:** ............................................
* **รุ่นอุปกรณ์ที่ใช้:** โหนด A: .................... โหนด B: .................... โหนด C: ....................

| ลำดับที่ | สภาพแวดล้อม (LOS/NLOS) | ระยะห่าง (ม.) | เวลาที่ส่ง (วินาที) | เวลาที่รับสำเร็จ (วินาที) | ผลลัพธ์ (สำเร็จ/ไม่สำเร็จ) | ได้รับ ACK (ใช่/ไม่ใช่) |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| 1 | LOS | 5 | | | | |
| 2 | LOS | 10 | | | | |
| 3 | LOS | 15 | | | | |
| 4 | LOS | 20 | | | | |
| 5 | NLOS | 5 | | | | |
| 6 | NLOS | 10 | | | | |
| 7 | NLOS | 15 | | | | |

#### ข.2 แบบฟอร์มบันทึกการทดสอบระบบพาหะข้อมูล (Data Mule Traversal)
* **เส้นทางการเคลื่อนที่:** จากพิกัด ........................................ ไปยังพิกัด ........................................
* **พาหนะ/วิธีการเคลื่อนที่:** ( ) เดินเท้า  ( ) วิ่ง  ( ) รถจักรยานยนต์  ( ) รถยนต์

| รอบที่ | ระยะทาง (เมตร) | เวลารับซอง (A->B) | เวลาส่งมอบ (B->C) | เวลารวม (นาที) | สถานะส่งมอบ | Anti-Packet Vaccine ลบสำเร็จ |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| 1 | 100 | | | | สำเร็จ / ไม่สำเร็จ | ใช่ / ไม่ใช่ |
| 2 | 200 | | | | สำเร็จ / ไม่สำเร็จ | ใช่ / ไม่ใช่ |
| 3 | 300 | | | | สำเร็จ / ไม่สำเร็จ | ใช่ / ไม่ใช่ |

---

## ภาคผนวก ค
### ซอร์สโค้ดส่วนสำคัญของระบบ (Core Source Code)

#### ค.1 โค้ดกลไกการส่งต่อและ Reverse Path ใน `nearby_service.dart`
```dart
// ------------------------------------------------------------------
// 🧭 บันทึก Reverse Path Routing Table สำหรับ Unicast ACK
// ------------------------------------------------------------------
_reversePathTable[msg.id] = endpointId;
final existingSender = discoveredMeshPeers[msg.senderId];
final bool hasDirectSenderLink = existingSender != null &&
    existingSender.directEndpoint != null &&
    connectedDevices.containsKey(existingSender.directEndpoint);
if (!hasDirectSenderLink || !msg.isRelayed) {
  _reversePathTable[msg.senderId] = endpointId;
}
if (_reversePathTable.length > 2000) {
  _reversePathTable.remove(_reversePathTable.keys.first);
}

// ------------------------------------------------------------------
// 📬 การส่งต่อแพ็กเก็ต ACK ย้อนกลับแบบ Unicast Direct
// ------------------------------------------------------------------
if (msg.isAck && msg.ackMessageId != null) {
  final targetIndex = messages.indexWhere((m) => m.id == msg.ackMessageId);
  if (targetIndex != -1) {
    final old = messages[targetIndex];
    final newStatus = msg.ackType == 'READ' ? 'READ' : 'DELIVERED';
    if (old.status != 'READ') {
      messages[targetIndex] = old.copyWith(status: newStatus);
      ChatDatabaseHelper.instance.updateMessageStatus(old.id, newStatus);
      notifyListeners();
    }
  }

  if (msg.ttl > 1) {
    final relayedAck = msg.copyWith(ttl: msg.ttl - 1, isRelayed: true);
    final ackBytes = utf8.encode(jsonEncode(relayedAck.toJson()));
    final targetEndpoint = _reversePathTable[msg.ackMessageId] ?? _reversePathTable[msg.recipientId];

    if (targetEndpoint != null && connectedDevices.containsKey(targetEndpoint) && targetEndpoint != endpointId) {
      await Nearby().sendBytesPayload(targetEndpoint, ackBytes);
    }
  }
}
```

#### ค.2 โค้ดเอนจินการเข้ารหัส E2EE V5 ใน `crypto_mesh_service.dart`
```dart
// ------------------------------------------------------------------
// 🔐 สังเคราะห์ Shared Secret และสกัดกุญแจสองบทบาทด้วย HKDF-SHA256
// ------------------------------------------------------------------
final sharedSecret = x25519(ephemeralPriv, recipientPubKey);
final keyMaterial = hkdfSha256(
  ikm: sharedSecret,
  info: utf8.encode('BantawanE2EE_V5_AES256CTR_HMACSHA256::$senderId::$recipientId'),
  length: 64,
);
final aesKey  = keyMaterial.sublist(0, 32);  // 256-bit AES Encryption Key
final hmacKey = keyMaterial.sublist(32, 64); // 256-bit HMAC Authentication Key

// สุ่ม 12-byte Nonce และเติมข้อมูล 64-byte Block Padding
final iv = List<int>.generate(12, (_) => _secureRandom.nextInt(256));
final plainBytes = utf8.encode(plainText);
final paddedBytes = _padToBlockSize(plainBytes, 64);

// เข้ารหัสด้วยโมดูลภาษา Dart ตามมาตรฐาน AES-256-CTR (FIPS 197 / NIST SP 800-38A)
final cipherBytes = _aes256CtrEncrypt(aesKey, iv, paddedBytes);
```

---

## ภาคผนวก ง
### คู่มือการติดตั้งและใช้งานระบบ BANTAWAN (User Manual)

#### ง.1 การติดตั้งแอปพลิเคชัน
1. ติดตั้งไฟล์แพ็กเกจ `app-release.apk` ลงในสมาร์ตโฟนระบบปฏิบัติการ Android 5.0 ขึ้นไป
2. เมื่อเปิดใช้งานแอปพลิเคชันครั้งแรก ระบบจะร้องขอสิทธิ์ (Permissions):
   * สิทธิ์ค้นหาและเชื่อมต่ออุปกรณ์ใกล้เคียง (Nearby Devices / Bluetooth)
   * สิทธิ์ระบุตำแหน่งพิกัดทางภูมิศาสตร์ (Location)
   * สิทธิ์การเข้าถึงไฟล์พื้นที่จัดเก็บเพื่ออ่านข้อมูลแผนที่ออฟไลน์
3. ให้กดยืนยัน "อนุญาตขณะใช้แอป" ทุกรายการ เพื่อให้ระบบเครือข่ายเมชสามารถทำงานได้

#### ง.2 การใช้งานฟังก์ชันส่งสัญญาณขอความช่วยเหลือฉุกเฉิน (SOS)
1. ในหน้าหลักฉุกเฉิน กดปุ่ม **"ส่งสัญญาณ SOS" ค้างไว้ 3 วินาที**
2. ระบบจะดึงพิกัด GNSS ปัจจุบันและบรอดแคสต์กระจายคลื่นวิทยุไปยังอุปกรณ์ใกล้เคียงในรัศมี
3. หากต้องการเปิดเสียงสัญญาณเตือนภัย ให้เลื่อนสวิตช์เปิดเสียงไซเรนและไฟกระพริบรหัสมอร์ส

#### ง.3 การสนทนาผ่านเครือข่ายเมช (Mesh Chat)
1. เข้าสู่แท็บ "เครือข่ายเมช" ระบบจะสแกนและแสดงรายชื่อเพื่อนบ้านอัตโนมัติ
2. โหนดที่มีสัญลักษณ์ "เชื่อมต่อตรง (Direct 1-hop)" สามารถส่งข้อความได้ทันที
3. โหนดที่มีสัญลักษณ์ "สะพานเชื่อมต่อ (Relayed 2-hop)" ข้อความจะถูกส่งผ่านโหนดกลางโดยอัตโนมัติ
4. เมื่อข้อความส่งถึงปลายทางสำเร็จ ไอคอนจะเปลี่ยนเป็น **เครื่องหมายติ๊กถูกคู่สีเขียว (DELIVERED)**

---

## ประวัติผู้จัดทำปริญญานิพนธ์ (Biographies)

### ประวัติผู้จัดทำปริญญานิพนธ์ คนที่ 1
```
+-------------------+
|                   |
|     [รูปถ่าย]     |   ชื่อ: นาย.................... ....................  รหัสประจำตัว: ....................
|   ชุดครุยปริญญา   |   สาขาวิชา: วิศวกรรมคอมพิวเตอร์ คณะวิศวกรรมศาสตร์
|    หรือชุดนศ.     |   วัน-เดือน-ปีเกิด: ....................................................
|                   |   สถานที่เกิด: ....................................................
+-------------------+   ที่อยู่: ............................................................................................
ประวัติการศึกษา: มัธยมศึกษาตอนปลาย (ม.6) โรงเรียน........................................ พ.ศ. ............
```

### ประวัติผู้จัดทำปริญญานิพนธ์ คนที่ 2
```
+-------------------+
|                   |
|     [รูปถ่าย]     |   ชื่อ: นาย.................... ....................  รหัสประจำตัว: ....................
|   ชุดครุยปริญญา   |   สาขาวิชา: วิศวกรรมคอมพิวเตอร์ คณะวิศวกรรมศาสตร์
|    หรือชุดนศ.     |   วัน-เดือน-ปีเกิด: ....................................................
|                   |   สถานที่เกิด: ....................................................
+-------------------+   ที่อยู่: ............................................................................................
ประวัติการศึกษา: มัธยมศึกษาตอนปลาย (ม.6) โรงเรียน........................................ พ.ศ. ............
```

### ประวัติผู้จัดทำปริญญานิพนธ์ คนที่ 3
```
+-------------------+
|                   |
|     [รูปถ่าย]     |   ชื่อ: นาย.................... ....................  รหัสประจำตัว: ....................
|   ชุดครุยปริญญา   |   สาขาวิชา: วิศวกรรมคอมพิวเตอร์ คณะวิศวกรรมศาสตร์
|    หรือชุดนศ.     |   วัน-เดือน-ปีเกิด: ....................................................
|                   |   สถานที่เกิด: ....................................................
+-------------------+   ที่อยู่: ............................................................................................
ประวัติการศึกษา: มัธยมศึกษาตอนปลาย (ม.6) โรงเรียน........................................ พ.ศ. ............
```
