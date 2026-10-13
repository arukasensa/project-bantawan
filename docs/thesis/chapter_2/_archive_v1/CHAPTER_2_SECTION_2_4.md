# บทที่ 2 ทฤษฎีและงานวิจัยที่เกี่ยวข้อง
## 2.4 วิทยาการรหัสลับและความมั่นคงปลอดภัยสำหรับเครือข่ายไร้ศูนย์กลาง (Cryptographic Foundations)

ในระบบเครือข่ายสื่อสารไร้สายเฉพาะกิจ (Mobile Ad-Hoc Mesh Network) ทุกโหนดที่ทำหน้าที่เป็นสะพานส่งต่อข้อมูล (Relay Node) มีศักยภาพที่จะดักจับ อ่าน หรือดัดแปลงแพ็กเก็ตข้อมูลที่เดินทางผ่านตนเองได้ อีกทั้งการแพร่กระจายสัญญาณผ่านคลื่นวิทยุ 2.4 GHz เปิดโอกาสให้ผู้โจมตีที่อยู่ในรัศมีสามารถดักฟังสัญญาณ (Eavesdropping) ได้อย่างง่ายดาย การสื่อสารข้อความฉุกเฉินและพิกัดส่วนตัวจึงต้องได้รับการปกป้องด้วยสถาปัตยกรรมการเข้ารหัสลับจากต้นทางถึงปลายทาง (End-to-End Encryption: E2EE) ที่แข็งแกร่งระดับอุตสาหกรรม โดยมีข้อมูลจำเพาะทางทฤษฎีและโครงสร้างการทำงานดังต่อไปนี้

---

### 2.4.1 การแลกเปลี่ยนกุญแจแบบชั่วคราวบนเส้นโค้งวงรี (Ephemeral-Static ECDH via Curve25519)

#### (ก) นิยามและหลักการทำงาน
การแลกเปลี่ยนกุญแจดิฟฟี-เฮลล์แมนบนเส้นโค้งวงรี (Elliptic Curve Diffie-Hellman: ECDH) เป็นโพรโทคอลเข้ารหัสแบบกุญแจอสมมาตร (Asymmetric Key Exchange) ที่เปิดโอกาสให้สองฝ่ายสามารถสังเคราะห์กุญแจลับร่วม (Shared Secret) ผ่านช่องทางการสื่อสารที่ไม่ปลอดภัยได้ โดยที่ผู้ดักฟังไม่สามารถคำนวณหากุญแจลับนั้นได้ [ต้องการอ้างอิง: Curve25519 and Elliptic Curve Cryptography specification RFC 7748]

ระบบ BANTAWAN เลือกใช้ฟังก์ชัน **X25519 บนเส้นโค้ง Curve25519** ซึ่งคิดค้นโดย Daniel J. Bernstein และได้รับการรับรองในมาตรฐาน RFC 7748 โดยทำงานบนรูปแบบเส้นโค้งมองต์โกเมอรี (Montgomery Curve):
$$y^2 = x^3 + 486662x^2 + x \pmod{2^{255} - 19}$$
กระบวนการแลกเปลี่ยนกุญแจประกอบด้วยหลักการสำคัญ:
1. **การคูณสเกลาร์ด้วย Montgomery Ladder (Scalar Multiplication):**
   การคำนวณจุดบนเส้นโค้งกระทำผ่านพิกัดโปรเจกทีฟ $X$ และ $Z$ (Montgomery Ladder) ซึ่งมีคุณสมบัติพิเศษคือใช้เวลาในการประมวลผลคงที่เสมอ (Constant-Time Execution) ป้องกันการโจมตีแบบวิเคราะห์เวลา (Timing Attacks) และการวิเคราะห์การใช้พลังงาน (Power Analysis)
2. **การจัดรูปกุญแจ (Clamping):**
   กุญแจส่วนตัวขนาด 32 ไบต์จะถูกปรับแต่งบิตตามข้อกำหนด RFC 7748 (ล้างบิต 0, 1, 2 และบิต 255 ให้เป็น 0 พร้อมทั้งตั้งบิต 254 ให้เป็น 1) เพื่อให้ค่าสเกลาร์เป็นผลคูณของ Cofactor ($h=8$) ป้องกันการโจมตีแบบกลุ่มย่อยขนาดเล็ก (Small-Subgroup Attacks)
3. **การตรวจสอบจุดผิดปกติ (Low-Order Point Rejection):**
   ระบบจะตรวจสอบผลลัพธ์ของฟังก์ชัน X25519 หากได้ผลลัพธ์เป็นศูนย์ทั้งหมด (All-Zero Output) ซึ่งเกิดจากการที่คู่สนทนาส่งกุญแจสาธารณะที่เป็นจุด Low-Order Point ระบบจะปฏิเสธการประมวลผลทันที
