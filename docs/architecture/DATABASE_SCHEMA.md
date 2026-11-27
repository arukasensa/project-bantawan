# Database Schema Documentation — โครงสร้างฐานข้อมูลและการจัดเก็บข้อมูล

**โครงการ**: BANTAWAN (Offline-First Smart Survival & Emergency Communication System)  
**ฐานข้อมูลหลัก**: SQLite (`bantawan_chat.db` — **Schema Version 9**) ผ่าน `sqflite` (`^2.3.3+1`)  
**ซอร์สโค้ดอ้างอิง**: `lib/features/chat/services/chat_database_helper.dart`, `lib/features/chat/services/crypto_mesh_service.dart`, `lib/features/chat/services/identity_service.dart`, `lib/core/database/poi_cache_service.dart`

---

## 1. ภาพรวมชั้นการจัดเก็บข้อมูล (Multi-Tier Local Storage Architecture)

เนื่องจาก BANTAWAN ทำงานแบบ **Offline-First 100% (No Central Server)** ข้อมูลทั้งหมดถูกจัดเก็บบนอุปกรณ์อย่างเป็นระบบแยกตามระดับความปลอดภัยและรูปแบบการใช้งานออกเป็น **4 ชั้น**:

| ชั้นจัดเก็บ | เทคโนโลยี | ไฟล์ / Storage | ข้อมูลที่จัดเก็บ |
| :--- | :--- | :--- | :--- |
| **1. Relational DB** | SQLite (`sqflite`) | `bantawan_chat.db` (V9) | ประวัติแชทสาธารณะ/ส่วนตัว, คิวฝากส่งออฟไลน์, ตารางป้องกัน Replay Attack, กระดานประกาศ, ซองจดหมายและใบเสร็จ Data Mule (**6 ตาราง + 8 Indexes**) |
| **2. Hardware Keystore** | `FlutterSecureStorage` | Android Keystore / iOS Keychain | กุญแจลับ X25519 Private Key (`x25519_private_key`) และ Public Key (`x25519_public_key`) |
| **3. Key-Value JSON** | `SharedPreferences` | App Local Preferences | Trust Store ยืนยันตัวตนเพื่อน, แคชสถานพยาบาล POI + Metadata, ข้อมูลโปรไฟล์ ICE, ผู้ติดต่อฉุกเฉิน, ภาษาที่เลือก |
| **4. Local File Cache** | `path_provider` + `dart:io` | `map_tiles/{z}/{x}/{y}.png` | แผ่นภาพแผนที่ออฟไลน์ (Zoom 12–16) เขียนแบบ Atomic (`.tmp` → `rename`) ป้องกันไฟล์เสีย 0-byte |

---

## 2. แผนภาพความสัมพันธ์ฐานข้อมูล (ER Diagram — `bantawan_chat.db` V9)

> **หมายเหตุเชิงสถาปัตยกรรม**: ตารางใน SQLite บนอุปกรณ์ใช้ **Logical Foreign Keys** ผ่าน `nodeId`, `conversationId` (`PUBLIC` / `PEER_<nodeId>`), `id` (Packet/Message UUID), และ `envelopeId` โดยไม่ล็อก Hard `FOREIGN KEY` constraint เพื่อให้โหนดกลางทาง (Silent Relay / Data Mule Carrier) สามารถบันทึกซองจดหมายหรือใบเสร็จของโหนดอื่นที่ยังไม่เคยเปิดห้องแชทด้วยกันได้ทันที

