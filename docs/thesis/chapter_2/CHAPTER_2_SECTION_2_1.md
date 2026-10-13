# บทที่ 2 ทฤษฎีและงานวิจัยที่เกี่ยวข้อง
## 2.1 สถาปัตยกรรมแอปพลิเคชันและการจัดการสถานะบนอุปกรณ์เคลื่อนที่ (Mobile Application Architecture and State Management)

การพัฒนาแอปพลิเคชันสำหรับภารกิจสนับสนุนความปลอดภัยและเอาชีวิตรอดในภาวะวิกฤตที่ต้องทำงานภายใต้สภาวะตัดขาดจากเครือข่ายอินเทอร์เน็ต (Offline-First Paradigm) จำเป็นต้องอาศัยโครงสร้างพื้นฐานทางซอฟต์แวร์ที่มีความเสถียรสูง ประมวลผลได้อย่างรวดเร็วทันท่วงที มีอัตราการตอบสนองระดับต่ำกว่าวินาที และบริหารจัดการทรัพยากรหน่วยความจำอย่างคุ้มค่า หัวข้อนี้จึงนำเสนอทฤษฎี หลักการ และโครงสร้างสถาปัตยกรรมทางซอฟต์แวร์ที่ใช้เป็นรากฐานในการพัฒนาระบบ BANTAWAN

---

### 2.1.1 ภาษา Dart และการประมวลผลแบบ Ahead-Of-Time (AOT Compilation)

#### (ก) นิยามและหลักการทำงาน
ภาษา Dart เป็นภาษาโปรแกรมเชิงวัตถุแบบกำหนดชนิดข้อมูลชัดเจน (Strongly Typed) พร้อมคุณสมบัติความปลอดภัยของค่าว่าง (Sound Null Safety) ที่ออกแบบโดยบริษัท Google [ต้องการอ้างอิง: Dart programming language specification and sound null safety] คุณลักษณะเด่นเชิงสถาปัตยกรรมของภาษา Dart คือระบบคอมไพเลอร์แบบคู่ขนาน 2 โหมดการทำงาน (Dual-Mode Compilation Pipeline) ได้แก่:

1. **การแปลคำสั่งขณะรันไทม์ (Just-In-Time Compilation: JIT):** ใช้ในระหว่างขั้นตอนการพัฒนาซอฟต์แวร์ ทำงานร่วมกับ Dart Virtual Machine (Dart VM) เพื่อเปิดใช้งานคุณสมบัติการสะท้อนการเปลี่ยนแปลงทันที (Stateful Hot Reload) ทำให้นักพัฒนาสามารถปรับแก้ตรรกะและเห็นผลลัพธ์บนอุปกรณ์ได้ทันทีโดยไม่สูญเสียสถานะปัจจุบันของแอปพลิเคชัน
2. **การคอมไพล์ล่วงหน้าเป็นรหัสเครื่อง (Ahead-Of-Time Compilation: AOT):** ใช้ในขั้นตอนการสร้างแอปพลิเคชันสำหรับการใช้งานจริง (Production Build) คอมไพเลอร์ของ Dart จะทำการแปลงซอร์สโค้ดทั้งหมด รวมถึงไลบรารีที่เกี่ยวข้อง ให้กลายเป็นภาษาเครื่องฐานสอง (Native Machine Code: สถาปัตยกรรม ARM64 หรือ ARMv7 สำหรับอุปกรณ์ Android) โดยตรงก่อนการติดตั้งลงบนอุปกรณ์จริง [ต้องการอ้างอิง: Dart AOT compilation architecture and ARM binary execution]

```mermaid
flowchart LR
    subgraph DevMode["วงจรการพัฒนา (Development Mode)"]
        SrcDev["ซอร์สโค้ดภาษา Dart"] --> JITComp["JIT Compiler & Dart VM"]
        JITComp --> HotReload["Stateful Hot Reload\n(อัปเดตโค้ดในหน่วยความจำทันที)"]
    end

    subgraph ProdMode["วงจรการใช้งานจริง (Production Mode)"]
        SrcProd["ซอร์สโค้ดภาษา Dart"] --> AOTComp["AOT Compiler (dart2native)"]
        AOTComp --> Snapshot["ARM64 / ARMv7 Machine Code\n(Native Binary App Snapshot)"]
        Snapshot --> DirectCPU["ประมวลผลบน CPU โดยตรง (Direct Execution)\nปราศจาก Interpreter Overhead"]
    end
```
<div align="center"><b>รูปที่ 2.1: วงจรการประมวลผลภาษา Dart แบบ JIT สำหรับการพัฒนา และ AOT สำหรับการใช้งานจริง</b></div>

การคอมไพล์แบบ AOT ทำงานประสานกับการตัดรหัสส่วนเกินที่ไม่ถูกเรียกใช้ทิ้ง (Tree Shaking) ทำให้ไบนารีมีขนาดกะทัดรัด พร้อมด้วยกลไกการจัดการหน่วยความจำแบบเก็บขยะอัตโนมัติ (Generational Garbage Collection) ซึ่งแบ่งการจัดสรรออบเจกต์ออกเป็นช่วงอายุสั้น (Young Generation) และช่วงอายุยาว (Old Generation) ช่วยลดปัญหาการหยุดชะงักของเธรดประมวลผล (UI Frame Dropping) ได้อย่างมีประสิทธิภาพ

