# BANTAWAN - ศูนย์รวมเอกสารทางเทคนิค (Documentation Hub)

ยินดีต้อนรับสู่ศูนย์รวมเอกสารข้อมูลเชิงเทคนิค สถาปัตยกรรมระบบ คู่มือการใช้งาน และเอกสารทางวิชาการทั้งหมดของโครงการ **BANTAWAN (Personal Safety Support & Emergency Communication System on Smartphones)**

---

## 📦 ชุดเอกสารมาตรฐานส่งโครงการ (7 Core Technical Documents + User Manual)

| ลำดับ | หมวดเอกสาร | รายละเอียดหลัก | ลิงก์เข้าชม |
| :---: | :--- | :--- | :--- |
| **1** | **README.md** | คำอธิบายโปรเจกต์ วิธีติดตั้ง รัน และตัวอย่างการใช้งานเบื้องต้น | [README.md](../README.md) |
| **2** | **Architecture Document** | แผนภาพสถาปัตยกรรมระบบ, เหตุผลการเลือกเทคโนโลยี และโครงสร้างโฟลเดอร์ | [SYSTEM_ARCHITECTURE.md](architecture/SYSTEM_ARCHITECTURE.md) |
| **3** | **API Documentation** | รายการ External REST API Endpoints ทั้งหมด, Request/Response JSON และตัวอย่างเรียกใช้ | [API_DOCUMENTATION.md](api/API_DOCUMENTATION.md) |
| **4** | **Database Schema** | ER Diagram (SQLite V9 — 6 ตาราง + 8 Indexes), ความสัมพันธ์, Keystore & SharedPreferences | [DATABASE_SCHEMA.md](architecture/DATABASE_SCHEMA.md) |
| **5** | **Setup & Configuration Guide** | Environment Variables (`config/secrets.json`), Dependencies, Permissions และ Deployment/CI-CD | [SETUP_AND_CONFIGURATION.md](guides/SETUP_AND_CONFIGURATION.md) |
| **6** | **Code Comments & Standards** | Coding Conventions, รูปแบบการคอมเมนต์ส่วนซับซ้อน และ Best Practices ประจำโปรเจกต์ | [CODING_STANDARDS.md](rules/CODING_STANDARDS.md) |
| **7** | **Known Issues & Future Plans** | ปัญหา/ข้อจำกัดที่ทราบ, ฟีเจอร์ที่พัฒนาแล้ว และแผนการพัฒนาต่อยอดในอนาคต | [KNOWN_ISSUES_AND_FUTURE_PLANS.md](modules/KNOWN_ISSUES_AND_FUTURE_PLANS.md) |
| **📘** | **System User Manual** | คู่มือการใช้งานระบบฉบับสมบูรณ์พร้อมภาพหน้าจอจริง 16 หน้า (HTML Export PDF A4 & Markdown) | [index.html](user_manual/index.html) \| [USER_MANUAL.md](user_manual/USER_MANUAL.md) |

---

## 🗺️ เอกสารเสริมและเอกสารวิชาการทั้งหมด (Additional & Academic Docs)

### 🏛️ สถาปัตยกรรมเชิงลึก (Deep-Dive Architecture)
| เอกสาร | รายละเอียดและขอบเขต | ลิงก์เข้าชม |
| :--- | :--- | :--- |
| **Mesh Routing Protocol** | เจาะลึกวิทยุสื่อสาร P2P Mesh, Multi-hop Relay 5 ทอด, Reverse-Path ACK, Data Mule | [MESH_ROUTING.md](architecture/MESH_ROUTING.md) |
| **Offline-First Design** | กลยุทธ์การทำงานออฟไลน์, Slippy Map Tiling Scheme, SQLite V9 Persistence | [OFFLINE_DESIGN.md](architecture/OFFLINE_DESIGN.md) |

### 🧩 ข้อมูลมอดูลระบบ (Modules & Guides)
| เอกสาร | รายละเอียดและขอบเขต | ลิงก์เข้าชม |
| :--- | :--- | :--- |
| **Map Module** | ระบบแผนที่ 3 สไตล์, Tile Caching, POI Pipeline, OSRM/Direct Bearing Routing | [MAP_MODULE.md](modules/MAP_MODULE.md) |
| **Feature Catalog** | รายการฟังก์ชันการทำงานทั้งหมดของระบบ | [FEATURES.md](modules/FEATURES.md) |
| **API Keys Setup** | ขั้นตอนตั้งค่า `config/secrets.json` สำหรับ `LONGDO_API_KEY` | [API_KEYS_SETUP.md](guides/API_KEYS_SETUP.md) |
| **Installation & Deployment** | คู่มือติดตั้งเบื้องต้นและขั้นตอนสร้างไฟล์ Release APK / AAB | [INSTALL.md](guides/INSTALL.md) \| [DEPLOYMENT.md](guides/DEPLOYMENT.md) |
| **Troubleshooting Guide** | วิธีแก้ไขปัญหาพบบ่อย (บลูทูธไม่เจอ, แผนที่ออฟไลน์, Doze Mode) | [TROUBLESHOOTING.md](guides/TROUBLESHOOTING.md) |
| **AI Rules & Contributing** | ข้อบังคับการทำงานร่วมกับ AI และมารยาทการส่งโค้ด | [AI_RULES.md](rules/AI_RULES.md) \| [CONTRIBUTING.md](../CONTRIBUTING.md) |

### 🎓 เอกสารเชิงวิชาการและโครงงาน (Academic & Thesis)
| เอกสาร | รายละเอียดและขอบเขต | ลิงก์เข้าชม |
| :--- | :--- | :--- |
| **Project Abstract** | บทคัดย่อโครงงานวิจัย (ภาษาไทยและภาษาอังกฤษ) | [ABSTRACT.md](academic/ABSTRACT.md) |
| **Chapter 3 Methodology** | ระเบียบวิธีวิจัยและขั้นตอนการออกแบบสถาปัตยกรรมระบบ | [CHAPTER3_METHODOLOGY.md](academic/CHAPTER3_METHODOLOGY.md) |
| **Project Scope** | ขอบเขตของโครงการ กลุ่มเป้าหมาย และตัวชี้วัดความสำเร็จ | [PROJECT_SCOPE.md](academic/PROJECT_SCOPE.md) |
| **Theory & Technology** | ทฤษฎีเครือข่าย Ad-hoc, การเข้ารหัสลับ, และระบบสารสนเทศภูมิศาสตร์ | [THEORY_AND_TECHNOLOGY.md](academic/THEORY_AND_TECHNOLOGY.md) |
| **Engineering Log** | บันทึกประวัติการพัฒนาและแก้ไขระบบเชิงวิศวกรรม | [AI_ENGINEERING_LOG.md](academic/AI_ENGINEERING_LOG.md) |
