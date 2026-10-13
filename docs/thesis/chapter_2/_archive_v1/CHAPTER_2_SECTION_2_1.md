# บทที่ 2 ทฤษฎีและงานวิจัยที่เกี่ยวข้อง
## 2.1 สถาปัตยกรรมแอปพลิเคชันและการจัดการสถานะบนอุปกรณ์เคลื่อนที่ (Mobile Application Architecture and State Management)

การพัฒนาแอปพลิเคชันสำหรับภารกิจสนับสนุนความปลอดภัยและเอาชีวิตรอดในภาวะวิกฤตที่ต้องทำงานภายใต้สภาวะตัดขาดจากอินเทอร์เน็ต (Offline-First Environment) จำเป็นต้องอาศัยโครงสร้างพื้นฐานทางซอฟต์แวร์ที่มีความเสถียร ประมวลผลได้รวดเร็วทันท่วงที มีอัตราการตอบสนองระดับต่ำกว่าวินาที และใช้ทรัพยากรระบบอย่างคุ้มค่า หัวข้อนี้จึงนำเสนอทฤษฎี หลักการ และโครงสร้างสถาปัตยกรรมทางซอฟต์แวร์ที่ใช้เป็นรากฐานในการพัฒนาระบบ BANTAWAN

---

### 2.1.1 ภาษา Dart และการประมวลผลแบบ Ahead-Of-Time (AOT Compilation)

#### (ก) นิยามและหลักการทำงาน
ภาษา Dart เป็นภาษาโปรแกรมเชิงวัตถุ (Object-Oriented Programming Language) แบบกำหนดชนิดข้อมูลชัดเจน (Strongly Typed) ที่รองรับการพัฒนาซอฟต์แวร์หลายแพลตฟอร์ม ออกแบบโดยบริษัท Google [ต้องการอ้างอิง: Dart programming language specification and type system] คุณลักษณะเด่นเชิงสถาปัตยกรรมของภาษา Dart คือการมีระบบคอมไพเลอร์แบบคู่ขนาน 2 โหมดการทำงาน (Dual-Mode Compilation Pipeline) ได้แก่:

1. **การแปลคำสั่งขณะรันไทม์ (Just-In-Time Compilation: JIT):** ใช้ในระหว่างขั้นตอนการพัฒนาซอฟต์แวร์ (Development Phase) ทำงานร่วมกับ Dart Virtual Machine (Dart VM) เพื่อเปิดใช้งานคุณสมบัติการสะท้อนการเปลี่ยนแปลงแบบทันที (Stateful Hot Reload) ทำให้วิศวกรซอฟต์แวร์สามารถปรับแก้โค้ดและเห็นผลลัพธ์บนอุปกรณ์ได้ภายในเสี้ยววินาทีโดยไม่สูญเสียสถานะปัจจุบันของแอปพลิเคชัน
2. **การคอมไพล์ล่วงหน้าเป็นรหัสเครื่อง (Ahead-Of-Time Compilation: AOT):** ใช้ในขั้นตอนการสร้างแอปพลิเคชันเพื่อนำไปใช้งานจริง (Production Build) คอมไพเลอร์ `dart2native` หรือ Flutter Build Pipeline จะทำการแปลงซอร์สโค้ดภาษา Dart ทั้งหมด รวมถึงไลบรารีที่เกี่ยวข้อง ให้กลายเป็นภาษาเครื่องฐานสอง (Native Machine Code: ARM64 หรือ ARMv7 สำหรับอุปกรณ์ Android) โดยตรงก่อนการติดตั้งลงบนอุปกรณ์จริง [ต้องการอ้างอิง: Dart AOT compilation architecture and ARM binary execution]

```mermaid
flowchart LR
    subgraph DevMode["วงจรการพัฒนา (Development Mode)"]
        SrcDev["ซอร์สโค้ดภาษา Dart"] --> JITComp["JIT Compiler & Dart VM"]
        JITComp --> HotReload["Stateful Hot Reload\n(วิเคราะห์และอัปเดตโค้ดในหน่วยความจำทันที)"]
    end

    subgraph ProdMode["วงจรการใช้งานจริง (Production Mode)"]
        SrcProd["ซอร์สโค้ดภาษา Dart"] --> AOTComp["AOT Compiler (dart2native)"]
        AOTComp --> Snapshot["ARM64 / ARMv7 Machine Code\n(ELF Binary / App Snapshot)"]
        Snapshot --> DirectCPU["ประมวลผลบนหน่วยประมวลผลกลาง (CPU Direct Execution)\nปราศจาก Bytecode Interpreter Overhead"]
    end
```
<div align="center"><b>รูปที่ 2.1: วงจรการประมวลผลภาษา Dart แบบ JIT สำหรับการพัฒนา และ AOT สำหรับการใช้งานจริง</b></div>

การคอมไพล์แบบ AOT ทำงานประสานกับการวิเคราะห์โค้ดเพื่อตัดส่วนที่ไม่ถูกเรียกใช้ทิ้ง (Tree Shaking) ทำให้ไบนารีมีขนาดกะทัดรัด และอาศัยกลไกการจัดการหน่วยความจำแบบเก็บขยะอัตโนมัติ (Generational Garbage Collection) ซึ่งแบ่งการจัดสรรออบเจกต์ออกเป็นช่วงอายุสั้น (Young Generation) และช่วงอายุยาว (Old Generation) ช่วยลดปัญหาการหยุดชะงักของเธรดประมวลผล (UI Frame Dropping) ได้อย่างมีนัยสำคัญ

#### (ข) ข้อดีและข้อจำกัด
* **ข้อดี:**
  1. *เวลาเริ่มต้นแอปพลิเคชันสั้นมาก (Near-Instant Startup Time):* เนื่องจากโค้ดถูกคอมไพล์เป็นรหัสเครื่องสมบูรณ์แล้ว ระบบจึงไม่ต้องเสียเวลาโหลดล่าช้าจากการแปลง Bytecode หรือตีความคำสั่ง (Interpretation) ในขณะเริ่มระบบ
  2. *ประสิทธิภาพการคำนวณคณิตศาสตร์สูงคงที่ (Predictable High Performance):* ปราศจากความล่าช้าแฝงของ JIT Deoptimization เหมาะสมอย่างยิ่งสำหรับงานประมวลผลคณิตศาสตร์หนัก เช่น การคำนวณ Montgomery Ladder บนเส้นโค้งวงรี X25519 และการแปลงบล็อกไซเฟอร์ AES-256
  3. *ความปลอดภัยของไบนารี (Binary Hardening):* ซอร์สโค้ดถูกแปลงเป็น Machine Code ทำให้การทำวิศวกรรมย้อนกลับ (Reverse Engineering) เพื่อแกะโครงสร้างอัลกอริทึมทำได้ยากกว่าแอปพลิเคชันที่รันบนสภาพแวดล้อม Bytecode ทั่วไป