#### (ข) ข้อดีและข้อจำกัด
* **ข้อดี:**
  1. *เวลาเริ่มต้นแอปพลิเคชันสั้นมาก (Near-Instant Startup Time):* โค้ดถูกคอมไพล์เป็นรหัสเครื่องสมบูรณ์แล้ว ระบบจึงไม่ต้องเสียเวลาโหลดและตีความคำสั่ง Bytecode ขณะเริ่มระบบ
  2. *ประสิทธิภาพการคำนวณคณิตศาสตร์สูงคงที่ (Predictable High Performance):* ปราศจากความหน่วงของการทำ Deoptimization เหมาะสมกับงานประมวลผลคณิตศาสตร์หนัก เช่น การคำนวณ Montgomery Ladder บนเส้นโค้งวงรี X25519 และการแปลงบล็อกไซเฟอร์ AES-256
  3. *ความปลอดภัยของไบนารี (Binary Hardening):* ซอร์สโค้ดถูกแปลงเป็น Machine Code ส่งผลให้การทำวิศวกรรมย้อนกลับ (Reverse Engineering) ทำได้ยากกว่าระบบที่ทำงานบนสภาพแวดล้อม Bytecode ทั่วไป
* **ข้อจำกัด:**
  1. *ขาดความสามารถในการโหลดโค้ดแบบพลวัต (No Dynamic Code Loading):* ในโหมด AOT ระบบไม่อนุญาตให้มีการประเมินสตริงเป็นโค้ด (`eval`) หรือโหลดไลบรารีโค้ดเพิ่มเติมขณะรันไทม์ ทำให้ทุกตรรกะการทำงานต้องถูกคอมไพล์ตั้งแต่ต้น
  2. *ขนาดไฟล์แพ็กเกจติดตั้ง (Binary Footprint):* ต้องบรรจุรันไทม์พื้นฐานและโครงสร้าง Machine Code ทั้งหมด ส่งผลให้ขนาดไฟล์ติดตั้งขั้นต่ำมีขนาดใหญ่กว่าแอปพลิเคชันเนทีฟที่เขียนด้วยภาษา C บริสุทธิ์เล็กน้อย

#### (ค) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในโครงงาน BANTAWAN ซอร์สโค้ดถูกพัฒนาบนสภาพแวดล้อม Dart SDK ที่รองรับ Sound Null Safety อย่างสมบูรณ์ การประมวลผลแบบ AOT ถูกนำมาใช้เป็นแกนหลักในการขับเคลื่อนส่วนงานสำคัญ ดังนี้:
1. **เอนจินการเข้ารหัสลับภาษา Dart บริสุทธิ์ (Pure Dart Cryptography Engine):** ในส่วนงาน `CryptoMeshService` ระบบได้พัฒนาอัลกอริทึมการแลกเปลี่ยนกุญแจ X25519 Montgomery Ladder, การสกัดกุญแจ HKDF-SHA256, และการเข้ารหัสลับแบบบล็อก AES-256 (FIPS 197) ด้วยภาษา Dart ทั้งหมดโดยไม่พึ่งพา External C-Bindings การคอมไพล์แบบ AOT ช่วยให้อัลกอริทึมเหล่านี้ประมวลผลได้ด้วยความเร็วระดับภาษาเครื่อง ส่งผลให้การเข้ารหัสข้อความและซองจดหมายฉุกเฉินเสร็จสิ้นในระดับมิลลิวินาที
2. **การตอบสนองฉุกเฉินแบบปราศจากความหน่วง (Zero Latency Execution):** เมื่อผู้ใช้สั่งการเปิดสัญญาณ SOS ฉุกเฉิน คำสั่งจะถูกส่งตรงเข้าสู่การประมวลผลของ CPU โดยปราศจากการตีความซ้ำซ้อน ส่งผลให้เสียงไซเรนและสัญญาณไฟกระพริบทำงานได้ทันที

---

### 2.1.2 สถาปัตยกรรมและวงจรการทำงานของ Flutter Framework

#### (ก) นิยามและหลักการทำงาน
Flutter คือชุดพัฒนาซอฟต์แวร์ส่วนต่อประสานผู้ใช้แบบโอเพนซอร์ส (UI Software Development Kit) ที่พัฒนาโดยบริษัท Google [ต้องการอ้างอิง: Flutter architectural design and rendering pipeline] สถาปัตยกรรมของ Flutter แตกต่างจากเฟรมเวิร์กข้ามแพลตฟอร์มแบบดั้งเดิมอย่าง React Native หรือ Apache Cordova เนื่องจาก Flutter ไม่ได้ใช้ Native OEM Widgets ผ่าน JavaScript Bridge แต่ใช้สถาปัตยกรรมแบบเรนเดอร์กราฟิกอิสระด้วยตนเองทั้งหมดผ่านเอนจินแสดงผลกราฟิกประสิทธิภาพสูง