```mermaid
erDiagram
    PEER_IDENTITY_VIRTUAL {
        string nodeId PK "Logical Identity (node_xxxxxxxxxxxx)"
        string publicKeyHex "X25519 Public Key (Trust Store)"
        string trustState "UNKNOWN | UNVERIFIED | VERIFIED | CHANGED"
    }

    MESSAGES {
        TEXT id PK "Message UUID"
        TEXT senderId "Sender Node ID"
        TEXT senderName "Sender Callsign"
        TEXT recipientId "NULL/ALL=Public, nodeId=Private"
        TEXT recipientName "Recipient Callsign"
        TEXT content "Plaintext (decoded at endpoint)"
        TEXT timestamp "ISO-8601 DateTime"
        REAL latitude "Optional GPS Lat"
        REAL longitude "Optional GPS Lng"
        INTEGER isLocation "0=No, 1=Yes"
        INTEGER isSOS "0=Normal, 1=SOS Priority"
        INTEGER isEncrypted "0=Public, 1=E2EE"
        INTEGER ttl "Default 3 (SOS/Private=5)"
        INTEGER isRelayed "0=Direct, 1=Multi-Hop"
        TEXT status "SENDING|PENDING|MULE_CARRIED|DELIVERED|READ"
        TEXT conversationId "PUBLIC or PEER_<nodeId>"
        TEXT mediaPath "Local path for image/voice"
        TEXT mediaType "image | voice | NULL"
        INTEGER durationSeconds "Voice duration (sec)"
    }

    PENDING_MESSAGES {
        TEXT id PK "Matches MESSAGES.id"
        TEXT recipientNodeId "Target Peer Node ID"
        TEXT payload "Encrypted E2EE JSON Payload"
        TEXT createdAt "ISO-8601 Created Time"
        TEXT expireAt "ISO-8601 (TTL 72h)"
    }

    PROCESSED_PACKETS {
        TEXT id PK "Mesh Packet / Message UUID"
        INTEGER receivedAt "Unix Epoch Milliseconds"
    }

    MESH_NOTICES {
        TEXT id PK "Notice UUID"
        TEXT authorId "Author Node ID"
        TEXT authorName "Author Callsign"
        TEXT content "Announcement Body"
        TEXT createdAt "ISO-8601 Created Time"
        TEXT expiresAt "ISO-8601 Expiration"
        INTEGER isUrgent "0=Normal, 1=Urgent"
        REAL latitude "Optional GPS Lat"
        REAL longitude "Optional GPS Lng"
        INTEGER hopCount "Default 1"
    }

    MULE_ENVELOPES {
        TEXT envelopeId PK "Envelope UUID"
        TEXT senderNodeId "Origin Node ID"
        TEXT senderCallsign "Origin Callsign"
        TEXT recipientNodeId "Target Node ID"
        TEXT recipientCallsign "Target Callsign"
        TEXT encryptedPayload "AES-256-CTR Ciphertext"
        TEXT payloadIv "16-byte IV + Ephemeral Key"
        TEXT payloadAuthTag "HMAC-SHA256 Tag"
        TEXT senderSignature "XEdDSA Signature (DATA_SIG_V3)"
        INTEGER isUrgentSOS "0=Normal, 1=SOS"
        TEXT createdAt "ISO-8601 Created Time"
        TEXT expiresAt "ISO-8601 (TTL 48h)"
        INTEGER hopCarryCount "Current Carrier Hops"
        INTEGER maxHops "Default 5"
        TEXT status "CARRIED | DELIVERED"
    }

    MULE_RECEIPTS {
        TEXT envelopeId PK "Delivered Envelope UUID"
        TEXT createdAt "ISO-8601 (Retained 3 Days)"
    }

    PEER_IDENTITY_VIRTUAL ||--o{ MESSAGES : "sends / receives (nodeId)"
    PEER_IDENTITY_VIRTUAL ||--o{ PENDING_MESSAGES : "queued for (recipientNodeId)"
    PEER_IDENTITY_VIRTUAL ||--o{ MESH_NOTICES : "authors (authorId)"
    PEER_IDENTITY_VIRTUAL ||--o{ MULE_ENVELOPES : "sends / receives"
    MESSAGES ||--o| PENDING_MESSAGES : "offline queue (id)"
    MESSAGES ||--o| PROCESSED_PACKETS : "dedup / anti-replay (id)"
    MULE_ENVELOPES ||--o| MULE_RECEIPTS : "delivery vaccine (envelopeId)"
```

---

## 3. คำอธิบายรายละเอียดตารางทั้งหมดใน SQLite (`bantawan_chat.db`)

### 3.1 ตาราง `messages` — ประวัติข้อความแชทสาธารณะและแชทส่วนตัว
จัดเก็บข้อความทั้งหมดทั้งห้อง `#mesh` (`conversationId = 'PUBLIC'`) และห้องแชทส่วนตัว (`conversationId = 'PEER_<nodeId>'`)