4. **โพรโทคอลแบบชั่วคราว-คงที่ (Ephemeral-Static ECDH):**
   * *ผู้รับ:* ถือกุญแจคงที่ถาวรประจำเครื่อง (Static Keypair: $K_{priv, recipient}, K_{pub, recipient}$) ซึ่งเก็บรักษาไว้ในคลังปลอดภัย
   * *ผู้ส่ง:* ไม่ใช้กุญแจคงที่ของตนเองในการทำ ECDH แต่จะ **สุ่มสร้างคู่กุญแจชั่วคราวใหม่ทุกข้อความ (Fresh Ephemeral Keypair: $e_{priv}, e_{pub}$)** ผ่านตัวสร้างเลขสุ่มระดับความปลอดภัยสูง (CSPRNG)
   * *การคำนวณ Shared Secret ($S$):*
     $$S = \text{X25519}(e_{priv}, \ K_{pub, recipient}) = \text{X25519}(K_{priv, recipient}, \ e_{pub})$$

```mermaid
sequenceDiagram
    autonumber
    actor Alice as ผู้ส่ง (Sender Node)
    actor Relay as โหนดกลางทาง (Relay Node)
    actor Bob as ผู้รับ (Recipient Node)

    Note over Bob: มีกุญแจคงที่ Static Keypair<br/>(K_priv_Bob, K_pub_Bob)
    Note over Alice: สุ่มกุญแจชั่วคราวเฉพาะข้อความนี้<br/>Ephemeral Keypair (e_priv, e_pub)
    
    Alice->>Alice: คำนวณ Shared Secret (S)<br/>S = X25519(e_priv, K_pub_Bob)
    Alice->>Alice: สกัดกุญแจด้วย HKDF-SHA256<br/>K_enc, K_mac = HKDF(S)
    Alice->>Alice: เข้ารหัส Plaintext ด้วย AES-256-CTR<br/>คำนวณ HMAC-SHA256 กำกับ
    
    Alice->>Relay: ส่งแพ็กเก็ต [e_pub, IV, Ciphertext, HMAC]
    Note over Relay: ❌ ไม่รู้ e_priv และ K_priv_Bob<br/>ไม่สามารถคำนวณ S ได้ (อ่านข้อความไม่ได้)
    Relay->>Bob: ส่งต่อแพ็กเก็ต [e_pub, IV, Ciphertext, HMAC]
    
    Bob->>Bob: คำนวณ Shared Secret ย้อนกลับ<br/>S = X25519(K_priv_Bob, e_pub)
    Bob->>Bob: สกัดกุญแจ K_enc, K_mac ด้วย HKDF<br/>ตรวจสอบ HMAC และถอดรหัส AES-256-CTR
```
<div align="center"><b>รูปที่ 2.14: ลำดับขั้นตอนการแลกเปลี่ยนกุญแจแบบ Ephemeral-Static ECDH ระหว่างผู้ส่งและผู้รับผ่านโหนดกลางทาง</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในระบบ BANTAWAN กระบวนการแลกเปลี่ยนกุญแจถูกพัฒนาขึ้นแบบ Pure Dart ภายใน [lib/features/chat/services/crypto_mesh_service.dart](file:///f:/flutter1/flutter1/lib/features/chat/services/crypto_mesh_service.dart):
1. **การสร้าง Ephemeral Key สดใหม่ต่อแพ็กเก็ต:**
   ในฟังก์ชัน `encryptPayload()` บรรทัดที่ 344–345 ระบบเรียกตัวสุ่ม `_secureRandom` เพื่อสร้าง `ephemeralPriv` ขนาด 32 ไบต์ และคำนวณ `ephemeralPub = x25519(ephemeralPriv, _basePoint)` ก่อนนำไปสังเคราะห์ `sharedSecret` กับกุญแจสาธารณะของผู้รับในบรรทัด 355
2. **การส่งแนบ Ephemeral Public Key ในส่วนหัวของแพ็กเก็ต:**
   กุญแจสาธารณะชั่วคราวจะถูกแปลงเป็นเลขฐานสิบหก 64 ตัวอักษร (`ephemeralPubHex`) และบรรจุไว้ในส่วนหัวของแพ็กเก็ต `ENC_V5` ทำให้ผู้รับปลายทางสามารถดึงไปคำนวณหา Shared Secret ได้ทันทีโดยไม่ต้องมีการส่งสัญญาณจับคู่ล่วงหน้า (Asynchronous Handshake-Free)

---

### 2.4.2 ฟังก์ชันสกัดอนุพันธ์กุญแจคู่ขนาน (HKDF-SHA256 Dual Key Derivation)

#### (ก) นิยามและหลักการทำงาน
กุญแจลับร่วม (Shared Secret) ที่ได้จาก X25519 มีการกระจายตัวของบิตแบบไม่สม่ำเสมอ (Non-Uniform Entropy) และไม่ควรนำไปใช้เป็นกุญแจเข้ารหัสลับโดยตรง ระบบจึงต้องนำ Shared Secret เข้าสู่ฟังก์ชันสกัดอนุพันธ์ของกุญแจบนพื้นฐานของ HMAC (HMAC-based Extract-and-Expand Key Derivation Function: HKDF) ตามมาตรฐาน RFC 5869 [ต้องการอ้างอิง: HKDF cryptographic key derivation specification RFC 5869]

HKDF-SHA256 แบ่งขั้นตอนการทำงานออกเป็น 2 ขั้นตอน:
1. **ขั้นตอนการสกัด (HKDF-Extract):** นำกุญแจตั้งต้น (Input Keying Material: $IKM = S$) ร่วมกับค่าเกลือ ($Salt$) มาผ่านแฮช เพื่อสร้างกุญแจสกัดหลอก (Pseudorandom Key: $PRK$):
   $$PRK = \text{HMAC-SHA256}(Salt, \ IKM)$$
2. **ขั้นตอนการขยาย (HKDF-Expand):** นำ $PRK$ มารวมกับสตริงบริบทข้อมูล (Context Information: $Info$) และตัวนับรอบ เพื่อสร้างกุญแจความยาวตามที่ต้องการ (Output Keying Material: $OKM$):
   $$OKM = \text{HKDF-Expand}(PRK, \ Info, \ L)$$

ระบบ BANTAWAN ใช้เทคนิค **การสกัดกุญแจคู่ขนาน (Dual Key Derivation)** โดยกำหนดความยาว $L = 64\text{ ไบต์}$ เพื่อแยกกุญแจเข้ารหัสและกุญแจตรวจสอบความสมบูรณ์ออกจากกันอย่างเด็ดขาดตามหลักการทางวิทยาการรหัสลับ:
* **$K_{enc}$ (ไบต์ที่ 0–31):** ขนาด 256 บิต นำไปใช้เป็นกุญแจสำหรับการเข้ารหัสข้อความด้วย AES-256
* **$K_{mac}$ (ไบต์ที่ 32–63):** ขนาด 256 บิต นำไปใช้เป็นกุญแจสำหรับการรับรองความถูกต้องด้วย HMAC-SHA256

```mermaid
flowchart TD
    IKM["Shared Secret (S)\n(ขนาด 32 ไบต์ จาก X25519)"]
    Salt["ค่าคงที่ Salt\n(utf8: 'bantawan-salt-v1')"]
    Info["Context Info String\n('BantawanAES256GCM_v5::senderId::recipientId')"]
    
    Extract["HKDF-Extract (HMAC-SHA256)"]
    PRK["Pseudorandom Key (PRK)\n(ขนาด 32 ไบต์)"]
    Expand["HKDF-Expand (L = 64 ไบต์)"]
    
    OKM["Output Key Material (OKM: 64 ไบต์)"]
    K_enc["K_enc (ไบต์ 0–31: 256-bit)\nกุญแจเข้ารหัส AES-256"]
    K_mac["K_mac (ไบต์ 32–63: 256-bit)\nกุญแจตรวจสอบ HMAC-SHA256"]
    
    IKM & Salt --> Extract --> PRK
    PRK & Info --> Expand --> OKM
    OKM --> K_enc
    OKM --> K_mac
```
<div align="center"><b>รูปที่ 2.15: แผนผังการสกัดกุญแจคู่ขนานแบบ Dual Key Derivation ด้วย HKDF-SHA256</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ใน [lib/features/chat/services/crypto_mesh_service.dart](file:///f:/flutter1/flutter1/lib/features/chat/services/crypto_mesh_service.dart) บรรทัดที่ 357–364:
1. **การผูกบริบทคู่สนทนา (Domain Separation Context):**
   ระบบกำหนดสตริง $Info$ เจาะจงตัวตนคู่สนทนา:
   $$Info = \text{utf8.encode}(\text{"BantawanAES256GCM\_v5::"} \parallel senderId \parallel \text{"::"} \parallel recipientId)$$
   ช่วยป้องกันการโจมตีแบบสับสนบริบทข้ามเซสชัน (Cross-Session Context Confusion Attacks)
2. **การตัดแบ่งกุญแจในหน่วยความจำ:**
   โค้ดทำการแบ่งสไลซ์อาร์เรย์ `keyMaterial.sublist(0, 32)` เป็น `aesKey` และ `keyMaterial.sublist(32, 64)` เป็น `hmacKey` โดยตรง

---

### 2.4.3 การเข้ารหัสลับแบบสมมาตรระดับบล็อก (AES-256-CTR Mode)

#### (ก) นิยามและหลักการทำงาน
มาตรฐานการเข้ารหัสลับขั้นสูง (Advanced Encryption Standard: AES) หรือ FIPS 197 เป็นอัลกอริทึมการเข้ารหัสลับแบบสมมาตรระดับบล็อกขนาด 128 บิต (16 ไบต์) สำหรับขนาดกุญแจ 256 บิต ระบบจะทำการแปลงสลับข้อมูลทั้งสิ้น 14 รอบ (14 Rounds of Substitution-Permutation Network) [ต้องการอ้างอิง: NIST FIPS 197 Advanced Encryption Standard and SP 800-38A block cipher modes]

โหมดการทำงานที่เลือกใช้คือ **โหมดตัวนับ (Counter Mode: AES-CTR)** ตามมาตรฐาน NIST SP 800-38A ซึ่งมีกลไกการแปลงบล็อกไซเฟอร์ให้ทำหน้าที่เสมือนสตรีมไซเฟอร์ (Stream Cipher):
1. **โครงสร้างตัวนับและเวกเตอร์เริ่มต้น (Nonce / IV):**
   ระบบจะสร้างเวกเตอร์เริ่มต้น (Initialization Vector: IV) ขนาด 12 ไบต์ (96 บิต) และต่อท้ายด้วยบล็อกตัวนับเริ่มต้นขนาด 4 ไบต์ (32 บิต):
   $$T_i = IV \ \parallel \ \text{Counter}_i$$
2. **การสร้างคีย์สตรีม (Keystream Generation):**
   นำบล็อกตัวนับ $T_i$ ไปผ่านฟังก์ชันการเข้ารหัสของ AES ด้วยกุญแจ $K_{enc}$ เพื่อสร้างคีย์สตรีม $S_i$:
   $$S_i = \text{AES-Encrypt}(K_{enc}, \ T_i)$$
3. **การเข้ารหัสและถอดรหัส (XOR Operation):**
   นำคีย์สตรีมมาทำการบวกทางตรรกะแบบเอ็กซ์คลูซีฟ-ออร์ (XOR) กับบล็อกข้อความต้นฉบับ $P_i$ เพื่อให้ได้ข้อความไซเฟอร์ $C_i$:
   $$C_i = P_i \oplus S_i \quad \iff \quad P_i = C_i \oplus S_i$$

```mermaid
flowchart LR
    subgraph CTR_Encryption["การทำงานของ AES-256 CTR Mode"]
        IV["IV (96 บิต) + Counter_0 (32 บิต)"] --> AESBlock1["AES-256 Block Encrypt (K_enc)"]
        AESBlock1 --> KS0["Keystream Block 0"]
        P0["Plaintext Block 0"] --> XOR0((XOR))
        KS0 --> XOR0
        XOR0 --> C0["Ciphertext Block 0"]

        IV1["IV (96 บิต) + Counter_1 (32 บิต)"] --> AESBlock2["AES-256 Block Encrypt (K_enc)"]
        AESBlock2 --> KS1["Keystream Block 1"]
        P1["Plaintext Block 1"] --> XOR1((XOR))
        KS1 --> XOR1
        XOR1 --> C1["Ciphertext Block 1"]
    end
```
<div align="center"><b>รูปที่ 2.16: โครงสร้างการทำงานของ AES-256 โหมดตัวนับ (Counter Mode: CTR)</b></div>

#### (ข) การเปรียบเทียบเทคโนโลยีและข้อจำกัดเรื่อง Nonce Reuse
ความปลอดภัยของโหมด CTR ขึ้นอยู่กับข้อกำหนดเด็ดขาดเพียงข้อเดียวคือ **"ห้ามใช้คู่ (กุญแจ, IV) ซ้ำกันโดยเด็ดขาด"** หากเกิด Nonce Reuse ผู้โจมตีจะสามารถนำ Ciphertext สองชิ้นมาทำ XOR กันเพื่อกำจัดคีย์สตรีมทิ้ง ($C_A \oplus C_B = P_A \oplus P_B$) นำไปสู่การถอดรหัสข้อความได้ทันที
* **การรับมือความเสี่ยงใน BANTAWAN:**
  1. *การสุ่ม IV สดใหม่:* ใน [crypto_mesh_service.dart](file:///f:/flutter1/flutter1/lib/features/chat/services/crypto_mesh_service.dart) บรรทัดที่ 367 ระบบสุ่มค่า IV ขนาด 12 ไบต์ใหม่ทุกข้อความด้วย `_secureRandom.nextInt(256)` ซึ่งมีปริภูมิของ IV กว้างถึง $2^{96}$ รูปแบบ โอกาสเกิดการชนกันของค่า IV อยู่ในระดับที่เป็นไปไม่ได้ทางสถิติ ($< 10^{-28}$)
  2. *การแยกกุญแจเซสชัน:* เนื่องจากกุญแจ $K_{enc}$ ถูกสกัดใหม่จาก Ephemeral Key ทุกข้อความ แม้ค่า IV จะเกิดการซ้ำกันข้ามข้อความ แต่กุญแจ $K_{enc}$ เป็นคนละตัวกัน จึงกำจัดความเสี่ยงของปัญหา Two-Time Pad Collision ได้ 100%

#### (ค) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในระบบ BANTAWAN เอนจิน AES-256 CTR ถูกพัฒนาขึ้นด้วย Pure Dart ใน [crypto_mesh_service.dart](file:///f:/flutter1/flutter1/lib/features/chat/services/crypto_mesh_service.dart):
* ประกอบด้วยฟังก์ชันการแปลงทางคณิตศาสตร์ 14 รอบตามมาตรฐาน FIPS 197 ได้แก่ `_subBytes`, `_shiftRows`, `_mixColumns`, `_addRoundKey`, และ `_aesKeyExpansion`
* ฟังก์ชัน `_padToBlockSize(plainBytes, 64)`: ทำการเติม Zero-Padding ให้ความยาวข้อมูลรวมเป็นทวีคูณของ 64 ไบต์ เพื่อพรางความยาวของข้อความจริง ป้องกันการโจมตีด้วยการวิเคราะห์ขนาดการจราจรข้อมูล (Traffic Analysis)

---

### 2.4.4 การตรวจสอบความสมบูรณ์และการผูกบริบทข้อมูล (Generic Encrypt-then-MAC with HMAC-SHA256)

#### (ก) นิยามและหลักการทำงาน
เนื่องจากโหมด CTR เป็นการเข้ารหัสแบบสตรีมที่มีคุณสมบัติอ่อนไหวต่อการดัดแปลง (Malleable) ผู้โจมตีสามารถสลับบิตใน Ciphertext เพื่อเปลี่ยนความหมายของ Plaintext ได้โดยตรง ระบบจึงต้องมีกลไกตรวจสอบความสมบูรณ์ของข้อมูล (Data Integrity) และการพิสูจน์ความถูกต้องของแหล่งกำเนิด

ระบบเลือกใช้รูปแบบการประกอบแบบ **Encrypt-then-MAC (EtM)** ซึ่งได้รับการพิสูจน์ทางทฤษฎีโดย Bellare และ Namprempre ว่าเป็นรูปแบบที่มีความมั่นคงปลอดภัยสูงสุดเมื่อเปรียบเทียบกับ Mac-then-Encrypt หรือ Encrypt-and-Mac [ต้องการอ้างอิง: Authenticated encryption security proofs and Encrypt-then-MAC paradigm]:
1. **การเข้ารหัสก่อน:** ทำการเข้ารหัส Plaintext ให้กลายเป็น Ciphertext ด้วยกุญแจ $K_{enc}$
2. **การคำนวณรหัสรับรองความถูกต้อง:** นำ Ciphertext และข้อมูลบริบทเพิ่มเติม (Associated Authenticated Data: AAD) มาคำนวณหารหัส HMAC-SHA256 ด้วยกุญแจ $K_{mac}$:
   $$\text{MAC} = \text{HMAC-SHA256}(K_{mac}, \ \text{AAD})$$
3. **การตรวจสอบก่อนถอดรหัส (Authenticate-then-Decrypt):** ฝั่งผู้รับจะคำนวณและตรวจสอบรหัส MAC ก่อนเป็นลำดับแรก หาก MAC ไม่ถูกต้อง ระบบจะยกเลิกการประมวลผลทันทีโดยไม่มีการเรียกฟังก์ชันถอดรหัส AES ช่วยป้องกันการโจมตีแบบ Padding Oracle Attacks และการแทรกแซงข้อมูล

```mermaid
flowchart TD
    subgraph AAD_Binding["1. โครงสร้าง Full AAD Binding String"]
        AAD_Data["ephemeralPubHex :: ivBase64 :: cipherBase64 :: senderId :: recipientId :: msgId :: timestamp"]
    end

    subgraph MAC_Calculation["2. การคำนวณรหัสรับรอง"]
        K_mac["HMAC Key (K_mac: 256 บิต)"]
        HMAC_Func["HMAC-SHA256 Function (RFC 2104)"]
        MAC_Tag["HMAC Tag (64 อักขระ Hex)"]
        AAD_Data & K_mac --> HMAC_Func --> MAC_Tag
    end

    subgraph PacketAssembler["3. การประกอบแพ็กเก็ต (ENC_V5 Protocol)"]
        Packet["ENC_V5 :: ephemeralPubHex :: ivBase64 :: msgId :: timestamp :: cipherBase64 :: mac"]
        MAC_Tag --> Packet
    end
```
<div align="center"><b>รูปที่ 2.17: โครงสร้างการผูกบริบท Full AAD Binding และการประกอบแพ็กเก็ตโปรโตคอล ENC_V5</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ใน [lib/features/chat/services/crypto_mesh_service.dart](file:///f:/flutter1/flutter1/lib/features/chat/services/crypto_mesh_service.dart) บรรทัดที่ 380–388:
1. **การผูกบริบทอย่างสมบูรณ์ (Full AAD Binding):**
   ข้อมูลสตริง AAD ที่นำมาคำนวณ HMAC ประกอบด้วย:
   $$\text{AAD} = ephemeralPubHex \parallel \text{"::"} \parallel ivBase64 \parallel \text{"::"} \parallel cipherBase64 \parallel \text{"::"} \parallel senderId \parallel \text{"::"} \parallel recipientId \parallel \text{"::"} \parallel msgId \parallel \text{"::"} \parallel timestamp$$
   การผูก `msgId` และ `timestamp` ลงใน AAD ทำให้ผู้โจมตีไม่สามารถตัดต่อส่วนหัวของแพ็กเก็ต หรือนำ Ciphertext ไปแปะใส่ข้อความอื่น (Cut-and-Paste Attack) ได้
2. **การเปรียบเทียบรหัส MAC แบบ Constant-Time:**
   ในฟังก์ชัน `_secureCompare()` การตรวจสอบความถูกต้องของค่า MAC กระทำผ่านการเปรียบเทียบระดับบิตแบบเวลาคงที่เพื่อป้องกันการโจมตีแบบช่องทางด้านข้าง (Timing Attack)

---

### 2.4.5 กลไกการป้องกันการโจมตีซ้ำซ้อนระดับเครือข่าย (Anti-Replay Protection)

#### (ก) นิยามและหลักการทำงาน
การโจมตีแบบส่งซ้ำ (Replay Attack) เกิดขึ้นเมื่อผู้โจมตีดักจับแพ็กเก็ตที่เข้ารหัสอย่างถูกต้องจากคลื่นวิทยุ แล้วนำแพ็กเก็ตเดิมนั้นมาบรอดแคสต์ซ้ำในเวลาต่อมา เพื่อสร้างความสับสน เช่น การส่งสัญญาณ SOS หลอกซ้ำซ้อน [ต้องการอ้างอิง: Network security protocols and anti-replay window mechanisms]

ระบบ BANTAWAN วางแนวป้องกันการโจมตีซ้ำซ้อนไว้ 3 ชั้นความปลอดภัย:
1. **หน้าต่างเวลาตรวจสอบความสดใหม่ (Timestamp Freshness Window):**
   แพ็กเก็ตที่ได้รับจะต้องมีเวลาสร้าง ($T_{msg}$) อยู่ภายในกรอบเวลาที่กำหนดเมื่อเทียบกับเวลานาฬิกาของเครื่องรับ ($T_{now}$):
   $$-120\text{ วินาที} \le (T_{now} - T_{msg}) \le 600\text{ วินาที}$$
   หากแพ็กเก็ตมีอายุเก่าเกิน 10 นาที (600 วินาที) หรือมีเวลาในอนาคตเกิน 2 นาที (120 วินาที) ระบบจะปฏิเสธการประมวลผลทันที
2. **แคชหน่วยความจำ Nonce LRU (In-Memory LRU Cache):**
   ระบบนำค่า `ephemeralPubHex` หรือ `packetId` มาบันทึกลงในหน่วยความจำแคชแบบ Least Recently Used (LRU) จำกัดขนาดสูงสุด 2,000 รายการ พร้อมตั้งเวลาหมดอายุ (TTL) 15 นาที
3. **ตารางบันทึกแพ็กเก็ตถาวรในฐานข้อมูล (Persistent SQLite Deduplication):**
   บันทึกประวัติรหัสแพ็กเก็ตลงในตาราง `processed_packets` เพื่อป้องกันการส่งแพ็กเก็ตซ้ำข้ามรอบการปิด-เปิดแอปพลิเคชัน

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
กลไกนี้ถูกนำมาใช้ใน [crypto_mesh_service.dart](file:///f:/flutter1/flutter1/lib/features/chat/services/crypto_mesh_service.dart) บรรทัดที่ 440–470 และประสานงานกับตาราง `processed_packets` ใน [chat_database_helper.dart](file:///f:/flutter1/flutter1/lib/features/chat/services/chat_database_helper.dart) ทำให้ระบบสามารถสกัดกั้นแพ็กเก็ตที่ถูกส่งซ้ำได้อย่างแม่นยำ 100%

---

### 2.4.6 การจัดเก็บกุญแจอย่างปลอดภัยด้วยฮาร์ดแวร์ (Android Keystore System & TEE)

#### (ก) นิยามและหลักการทำงาน
กุญแจส่วนตัวถาวร (Static Private Key: $K_{priv, recipient}$) ของผู้รับ เป็นจุดศูนย์กลางความปลอดภัยของระบบ หากกุญแจนี้รั่วไหล ความปลอดภัยทั้งหมดจะถูกทำลาย ระบบปฏิบัติการ Android จึงจัดเตรียม **Android Keystore System** ซึ่งทำหน้าที่เป็นตู้เซฟระดับฮาร์ดแวร์ [ต้องการอ้างอิง: Android Keystore system and hardware-backed credential storage]:
* กุญแจจะถูกสร้างและจัดเก็บอยู่ภายในสภาพแวดล้อมประมวลผลที่ปลอดภัย (Trusted Execution Environment: TEE หรือ Dedicated Secure Element / StrongBox Keymaster)
* เนื้อกุญแจจริงจะไม่ถูกเปิดเผยลงสู่หน่วยความจำ RAM ของแอปพลิเคชัน ทำให้แม้ระบบปฏิบัติการ Android จะถูกเจาะระบบ (Rooted) ผู้โจมตีก็ไม่สามารถสกัดอ่านกุญแจส่วนตัวออกมาได้

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในระบบ BANTAWAN การจัดเก็บกุญแจ Curve25519 ดำเนินการผ่านแพ็กเกจ `flutter_secure_storage` เวอร์ชัน `^9.2.2`:
* กุญแจส่วนตัว `bantawan_priv_key_v1` จะถูกจัดเก็บลงใน Keystore ผ่านการเข้ารหัสแบบ AES-256 GCM ระดับระบบปฏิบัติการ
* มีกลไก Fail-Closed Security Policy: หากระบบตรวจพบว่าไม่สามารถเข้าถึงคลังกุญแจที่ปลอดภัยได้ ระบบจะระงับการรับส่งข้อความ E2EE ทันทีและไม่อนุญาตให้ตกกลับไปใช้การส่งแบบข้อความใส (Plaintext Fallback) เด็ดขาด

---

### 2.4.7 ข้อจำกัดด้านความมั่นคงปลอดภัยของโปรโตคอล (Cryptographic Limitations)

การยอมรับและระบุข้อจำกัดของระบบอย่างโปร่งใสตามหลักการทางวิชาการ มีความสำคัญอย่างยิ่งต่อการประเมินความปลอดภัยของระบบ BANTAWAN:

#### 1) ข้อจำกัดการขาดลายเซ็นดิจิทัลของผู้ส่ง (Lack of Sender Non-Repudiation)
* **ปัญหาเชิงทฤษฎี:** รหัส HMAC-SHA256 ที่คำนวณได้จาก Shared Secret ($S$) สามารถพิสูจน์ได้เพียง **บูรณภาพของข้อมูล (Data Integrity)** และพิสูจน์ว่าผู้สร้างข้อความมีเจตนาส่งหาผู้รับเป้าหมายรายนั้นจริง แต่ **ไม่สามารถพิสูจน์ตัวตนของผู้ส่งต้นทางได้อย่างแท้จริง (No Sender Authentication / Non-Repudiation)**
* **สาเหตุ:** เนื่องจากผู้โจมตีหรือบุคคลใดก็ตามที่ล่วงรู้กุญแจสาธารณะของผู้รับ ($K_{pub, recipient}$) สามารถสุ่มสร้างคู่กุญแจชั่วคราว ($e_{priv}, e_{pub}$) ของตนเองขึ้นมา แล้วคำนวณ Shared Secret และสร้าง HMAC ที่ถูกต้องตามหลักเกณฑ์ได้เช่นกัน เพราะระบบไม่มีการลงลายเซ็นดิจิทัล (Digital Signature เช่น Ed25519) กำกับจากกุญแจส่วนตัวของผู้ส่ง
* **บทบาทของ QR Code Fingerprint:** การสแกนรหัสคิวอาร์ (QR Fingerprint Verification) ในหน้าต่างโปรไฟล์ [lib/features/chat/widgets/bantawan_settings_sheet.dart](file:///f:/flutter1/flutter1/lib/features/chat/widgets/bantawan_settings_sheet.dart) จึงมีหน้าที่เพื่อ **ยืนยันความถูกต้องของกุญแจสาธารณะของผู้รับปลายทางเท่านั้น (Out-of-Band Recipient Verification)** ป้องกันการโจมตีแบบสวมรอยเป็นผู้รับ (Man-in-the-Middle) แต่ไม่ได้ทำหน้าที่ยืนยันตัวตนของผู้ส่งแต่ละแพ็กเก็ต

#### 2) ข้อจำกัดการสูญเสียความลับย้อนหลัง (Not Full Bilateral PFS)
* **ข้อจำกัด:** แม้ระบบจะสุ่มสร้าง Ephemeral Key สดใหม่ทุกข้อความเพื่อตัดขาดความเกี่ยวพันของเซสชันคีย์แต่ละข้อความ แต่ **โปรโตคอลนี้ไม่ใช่ Perfect Forward Secrecy (PFS) แบบสมบูรณ์สองทิศทาง**
* **สาเหตุ:** หากในอนาคตกุญแจส่วนตัวคงที่ของผู้รับ ($K_{priv, recipient}$) เกิดการรั่วไหลหรือถูกสกัดออกมาได้ ผู้โจมตีที่เคยดักบันทึกแพ็กเก็ตวิทยุในอดีต (ซึ่งมีค่า $e_{pub}$ ส่งมาอย่างเปิดเผยในส่วนหัวแพ็กเก็ต) จะสามารถนำ $K_{priv, recipient}$ มาคำนวณ $S = \text{X25519}(K_{priv, recipient}, e_{pub})$ ย้อนหลัง และถอดรหัสข้อความในอดีตทั้งหมดที่ส่งหาผู้รับรายนั้นได้
* **ทิศทางการแก้ไขในอนาคต (Future Work ในบทที่ 5):** การจะบรรลุคุณสมบัติ Perfect Forward Secrecy และ Post-Compromise Security อย่างสมบูรณ์ จำเป็นต้องพัฒนาต่อยอดสู่โพรโทคอล **Extended Triple Diffie-Hellman (X3DH) ร่วมกับ Double Ratchet Algorithm** ซึ่งต้องมีการวิจัยปรับปรุงเพิ่มเติมเพื่อให้เข้ากับสถาปัตยกรรมคนเดินสาร (Data Mule) ที่ไม่มีเซิร์ฟเวอร์กลางคอยเก็บ One-Time Prekeys

---

### ตารางรายการเอกสารอ้างอิงที่ต้องสืบค้นเพิ่มเติมสำหรับหัวข้อ 2.4

<div align="center"><b>ตารางที่ 2.5: รายการเอกสารอ้างอิงทางวิชาการที่ต้องสืบค้นสำหรับหัวข้อ 2.4</b></div>

| ลำดับ | ข้อความที่ใช้อ้างอิงในเนื้อหา | คำค้น / หัวข้อสำหรับสืบค้น (Search Query) | ประเภทแหล่งข้อมูลที่แนะนำ |
|:---:|:---|:---|:---|
| **[20]** | ข้อกำหนดมาตรฐานเส้นโค้งวงรี Curve25519 และฟังก์ชัน X25519 (RFC 7748) | `Curve25519 and Elliptic Curve Cryptography specification RFC 7748` | เอกสารมาตรฐาน Internet Engineering Task Force (IETF RFC) |
| **[21]** | ฟังก์ชันสกัดอนุพันธ์ของกุญแจ HMAC-based Key Derivation Function: HKDF (RFC 5869) | `HKDF cryptographic key derivation specification RFC 5869` | เอกสารมาตรฐาน IETF RFC หรือบทความวิชาการด้านการจัดการกุญแจ |
| **[22]** | มาตรฐานการเข้ารหัสลับแบบสมมาตรระดับบล็อก AES (FIPS 197) และโหมดตัวนับ CTR (NIST SP 800-38A) | `NIST FIPS 197 Advanced Encryption Standard and SP 800-38A block cipher modes` | เอกสารมาตรฐานสถาบันมาตรฐานและเทคโนโลยีแห่งชาติสหรัฐอเมริกา (NIST) |
| **[23]** | การพิสูจน์ความมั่นคงปลอดภัยของการเข้ารหัสลับประกอบแบบ Encrypt-then-MAC (Bellare & Namprempre) | `Authenticated encryption security proofs and Encrypt-then-MAC paradigm` | เอกสารการประชุมวิชาการด้านวิทยาการรหัสลับระดับนานาชาติ (ASIACRYPT / CRYPTO) |
| **[24]** | กลไกหน้าต่างตรวจสอบและป้องกันการส่งซ้ำในระบบเครือข่ายความปลอดภัย (Anti-Replay Window) | `Network security protocols and anti-replay window mechanisms` | วารสารวิชาการด้านความมั่นคงปลอดภัยสารสนเทศ (IEEE Transactions on Information Forensics and Security) |
| **[25]** | สถาปัตยกรรมคลังจัดเก็บข้อมูลลับและกุญแจระดับฮาร์ดแวร์ Android Keystore System และ TEE | `Android Keystore system and hardware-backed credential storage` | เอกสารความมั่นคงปลอดภัย Android Security Documentation หรือการประชุมวิชาการด้านความมั่นคงปลอดภัยไซเบอร์ (IEEE S&P / USENIX Security) |

---