สถาปัตยกรรมของ Flutter แบ่งออกเป็น 3 ระดับชั้นหลัก (Layered Architecture):
1. **Framework Layer (ระดับภาษา Dart):** เป็นระดับที่นักพัฒนาปฏิสัมพันธ์ด้วยโดยตรง ประกอบด้วยวิดเจ็ตส่วนต่อประสานผู้ใช้ (Widgets), ระบบจัดการอนิเมชัน (Animation), การจัดการท่าทางนิ้วสัมผัส (Gestures), และระบบแสดงผลภาพวาด (Rendering Pipeline)
2. **Engine Layer (ระดับภาษา C/C++):** ทำหน้าที่เป็นแกนประมวลผลหลัก ประกอบด้วยเอนจินเรนเดอร์ภาพกราฟิก 2D (Skia Graphics Engine หรือ Impeller), Dart Runtime, ระบบจัดการข้อความและฟอนต์ (Text Layout via HarfBuzz), และระบบประมวลผลเหตุการณ์ (Event Loop)
3. **Embedder / Platform Shell (ระดับระบบปฏิบัติการ):** ทำหน้าที่ประสานงานกับระบบปฏิบัติการเป้าหมาย (Android Shell) รับผิดชอบการจัดสรรพื้นผิววาดภาพกราฟิก (Surface Allocation ผ่าน `SurfaceView`), การรับเหตุการณ์การสัมผัสจอภาพ, และการจัดเตรียมช่องทางการสื่อสารระดับล่าง (Platform Channels) ระหว่างภาษา Dart และระบบปฏิบัติการ Android

```mermaid
flowchart TD
    subgraph FrameworkLayer["1. Framework Layer (ภาษา Dart)"]
        Widgets["วิดเจ็ตระดับสูง (Material / Tactical UI Components)"]
        Rendering["ระบบวาดและคำนวณเลย์เอาต์ (RenderObject Tree)"]
        Animation["ระบบคำนวณการเคลื่อนไหวและท่าทาง (Gestures & Animation)"]
        Widgets --> Rendering --> Animation
    end

    subgraph EngineLayer["2. Engine Layer (ภาษา C/C++)"]
        GraphicsEngine["เอนจินเรนเดอร์ภาพ 2D (Skia / Impeller)"]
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

วงจรการเรนเดอร์ภาพของ Flutter ทำงานประสานกับสัญญาณนาฬิกาอัตราการรีเฟรชหน้าจอ (VSYNC Signal) ที่ 60 ถึง 120 เฟรมต่อวินาที (FPS) โดยผ่าน 4 ขั้นตอนต่อเนื่อง: (1) Animate (คำนวณการเปลี่ยนแปลงสถานะ) $\rightarrow$ (2) Build (สร้าง Widget Tree) $\rightarrow$ (3) Layout (คำนวณพิกัดและขนาดตามข้อจำกัด Box Constraints) $\rightarrow$ (4) Paint (วาดภาพลงบนผืนผ้าใบ Canvas) และส่งต่อไปยัง Compositing เพื่อให้ GPU ประมวลผล

#### (ข) ข้อดีและข้อจำกัด
* **ข้อดี:**
  1. *ความสม่ำเสมอของส่วนต่อประสานผู้ใช้ (Pixel-Perfect Uniformity):* การวาดทุกพิกเซลผ่านกราฟิกเอนจินของตนเอง ทำให้ส่วนต่อประสานผู้ใช้บนอุปกรณ์ Android ทุกรุ่นแสดงผลเหมือนกันอย่างสมบูรณ์ ปราศจากปัญหาความเพี้ยนของ UI จากการปรับแต่งระบบของผู้ผลิตอุปกรณ์ (OEM Fragmentation)
  2. *อัตราการตอบสนองที่ราบรื่น (60/120 FPS High Performance):* การประมวลผลส่วนใหญ่เกิดขึ้นบนภาษาเครื่องและส่งคำสั่งวาดภาพไปยัง GPU โดยตรง ทำให้ไม่เกิดคอขวดของการสลับบริบท (Bridge Context Switch Overhead)
* **ข้อจำกัด:**
  1. *ภาระการแปลงข้อมูลข้ามแพลตฟอร์ม (Platform Channel Serialization Cost):* เมื่อต้องเข้าถึงฮาร์ดแวร์ระดับล่างของ Android (เช่น การสื่อสาร Bluetooth Low Energy) ข้อมูลจะต้องถูกแปลงรูป (Serialize/Deserialize) ข้ามขอบเขตรันไทม์ระหว่าง Dart และ Android Platform
  2. *การใช้หน่วยความจำพื้นฐานเริ่มต้น:* การโหลดรันไทม์เอนจินกราฟิกของตนเองขึ้นสู่หน่วยความจำ ส่งผลให้แอปพลิเคชันบริโภค RAM เริ่มต้นประมาณ 30–40 MB

#### (ค) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในระบบ BANTAWAN จุดเริ่มต้นของระบบในไฟล์ `main.dart` เรียกใช้งาน `WidgetsFlutterBinding.ensureInitialized()` เพื่อเตรียมความพร้อมของ Engine Layer และ Platform Channels ก่อนเริ่มโหลด UI สถาปัตยกรรมของ Flutter ถูกนำมาประยุกต์ใช้งานดังนี้:
1. **การปรับแต่งธีมสไตล์ยุทธวิธี (Tactical Dark UI):** ใช้ประโยชน์จากการควบคุมการวาดภาพอิสระของ Flutter ในการออกแบบส่วนต่อประสานผู้ใช้แบบคอนทราสต์สูงพื้นหลังดำสนิท (AMOLED Pure Black `#070B14`) เพื่อความชัดเจนในการมองเห็นในสถานการณ์ภัยพิบัติและช่วยลดการใช้พลังงานของจอภาพ
2. **การเรนเดอร์แผนที่ออฟไลน์ประสิทธิภาพสูง:** คอมโพเนนต์ `FlutterMap` วาดกระเบื้องแผนที่และเส้นทางโพลีไลน์ (Polyline Layer) ซ้อนทับบนผืนผ้าใบ Canvas ได้อย่างราบรื่นโดยไม่อาศัย Google Maps API ในโหมดออฟไลน์

