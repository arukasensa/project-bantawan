# บทคัดย่อ (Abstract)

**ชื่อโครงงาน:** ระบบสนับสนุนความปลอดภัยส่วนบุคคลบนสมาร์ทโฟน (BANTAWAN - SOS Premier)  
**ประเภทโครงงาน:** แอปพลิเคชันบนอุปกรณ์เคลื่อนที่ (Mobile Application)  

---

## บทคัดย่อภาษาไทย

โครงงานนี้มีวัตถุประสงค์เพื่อพัฒนาโมบายแอปพลิเคชันช่วยชีวิตและสื่อสารฉุกเฉินในสภาวะวิกฤตภายใต้ชื่อ **ระบบสนับสนุนความปลอดภัยส่วนบุคคลบนสมาร์ทโฟน ** ซึ่งถูกออกแบบตามสถาปัตยกรรมแบบการทำงานออฟไลน์เป็นหลัก (Offline-First Architecture) เพื่อรองรับการใช้งานในพื้นที่ไร้สัญญาณอินเทอร์เน็ตหรือระหว่างเกิดภัยพิบัติทางธรรมชาติ แอปพลิเคชันมีฟังก์ชันการทำงานหลัก 4 ส่วน ได้แก่ 1) ระบบสื่อสารไร้สายแบบไม่อาศัยเซิร์ฟเวอร์ (Off-Grid Mesh Communication) ผ่านเทคโนโลยี Google Nearby Connections (Bluetooth Low Energy และ Wi-Fi Direct) ร่วมกับการเข้ารหัสข้อมูลแบบ End-to-End Encryption (E2EE) ด้วยอัลกอริทึม SHA-256 และ HMAC-SHA256 เพื่อความคุ้มครองความปลอดภัยของข้อมูลฉุกเฉิน 2) ระบบแผนที่ฉุกเฉินออฟไลน์และการนำทางไปยังสถานพยาบาลรอบตัว โดยผสานข้อมูลจาก Longdo Map API, Overpass API (OpenStreetMap) และ OSRM Routing API 3) ระบบเฝ้าระวังภัยพิบัติและสภาพแวดล้อม โดยติดตามสภาพอากาศ สัญญาณเตือนภัย และดรรชนีฝุ่นละออง PM 2.5 ผ่าน Open-Meteo API และ 4) เครื่องมือช่วยชีวิตฉุกเฉิน ได้แก่ สัญญาณไฟฉายรหัสสื่อสาร SOS สัญญาณเสียงไซเรนเตือนภัย เข็มทิศดิจิทัล และคู่มือปฐมพยาบาลออฟไลน์พร้อมระบบอ่านออกเสียง (Text-to-Speech)

ผลการประเมินประสิทธิภาพของระบบสื่อสารเมช (อัตราความสำเร็จในการส่งข้อความ ความหน่วงเวลา และปริมาณแพ็กเก็ตควบคุมของกลไก Reverse-Path Unicast ACK) ผลการทดสอบแผนที่ออฟไลน์ และอัตราการใช้พลังงาน [รอผลทดสอบ] ส่วนความถูกต้องเชิงตรรกะของซอฟต์แวร์ได้รับการตรวจสอบด้วยชุดทดสอบอัตโนมัติ 13 ไฟล์ รวม 70 กรณีทดสอบ ซึ่งผ่านทั้งหมดเมื่อรันด้วยคำสั่ง flutter test เมื่อวันที่ 10 ตุลาคม พ.ศ. 2569 ทั้งนี้ชุดทดสอบดังกล่าวทำงานบน Dart VM ของเครื่องพัฒนา ไม่ได้ทดสอบฮาร์ดแวร์ไร้สายและเซนเซอร์บนอุปกรณ์จริง

**คำสำคัญ :** ระบบสื่อสารฉุกเฉินไร้สาย  เครือข่ายเมช  แผนที่ออฟไลน์  การเข้ารหัสแบบต้นทางถึงปลายทาง  การกู้ภัยพิบัติ

---

## English Abstract

This project aims to develop a mobile application for emergency survival and communication in crisis situations, named **BANTAWAN (SOS Premier)**. Designed around an Offline-First Architecture, the application guarantees operational capability in off-grid environments or during natural disasters when cellular networks fail. The system consists of four core functional modules: 1) Off-Grid Mesh Communication utilizing Google Nearby Connections (Bluetooth Low Energy and Wi-Fi Direct) secured with End-to-End Encryption (E2EE) via SHA-256 and HMAC-SHA256 algorithms; 2) Offline Emergency Mapping and Turn-by-Turn Navigation to nearby medical facilities, integrating data from Longdo Map API, Overpass API (OpenStreetMap), and OSRM Routing API; 3) Environmental and Disaster Risk Monitoring, tracking real-time weather and PM 2.5 air quality indices via Open-Meteo API; and 4) Emergency Survival Tools, including an SOS Morse Code flashlight strobe, high-frequency audio siren, digital compass, and an offline first-aid guide with Text-to-Speech capabilities.

Field results for the mesh communication layer (delivery ratio, latency, and control-packet overhead of the Reverse-Path Unicast ACK mechanism), offline map performance, and power consumption are [pending test results]. The logical correctness of the software was checked with 13 automated test files comprising 70 test cases, all of which passed when run with flutter test on 10 October 2026. These tests run on the host Dart VM and do not exercise the wireless hardware or sensors on physical devices.

**Keywords:** Emergency Wireless Communication, Mesh Network, Offline Map, End-to-End Encryption, Disaster Relief