| คอลัมน์ | ชนิดข้อมูล | ข้อกำหนด | ค่าเริ่มต้น | คำอธิบาย |
| :--- | :--- | :--- | :--- | :--- |
| `id` | `TEXT` | `PRIMARY KEY` | - | รหัสประจำข้อความ (UUID) |
| `senderId` | `TEXT` | `NOT NULL` | - | Node ID ถาวรของผู้ส่ง |
| `senderName` | `TEXT` | `NOT NULL` | - | ชื่อ Callsign ของผู้ส่ง |
| `recipientId` | `TEXT` | Nullable | `NULL` | `NULL`/`ALL` = สาธารณะ, `nodeId` = แชทส่วนตัว |
| `recipientName` | `TEXT` | Nullable | `NULL` | ชื่อ Callsign ผู้รับ |
| `content` | `TEXT` | `NOT NULL` | - | เนื้อหาข้อความที่ถอดรหัสแล้วบนเครื่องปลายทาง |
| `timestamp` | `TEXT` | `NOT NULL` | - | เวลาสร้างข้อความรูปแบบ ISO-8601 |
| `latitude` / `longitude` | `REAL` | Nullable | `NULL` | พิกัด GPS กรณีข้อความแนบตำแหน่ง |
| `isLocation` | `INTEGER` | `NOT NULL` | `0` | Flag ข้อความพิกัด (`0` = ไม่ใช่, `1` = ใช่) |
| `isSOS` | `INTEGER` | `NOT NULL` | `0` | Flag สัญญาณฉุกเฉิน SOS (ได้รับการยกเว้นจาก Auto-Purge) |
| `isEncrypted` | `INTEGER` | `NOT NULL` | `0` | Flag ระบุว่าข้อความส่งผ่าน E2EE (`1` = เข้ารหัสลับ) |
| `ttl` | `INTEGER` | `NOT NULL` | `3` | จำนวนทอดสูงสุดที่อนุญาตให้รีเลย์ (`3` สาธารณะ, `5` SOS/ส่วนตัว) |
| `isRelayed` | `INTEGER` | `NOT NULL` | `0` | ระบุว่าข้อความรับมาผ่านโหนดกลางทาง (`1` = Relayed) |
| `status` | `TEXT` | `NOT NULL` | `'SENDING'` | สถานะข้อความ (`SENDING`, `PENDING`, `MULE_CARRIED`, `DELIVERED`, `READ` — ป้องกันการลดระดับจาก `READ`) |
| `conversationId` | `TEXT` | `NOT NULL` | - | คีย์จัดกลุ่มห้องแชท (`'PUBLIC'` หรือ `'PEER_<peerNodeId>'`) |
| `mediaPath` | `TEXT` | Nullable | `NULL` | พาธไฟล์รูปภาพหรือไฟล์เสียงในเครื่อง (เพิ่มใน V2) |
| `mediaType` | `TEXT` | Nullable | `NULL` | ประเภทสื่อ (`'image'`, `'voice'`) (เพิ่มใน V2) |
| `durationSeconds` | `INTEGER` | Nullable | `NULL` | ความยาวคลิปเสียงเป็นวินาที (เพิ่มใน V2) |

### 3.2 ตาราง `pending_messages` — คิวฝากข้อความออฟไลน์ (Direct Store-and-Forward)
เก็บแพ็กเก็ตที่เข้ารหัสแล้วเมื่อปลายทางออฟไลน์ เพื่อส่งอัตโนมัติทันทีที่เดินมาพบกันในเครือข่าย Mesh

| คอลัมน์ | ชนิดข้อมูล | ข้อกำหนด | คำอธิบาย |
| :--- | :--- | :--- | :--- |
| `id` | `TEXT` | `PRIMARY KEY` | รหัสข้อความ (ตรงกับ `messages.id`) |
| `recipientNodeId` | `TEXT` | `NOT NULL` | Node ID ของผู้รับปลายทาง |
| `payload` | `TEXT` | `NOT NULL` | JSON String ของแพ็กเก็ตที่เข้ารหัส E2EE เรียบร้อยแล้ว |
| `createdAt` | `TEXT` | `NOT NULL` | เวลาที่บันทึกเข้าคิว (ISO-8601) |
| `expireAt` | `TEXT` | `NOT NULL` | เวลาหมดอายุ (**TTL = 72 ชั่วโมง**) |