---

### 2.1.3 รูปแบบสถาปัตยกรรมแบบ Feature-First Architecture

#### (ก) นิยามและหลักการทำงาน
Feature-First Architecture คือรูปแบบการจัดวางโครงสร้างโค้ดและโมดูลของซอฟต์แวร์โดยยึด "ฟังก์ชันการทำงานหลักของผู้ใช้" (Domain Feature) เป็นเกณฑ์ในการแบ่งโมดูล แทนที่รูปแบบ Layer-First ดั้งเดิมที่มักแยกโฟลเดอร์ตามประเภทของไฟล์ทางเทคนิค (เช่น โฟลเดอร์ `screens/`, `models/`, `controllers/` ขนาดใหญ่) [ต้องการอ้างอิง: Modular mobile application architecture and Domain-Driven Design patterns]

หลักการสำคัญของ Feature-First ประกอบด้วย:
1. **การรวมกลุ่มตามหน้าที่ (High Functional Cohesion):** โค้ดที่ทำงานร่วมกันเพื่อตอบสนองฟีเจอร์ใดฟีเจอร์หนึ่ง (เช่น หน้าจอ UI, เซอร์วิสประมวลผล, โมเดลข้อมูล, และวิดเจ็ตย่อย) ถูกจัดเก็บอยู่ร่วมกันภายในแพ็กเกจของฟีเจอร์นั้น
2. **การลดการพึ่งพาซึ่งกันและกัน (Loose Coupling):** แต่ละฟีเจอร์ถูกออกแบบให้เป็นอิสระต่อกันมากที่สุด และมีขอบเขตการทำงาน (Bounded Context) ที่ชัดเจน
3. **การแยกส่วนประกอบส่วนกลาง (Core Abstraction):** ฟังก์ชันพื้นฐานที่เป็นสาธารณูปโภคส่วนกลางของระบบ เช่น ฐานข้อมูลท้องถิ่น, การตั้งค่าระบบ, และระบบชุดสีธีม จะถูกแยกไว้ในโมดูล `core/` เพื่อให้ทุกฟีเจอร์สามารถเรียกใช้งานร่วมกันได้โดยไม่เกิดการอ้างอิงแบบวงกลม (Circular Dependencies)

```mermaid
graph TD
    Root["lib/ (โครงสร้างซอร์สโค้ดระบบ BANTAWAN)"]
    
    subgraph CoreModule["lib/core/ (แกนกลางระบบ)"]
        Config["config/ (การกำหนดค่าระบบ)"]
        DB["database/ (ส่วนติดต่อฐานข้อมูล)"]
        Theme["theme/ (รูปแบบสีและธีม)"]
        Utils["utils/ (เครื่องมืออำนวยความสะดวก)"]
    end

    subgraph FeatureModules["lib/features/ (โมดูลตามฟังก์ชันการทำงาน)"]
        Chat["chat/ (ระบบส่งข้อความเมชและ E2EE)"]
        MapMod["map/ (ระบบแผนที่และจุดปลอดภัย)"]
        Emergency["emergency/ (ปุ่ม SOS และการตรวจจับความปลอดภัย)"]
        FirstAid["first_aid/ (คู่มือปฐมพยาบาลและเสียงแนะนำ)"]
        Survival["survival/ (เข็มทิศเรดาร์และสถานะอุปกรณ์)"]
        Weather["weather/ (สภาพอากาศและดัชนี PM2.5)"]
        Home["home/ (หน้าหลักและการตั้งค่าภาษา)"]
        Notifications["notifications/ (ระบบแจ้งเตือนฉุกเฉิน)"]
    end

    subgraph SharedModule["lib/providers/ & lib/repositories/"]
        GlobalProviders["ผู้ให้บริการสถานะระดับสากล (Global State Providers)"]
    end

    Root --> CoreModule
    Root --> FeatureModules
    Root --> SharedModule
    FeatureModules --> CoreModule
```
<div align="center"><b>รูปที่ 2.3: ผังโครงสร้างโฟลเดอร์แบบ Feature-First Architecture ของระบบ BANTAWAN</b></div>

#### (ข) ข้อดีและข้อจำกัด
* **ข้อดี:**
  1. *การดูแลและปรับปรุงรักษาทำได้สะดวกรวดเร็ว (Maintainability & Scalability):* เมื่อต้องการปรับปรุงตรรกะของระบบแชทเมช ไฟล์ที่เกี่ยวข้องทั้งหมดจะอยู่รวมกันใน `lib/features/chat/` โดยตรง
  2. *การทดสอบระดับหน่วยมีความเป็นอิสระ (Isolated Testability):* ฟีเจอร์แต่ละส่วนมีขอบเขตการทำงานที่ชัดเจน สามารถจำลองข้อมูล (Mock Data) และเขียนชุดทดสอบยูนิตเทสต์เพื่อตรวจสอบตรรกะเฉพาะส่วนได้อย่างสมบูรณ์
  3. *การจำกัดขอบเขตของข้อผิดพลาด (Fault Domain Isolation):* ความขัดข้องที่เกิดขึ้นภายในฟีเจอร์หนึ่ง (เช่น เซ็นเซอร์ในฟีเจอร์เดินป่าขัดข้อง) จะไม่ส่งผลกระทบให้การทำงานของระบบแชทฉุกเฉินหรือระบบ SOS ล้มเหลว
