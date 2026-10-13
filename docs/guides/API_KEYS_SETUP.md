# การตั้งค่า API Key (ไม่ฝังคีย์ในซอร์สโค้ด)

แอปอ่านคีย์ Longdo Map จาก compile-time environment ผ่าน [`AppSecrets`](../../lib/core/config/app_secrets.dart)

## ตั้งค่าครั้งแรก

1. คัดลอกไฟล์ตัวอย่าง
   ```bash
   copy config\secrets.example.json config\secrets.json
   ```
2. แก้ `config/secrets.json` ใส่คีย์ที่ออกเอง (ไฟล์นี้อยู่ใน `.gitignore` จะไม่ถูก commit)
   ```json
   { "LONGDO_API_KEY": "<คีย์ของคุณ>" }
   ```
3. รันหรือบิลด์โดยส่งไฟล์ config
   ```bash
   flutter run --dart-define-from-file=config/secrets.json
   flutter build apk --release --dart-define-from-file=config/secrets.json
   ```

## พฤติกรรมเมื่อไม่มีคีย์
- เลเยอร์ไทล์จราจร (Longdo Traffic) จะไม่ถูกแสดง
- คำขอ Longdo REST/POI จะล้มเหลวและระบบถอยไปใช้แหล่งข้อมูลอื่น/แคชตามเดิม

## หมายเหตุ
- ค่าที่ส่งด้วย `--dart-define` ถูกฝังในไบนารีของแอป จึงกันคีย์หลุดผ่าน Git ได้ แต่ไม่ซ่อนคีย์จากผู้ที่ถอดแพ็กเกจ APK
- คีย์เดิมเคยอยู่ในประวัติ Git ของรีโพ ต้องยกเลิก/ออกคีย์ใหม่ที่ผู้ให้บริการ