- **นโยบายควบคุมขนาด (FIFO Quota)**: สูงสุด **30 ข้อความ/คน** (`maxPendingPerPeer = 30`) และ **200 ข้อความรวมทั้งหมด** (`maxTotalPending = 200`) หากเกินจะลบรายการที่เก่าที่สุดอัตโนมัติ

### 3.3 ตาราง `processed_packets` — ป้องกันการโจมตีซ้ำและ Broadcast Storm (Persistent Anti-Replay)
| คอลัมน์ | ชนิดข้อมูล | ข้อกำหนด | คำอธิบาย |
| :--- | :--- | :--- | :--- |
| `id` | `TEXT` | `PRIMARY KEY` | รหัส Packet ID ที่เคยรับและประมวลผลแล้ว |
| `receivedAt` | `INTEGER` | `NOT NULL` | เวลาที่รับแพ็กเก็ต (Unix Epoch Milliseconds) เพื่อใช้ล้างรายการเก่า |

### 3.4 ตาราง `mesh_notices` — กระดานประกาศฉุกเฉินออฟไลน์ (Offline Bulletin Board)
| คอลัมน์ | ชนิดข้อมูล | ข้อกำหนด | ค่าเริ่มต้น | คำอธิบาย |
| :--- | :--- | :--- | :--- | :--- |
| `id` | `TEXT` | `PRIMARY KEY` | - | รหัสประกาศ (UUID) |
| `authorId` / `authorName` | `TEXT` | `NOT NULL` | - | Node ID และ Callsign ของผู้ประกาศ |
| `content` | `TEXT` | `NOT NULL` | - | ข้อความประกาศ (เช่น จุดอพยพ/จุดแจกน้ำ) |
| `createdAt` / `expiresAt` | `TEXT` | `NOT NULL` | - | เวลาสร้างและเวลาหมดอายุ (ISO-8601) |
| `isUrgent` | `INTEGER` | `NOT NULL` | `0` | ระดับความเร่งด่วน (`1` = ด่วนพิเศษ) |
| `latitude` / `longitude` | `REAL` | Nullable | `NULL` | พิกัดสถานที่ที่ประกาศอ้างอิง |
| `hopCount` | `INTEGER` | `NOT NULL` | `1` | จำนวนทอดที่ประกาศแพร่กระจายมา |

### 3.5 ตาราง `mule_envelopes` — กระเป๋าคนเดินสาร (Data Mule Store-Carry-and-Forward)
เก็บซองจดหมายเข้ารหัส Zero-Knowledge ที่เครื่องนี้ช่วยหิ้วเพื่อนำไปส่งมอบให้ผู้รับเป้าหมาย

| คอลัมน์ | ชนิดข้อมูล | ข้อกำหนด | ค่าเริ่มต้น | คำอธิบาย |
| :--- | :--- | :--- | :--- | :--- |
| `envelopeId` | `TEXT` | `PRIMARY KEY` | - | รหัสซองจดหมาย (UUID) |
| `senderNodeId` / `senderCallsign` | `TEXT` | `NOT NULL` | - | Node ID และชื่อผู้ฝากส่งต้นทาง |
| `recipientNodeId` | `TEXT` | `NOT NULL` | - | Node ID ผู้รับเป้าหมาย (ใช้ Query แบบ Exact Match) |
| `recipientCallsign` | `TEXT` | `NOT NULL` | `''` | ชื่อ Callsign ผู้รับสำหรับแสดงบนหน้ากระเป๋าคนส่งสาร (เพิ่มใน V8) |
| `encryptedPayload` | `TEXT` | `NOT NULL` | - | เนื้อหาเข้ารหัส AES-256-CTR (คนหิ้วเปิดอ่านไม่ได้) |
| `payloadIv` | `TEXT` | `NOT NULL` | - | IV และข้อมูล Ephemeral Key สำหรับถอดรหัส |
| `payloadAuthTag` | `TEXT` | `NOT NULL` | - | HMAC-SHA256 Authentication Tag |
| `senderSignature` | `TEXT` | `NOT NULL` | - | ลายเซ็นดิจิทัลอสมมาตร **XEdDSA (`DATA_SIG_V3`)** ป้องกันการปลอมแปลงซอง |
| `isUrgentSOS` | `INTEGER` | `NOT NULL` | `0` | Flag ซองจดหมายฉุกเฉิน SOS |
| `createdAt` / `expiresAt` | `TEXT` | `NOT NULL` | - | เวลาสร้างและหมดอายุ (**TTL = 48 ชั่วโมง**) |
| `hopCarryCount` / `maxHops` | `INTEGER` | `NOT NULL` | `0` / `5` | จำนวนทอดที่หิ้วต่อมาแล้ว และเพดานสูงสุด **5 ทอด** (อัปเดตใน V7/V9) |
| `status` | `TEXT` | `NOT NULL` | `'CARRIED'` | สถานะซอง (`CARRIED` หรือ `DELIVERED`) |