* **ข้อจำกัด:** การสื่อสารข้ามฟีเจอร์ (Cross-Feature Communication) จำเป็นต้องออกแบบจุดเชื่อมต่อผ่าน Service Layer หรือ Global State Provider อย่างรัดกุมเพื่อป้องกันการผูกติดกันของโมดูล

#### (ค) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ระบบ BANTAWAN จัดระเบียบโมดูลตามหลักการ **Feature-First Architecture** โดยแบ่งออกเป็น 8 โมดูลหลักภายใต้ไดเรกทอรี `lib/features/`:
1. `chat/`: รวบรวมหน้าจอแชทเมช (`nearby_chat_screen.dart`), โมเดลข้อความและซองจดหมาย (`mule_envelope.dart`, `mesh_notice.dart`), เซอร์วิสเข้ารหัสลับ (`crypto_mesh_service.dart`), ฐานข้อมูลแชท (`chat_database_helper.dart`), และระบบเชื่อมต่อ P2P (`nearby_service.dart`)
2. `map/`: จัดการหน้าจอแผนที่ไฮบริด, การเรนเดอร์กระเบื้องแผนที่ออฟไลน์ (`map_offline_service.dart`), และการแสดงผลจุดพิกัดสถานพยาบาล
3. `emergency/`: จัดการตรรกะปุ่มขอความช่วยเหลือฉุกเฉิน (SOS Emergency Trigger), ระบบส่งเสียงไซเรน, และบริการตรวจสอบความปลอดภัยของผู้ใช้ (`safety_check_service.dart`)
4. `first_aid/`: รวบรวมแนวทางการปฐมพยาบาล 15 หมวดหมู่ฉุกเฉิน, ระบบสังเคราะห์เสียงพูด (TTS), และจังหวะเครื่องเคาะ CPR Metronome
5. `survival/`: จัดการเซ็นเซอร์เข็มทิศเรดาร์ดิจิทัล, การติดตามระยะทางเดินป่า (`hike_service.dart`), และการตรวจสอบระดับพลังงานของอุปกรณ์ (`device_health_service.dart`)
6. `weather/`: จัดการเชื่อมต่อ Open-Meteo API เพื่อพยากรณ์อากาศและรายงานดัชนีคุณภาพอากาศ (PM2.5) ในโหมดออนไลน์
7. `home/`: หน้าจอศูนย์กลางยุทธวิธี (Tactical Dashboard), การควบคุมการเชื่อมต่อ (`connectivity_service.dart`), และการจัดการภาษาของแอปพลิเคชัน
8. `notifications/`: การแจ้งเตือนฉุกเฉินระดับระบบบนอุปกรณ์ Android (`notification_service.dart`)

---

### 2.1.4 หลักการจัดการสถานะแอปพลิเคชันด้วย Provider Pattern (ChangeNotifier & MultiProvider)

#### (ก) นิยามและหลักการทำงาน
การจัดการสถานะ (State Management) เป็นกลไกสำคัญในการควบคุมให้การเปลี่ยนแปลงข้อมูลในหน่วยความจำสะท้อนผลไปยังส่วนต่อประสานผู้ใช้ได้อย่างถูกต้องและมีประสิทธิภาพตามหลักการทางคณิตศาสตร์ $UI = f(State)$ [ต้องการอ้างอิง: Reactive programming and State Management in declarative UI frameworks]

แพ็กเกจ `provider` ทำหน้าที่เป็นตัวห่อหุ้มกลไก `InheritedWidget` ดั้งเดิมของ Flutter ให้ใช้งานได้ง่ายและมีประสิทธิภาพตามรูปแบบ **Observer Pattern** ร่วมกับ **Dependency Injection** โดยมี 3 องค์ประกอบหลัก:
1. **`ChangeNotifier` (ผู้ผลิตสถานะ: Observable):** เป็นคลาสพื้นฐานที่เก็บรักษาข้อมูลสถานะ เมื่อข้อมูลเกิดการเปลี่ยนแปลง (State Mutation) จะส่งสัญญาณแจ้งเตือนไปยังผู้ติดตามผ่านเมธอด `notifyListeners()`
2. **`ChangeNotifierProvider` & `MultiProvider` (ผู้ฉีดสถานะ: Dependency Injector):** ทำหน้าที่ถือครองออบเจกต์ `ChangeNotifier` และส่งผ่านลงไปยังลำดับชั้นของ Widget Tree ทำให้วิดเจ็ตในระดับลึกลงไปสามารถเข้าถึงสถานะได้โดยตรง กำจัดปัญหาการส่งผ่านตัวแปรซ้ำซ้อนผ่านคอนสตรัคเตอร์ (Prop Drilling)
3. **`Consumer` & `context.watch()` (ผู้บริโภคสถานะ: Observer):** ลงทะเบียนเพื่อรับฟังการแจ้งเตือนจาก `ChangeNotifier` เมื่อเกิดการเรียก `notifyListeners()` วิดเจ็ตเฉพาะส่วนที่ผูกกับสถานะนั้นจะถูกสั่งให้เรนเดอร์ใหม่ (Rebuild) ทันที ในขณะที่วิดเจ็ตอื่นที่ไม่มีการเปลี่ยนแปลงจะไม่ได้รับผลกระทบ