* **ข้อจำกัด:**
  1. *ขาดความสามารถในการโหลดโค้ดแบบพลวัต (No Dynamic Code Loading):* ในโหมด AOT ระบบจะไม่อนุญาตให้มีการประเมินสตริงเป็นโค้ด (`eval`) หรือโหลดไลบรารีโค้ดเพิ่มเติมในขณะรันไทม์ ทำให้ทุกตรรกะการทำงานต้องถูกรวมและคอมไพล์ตั้งแต่ต้น
  2. *ขนาดไฟล์แพ็กเกจ (Binary Footprint):* เนื่องจากต้องบรรจุรันไทม์พื้นฐานและโครงสร้าง Machine Code ทั้งหมด ส่งผลให้ขนาดไฟล์ติดตั้งขั้นต่ำมีขนาดใหญ่กว่าแอปพลิเคชันเนทีฟที่เขียนด้วยภาษา C บริสุทธิ์เล็กน้อย

#### (ค) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในโครงงาน BANTAWAN ตัวแอปพลิเคชันกำหนดสภาพแวดล้อมการทำงานด้วยภาษา Dart SDK เวอร์ชัน `^3.10.4` ตามที่ระบุไว้ในไฟล์ [pubspec.yaml](file:///f:/flutter1/flutter1/pubspec.yaml) บรรทัดที่ 21–22 การประมวลผลแบบ AOT ถูกนำมาใช้เป็นแกนหลักในการขับเคลื่อนส่วนงานสำคัญ ดังนี้:
1. **เอนจินการเข้ารหัสลับแบบเพียวดาร์ต (Pure Dart Cryptography Engine):** ในไฟล์ [lib/features/chat/services/crypto_mesh_service.dart](file:///f:/flutter1/flutter1/lib/features/chat/services/crypto_mesh_service.dart) ระบบได้พัฒนาอัลกอริทึมการแลกเปลี่ยนกุญแจ X25519 Montgomery Ladder, การสกัดกุญแจ HKDF-SHA256, และการเข้ารหัสลับแบบบล็อก AES-256 (FIPS 197) ด้วยภาษา Dart ทั้งหมดโดยไม่พึ่งพา C-Bindings ภายนอก การคอมไพล์แบบ AOT ช่วยให้อัลกอริทึมเหล่านี้ทำงานได้ด้วยความเร็วระดับภาษาเครื่อง ทำให้การเข้ารหัสข้อความและซองจดหมายฉุกเฉินเสร็จสิ้นในระดับมิลลิวินาที
2. **การลดทอนความหน่วงในสภาวะฉุกเฉิน (Zero Latency Execution):** เมื่อผู้ใช้กดปุ่ม SOS ฉุกเฉินใน [lib/features/emergency/](file:///f:/flutter1/flutter1/lib/features/emergency/) คำสั่งจะถูกส่งตรงเข้าสู่การประมวลผลของ CPU โดยปราศจากการตีความซ้ำซ้อน ส่งผลให้เสียงไซเรนและสัญญาณไฟกระพริบทำงานได้ทันที

---

### 2.1.2 สถาปัตยกรรมและวงจรการทำงานของ Flutter Framework

#### (ก) นิยามและหลักการทำงาน
Flutter คือชุดพัฒนาซอฟต์แวร์ส่วนต่อประสานผู้ใช้แบบโอเพนซอร์ส (UI Software Development Kit) ที่พัฒนาโดยบริษัท Google [ต้องการอ้างอิง: Flutter architectural design and rendering pipeline] สถาปัตยกรรมของ Flutter มีความแตกต่างจากเฟรมเวิร์กข้ามแพลตฟอร์มแบบดั้งเดิม (เช่น React Native หรือ Apache Cordova) เนื่องจาก Flutter ไม่ได้ใช้ Native OEM Widgets ผ่าน JavaScript Bridge แต่ใช้สถาปัตยกรรมแบบเรนเดอร์กราฟิกอิสระด้วยตนเองทั้งหมดผ่านเอนจินแสดงผลกราฟิกประสิทธิภาพสูง

สถาปัตยกรรมของ Flutter แบ่งออกเป็น 3 ระดับชั้นหลัก (Layered Architecture):
1. **Framework Layer (ระดับภาษา Dart):** เป็นระดับที่นักพัฒนาปฏิสัมพันธ์ด้วยโดยตรง ประกอบด้วยวิดเจ็ตส่วนติดต่อผู้ใช้ (Widgets: Material Design และ Cupertino), ระบบจัดการอนิเมชัน (Animation), การจัดการท่าทางนิ้วสัมผัส (Gestures), และระบบแสดงผลภาพวาด (Rendering Tree)
2. **Engine Layer (ระดับภาษา C/C++):** ทำหน้าที่เป็นแกนประมวลผลหลัก ประกอบด้วยเอนจินเรนเดอร์ภาพกราฟิก (Skia Graphics Engine ในระบบ Android ทั่วไป หรือ Impeller ในสถาปัตยกรรมรุ่นใหม่), Dart Runtime, ระบบจัดการข้อความและฟอนต์ (Text Layout via HarfBuzz/Minikin), และระบบประมวลผลเหตุการณ์ (Event Loop)
3. **Embedder / Platform Shell (ระดับระบบปฏิบัติการ):** ทำหน้าที่ประสานงานกับระบบปฏิบัติการเป้าหมาย (Android Shell) รับผิดชอบการจัดสรรพื้นผิววาดภาพกราฟิก (Surface Allocation ผ่าน `FlutterActivity` และ `SurfaceView`), การรับเหตุการณ์การสัมผัสจอภาพ, และการจัดเตรียมช่องทางการสื่อสารระดับล่าง (Platform Channels) ระหว่าง Dart และระบบปฏิบัติการ Android

```mermaid
flowchart TD
    subgraph FrameworkLayer["1. Framework Layer (ภาษา Dart)"]
        Widgets["วิดเจ็ตระดับสูง (Material / Cupertino / Tactical UI)"]
        Rendering["ระบบวาดและคำนวณเลย์เอาต์ (RenderObject Tree)"]
        Animation["ระบบคำนวณการเคลื่อนไหวและท่าทาง (Gestures & Animation)"]
        Widgets --> Rendering --> Animation
    end

    subgraph EngineLayer["2. Engine Layer (ภาษา C/C++)"]
        GraphicsEngine["เอนจินเรนเดอร์ภาพ (Skia 2D Graphics Engine)"]
        DartVM["สภาพแวดล้อมรันไทม์ภาษา Dart (Dart Runtime)"]
        TextLayout["ระบบจัดวางอักขระและฟอนต์ (HarfBuzz Text Layout)"]
        GraphicsEngine --- DartVM --- TextLayout
    end

    subgraph PlatformLayer["3. Platform Embedder (ระบบปฏิบัติการ Android)"]
        Surface["SurfaceView / TextureView (OpenGL ES / Vulkan)"]
        PlatformChannels["ช่องทางส่งสารระดับล่าง (MethodChannel / EventChannel)"]
        AndroidServices["บริการระบบ (Location, Bluetooth, Keystore, Notifications)"]
        Surface --- PlatformChannels --- AndroidServices
    end

    FrameworkLayer --> EngineLayer
    EngineLayer --> PlatformLayer
```
<div align="center"><b>รูปที่ 2.2: สถาปัตยกรรม 3 ระดับชั้นของ Flutter Framework และการเชื่อมต่อสู่แพลตฟอร์ม Android</b></div>

วงจรการเรนเดอร์ภาพของ Flutter ทำงานประสานกับสัญญาณนาฬิกาอัตราการรีเฟรชหน้าจอ (VSYNC Signal) ที่ 60 ถึง 120 เฟรมต่อวินาที (FPS) โดยผ่าน 4 ขั้นตอนต่อเนื่อง: (1) Animate (คำนวณการเปลี่ยนแปลงสถานะ) $\rightarrow$ (2) Build (สร้าง Widget Tree) $\rightarrow$ (3) Layout (คำนวณพิกัดและขนาดกล่องสี่เหลี่ยมตามข้อจำกัด Box Constraints) $\rightarrow$ (4) Paint (วาดภาพลงบนผืนผ้าใบ Canvas) และส่งต่อไปยัง Compositing เพื่อให้ GPU ประมวลผล

#### (ข) ข้อดีและข้อจำกัด
* **ข้อดี:**
  1. *ความสม่ำเสมอของส่วนต่อประสานผู้ใช้ (Pixel-Perfect Uniformity):* การวาดทุกพิกเซลผ่านกราฟิกเอนจินของตนเอง ทำให้หน้าตาของปุ่ม แผนที่ และแผงควบคุมบนอุปกรณ์ Android ทุกยี่ห้อและทุกเวอร์ชัน (ตั้งแต่ Android 5.0 Lollipop ขึ้นไป) แสดงผลเหมือนกันทุกประการ ปราศจากปัญหาความเพี้ยนของ UI จากการปรับแต่งระบบของผู้ผลิต (OEM Fragmentation)
  2. *อัตราการตอบสนองที่ราบรื่น (60/120 FPS High Performance):* เนื่องจากการประมวลผลส่วนใหญ่เกิดขึ้นบนภาษาเครื่องและส่งคำสั่งวาดภาพไปยัง GPU โดยตรง ทำให้ไม่เกิดคอขวดของการสลับบริบท (Bridge Context Switch Overhead)
* **ข้อจำกัด:**
  1. *การใช้ช่องทางเชื่อมต่อข้ามแพลตฟอร์ม (Platform Channel Serialization Cost):* เมื่อระบบจำเป็นต้องเข้าถึงฮาร์ดแวร์ระดับล่างของ Android (เช่น การสแกน Bluetooth Low Energy ผ่าน Google Nearby Connections) ข้อมูลจะต้องถูกแปลงรูป (Serialize/Deserialize) ข้ามขอบเขตระหว่างภาษา Dart และภาษา Java/Kotlin ซึ่งอาจก่อให้เกิดความล่าช้าเล็กน้อยหากมีการส่งข้อมูลขนาดใหญ่ต่อเนื่อง
  2. *การใช้หน่วยความจำสูงกว่าเนทีฟบริสุทธิ์:* เนื่องจากการโหลดรันไทม์เอนจินกราฟิกของตนเองขึ้นสู่ RAM ส่งผลให้แอปพลิเคชันบริโภคหน่วยความจำพื้นฐานเริ่มต้นประมาณ 30–40 MB

#### (ค) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในระบบ BANTAWAN โครงสร้างไฟล์ [lib/main.dart](file:///f:/flutter1/flutter1/lib/main.dart) ทำหน้าที่เริ่มต้นวงจรการทำงานด้วยคำสั่ง `WidgetsFlutterBinding.ensureInitialized()` ที่บรรทัด 46 เพื่อเตรียมความพร้อมของ Engine Layer และ Platform Channels ก่อนเริ่มโหลด UI สถาปัตยกรรมของ Flutter ถูกนำมาประยุกต์ใช้งานดังนี้:
1. **การปรับแต่งธีมสไตล์ยุทธวิธี (Tactical Dark UI Palette):** ใช้ประโยชน์จากการควบคุมการวาดภาพอิสระของ Flutter ในการออกแบบอินเทอร์เฟซแบบความคมชัดสูงพื้นหลังดำสนิท (AMOLED Pure Black `#070B14`) และชุดไอคอนทางยุทธวิธีใน [lib/features/home/](file:///f:/flutter1/flutter1/lib/features/home/) และ [lib/features/emergency/](file:///f:/flutter1/flutter1/lib/features/emergency/) เพื่อการมองเห็นที่ชัดเจนในสถานการณ์ภัยพิบัติและการประหยัดพลังงาน
2. **การเรนเดอร์แผนที่ออฟไลน์แบบเรียลไทม์:** ใช้คอมโพเนนต์ `FlutterMap` ใน [lib/features/map/screens/map_screen.dart](file:///f:/flutter1/flutter1/lib/features/map/screens/map_screen.dart) ซึ่งวาดกระเบื้องแผนที่และเส้นทางโพลีไลน์ (Polyline Layer) ซ้อนทับบนผืนผ้าใบ Canvas ได้อย่างลื่นไหลโดยไม่อาศัย Google Maps API ในโหมดออฟไลน์

---

### 2.1.3 รูปแบบสถาปัตยกรรมแบบ Feature-First Architecture

#### (ก) นิยามและหลักการทำงาน
Feature-First Architecture (หรือโครงสร้างตามขอบเขตหน้าที่) คือรูปแบบการจัดวางโครงสร้างโค้ดและโมดูลของซอฟต์แวร์โดยยึด "ฟังก์ชันการทำงานหลักของผู้ใช้" (Domain Feature) เป็นเกณฑ์ในการแบ่งโฟลเดอร์ แทนที่รูปแบบดั้งเดิมอย่าง Layer-First Architecture ที่มักแยกโฟลเดอร์ตามประเภทของไฟล์ทางเทคนิค (เช่น แยกเป็นโฟลเดอร์ `screens/`, `models/`, `controllers/` ขนาดใหญ่) [ต้องการอ้างอิง: Modular mobile application architecture and Domain-Driven Design patterns]

หลักการสำคัญของ Feature-First ประกอบด้วย:
1. **การรวมกลุ่มตามหน้าที่ (High Functional Cohesion):** โค้ดที่ทำงานร่วมกันเพื่อตอบสนองฟีเจอร์ใดฟีเจอร์หนึ่ง (เช่น หน้าจอ UI, เซอร์วิสประมวลผล, โมเดลข้อมูล, และวิดเจ็ตย่อย) จะถูกจัดเก็บอยู่ร่วมกันภายในแพ็กเกจของฟีเจอร์นั้น
2. **การตัดการพึ่งพาซึ่งกันและกัน (Loose Coupling):** แต่ละฟีเจอร์จะถูกออกแบบให้เป็นอิสระต่อกันมากที่สุด และมีขอบเขตการทำงาน (Bounded Context) ที่ชัดเจน
3. **การแยกส่วนประกอบส่วนกลาง (Core Abstraction):** ฟังก์ชันพื้นฐานที่เป็นสาธารณูปโภคส่วนกลางของระบบ เช่น ฐานข้อมูลท้องถิ่น, การตั้งค่าระบบ, และระบบการนำทาง จะถูกแยกไว้ในโมดูล `core/` เพื่อให้ทุกฟีเจอร์สามารถเรียกใช้งานร่วมกันได้โดยไม่เกิดการอ้างอิงแบบวงกลม (Circular Dependencies)

```mermaid
graph TD
    Root["lib/ (โครงสร้างซอร์สโค้ดระบบ BANTAWAN)"]
    
    subgraph CoreModule["lib/core/ (แกนกลางระบบ)"]
        Config["config/ (ความลับและการกำหนดค่า)"]
        DB["database/ (ส่วนติดต่อฐานข้อมูล)"]
        Theme["theme/ (รูปแบบสีและธีม)"]
        Utils["utils/ (เครื่องมืออำนวยความสะดวก)"]
    end

    subgraph FeatureModules["lib/features/ (โมดูลตามฟังก์ชันการทำงาน)"]
        Chat["chat/ (ระบบส่งข้อความเมชและ E2EE)"]
        Map["map/ (ระบบแผนที่และสถานพยาบาล)"]
        Emergency["emergency/ (ปุ่ม SOS และการตรวจจับความปลอดภัย)"]
        FirstAid["first_aid/ (คู่มือปฐมพยาบาลและเสียงสังเคราะห์)"]
        Survival["survival/ (เข็มทิศเรดาร์และสถานะอุปกรณ์)"]
        Weather["weather/ (สภาพอากาศและดัชนี PM2.5)"]
        Home["home/ (หน้าหลักและการตั้งค่าภาษา)"]
        Notifications["notifications/ (ระบบแจ้งเตือนฉุกเฉิน)"]
    end

    subgraph SharedModule["lib/providers/ & lib/repositories/"]
        GlobalProviders["ผู้ให้บริการสถานะระดับสากล (Global State)"]
    end

    Root --> CoreModule
    Root --> FeatureModules
    Root --> SharedModule
    FeatureModules --> CoreModule
```
<div align="center"><b>รูปที่ 2.3: ผังโครงสร้างโฟลเดอร์แบบ Feature-First Architecture ของระบบ BANTAWAN</b></div>

#### (ข) ข้อดีและข้อจำกัด
* **ข้อดี:**
  1. *การดูแลและปรับปรุงรักษาทำได้รวดเร็ว (Maintainability & Scalability):* เมื่อวิศวกรต้องการปรับแก้ตรรกะของระบบแชทเมช ไฟล์ที่เกี่ยวข้องทั้งหมดจะอยู่รวมกันใน `lib/features/chat/` ทำให้ไม่ต้องสลับไปมาระหว่างโฟลเดอร์ต่างๆ ที่อยู่ห่างไกลกัน
  2. *การทดสอบระดับหน่วยมีความเป็นอิสระ (Isolated Testability):* ฟีเจอร์แต่ละส่วนมีขอบเขตการทำงานที่ชัดเจน สามารถจำลองข้อมูล (Mock Data) และเขียนชุดทดสอบยูนิตเทสต์เพื่อตรวจสอบตรรกะเฉพาะส่วนได้อย่างสมบูรณ์
  3. *การจำกัดขอบเขตของข้อผิดพลาด (Fault Domain Isolation):* ความผิดพลาดหรือข้อขัดข้องที่เกิดขึ้นภายในฟีเจอร์หนึ่ง (เช่น เซ็นเซอร์วัดก้าวเดินในฟีเจอร์เดินป่าขัดข้อง) จะไม่ส่งผลกระทบให้การทำงานของระบบแชทฉุกเฉินหรือระบบ SOS พังทลายลง
* **ข้อจำกัด:**
  1. *การออกแบบความสัมพันธ์ระหว่างฟีเจอร์มีความซับซ้อน (Cross-Feature Communication Overhead):* ในกรณีที่ฟีเจอร์หนึ่งต้องการเรียกใช้ข้อมูลจากอีกฟีเจอร์หนึ่ง (เช่น ฟีเจอร์แชทต้องการพิกัดตำแหน่งจากฟีเจอร์แผนที่) จะต้องออกแบบจุดเชื่อมต่อผ่าน Service Layer หรือ Global State Provider เพื่อป้องกันการผูกติดกันของโค้ด

#### (ค) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ระบบ BANTAWAN ได้ปรับปรุงโครงสร้างจากเดิมที่เป็นสถาปัตยกรรมแบบรวมศูนย์ เข้าสู่ **Feature-First Architecture** อย่างสมบูรณ์ โดยแบ่งออกเป็น 8 โมดูลหลักภายใต้ไดเรกทอรี [lib/features/](file:///f:/flutter1/flutter1/lib/features/):
1. [lib/features/chat/](file:///f:/flutter1/flutter1/lib/features/chat/): รวบรวมหน้าจอแชทเมช (`nearby_chat_screen.dart`), โมเดลข้อความและซองจดหมาย (`mule_envelope.dart`, `mesh_notice.dart`), เซอร์วิสเข้ารหัสลับ (`crypto_mesh_service.dart`), ฐานข้อมูลแชท (`chat_database_helper.dart`), และระบบเชื่อมต่อ P2P (`nearby_service.dart`)
2. [lib/features/map/](file:///f:/flutter1/flutter1/lib/features/map/): จัดการหน้าจอแผนที่ไฮบริด, การเรนเดอร์กระเบื้องออฟไลน์ (`map_offline_service.dart`), และการแสดงผลจุดพิกัดสถานพยาบาล
3. [lib/features/emergency/](file:///f:/flutter1/flutter1/lib/features/emergency/): จัดการตรรกะปุ่มขอความช่วยเหลือฉุกเฉิน (SOS Emergency Trigger), ระบบส่งเสียงไซเรน, และบริการตรวจสอบความปลอดภัยของผู้ใช้ (`safety_check_service.dart`)
4. [lib/features/first_aid/](file:///f:/flutter1/flutter1/lib/features/first_aid/): รวบรวมแนวทางการปฐมพยาบาล 15 หมวดหมู่ฉุกเฉิน, ระบบสังเคราะห์เสียงพูดภาษาไทย (Text-to-Speech), และจังหวะเครื่องเคาะ CPR Metronome
5. [lib/features/survival/](file:///f:/flutter1/flutter1/lib/features/survival/): จัดการเซ็นเซอร์เข็มทิศเรดาร์ดิจิทัล, การติดตามระยะทางเดินป่า (`hike_service.dart`), และการตรวจสอบระดับพลังงานของอุปกรณ์ (`device_health_service.dart`)
6. [lib/features/weather/](file:///f:/flutter1/flutter1/lib/features/weather/): จัดการเชื่อมต่อ Open-Meteo API เพื่อพยากรณ์อากาศและรายงานดัชนีคุณภาพอากาศ (PM2.5) ในโหมดออนไลน์
7. [lib/features/home/](file:///f:/flutter1/flutter1/lib/features/home/): หน้าจอศูนย์กลางยุทธวิธี (Tactical Dashboard), การควบคุมการเชื่อมต่อ (`connectivity_service.dart`), และการจัดการภาษาของแอปพลิเคชัน
8. [lib/features/notifications/](file:///f:/flutter1/flutter1/lib/features/notifications/): การแจ้งเตือนฉุกเฉินระดับระบบบนอุปกรณ์ Android (`notification_service.dart`)

โครงสร้างที่เป็นระบบนี้ทำให้โครงงาน BANTAWAN สามารถผ่านชุดทดสอบแบบอัตโนมัติได้อย่างมีประสิทธิภาพและรองรับการขยายตัวในอนาคต

---

### 2.1.4 หลักการจัดการสถานะแอปพลิเคชันด้วย Provider Pattern (ChangeNotifier & MultiProvider)

#### (ก) นิยามและหลักการทำงาน
การจัดการสถานะ (State Management) เป็นหัวใจสำคัญของแอปพลิเคชันบนอุปกรณ์เคลื่อนที่ เพื่อให้การเปลี่ยนแปลงข้อมูลในหน่วยความจำสะท้อนผลไปยังส่วนต่อประสานผู้ใช้ได้อย่างถูกต้องและมีประสิทธิภาพตามหลักการทางคณิตศาสตร์ $UI = f(State)$ [ต้องการอ้างอิง: Reactive programming and State Management in declarative UI frameworks]

แพ็กเกจ `provider` (ในโครงการใช้เวอร์ชัน `^6.1.1` [pubspec.yaml](file:///f:/flutter1/flutter1/pubspec.yaml#L47)) ทำหน้าที่เป็นตัวห่อหุ้มกลไก `InheritedWidget` ดั้งเดิมของ Flutter ให้ใช้งานได้ง่ายและปลอดภัยยิ่งขึ้นตามรูปแบบ **Observer Pattern** ร่วมกับ **Dependency Injection** โดยมีกลไกการทำงาน 3 องค์ประกอบหลัก:
1. **`ChangeNotifier` (ผู้ผลิตสถานะ: Observable/Subject):** เป็นคลาสพื้นฐานที่เก็บรักษาข้อมูลสถานะของระบบ เมื่อข้อมูลมีการเปลี่ยนแปลง (State Mutation) จะทำการส่งสัญญาณแจ้งเตือนไปยังผู้ติดตามผ่านเมธอด `notifyListeners()`
2. **`ChangeNotifierProvider` & `MultiProvider` (ผู้ฉีดสถานะ: Dependency Injector):** ทำหน้าที่ถือครองออบเจกต์ `ChangeNotifier` และส่งผ่านลงไปยังลำดับชั้นของ Widget Tree ทำให้วิดเจ็ตในระดับลึกลงไปสามารถเข้าถึงสถานะได้โดยไม่ต้องส่งผ่านตัวแปรทาง Constructor (กำจัดปัญหา Prop Drilling)
3. **`Consumer` & `context.watch()` (ผู้บริโภคสถานะ: Observer/Subscriber):** ทำหน้าที่ลงทะเบียนเพื่อรับฟังการแจ้งเตือนจาก `ChangeNotifier` เมื่อเกิดการเรียก `notifyListeners()` วิดเจ็ตเฉพาะส่วนที่ผูกกับตัวแปรนั้นจะถูกสั่งให้เรนเดอร์ใหม่ (Rebuild) ทันที ในขณะที่วิดเจ็ตอื่นที่ไม่มีการเปลี่ยนแปลงจะไม่ถูกกระทบ

```mermaid
sequenceDiagram
    autonumber
    actor User as ผู้ใช้งาน (UI Interaction)
    participant Widget as วิดเจ็ตหน้าจอ (Consumer / UI)
    participant Provider as ผู้จัดการสถานะ (ChangeNotifier Provider)
    participant Service as เซอร์วิสประมวลผล (Background Service / DB)

    User->>Widget: กดปุ่มหรือกระทำการใดๆ บนหน้าจอ
    Widget->>Provider: เรียกใช้ฟังก์ชันปรับปรุงสถานะ (Action Method)
    Provider->>Service: สั่งการประมวลผลระดับล่าง (เช่น บันทึก DB, ส่งคลื่นวิทยุ)
    Service-->>Provider: ผลลัพธ์การประมวลผลกลับคืนมา
    Note over Provider: ปรับปรุงค่าตัวแปรภายใน (State Mutation)
    Provider->>Widget: แจ้งเตือนการเปลี่ยนแปลง notifyListeners()
    Note over Widget: ทำการ Rebuild เฉพาะจุดที่มีการเปลี่ยนแปลงสถานะ
    Widget-->>User: หน้าจอแสดงผลข้อมูลใหม่แบบเรียลไทม์
```
<div align="center"><b>รูปที่ 2.4: ลำดับขั้นตอนการทำงานของ Provider Pattern แบบ Reactive State Flow</b></div>

#### (ข) ข้อดีและข้อจำกัด
* **ข้อดี:**
  1. *การใช้ทรัพยากรประมวลผลอย่างมีประสิทธิภาพ (Surgical Rebuilding):* การแบ่งแยกขอบเขตของ `Consumer` ช่วยให้ระบบสั่งวาดใหม่เฉพาะวิดเจ็ตชิ้นที่เกี่ยวข้อง ลดภาระการคำนวณของ CPU และ GPU ไม่ก่อให้เกิดการวาดใหม่ทั้งหน้าจอ
  2. *การทดสอบแยกส่วนทำได้ง่าย (Separation of Concerns):* Business Logic และ Network Logic ถูกแยกออกจากโค้ดส่วน UI ของหน้าจออย่างเด็ดขาด ทำให้สามารถเขียน Unit Test ตรวจสอบคลาส `ChangeNotifier` ได้โดยไม่ต้องสร้าง Widget Test
  3. *การจัดการวงจรชีวิตออบเจกต์ที่ปลอดภัย (Lifecycle Management):* `ChangeNotifierProvider` จะเรียกใช้เมธอด `dispose()` เพื่อปลดปล่อยทรัพยากร (เช่น การปิด Stream หรือ Timer) โดยอัตโนมัติเมื่อวิดเจ็ตนั้นถูกทำลายออกจากหน่วยความจำ
* **ข้อจำกัด:**
  1. *ความเสี่ยงจากการเรียก Rebuild วงกว้างเกินจำเป็น:* หากนักพัฒนาใช้งาน `Provider.of(context)` หรือ `context.watch()` ในระดับรากของวิดเจ็ตขนาดใหญ่ อาจทำให้ทั้งหน้าจอถูกวาดใหม่ทั้งหมดโดยไม่จำเป็น
  2. *การจัดการสถานะแบบ Singleton ต้องระมัดระวังเป็นพิเศษ:* หากนำออบเจกต์ Singleton ถาวรไปลงทะเบียนใน `ChangeNotifierProvider(create: ...)` ทั่วไป ตัวเฟรมเวิร์กอาจเรียก `dispose()` ทำลายออบเจกต์ทิ้งเมื่อวิดเจ็ตหลุดจากต้นไม้ ทำให้เกิดข้อยกเว้นร้ายแรงเมื่อถูกเรียกใช้งานในอนาคต

#### (ค) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในระบบ BANTAWAN จุดเริ่มต้นของแอปพลิเคชันใน [lib/main.dart](file:///f:/flutter1/flutter1/lib/main.dart) บรรทัดที่ 58–77 ได้ใช้ **`MultiProvider`** เป็นแกนกลางในการลงทะเบียนผู้จัดการสถานะระดับสากลรวมทั้งสิ้น 11 ผู้ให้บริการ:
1. **การลงทะเบียนแบบ Singleton ด้วย `.value` ป้องกันปัญหา Dispose ผิดพลาด:**
   สำหรับบริการเบื้องหลังที่ถือครองสตรีมวิทยุ, ไซเรนเสียง, และการติดตามเครือข่าย ซึ่งต้องคงอยู่ตลอดอายุการทำงานของแอปพลิเคชัน ระบบได้ใช้ `ChangeNotifierProvider.value()` ตามข้อกำหนดทางสถาปัตยกรรม (บรรทัด 63–74):
   * `NearbyService()`: จัดการโครงข่ายเมช P2P, รายชื่อโหนดใกล้เคียง, และคิวการส่งข้อความ
   * `EmergencyToolService()`: จัดการสถานะไฟฉายฉุกเฉิน, ไซเรนเสียง, และจังหวะ CPR
   * `MapOfflineService()`: ควบคุมสถานะความพร้อมของแผนที่และการสลับโหมดออนไลน์-ออฟไลน์
   * `ConnectivityService()`: ตรวจสอบสถานะการเชื่อมต่ออินเทอร์เน็ต (Cellular / Wi-Fi / None)
   * `DeviceHealthService()`: ตรวจสอบระดับแบตเตอรี่และสถานะความร้อนของเครื่อง
   * `NotificationService.instance`: บริหารจัดการคิวการแจ้งเตือนระดับระบบ
2. **การลงทะเบียนแบบวงจรชีวิตอิสระ (Scoped Providers):**
   สำหรับข้อมูลที่มีวงจรชีวิตเฉพาะตัว ได้แก่ `LanguageProvider()`, `ProfileProvider()`, `SafetyCheckService()`, `HikeService()`, และ `MapProvider()`
3. **การอัปเดต UI แบบเจาะจงจุด:** ในหน้าจอเรดาร์และแชทเมช [lib/features/chat/screens/nearby_chat_screen.dart](file:///f:/flutter1/flutter1/lib/features/chat/screens/nearby_chat_screen.dart) ระบบใช้ `Consumer<NearbyService>` ครอบเฉพาะแผงแสดงจำนวนโหนดที่เชื่อมต่อ (`connectedDevices.length`) และรายการข้อความแชท ทำให้เมื่อมีข้อความแพ็กเก็ตใหม่วิ่งเข้ามา หน้าจอจะอัปเดตเฉพาะแถบข้อความใหม่โดยที่แถบพิมพ์ข้อความและแผนที่ไม่ต้องกระตุกหรือเรนเดอร์ซ้ำ

---

### 2.1.5 การจัดเก็บข้อมูลถาวรภายในเครื่องแบบไร้เซิร์ฟเวอร์ (SQLite V7 Engine และ Secure Storage)

#### (ก) นิยามและหลักการทำงาน
สำหรับระบบที่ต้องทำงานในสภาวะตัดขาดจากเครือข่ายอินเทอร์เน็ตอย่างสมบูรณ์ (Offline-First Paradigm) ข้อมูลทั้งหมดจะต้องถูกจัดเก็บบนหน่วยความจำถาวร (Persistent Local Storage) ภายในเครื่องสมาร์ตโฟน โดยระบบแบ่งการจัดเก็บออกเป็น 2 ชั้นความปลอดภัย:

1. **ระบบจัดการฐานข้อมูลเชิงสัมพันธ์แบบฝังตัว (Embedded Relational Database: SQLite):**
   ทำงานผ่านแพ็กเกจ `sqflite` เวอร์ชัน `^2.3.3+1` [pubspec.yaml](file:///f:/flutter1/flutter1/pubspec.yaml#L63) ซึ่งสื่อสารตรงกับ SQLite C-Library ภายในระบบปฏิบัติการ Android มีคุณสมบัติตามมาตรฐาน ACID (Atomicity, Consistency, Isolation, Durability) รองรับการเขียนและอ่านข้อมูลแบบอะซิงโครนัสผ่านธุรกรรม (Transactions) [ต้องการอ้างอิง: SQLite architecture and transactional database storage in mobile systems]
2. **คลังจัดเก็บข้อมูลลับที่ปลอดภัยระดับฮาร์ดแวร์ (Hardware-Backed Secure Key-Value Vault):**
   ทำงานผ่านแพ็กเกจ `flutter_secure_storage` เวอร์ชัน `^9.2.2` [pubspec.yaml](file:///f:/flutter1/flutter1/pubspec.yaml#L34) ซึ่งในระบบปฏิบัติการ Android จะเรียกใช้งาน **Android Keystore System** ร่วมกับ `EncryptedSharedPreferences` กุญแจส่วนตัวจะถูกเข้ารหัสด้วยคีย์มาสเตอร์ที่ฝังอยู่ในฮาร์ดแวร์ที่ปลอดภัย (Trusted Execution Environment: TEE หรือ StrongBox Keymaster) ป้องกันการสกัดกุญแจแม้เครื่องจะถูกรูท (Rooted) ก็ตาม [ต้องการอ้างอิง: Android Keystore system and hardware-backed credential storage]

```mermaid
erDiagram
    MESSAGES {
        string id PK "UUID v4 ประจำข้อความ"
        string senderId "Node ID ของผู้ส่ง"
        string senderName "Callsign ผู้ส่ง"
        string recipientId "Node ID ของผู้รับ"
        string recipientName "Callsign ผู้รับ"
        string content "เนื้อหาข้อความ (หรือ Ciphertext)"
        int timestamp "เวลาส่งระดับมิลลิวินาที"
        float latitude "พิกัดละติจูด"
        float longitude "พิกัดลองจิจูด"
        string status "สถานะ (SENDING / DELIVERED / READ)"
        int isDirect "เชื่อมต่อโดยตรงหรือไม่ (0 หรือ 1)"
        int hopCount "จำนวนทอดที่เดินทางมา"
    }

    PENDING_MESSAGES {
        string id PK "UUID v4 ประจำข้อความ"
        string recipientId "Node ID ปลายทางที่ออฟไลน์"
        string payload "เพย์โหลดข้อความรอส่ง"
        int createdAt "เวลาสร้าง"
        int retryCount "จำนวนครั้งที่พยายามส่งซ้ำ"
    }

    PROCESSED_PACKETS {
        string packetId PK "Packet ID ที่เคยผ่านโหนดนี้"
        int timestamp "เวลาที่ประมวลผล (สำหรับล้างข้อมูลเก่า)"
    }

    MESH_NOTICES {
        string id PK "UUID v4 ประจำประกาศ"
        string senderId "ผู้สร้างประกาศ"
        string senderCallsign "นามเรียกขาน"
        string title "หัวข้อประกาศฉุกเฉิน"
        string content "รายละเอียด"
        string category "หมวดหมู่ (SOS / MEDICAL / WATER)"
        int timestamp "เวลาประกาศ"
    }

    MULE_ENVELOPES {
        string envelopeId PK "UUID v4 ประจำซองจดหมาย"
        string senderNodeId "โหนดต้นทางผู้สร้างซอง"
        string recipientNodeId "โหนดเป้าหมายปลายทาง"
        string encryptedPayload "เพย์โหลด E2EE"
        string payloadIv "เวกเตอร์เริ่มต้น IV"
        string payloadAuthTag "แท็กยืนยันบูรณภาพ HMAC"
        int isUrgentSOS "ระดับความด่วนฉุกเฉิน (0 หรือ 1)"
        string createdAt "เวลาสร้าง"
        string expiresAt "เวลาหมดอายุซอง (48 ชม.)"
        int hopCarryCount "จำนวนทอดที่ถูกขนส่ง"
        int maxHops "เพดานการส่งต่อสูงสุด"
        string status "สถานะ (CARRIED / DELIVERED)"
    }
```
<div align="center"><b>รูปที่ 2.5: โครงสร้างความสัมพันธ์ของตารางฐานข้อมูล SQLite V7 (bantawan_chat.db) ภายในระบบ BANTAWAN</b></div>

#### (ข) ข้อดีและข้อจำกัด
* **ข้อดี:**
  1. *การทำงานแบบออฟไลน์โดยสมบูรณ์ (100% Offline Autonomy):* ข้อมูลทั้งหมดถูกบันทึกลงหน่วยความจำถาวรของชิป eMMC/UFS บนโทรศัพท์ ทำให้ระบบสามารถดึงประวัติการแชท พิกัดจุดปลอดภัย และข้อความรอส่งขึ้นมาใช้งานได้ทันทีแม้ปิดเครื่องและเปิดใหม่ในพื้นที่อับสัญญาณ
  2. *การค้นหาข้อมูลที่มีประสิทธิภาพด้วยดัชนี (Indexed Query Performance):* โครงสร้างตารางมีการจัดทำดัชนี (Index) บนคอลัมน์สำคัญ เช่น `timestamp` และ `recipientId` ทำให้การค้นหาและดึงประวัติข้อความหลักพันรายการใช้เวลาต่ำกว่า 10 มิลลิวินาที
  3. *ความทนทานต่อการขัดข้อง (Crash Resilience):* กลไก Write-Ahead Logging (WAL) ของ SQLite ป้องกันการเสียหายของฐานข้อมูลในกรณีที่แบตเตอรี่โทรศัพท์หมดกะทันหันขณะกำลังบันทึกข้อมูล
* **ข้อจำกัด:**
  1. *ข้อจำกัดด้านพื้นที่จัดเก็บบนสมาร์ตโฟน (Storage Budget Limitation):* ข้อมูลไม่สามารถเก็บสะสมได้อย่างไร้ขีดจำกัด จำเป็นต้องมีกลไกตรวจสอบและล้างข้อมูลเก่าโดยอัตโนมัติ (Data Retention Policy & Purge) เพื่อไม่ให้กระทบต่อหน่วยความจำของระบบปฏิบัติการ
  2. *คอขวดของการอ่านเขียนแบบแถวเดียว (Single-Writer Concurrency Bottleneck):* SQLite อนุญาตให้มีกระบวนการเขียนข้อมูลได้เพียงเธรดเดียว ณ ช่วงเวลาหนึ่ง หากมีแพ็กเก็ตเมชไหลเข้ามาพร้อมกันจำนวนมาก ระบบต้องอาศัยคิวการทำงาน (Asynchronous Queuing) เพื่อจัดลำดับการบันทึกข้อมูล

#### (ค) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในระบบ BANTAWAN การจัดเก็บข้อมูลถาวรถูกบริหารจัดการผ่านคลาส [ChatDatabaseHelper](file:///f:/flutter1/flutter1/lib/features/chat/services/chat_database_helper.dart) ในรูปแบบ Singleton Pattern ซึ่งใช้ฐานข้อมูลชื่อ `bantawan_chat.db` และมีเวอร์ชันสกีมาปัจจุบันคือ **Database Version 7** (`_dbVersion = 7` บรรทัดที่ 35):
1. **การแบ่งแยก 5 ตารางฐานข้อมูลเพื่อรองรับโปรโตคอลเมช:**
   * `messages`: บันทึกประวัติข้อความแชทที่ถอดรหัสแล้ว ทั้งข้อความแชทส่วนตัวและห้องสาธารณะ
   * `pending_messages`: ตารางสำหรับกลไก **Offline Store-and-Forward** เก็บข้อความที่ปลายทางยังออฟไลน์อยู่ เพื่อส่งต่ออัตโนมัติเมื่อพบโหนดปลายทางออนไลน์
   * `processed_packets`: ตารางเกราะป้องกันการโจมตีซ้ำซ้อน (**Anti-Replay Attack Guard**) บันทึก `packetId` ของทุกแพ็กเก็ตที่เคยผ่านเครื่องนี้ เพื่อไม่ให้เกิดการส่งต่อซ้ำข้ามการเปิด-ปิดแอปพลิเคชัน
   * `mesh_notices`: ตารางกระดานข่าวฉุกเฉินออฟไลน์ (Offline Public Bulletin Board) บันทึกประกาศเตือนภัยจากชุมชน
   * `mule_envelopes`: ตารางจัดเก็บซองจดหมายดิจิทัลของระบบคนเดินสาร (**Data Mule Engine**) รองรับการเก็บซองจดหมายที่เข้ารหัสระดับ Zero-Knowledge พร้อมข้อมูลอายุหมดอายุ 48 ชั่วโมง (`expiresAt`), การจำกัดจำนวนทอดฝากส่ง (`maxHops`), และการลบซองทิ้งอัตโนมัติเมื่อได้รับใบเสร็จ `DELIVER_ACK`
2. **การจัดเก็บกุญแจเข้ารหัสลับถาวร (Cryptographic Key Persistence):**
   ใน [lib/features/chat/services/crypto_mesh_service.dart](file:///f:/flutter1/flutter1/lib/features/chat/services/crypto_mesh_service.dart) กุญแจส่วนตัวถาวร Curve25519 (`bantawan_priv_key_v1`) ของเครื่อง จะถูกจัดเก็บลงใน `FlutterSecureStorage` เพื่อให้มั่นใจได้ว่าแม้ผู้ใช้จะปิดแอปพลิเคชัน กุญแจส่วนตัวจะไม่สูญหาย และไม่ถูกเข้าถึงโดยแอปพลิเคชันอื่นในระบบปฏิบัติการ Android

---

### ตารางรายการเอกสารอ้างอิงที่ต้องสืบค้นเพิ่มเติมสำหรับหัวข้อ 2.1

ตามหลักเกณฑ์การจัดทำปริญญานิพนธ์วิศวกรรมคอมพิวเตอร์ ข้อเท็จจริงเชิงวิชาการในหัวข้อ 2.1 ได้ระบุเครื่องหมาย `[ต้องการอ้างอิง: คำค้น]` เพื่อรองรับการสืบค้นเอกสารอ้างอิงมาตรฐาน IEEE ดังแสดงในตารางที่ 2.1:

<div align="center"><b>ตารางที่ 2.1: รายการเอกสารอ้างอิงทางวิชาการที่ต้องสืบค้นสำหรับหัวข้อ 2.1</b></div>

| ลำดับ | ข้อความที่ใช้อ้างอิงในเนื้อหา | คำค้น / หัวข้อสำหรับสืบค้น (Search Query) | ประเภทแหล่งข้อมูลที่แนะนำ |
|:---:|:---|:---|:---|
| **[1]** | ภาษา Dart เป็นภาษาโปรแกรมเชิงวัตถุแบบกำหนดชนิดข้อมูลชัดเจน ออกแบบโดย Google | `Dart programming language specification and type system` | ข้อกำหนดมาตรฐานอย่างเป็นทางการ (Language Specification / ECMA) หรือบทความวิชาการ |
| **[2]** | การคอมไพล์ภาษา Dart ล่วงหน้าเป็นรหัสเครื่อง (Ahead-Of-Time: AOT) บน ARM Architecture | `Dart AOT compilation architecture and ARM binary execution` | เอกสารทางเทคนิคของ Google Dart Team / สมาคม IEEE/ACM |
| **[3]** | สถาปัตยกรรมและวงจรการเรนเดอร์ภาพของ Flutter Framework (Framework, Engine, Platform Embedder) | `Flutter architectural design and rendering pipeline` | งานวิจัยการประชุมวิชาการด้านวิศวกรรมซอฟต์แวร์ (IEEE/ACM Proceedings) หรือเอกสารทางการของ Flutter |
| **[4]** | รูปแบบสถาปัตยกรรมระดับโมดูลแบบ Feature-First Architecture และ Domain-Driven Design บนแอปพลิเคชันเคลื่อนที่ | `Modular mobile application architecture and Domain-Driven Design patterns` | หนังสือหรือบทความวิชาการสถาปัตยกรรมซอฟต์แวร์ (Software Architecture / IEEE Software) |
| **[5]** | การจัดการสถานะแบบปฏิกิริยา (Reactive Programming) และ Provider Pattern ใน Declarative UI Frameworks | `Reactive programming and State Management in declarative UI frameworks` | วารสารวิชาการด้านการพัฒนาส่วนต่อประสานผู้ใช้ (ACM CHI / IEEE Software) |
| **[6]** | สถาปัตยกรรมระบบฐานข้อมูลเชิงสัมพันธ์แบบฝังตัว SQLite และคุณสมบัติความคงทนของข้อมูลแบบธุรกรรมบนอุปกรณ์พกพา | `SQLite architecture and transactional database storage in mobile systems` | เอกสารสถาปัตยกรรม SQLite หรือบทความวิจัยด้านระบบจัดเก็บข้อมูลในสมาร์ตโฟน |
| **[7]** | การจัดเก็บข้อมูลรับรองและกุญแจเข้ารหัสลับอย่างปลอดภัยด้วยฮาร์ดแวร์ Android Keystore System | `Android Keystore system and hardware-backed credential storage` | เอกสารความมั่นคงปลอดภัย Android Security Documentation หรือการประชุมวิชาการด้านความมั่นคงปลอดภัยไซเบอร์ (IEEE S&P / USENIX Security) |

---