### 3.6 ตาราง `mule_receipts` — ใบเสร็จยืนยันการส่งมอบถาวร (Anti-Packet Vaccine — เพิ่มใน V9)
| คอลัมน์ | ชนิดข้อมูล | ข้อกำหนด | คำอธิบาย |
| :--- | :--- | :--- | :--- |
| `envelopeId` | `TEXT` | `PRIMARY KEY` | รหัสซองจดหมายที่ส่งถึงปลายทางแล้ว |
| `createdAt` | `TEXT` | `NOT NULL` | เวลาที่บันทึกใบเสร็จ (เก็บถาวร **3 วัน** เพื่อป้องกันการส่งซองเดิมซ้ำและแจ้งสถานะผู้ส่ง) |

---

## 4. ข้อมูลสำคัญเกี่ยวกับ Indexes และการเพิ่มประสิทธิภาพ (Indexing & Optimization)

ตารางทั้งหมดถูกสร้าง **8 Explicit Indexes** (นอกเหนือจาก Primary Key Indexes อัตโนมัติของ SQLite) อย่างเจาะจงตามรูปแบบการ Query ที่เกิดขึ้นบ่อยที่สุดบนอุปกรณ์พกพา:

| ชื่อ Index | ตารางเป้าหมาย | คอลัมน์ที่ทำ Index | เหตุผลและ Query ที่ได้ประโยชน์ |
| :--- | :--- | :--- | :--- |
| `idx_conversation_timestamp` | `messages` | `(conversationId, timestamp DESC)` | **Composite Index** ใช้ตอนเปิดห้องแชท `#mesh` หรือแชทส่วนตัว (`WHERE conversationId = ? ORDER BY timestamp DESC LIMIT 100`) ทำให้โหลดได้ทันทีโดยไม่ต้องทำ Full Table Scan + Sort |
| `idx_message_status` | `messages` | `(status)` | ค้นหาข้อความที่สถานะยังไม่ `DELIVERED` / `READ` หรือสถานะ `PENDING` / `MULE_CARRIED` อย่างรวดเร็ว |
| `idx_pending_recipient` | `pending_messages` | `(recipientNodeId)` | ทันทีที่ Peer ออนไลน์ ระบบจะ Query `WHERE recipientNodeId = ? AND expireAt > ?` เพื่อ Flush คิวส่งทันที |
| `idx_processed_packets_received` | `processed_packets` | `(receivedAt)` | ใช้ล้าง Packet ID เก่าตามเวลา (Purge by Timestamp) โดยไม่ทำให้บล็อกการรับแพ็กเก็ตใหม่ |
| `idx_notices_expires` | `mesh_notices` | `(expiresAt)` | คัดกรองเฉพาะประกาศที่ยังไม่หมดอายุและล้างประกาศหมดอายุอัตโนมัติ |
| `idx_mule_recipient` | `mule_envelopes` | `(recipientNodeId)` | ตรวจสอบแบบ $O(\log n)$ ทันทีที่พบโหนดใหม่ใน Mesh ว่าในกระเป๋ามีซองจดหมายถึง `recipientNodeId` นี้หรือไม่ |
| `idx_mule_expires` | `mule_envelopes` | `(expiresAt)` | ล้างซองจดหมายที่หมดอายุเกิน 48 ชม. ออกจากเครื่องคนเดินสารโดยอัตโนมัติ |
| `idx_mule_receipts_created` | `mule_receipts` | `(createdAt)` | ล้างใบเสร็จยืนยันการส่งมอบที่เก่าเกิน 3 วันออกจากระบบ |