```mermaid
sequenceDiagram
    autonumber
    actor User as ผู้ใช้งาน (UI Interaction)
    participant Widget as วิดเจ็ตหน้าจอ (Consumer / UI)
    participant Provider as ผู้จัดการสถานะ (ChangeNotifier Provider)
    participant Service as เซอร์วิสประมวลผล (Background Service / DB)

    User->>Widget: กดปุ่มหรือกระทำการใดๆ บนหน้าจอ
    Widget->>Provider: เรียกใช้ฟังก์ชันปรับปรุงสถานะ (Action Method)
    Provider->>Service: สั่งการประมวลผลระดับล่าง (บันทึก DB / รับส่งคลื่นวิทยุ)
    Service-->>Provider: คืนผลลัพธ์การประมวลผล
    Note over Provider: ปรับปรุงค่าสถานะภายใน (State Mutation)
    Provider->>Widget: แจ้งเตือนการเปลี่ยนแปลง notifyListeners()
    Note over Widget: วาดใหม่เฉพาะจุดที่มีการเปลี่ยนแปลงสถานะ (Surgical Rebuild)
    Widget-->>User: หน้าจอแสดงผลข้อมูลใหม่แบบเรียลไทม์
```
<div align="center"><b>รูปที่ 2.4: ลำดับขั้นตอนการทำงานของ Provider Pattern แบบ Reactive State Flow</b></div>

#### (ข) ข้อดีและข้อจำกัด
* **ข้อดี:**
  1. *การใช้ทรัพยากรประมวลผลอย่างคุ้มค่า (Surgical Rebuilding):* การแบ่งแยกขอบเขตของ `Consumer` ช่วยให้ระบบสั่งวาดใหม่เฉพาะวิดเจ็ตชิ้นที่เกี่ยวข้อง ลดภาระการคำนวณของ CPU และ GPU
  2. *การแยกส่วนความรับผิดชอบอย่างชัดเจน (Separation of Concerns):* Business Logic และ Network Logic ถูกแยกออกจากโค้ดส่วน UI ของหน้าจออย่างเด็ดขาด ส่งผลให้สามารถเขียน Unit Test ตรวจสอบคลาสสถานะได้โดยไม่ต้องพึ่งพา Widget Test
  3. *การจัดการวงจรชีวิตออบเจกต์อัตโนมัติ:* `ChangeNotifierProvider` จะเรียกใช้เมธอด `dispose()` เพื่อปลดปล่อยทรัพยากรเมื่อวิดเจ็ตนั้นถูกทำลายออกจากหน่วยความจำ
* **ข้อจำกัด:** การนำออบเจกต์แบบ Singleton ถาวรไปลงทะเบียนใน `ChangeNotifierProvider(create: ...)` แบบทั่วไป ตัวเฟรมเวิร์กอาจเรียก `dispose()` ทำลายออบเจกต์ทิ้งเมื่อวิดเจ็ตหลุดจากโครงสร้างต้นไม้ จึงจำเป็นต้องใช้ `.value` ในการลงทะเบียน Singleton เพื่อป้องกันข้อผิดพลาดร้ายแรง

#### (ค) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในระบบ BANTAWAN ไฟล์ `main.dart` ใช้ **`MultiProvider`** เป็นแกนกลางในการลงทะเบียนผู้จัดการสถานะระดับสากลรวม 11 ผู้ให้บริการ:
1. **การลงทะเบียน Singleton ด้วย `.value` เพื่อป้องกันการถูกทำลายทรัพยากร:**
   สำหรับบริการเบื้องหลังที่ถือครองสตรีมวิทยุ, ไซเรนเสียง, และการติดตามเครือข่าย ซึ่งต้องคงอยู่ตลอดอายุการทำงานของแอปพลิเคชัน ระบบได้ลงทะเบียนด้วย `ChangeNotifierProvider.value()`:
   * `NearbyService`: จัดการโครงข่ายเมช P2P, รายชื่อโหนดใกล้เคียง, และคิวการส่งข้อความ
   * `EmergencyToolService`: จัดการสถานะไฟฉายฉุกเฉิน, ไซเรนเสียง, และจังหวะเคาะ CPR
   * `MapOfflineService`: ควบคุมสถานะความพร้อมของแผนที่และการสลับโหมดออนไลน์-ออฟไลน์
   * `ConnectivityService`: ตรวจสอบสถานะการเชื่อมต่อเครือข่ายอินเทอร์เน็ต
   * `DeviceHealthService`: ตรวจสอบระดับแบตเตอรี่และสถานะความร้อนของอุปกรณ์
   * `NotificationService`: บริหารจัดการคิวการแจ้งเตือนระดับระบบ
2. **การลงทะเบียนแบบวงจรชีวิตตามขอบเขต (Scoped Providers):**
   สำหรับข้อมูลที่มีวงจรชีวิตเฉพาะตัว ได้แก่ `LanguageProvider`, `ProfileProvider`, `SafetyCheckService`, `HikeService`, และ `MapProvider`
