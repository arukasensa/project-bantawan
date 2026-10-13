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

**รูปที่ 3.8:** แผนภาพ Entity-Relationship Diagram (ERD) ของฐานข้อมูล SQLite `bantawan_chat.db` (Schema V8)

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
    expiresAt TEXT NOT NULL,            -- เวลาหมดอายุของซองจดหมาย (ดีฟอลต์ 24 ชั่วโมง)
    hopCarryCount INTEGER NOT NULL DEFAULT 0, -- จำนวนครั้งที่ซองจดหมายถูกส่งต่อระหว่างคนเดินสาร
    maxHops INTEGER NOT NULL DEFAULT 5, -- เพดานจำนวนครั้งสูงสุดที่อนุญาตให้คนเดินสารส่งต่อ (ดีฟอลต์ 5 ทอด)
    status TEXT NOT NULL DEFAULT 'CARRIED'   -- สถานะซองจดหมาย: 'CARRIED' (กำลังนำพา) หรือ 'DELIVERED'
);
```
* **ดัชนีเพิ่มความเร็ว (Performance Indexes):**
  * `idx_mule_recipient`: กำหนดบน `(recipientNodeId)` เพื่อค้นหาซองจดหมายที่ต้องส่งมอบเมื่อพบโหนดปลายทาง
  * `idx_mule_expires`: กำหนดบน `(expiresAt)` เพื่อตรวจสอบและลบซองจดหมายที่หมดอายุเกิน 24 ชั่วโมง