### นโยบายควบคุมขนาดฐานข้อมูลอัตโนมัติ (Auto-Purge & Retention Policies)
- **แชทสาธารณะ (`PUBLIC`)**: เก็บล่าสุดไม่เกิน **300 ข้อความ** (ยกเว้น `isSOS = 1`) และล้างข้อความที่เก่าเกิน **24 ชั่วโมง** ตอนเริ่มต้นแอป (`purgeExpiredPublicMessages`)
- **แชทส่วนตัว (`PEER_*`)**: เก็บได้สูงสุด **500 ข้อความต่อห้อง** (ยกเว้น `isSOS = 1`)
- **คิวฝากส่ง (`pending_messages`)**: หมดอายุใน **72 ชั่วโมง** / จำกัด 30 ข้อความต่อคน และ 200 ข้อความรวม
- **ซองคนเดินสาร (`mule_envelopes`) & ใบเสร็จ (`mule_receipts`)**: ซองหมดอายุใน **48 ชั่วโมง** / ใบเสร็จเก็บ **3 วัน**

### ประวัติการอัปเกรด Schema (Migration History V1 → V9)
| เวอร์ชัน | การเปลี่ยนแปลงโครงสร้างฐานข้อมูล |
| :---: | :--- |
| **V1** | สร้างตาราง `messages` + `idx_conversation_timestamp` + `idx_message_status` |
| **V2** | เพิ่มคอลัมน์สื่อ `mediaPath`, `mediaType`, `durationSeconds` ใน `messages` |
| **V3** | เพิ่มตาราง `pending_messages` + `idx_pending_recipient` (Store-and-Forward) |
| **V4** | เพิ่มตาราง `processed_packets` + `idx_processed_packets_received` (Anti-Replay) |
| **V5** | เพิ่มตาราง `mesh_notices` + `idx_notices_expires` (Offline Notice Board) |
| **V6** | เพิ่มตาราง `mule_envelopes` + `idx_mule_recipient` + `idx_mule_expires` (Data Mule) |
| **V7** | เพิ่มคอลัมน์ `maxHops` ใน `mule_envelopes` |
| **V8** | เพิ่มคอลัมน์ `recipientCallsign` ใน `mule_envelopes` |
| **V9** | เพิ่มตาราง `mule_receipts` + `idx_mule_receipts_created` และปรับค่าเริ่มต้น `maxHops = 5` |

---

## 5. โครงสร้างการจัดเก็บข้อมูลส่วนอื่นๆ (Secure Storage & SharedPreferences)

### 5.1 Hardware-Backed Secure Storage (`FlutterSecureStorage`)
| Key | รูปแบบข้อมูล | คำอธิบาย |
| :--- | :--- | :--- |
| `x25519_private_key` | 64-char Hex (32 bytes) | กุญแจส่วนตัว X25519 ประจำอุปกรณ์ เก็บใน Android Keystore / iOS Keychain |
| `x25519_public_key` | 64-char Hex (32 bytes) | กุญแจสาธารณะ X25519 ตามมาตรฐาน RFC 7748 (Auto-sync ใน `initKeys()`) |

### 5.2 SharedPreferences Keys
| Key | Service ที่ดูแล | รูปแบบข้อมูล | นโยบายแคช |
| :--- | :--- | :--- | :--- |
| `bantawan_peer_trust_store_v1` | `IdentityService` | JSON Map (`peerId → PeerTrust`) | ถาวร — เก็บ Public Key, SHA-256 Fingerprint และ Trust State |
| `cached_poi_facilities_v5` | `PoiCacheService` | JSON Array (`List<MedicalFacility>`) | ผสานข้อมูลใหม่-เก่าแบบ De-duplicate ด้วย ID |
| `cached_poi_metadata_v5` | `PoiCacheService` | JSON Array (`List<CacheMetadata>`) | สดใหม่ 24 ชม. / ล้างประวัติเก่าเกิน 7 วัน |
| `user_profile` | `ProfileService` | JSON Object (`name`, `bloodType`, `allergies`, `conditions`, Privacy flags) | ถาวรบนเครื่อง |
| `emergency_contacts` | `EmergencyContactService` | JSON Array (`[{name, phone, relationship}]`) | ถาวรบนเครื่อง |
| `selected_language` | `LanguageProvider` | String (`'th'` หรือ `'en'`) | ถาวรบนเครื่อง (ค่าเริ่มต้น `'th'`) |