3. **การปรับปรุง UI แบบเจาะจงจุด:** ในหน้าจอเรดาร์และแชทเมช (`nearby_chat_screen.dart`) ระบบใช้ `Consumer<NearbyService>` ครอบเฉพาะแผงแสดงจำนวนโหนดที่เชื่อมต่อและรายการข้อความแชท ทำให้เมื่อมีข้อความแพ็กเก็ตใหม่เข้ามา หน้าจอจะอัปเดตเฉพาะแถบข้อความใหม่โดยที่แถบพิมพ์ข้อความและแผนที่ไม่ต้องถูกวาดซ้ำ

---

### 2.1.5 การจัดเก็บข้อมูลถาวรภายในเครื่องแบบไร้เซิร์ฟเวอร์ (SQLite V7 Engine และ Hardware-Backed Secure Storage)

#### (ก) นิยามและหลักการทำงาน
สำหรับระบบที่ต้องทำงานในสภาวะตัดขาดจากเครือข่ายอินเทอร์เน็ตอย่างสมบูรณ์ (Offline-First Paradigm) ข้อมูลทั้งหมดจะต้องถูกจัดเก็บบนหน่วยความจำถาวรภายในเครื่องสมาร์ตโฟน โดยระบบแบ่งการจัดเก็บออกเป็น 2 ชั้นความปลอดภัย:

1. **ระบบจัดการฐานข้อมูลเชิงสัมพันธ์แบบฝังตัว (Embedded Relational Database: SQLite):**
   ทำงานผ่านแพ็กเกจ `sqflite` ซึ่งสื่อสารตรงกับ SQLite C-Library ภายในระบบปฏิบัติการ Android มีคุณสมบัติตามมาตรฐาน ACID (Atomicity, Consistency, Isolation, Durability) รองรับการเขียนและอ่านข้อมูลแบบอะซิงโครนัสผ่านธุรกรรม (Transactions) และโหมดบันทึกล่วงหน้า (Write-Ahead Logging: WAL) [ต้องการอ้างอิง: SQLite architecture and transactional database storage in mobile systems]
2. **คลังจัดเก็บข้อมูลลับที่ปลอดภัยระดับฮาร์ดแวร์ (Hardware-Backed Secure Key-Value Vault):**
   ทำงานผ่านแพ็กเกจ `flutter_secure_storage` ซึ่งในระบบปฏิบัติการ Android จะเรียกใช้งาน **Android Keystore System** ร่วมกับ `EncryptedSharedPreferences` กุญแจส่วนตัวจะถูกเข้ารหัสด้วยคีย์มาสเตอร์ที่ฝังอยู่ในฮาร์ดแวร์ที่ปลอดภัย (Trusted Execution Environment: TEE หรือ StrongBox Keymaster) ป้องกันการสกัดกุญแจแม้เครื่องจะถูกรูท (Rooted) [ต้องการอ้างอิง: Android Keystore system and hardware-backed credential storage]

#### (ข) ข้อดีและข้อจำกัด
* **ข้อดี:**
  1. *การทำงานแบบออฟไลน์โดยสมบูรณ์ (100% Offline Autonomy):* ข้อมูลทั้งหมดถูกบันทึกลงหน่วยความจำถาวรของสมาร์ตโฟน ทำให้ระบบสามารถดึงประวัติข้อความ พิกัดจุดปลอดภัย และข้อความรอส่งขึ้นมาใช้งานได้ทันทีแม้ปิดและเปิดเครื่องใหม่ในพื้นที่อับสัญญาณ
  2. *การค้นหาข้อมูลที่มีประสิทธิภาพด้วยดัชนี (Indexed Performance):* ตารางฐานข้อมูลมีการจัดทำดัชนีบนคอลัมน์สำคัญ เช่น ค่าเวลา (`timestamp`) และรหัสโหนดปลายทาง (`recipientId`) ทำให้การสืบค้นประวัติข้อความทำได้อย่างรวดเร็ว
  3. *ความทนทานต่อการขัดข้อง (Crash Resilience):* โหมด WAL ของ SQLite ป้องกันการเสียหายของฐานข้อมูลในกรณีที่แบตเตอรี่โทรศัพท์หมดกะทันหันขณะกำลังบันทึกข้อมูล
* **ข้อจำกัด:**
  1. *ข้อจำกัดด้านพื้นที่จัดเก็บ (Storage Budget):* ต้องมีนโยบายตรวจสอบและตัดล้างข้อมูลเก่าโดยอัตโนมัติ (Data Retention & Purge Policy) เพื่อไม่ให้กระทบต่อหน่วยความจำของอุปกรณ์
  2. *ข้อจำกัดการเขียนข้อมูลแบบเธรดเดี่ยว (Single-Writer Concurrency):* SQLite อนุญาตให้เขียนข้อมูลได้ครั้งละหนึ่งธุรกรรม จึงจำเป็นต้องบริหารจัดการคิวการบันทึกข้อมูลแบบอะซิงโครนัสอย่างมีประสิทธิภาพ

#### (ค) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในระบบ BANTAWAN การจัดเก็บข้อมูลถาวรถูกบริหารจัดการผ่านคลาส `ChatDatabaseHelper` ในรูปแบบ Singleton Pattern ซึ่งใช้ฐานข้อมูลชื่อ `bantawan_chat.db` ภายใต้โครงสร้างฐานข้อมูลเวอร์ชัน 7 (Database Schema Version 7) โดยมีโครงสร้างหลัก 5 ตาราง (รายละเอียดสกีมาทางเทคนิคและโครงสร้างความสัมพันธ์ระหว่างตารางแสดงไว้ในบทที่ 3 หัวข้อ 3.8):
1. `messages`: บันทึกประวัติข้อความแชทที่ถอดรหัสแล้ว ทั้งข้อความแชทส่วนบุคคลและข้อความกระจายเสียงสาธารณะ
2. `pending_messages`: ตารางสำหรับกลไก **Offline Store-and-Forward** เก็บข้อความที่ปลายทางยังออฟไลน์อยู่ เพื่อส่งต่ออัตโนมัติเมื่อพบโหนดปลายทางออนไลน์
3. `processed_packets`: ตารางเกราะป้องกันการโจมตีซ้ำซ้อน (**Anti-Replay Attack Guard**) บันทึกรหัสแพ็กเก็ต (`packetId`) ที่เคยประมวลผล เพื่อป้องกันการส่งต่อซ้ำข้ามรอบการเปิด-ปิดแอปพลิเคชัน
4. `mesh_notices`: ตารางกระดานข่าวฉุกเฉินออฟไลน์ (Offline Public Bulletin Board) บันทึกประกาศเตือนภัยจากชุมชน
5. `mule_envelopes`: ตารางจัดเก็บซองจดหมายดิจิทัลของระบบคนเดินสาร (**Data Mule Engine**) รองรับการเก็บซองจดหมายที่เข้ารหัสระดับ Zero-Knowledge พร้อมข้อมูลอายุหมดอายุ 48 ชั่วโมง (`expiresAt`), การจำกัดจำนวนทอดฝากส่ง (`maxHops`), และการลบซองทิ้งอัตโนมัติเมื่อได้รับใบเสร็จยืนยัน `DELIVER_ACK`

นอกจากนี้ ในส่วนของกุญแจเข้ารหัสลับถาวร กุญแจส่วนตัว Curve25519 (`bantawan_priv_key_v1`) ของเครื่อง จะถูกจัดเก็บลงใน `FlutterSecureStorage` เพื่อให้มั่นใจได้ว่ากุญแจส่วนตัวจะไม่สูญหายและไม่สามารถถูกเข้าถึงโดยแอปพลิเคชันอื่นในระบบปฏิบัติการ Android

---

### ตารางรายการเอกสารอ้างอิงที่ต้องสืบค้นเพิ่มเติมสำหรับหัวข้อ 2.1

<div align="center"><b>ตารางที่ 2.1: รายการเอกสารอ้างอิงทางวิชาการที่ต้องสืบค้นสำหรับหัวข้อ 2.1</b></div>

| ลำดับ | ข้อความที่ใช้อ้างอิงในเนื้อหา | คำค้น / หัวข้อสำหรับสืบค้น (Search Query) | ประเภทแหล่งข้อมูลที่แนะนำ |
|:---:|:---|:---|:---|
| **[1]** | ภาษา Dart ข้อกำหนดทางภาษา และระบบความปลอดภัยของชนิดข้อมูล Sound Null Safety | `Dart programming language specification and sound null safety` | ข้อกำหนดมาตรฐานภาษา (ECMA / Dart Language Specification) |
| **[2]** | สถาปัตยกรรมการคอมไพล์ภาษา Dart แบบ Ahead-Of-Time (AOT) สู่รหัสเครื่อง ARM | `Dart AOT compilation architecture and ARM binary execution` | เอกสารทางเทคนิค Google Dart / การประชุมวิชาการ IEEE/ACM |
| **[3]** | สถาปัตยกรรมและวงจรการเรนเดอร์ภาพของ Flutter Framework (Framework, Engine, Embedder) | `Flutter architectural design and rendering pipeline` | งานวิจัยวิศวกรรมซอฟต์แวร์ (IEEE/ACM Proceedings) หรือเอกสาร Flutter Architecture |
| **[4]** | รูปแบบสถาปัตยกรรมระดับโมดูล Feature-First Architecture และ Domain-Driven Design บนแอปพลิเคชันเคลื่อนที่ | `Modular mobile application architecture and Domain-Driven Design patterns` | หนังสือหรือบทความวิชาการสถาปัตยกรรมซอฟต์แวร์ (IEEE Software / ACM) |
| **[5]** | การจัดการสถานะแบบปฏิกิริยา (Reactive State Management) และ Provider Pattern ใน Declarative UI | `Reactive programming and State Management in declarative UI frameworks` | วารสารวิชาการด้านการพัฒนาส่วนต่อประสานผู้ใช้ (ACM CHI / IEEE Software) |
| **[6]** | สถาปัตยกรรมระบบฐานข้อมูลเชิงสัมพันธ์แบบฝังตัว SQLite และคุณสมบัติความคงทนแบบธุรกรรมบนอุปกรณ์พกพา | `SQLite architecture and transactional database storage in mobile systems` | เอกสารสถาปัตยกรรม SQLite หรือบทความวิจัยด้าน Mobile Embedded Database |
| **[7]** | การจัดเก็บข้อมูลลับและกุญแจเข้ารหัสลับอย่างปลอดภัยด้วยฮาร์ดแวร์ Android Keystore System | `Android Keystore system and hardware-backed credential storage` | เอกสารความปลอดภัย Android Security หรือการประชุมความมั่นคงปลอดภัยไซเบอร์ (IEEE S&P / USENIX) |

---
