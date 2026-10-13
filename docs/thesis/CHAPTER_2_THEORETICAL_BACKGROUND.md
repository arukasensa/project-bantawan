# บทที่ 2
# ทฤษฎีและงานวิจัยที่เกี่ยวข้อง
## โครงงาน: ระบบสนับสนุนความปลอดภัยส่วนบุคคลบนสมาร์ตโฟน (BANTAWAN)

---

ในการพัฒนาระบบสนับสนุนความปลอดภัยส่วนบุคคลบนสมาร์ตโฟน (Personal Safety Support System on Smartphone) หรือระบบ **BANTAWAN** ผู้พัฒนาได้ทำการศึกษาและประยุกต์ใช้ทฤษฎี หลักการทางวิศวกรรมซอฟต์แวร์ สถาปัตยกรรมเครือข่ายไร้สายเฉพาะกิจ วิทยาการรหัสลับ ระบบสารสนเทศภูมิศาสตร์ ตลอดจนมาตรฐานการแพทย์ฉุกเฉินและงานวิจัยที่เกี่ยวข้อง เพื่อเป็นรากฐานสำคัญในการวิเคราะห์ ออกแบบ และพัฒนาระบบให้สามารถปฏิบัติการได้อย่างมีเสถียรภาพสูงสุด โดยเฉพาะอย่างยิ่งในสภาวะวิกฤตที่โครงสร้างพื้นฐานอินเทอร์เน็ตและเครือข่ายเซลลูลาร์ไม่สามารถให้บริการได้ เนื้อหาในบทนี้ประกอบด้วยหัวข้อหลัก 9 ประการ ดังต่อไปนี้:

1. **สถาปัตยกรรมแอปพลิเคชันและการจัดการสถานะบนอุปกรณ์เคลื่อนที่ (Mobile Application Architecture and State Management)**
2. **สถาปัตยกรรมและข้อกำหนดการทำงานของระบบปฏิบัติการ Android (Android OS Architecture and System Constraints)**
3. **เครือข่ายสื่อสารไร้สายเฉพาะกิจบนสมาร์ตโฟน (Mobile Ad-Hoc & Mesh Networking)**
4. **วิทยาการรหัสลับและความมั่นคงปลอดภัยสำหรับเครือข่ายไร้ศูนย์กลาง (Cryptographic Foundations)**
5. **ระบบสารสนเทศภูมิศาสตร์และการคำนวณตำแหน่งออฟไลน์ (Geographic Information Systems & Routing)**
6. **สรีรวิทยาการแพทย์ฉุกเฉินและเทคโนโลยีการบรรเทาสาธารณภัย (Emergency Medicine & Survival Support)**
7. **การประหยัดพลังงานและการจัดการทรัพยากรฮาร์ดแวร์บนสมาร์ตโฟน (Resource & Power Optimization)**
8. **งานวิจัยและระบบที่เกี่ยวข้อง (Related Work & State-of-the-Art Systems)**
9. **สรุปบทที่ 2 (Chapter Summary)**

---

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

## 2.2 สถาปัตยกรรมและข้อกำหนดการทำงานของระบบปฏิบัติการ Android (Android OS Architecture and System Constraints)

ระบบปฏิบัติการ Android เป็นแพลตฟอร์มแบบเปิดสำหรับอุปกรณ์เคลื่อนที่ที่ได้รับความนิยมสูงที่สุดในโลก และเป็นสภาพแวดล้อมหลักในการพัฒนาและทดสอบระบบ BANTAWAN การทำความเข้าใจโครงสร้างทางสถาปัตยกรรม สภาพแวดล้อมรันไทม์ และกลไกการบริหารจัดการทรัพยากรเบื้องหลังของระบบปฏิบัติการ Android มีความสำคัญอย่างยิ่งต่อการออกแบบระบบเครือข่ายเมชไร้สายและการสื่อสารยามฉุกเฉินให้สามารถทำงานได้อย่างต่อเนื่องและมีเสถียรภาพสูงสุด

---

### 2.2.1 สภาพแวดล้อมรันไทม์และวิวัฒนาการสิทธิ์ความปลอดภัย (Android Runtime and Security Permissions)

#### (ก) นิยามและหลักการทำงาน
ระบบปฏิบัติการ Android มีวิวัฒนาการทางสถาปัตยกรรมที่สำคัญซึ่งส่งผลต่อประสิทธิภาพและความมั่นคงปลอดภัยของแอปพลิเคชัน [ต้องการอ้างอิง: Dalvik to ART transition and Ahead-Of-Time compilation in Android]:
1. **Android Runtime (ART):** สภาพแวดล้อมการประมวลผลที่เข้ามาแทนที่ Dalvik VM ดั้งเดิม โดยใช้การคอมไพล์แบบ Ahead-Of-Time (AOT) ร่วมกับ Profile-Guided Optimization (PGO) แปลงโค้ดไบนารีเป็น Native Machine Code ส่งผลให้อัตราการตอบสนองเร็วขึ้นอย่างก้าวกระโดด และช่วยให้งานคำนวณคณิตศาสตร์หนักของการเข้ารหัสลับทำงานได้อย่างมีประสิทธิภาพ
2. **วิวัฒนาการด้านสิทธิ์ความปลอดภัยของเครือข่ายระยะใกล้:** ในระบบปฏิบัติการ Android 12 เป็นต้นมา (API 31+) มีการยกเลิกการผูกสิทธิ์บลูทูธเข้ากับสิทธิ์ตำแหน่งพิกัด (Location) โดยแยกสิทธิ์ออกเป็น `BLUETOOTH_SCAN`, `BLUETOOTH_ADVERTISE`, และ `BLUETOOTH_CONNECT` อย่างเป็นอิสระ พร้อมทั้งเพิ่มสิทธิ์ `NEARBY_WIFI_DEVICES` ใน Android 13 (API 33) และสิทธิ์การแจ้งเตือน `POST_NOTIFICATIONS`

#### (ข) ข้อดีและข้อจำกัดเชิงวิศวกรรม
* **ข้อดี:** สถาปัตยกรรม ART ทำให้การประมวลผลอัลกอริทึมการเข้ารหัสลับทำงานได้รวดเร็ว และการแยกสิทธิ์อย่างละเอียดช่วยปกป้องความเป็นส่วนตัวของผู้ใช้
* **ข้อจำกัดจากความหลากหลายของระบบปฏิบัติการ (OS Fragmentation):** ในสถานการณ์ภัยพิบัติ ผู้ประสบภัยจะใช้งานสมาร์ตโฟนที่มีเวอร์ชันระบบปฏิบัติการแตกต่างกันอย่างมาก ตั้งแต่อุปกรณ์รุ่นเก่าไปจนถึงรุ่นล่าสุด แอปพลิเคชันจึงต้องมีความยืดหยุ่นในการปรับตัวตามรันไทม์

#### (ค) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
เพื่อรองรับความหลากหลายของอุปกรณ์ในสถานการณ์ภัยพิบัติ ระบบ BANTAWAN วางกรอบการพัฒนาไว้ดังนี้:
1. **การกำหนดช่วงความเข้ากันได้กว้างเป็นพิเศษ (Broad Compatibility Range):**
   * กำหนด `minSdk = 21` (Android 5.0 Lollipop) เพื่อให้สมาร์ตโฟนรุ่นเก่าราคาประหยัดยังคงสามารถติดตั้งและใช้งานระบบส่งข้อความฉุกเฉินได้ในยามเกิดภัยพิบัติ
   * กำหนด `targetSdk = 36` เพื่อรองรับมาตรฐานความปลอดภัยและสถาปัตยกรรมล่าสุดของ Android
2. **การเปิดใช้งาน Core Library Desugaring:**
   เปิดใช้ `isCoreLibraryDesugaringEnabled = true` ร่วมกับไลบรารี `desugar_jdk_libs` ทำให้ระบบสามารถประมวลผลชุดคำสั่ง Java 8+ APIs (เช่น `java.time` และ Stream APIs) บนอุปกรณ์ Android รุ่นเก่า (Android 5.0–7.0) ได้อย่างสมบูรณ์
3. **การออกแบบสิทธิ์แบบปรับตัวตามเวอร์ชัน (Adaptive Permission Model):**
   ในไฟล์ `AndroidManifest.xml` มีการประกาศสิทธิ์ครอบคลุมทั้งสิทธิ์คลาสสิกสำหรับ Android 5.0 ถึง 11 (`BLUETOOTH`, `ACCESS_FINE_LOCATION`) สิทธิ์รันไทม์ยุคใหม่สำหรับ Android 12+ (`BLUETOOTH_SCAN`, `BLUETOOTH_CONNECT`) และสิทธิ์เครือข่ายสำหรับ Android 13+ (`NEARBY_WIFI_DEVICES` พร้อมแฟล็ก `usesPermissionFlags="neverForLocation"`)

---

### 2.2.2 การปฏิสัมพันธ์ระดับชั้นของระบบปฏิบัติการ Android กับระบบสื่อสารเฉพาะกิจ

สถาปัตยกรรมของ Android แบ่งออกเป็นระดับชั้น (Layered Software Stack) โดยระบบ BANTAWAN มีการเชื่อมต่อและส่งผ่านข้อมูลข้ามระดับชั้นหลักดังนี้ [ต้องการอ้างอิง: Android platform software stack architecture and IPC mechanisms]:
1. **Application Framework Layer:** ระบบส่งคำสั่งควบคุมข้าม Platform Channel ไปยัง Google Nearby Connections API เพื่อเปิดโหมดกระจายสัญญาณ (Advertising) และค้นหาโหนด (Discovering) ภายใต้โครงสร้าง `P2P_CLUSTER`
2. **Native Libraries & ART Layer:** ฐานข้อมูลใน `ChatDatabaseHelper` สื่อสารตรงกับ SQLite C-Library ที่ฝังอยู่ในระบบปฏิบัติการ ทำให้การบันทึกข้อมูลทำได้อย่างรวดเร็วและทนทานต่อการขัดข้อง
3. **Hardware Abstraction Layer (HAL) & Linux Kernel:** คำสั่งสื่อสารไร้สายถูกส่งผ่าน Binder IPC ลงสู่ Bluetooth HAL และ Wi-Fi Direct HAL เพื่อสั่งการชิปเซ็ตฮาร์ดแวร์ให้รับส่งคลื่นความถี่ 2.4 GHz ตามมาตรฐาน Physical Layer

---

### 2.2.3 กลไกการจัดการพลังงานและข้อจำกัดของระบบปฏิบัติการ (Doze Mode และ App Standby)

#### (ก) นิยามและหลักการทำงาน
เพื่อยืดอายุการใช้งานแบตเตอรี่ ระบบปฏิบัติการ Android ได้กำหนดกลไกควบคุมและจำกัดการใช้พลังงานเบื้องหลังอย่างเข้มงวด [ต้องการอ้างอิง: Android power management, Doze Mode, and App Standby mechanisms]:
1. **โหมดพักลึก (Doze Mode):** เมื่อผู้ใช้ปิดหน้าจอและไม่ได้เสียบสายชาร์จ ระบบจะเข้าสู่ **Light Doze** (จำกัดการเข้าถึงเครือข่ายและเลื่อนเวลางานเบื้องหลัง) และหากเครื่องวางอยู่นิ่งสนิทโดยไม่มีการเคลื่อนไหว ระบบจะเข้าสู่ **Deep Doze**
   * ในสภาวะ Deep Doze: ระบบจะตัดการเข้าถึงเครือข่ายภายนอกทั้งหมด ระงับการทำงานของ WakeLock และไม่อนุญาตให้รันงานเบื้องหลัง โดยอนุญาตให้ทำงานได้เฉพาะในช่วง **หน้าต่างบำรุงรักษา (Maintenance Window)** สั้นๆ ซึ่งรอบการบำรุงรักษาจะทอดยาวออกไปเรื่อยๆ (Exponential Backoff)
2. **โหมดจำศีลของแอปพลิเคชัน (App Standby Buckets):** ระบบจัดกลุ่มแอปพลิเคชันตามความถี่ในการใช้งาน แอปที่ถูกจัดอยู่ในกลุ่มใช้งานน้อยจะถูกจำกัดสิทธิ์การเข้าถึงเครือข่ายอย่างเข้มงวด

```mermaid
stateDiagram-v2
    [*] --> ScreenOn: ผู้ใช้เปิดหน้าจอใช้งาน
    ScreenOn --> ScreenOff: ปิดหน้าจอ (ไม่ได้ชาร์จ)
    
    state "Light Doze Mode" as LightDoze {
        [*] --> LightRestrictions: ระงับการเชื่อมต่อเครือข่ายชั่วคราว
        LightRestrictions --> LightMaintenance: รอบบำรุงรักษาชั่วคราว
        LightMaintenance --> LightRestrictions: ปิดการเชื่อมต่ออีกครั้ง
    }
    
    ScreenOff --> LightDoze: ผ่านไประยะหนึ่ง
    LightDoze --> DeepDoze: เครื่องวางนิ่งสนิท (ไร้การสั่นสะเทือน)
    
    state "Deep Doze Mode (วิกฤติต่อเครือข่ายเมช)" as DeepDoze {
        [*] --> DeepSleep: ระงับ WakeLock และตัดคลื่นวิทยุทั้งหมด
        DeepSleep --> MaintenanceWindow: Maintenance Window (สั้นมาก)
        MaintenanceWindow --> DeepSleep: ยืดระยะเวลาพักลึกนานขึ้น (Exponential Backoff)
    }
    
    DeepDoze --> ScreenOn: ผู้ใช้ขยับเครื่องหรือเปิดหน้าจอ
    LightDoze --> ScreenOn: ผู้ใช้เปิดหน้าจอ
```
<div align="center"><b>รูปที่ 2.5: วงจรสถานะของระบบจัดการพลังงาน Doze Mode และผลกระทบต่อการทำงานเบื้องหลัง</b></div>

#### (ข) ผลกระทบวิกฤตต่อเครือข่ายเฉพาะกิจไร้สาย (Critical Impact on Ad-Hoc Mesh)
กลไก Doze Mode ถือเป็น **"ข้อจำกัดเชิงเทคนิคระดับวิกฤต"** ต่อระบบสื่อสารไร้สายเฉพาะกิจแบบ MANET:
* **ปัญหาการขาดตอนของเส้นทางเมช (Mesh Network Severance):** ในภาวะภัยพิบัติ หากผู้ใช้เก็บโทรศัพท์ไว้ในกระเป๋า เครื่องจะเข้าสู่ Deep Doze ส่งผลให้ระบบปฏิบัติการตัดการทำงานของชิปบลูทูธและ Wi-Fi Direct โหนดนั้นจะไม่สามารถทำหน้าที่เป็นโหนดส่งต่อข้อมูล (Relay Node) หรือรับส่งซองจดหมายคนเดินสาร (Data Mule Handover) ได้อีกต่อไป
* **ความล้มเหลวของการตรวจจับพิกัดฉุกเฉิน:** การตัดสิทธิ์การอ่านค่าพิกัด GNSS เบื้องหลัง ทำให้ไม่สามารถบันทึกตำแหน่งสุดท้ายของผู้ประสบภัยได้อย่างต่อเนื่อง

---

### 2.2.4 กลไกการประมวลผลเบื้องหลังระดับวิกฤต (Foreground Services และ WakeLock Management)

#### (ก) นิยามและหลักการทำงาน
เพื่อป้องกันไม่ให้แอปพลิเคชันถูกระบบปฏิบัติการยุติการทำงานเพื่อคืนหน่วยความจำ (Out-Of-Memory: OOM Killer) ระบบปฏิบัติการ Android ได้จัดเตรียมกลไก **Foreground Service** ซึ่งเป็นบริการที่มีลำดับความสำคัญเทียบเท่ากับแอปพลิเคชันที่กำลังแสดงผลบนหน้าจอ (`PROCESS_STATE_FOREGROUND_SERVICE`) [ต้องการอ้างอิง: Android Foreground Services and background execution architecture]

คุณลักษณะทางสถาปัตยกรรมประกอบด้วย:
1. **การแจ้งเตือนแบบถาวร (Persistent Notification):** ระบบบังคับให้ Foreground Service ต้องแสดงการแจ้งเตือนบนแถบสถานะตลอดเวลา เพื่อให้ผู้ใช้ทราบว่าแอปพลิเคชันกำลังใช้ทรัพยากรอยู่เบื้องหลัง และไม่สามารถถูกปัดทิ้งได้โดยง่าย
2. **การระบุประเภทของบริการเฉพาะทาง (Foreground Service Types ใน Android 14+):** นักพัฒนาต้องระบุประเภทของบริการให้ตรงกับวัตถุประสงค์จริง ได้แก่ `connectedDevice` สำหรับการเชื่อมต่ออุปกรณ์บลูทูธต่อเนื่อง และ `location` สำหรับการติดตามพิกัดฉุกเฉิน
3. **การจัดการ WakeLock ในระดับลินุกซ์เคอร์เนล:** WakeLock เป็นกลไกที่ส่งคำสั่งผ่าน Binder ไปยัง `PowerManagerService` เพื่อบันทึกคีย์ลงในเคอร์เนล (`/sys/power/wake_lock`) โดย Partial WakeLock จะบังคับให้ CPU ทำงานต่อเนื่องแม้หน้าจอปิดอยู่

```mermaid
flowchart TD
    subgraph AppProcess["BANTAWAN Application Process"]
        NearbySvc["NearbyService / EmergencyService"]
        NotifBuilder["NotificationService (Persistent Alert)"]
        WakeLockClient["WakeLock.acquire() (Partial WakeLock)"]
    end

    subgraph AndroidFramework["Android OS Framework Layer"]
        PMS["PowerManagerService\n(จัดการสิทธิ์พลังงาน)"]
        AMS["ActivityManagerService\n(กำหนดลำดับความสำคัญเป็น FOREGROUND)"]
        NMS["NotificationManagerService\n(แสดงผลแถบแจ้งเตือนถาวร)"]
    end

    subgraph LinuxKernel["Linux Kernel & Hardware"]
        SysPower["/sys/power/wake_lock\n(บล็อกคำสั่ง Deep Sleep ของ CPU)"]
        BTChipset["ชิปเซ็ตบลูทูธ & Wi-Fi\n(รักษาการรับส่งสัญญาณต่อเนื่อง)"]
    end

    NearbySvc --> NotifBuilder
    NearbySvc --> WakeLockClient
    NotifBuilder --> NMS
    NearbySvc --> AMS
    WakeLockClient --> PMS
    PMS --> SysPower
    AMS --> BTChipset
```
<div align="center"><b>รูปที่ 2.6: กลไกการทำงานของ Foreground Service และการควบคุม WakeLock ข้ามระดับชั้นระบบปฏิบัติการ</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในระบบ BANTAWAN กลไก Foreground Service และ WakeLock ถูกนำมาประยุกต์ใช้งานดังนี้:
1. **การประกาศสิทธิ์ Foreground Service เฉพาะทาง:**
   ในไฟล์ `AndroidManifest.xml` มีการระบุสิทธิ์ครบถ้วนตามข้อกำหนดของ Android 14+:
   * `FOREGROUND_SERVICE`
   * `FOREGROUND_SERVICE_LOCATION`
   * `FOREGROUND_SERVICE_CONNECTED_DEVICE`
2. **การแจ้งเตือนเฝ้าระวังเครือข่ายเมชแบบถาวร:**
   ใน `NotificationService` มีการสร้างช่องทางการแจ้งเตือนฉุกเฉิน (`NotificationChannel`) กำหนดระดับความสำคัญเป็นระดับสูงสุด (`Importance.max`) พร้อมแสดงสถานะการเชื่อมต่อเครือข่ายเมชอย่างต่อเนื่อง
3. **การควบคุมสัญญาณขอความช่วยเหลือในสภาวะหน้าจอดับ:**
   ใน `EmergencyToolService` เมื่อเปิดใช้งานโหมดขอความช่วยเหลือฉุกเฉิน (SOS Siren หรือ สัญญาณไฟฉายรหัสมอร์ส) ระบบจะเข้าถือครอง WakeLock เพื่อให้เสียงไซเรนและไฟกระพริบทำงานต่อเนื่องแม้หน้าจอดับลง
4. **การบริหารจัดการพลังงานแบบปรับตัว (Adaptive Power Management):**
   ใน `DeviceHealthService` มีระบบตรวจสอบระดับแบตเตอรี่ หากพลังงานลดลงต่ำกว่า 15% ระบบจะปรับลดความถี่ในการบรอดแคสต์บีคอนเพื่อรักษาพลังงานสำรองให้ยาวนานที่สุด

---

### ตารางรายการเอกสารอ้างอิงที่ต้องสืบค้นเพิ่มเติมสำหรับหัวข้อ 2.2

<div align="center"><b>ตารางที่ 2.2: รายการเอกสารอ้างอิงทางวิชาการที่ต้องสืบค้นสำหรับหัวข้อ 2.2</b></div>

| ลำดับ | ข้อความที่ใช้อ้างอิงในเนื้อหา | คำค้น / หัวข้อสำหรับสืบค้น (Search Query) | ประเภทแหล่งข้อมูลที่แนะนำ |
|:---:|:---|:---|:---|
| **[8]** | การเปลี่ยนผ่านสภาพแวดล้อมรันไทม์จาก Dalvik สู่ Android Runtime (ART) และ AOT Compilation | `Dalvik to ART transition and Ahead-Of-Time compilation in Android` | บทความวิจัยการประชุมวิชาการระบบคอมพิวเตอร์ (USENIX ATC / ACM VEE) หรือ Android AOSP |
| **[9]** | สถาปัตยกรรมซอฟต์แวร์ระดับชั้นของแพลตฟอร์ม Android และกลไกการสื่อสาร Binder IPC | `Android platform software stack architecture and IPC mechanisms` | ตำราวิชาการสถาปัตยกรรม Android (Android Security Internals) หรือบทความ IEEE |
| **[10]** | กลไกการจัดการพลังงาน Doze Mode, App Standby, และข้อจำกัดการประมวลผลเบื้องหลังในระบบ Android | `Android power management, Doze Mode, and App Standby mechanisms` | บทความวิจัยด้านประสิทธิภาพพลังงานบนสมาร์ตโฟน (ACM MobiCom / IEEE TMC) |
| **[11]** | สถาปัตยกรรมบริการเบื้องหน้า Foreground Services และการจัดการ WakeLock ในระบบปฏิบัติการ Android | `Android Foreground Services and background execution architecture` | เอกสารทางการ Android Developers Guide หรือบทความวิชาการด้านความน่าเชื่อถือของระบบมือถือ |

---

## 2.3 เครือข่ายสื่อสารไร้สายเฉพาะกิจบนสมาร์ตโฟน (Mobile Ad-Hoc & Mesh Networking)

ในสภาวะที่เกิดภัยพิบัติทางธรรมชาติอย่างรุนแรง เช่น แผ่นดินไหว วาตภัย หรืออุทกภัยฉับพลัน เสาสัญญาณโทรศัพท์เคลื่อนที่และโครงข่ายสายใยแก้วนำแสงของระบบอินเทอร์เน็ตมักได้รับความเสียหายหรือเกิดภาวะล่มทั้งระบบ การสื่อสารผ่านโครงสร้างพื้นฐานเดิมจึงไม่สามารถกระทำได้ ระบบสนับสนุนความปลอดภัยส่วนบุคคลบนสมาร์ตโฟน (BANTAWAN) จึงนำเสนอการสร้างเครือข่ายสื่อสารไร้สายเฉพาะกิจ (Mobile Ad-Hoc Network: MANET) ในรูปแบบโครงข่ายเมช (Mesh Topology) ที่ขับเคลื่อนด้วยคลื่นวิทยุระยะสั้นบนอุปกรณ์สมาร์ตโฟน เพื่อเปิดโอกาสให้ผู้ประสบภัยสามารถส่งสัญญาณขอความช่วยเหลือและข้อความฉุกเฉินต่อกันได้แบบไร้ศูนย์กลาง (Decentralized Communication)

---

### 2.3.1 มาตรฐานและคุณสมบัติทางกายภาพของคลื่นวิทยุระยะสั้น (BLE 2.4 GHz และ Wi-Fi Direct)

#### (ก) นิยามและหลักการทำงาน
การสื่อสารแบบไร้โครงสร้างพื้นฐานบนสมาร์ตโฟนทั่วไปอาศัยคลื่นความถี่วิทยุย่านอุตสาหกรรม วิทยาศาสตร์ และการแพทย์ (Industrial, Scientific and Medical: ISM Band) ในย่านความถี่ 2.4 GHz ซึ่งเป็นย่านความถี่ที่ไม่ต้องขอใบอนุญาตสากล (Unlicensed Spectrum) [ต้องการอ้างอิง: Bluetooth Core Specification and BLE advertising/scanning standards] เทคโนโลยีหลัก 2 ชนิดที่ใช้ในการสร้างโครงข่ายเฉพาะกิจ ได้แก่:

1. **บลูทูธพลังงานต่ำ (Bluetooth Low Energy: BLE):**
   * *โครงสร้างช่องสัญญาณ:* ทำงานบนย่านความถี่ 2.400–2.4835 GHz แบ่งออกเป็น 40 ช่องสัญญาณย่อย (แบนด์วิดท์ช่องละ 2 MHz) โดยแบ่งเป็น **ช่องสัญญาณโฆษณา (Advertising Channels 3 ช่อง ได้แก่ ช่อง 37, 38, 39)** ซึ่งกระจายอยู่คนละช่วงความถี่เพื่อหลีกเลี่ยงการชนกันกับคลื่น Wi-Fi และ **ช่องสัญญาณรับส่งข้อมูล (Data Channels 37 ช่อง)**
   * *กลไกการค้นหาโหนด:* อุปกรณ์ส่งสัญญาณจะทำการแพร่กระจายแพ็กเก็ตโฆษณา (Advertising Packets) ในช่วงเวลาที่กำหนด (Advertising Interval) และอุปกรณ์รับสัญญาณจะทำการเปิดหน้าต่างรับสัญญาณ (Scan Window) ในช่วงความถี่เดียวกัน (Scan Interval) เพื่อตรวจจับการมีอยู่ของโหนดใกล้เคียง
   * *การบริโภคพลังงานต่ำ:* BLE ใช้การส่งสัญญาณแบบเป็นจังหวะกระตุกสั้น (Short Bursts) และตัดเข้าสู่สภาวะหลับทันทีหลังส่งข้อมูลเสร็จ ทำให้บริโภคกระแสไฟฟ้าเฉลี่ยเพียง 10–15 mA ในขณะส่งสัญญาณ
2. **ไวไฟโดยตรง (Wi-Fi Direct / Wi-Fi P2P):**
   * *มาตรฐาน IEEE 802.11 P2P:* อนุญาตให้อุปกรณ์สมาร์ตโฟนสามารถสร้างการเชื่อมต่อเครือข่ายเฉพาะจุดได้โดยตรงโดยไม่ต้องพึ่งพาเราเตอร์ไร้สาย (Access Point) [ต้องการอ้างอิง: Wi-Fi Direct (P2P) specification and MAC layer protocols]
   * *การเจรจากลุ่ม (Group Owner Negotiation):* อุปกรณ์จะทำการเจรจาผ่านโปรโตคอลระดับล่างเพื่อแต่งตั้งให้อุปกรณ์เครื่องหนึ่งทำหน้าที่เป็น Group Owner (Soft-AP พร้อมจ่าย IP ภายใน) ในขณะที่อีกเครื่องทำหน้าที่เป็น Client
   * *แบนด์วิดท์สูง:* มีอัตราการถ่ายโอนข้อมูลสูงถึง 10–50 Mbps แต่มีอัตราการบริโภคพลังงานสูงกว่า BLE ประมาณ 5–10 เท่า

```mermaid
flowchart TD
    subgraph DiscoveryPhase["1. ขั้นตอนการค้นหาโหนด (Discovery Phase: พลังงานต่ำ)"]
        BLE_Adv["BLE Advertising (ช่อง 37, 38, 39)\nแพร่กระจายบีคอนค้นหาโหนด"]
        BLE_Scan["BLE Scanning Window\nตรวจจับสัญญาณและชื่อประจำโหนด"]
        BLE_Adv <-->|คลื่นวิทยุ 2.4 GHz กำลังส่งต่ำ| BLE_Scan
    end

    subgraph ChannelNegotiation["2. ขั้นตอนการเจรจาช่องสัญญาณ (Handshake & Upgrade)"]
        Pairing["Handshake แลกเปลี่ยนตัวตนดิจิทัล\nและประเมินขนาดข้อมูล"]
        BandwidthCheck{"ข้อมูลขนาดใหญ่หรือไม่?\n(เช่น รูปภาพ / แฟ้มสื่อ)"}
        Pairing --> BandwidthCheck
    end

    subgraph DataTransmission["3. ขั้นตอนการรับส่งข้อมูล (Data Transmission Phase)"]
        BLE_Data["BLE Data Channels\n(เหมาะสำหรับข้อความสั้น, SOS, พิกัด)"]
        WiFi_Direct["Wi-Fi Direct High-Speed Socket\n(อัปเกรดช่องทางรับส่งรูปภาพ/เสียงอัตโนมัติ)"]
    end

    DiscoveryPhase --> ChannelNegotiation
    BandwidthCheck -- "ข้อมูลขนาดเล็ก (< 1 KB)" --> BLE_Data
    BandwidthCheck -- "ข้อมูลขนาดใหญ่ (> 1 KB)" --> WiFi_Direct
```
<div align="center"><b>รูปที่ 2.7: สถาปัตยกรรมการทำงานร่วมกันแบบไฮบริดระหว่าง BLE และ Wi-Fi Direct ในระบบเครือข่ายระยะใกล้</b></div>

#### (ข) การเปรียบเทียบเทคโนโลยีทางเลือกและข้อจำกัด
การเลือกใช้เทคโนโลยีสื่อสารไร้สายในภาวะภัยพิบัติจำเป็นต้องชั่งน้ำหนักระหว่างแบนด์วิดท์ ระยะทางส่ง และอัตราการใช้พลังงาน ดังแสดงในตารางที่ 2.3:

<div align="center"><b>ตารางที่ 2.3: การเปรียบเทียบคุณสมบัติเชิงเทคนิคของสื่อกลางสื่อสารไร้สายระยะสั้นบนสมาร์ตโฟน</b></div>

| คุณสมบัติทางเทคนิค | Bluetooth Low Energy (BLE) | Wi-Fi Direct (P2P) | Bluetooth Classic (BR/EDR) | คลื่นวิทยุภายนอก (LoRa) |
|:---|:---:|:---:|:---:|:---:|
| **ย่านความถี่ (Frequency)** | 2.4 GHz ISM | 2.4 / 5 GHz ISM | 2.4 GHz ISM | 433 / 868 / 920 MHz |
| **อัตราการส่งข้อมูล (Data Rate)** | 1–2 Mbps | 11–54+ Mbps | 2–3 Mbps | 0.3–50 kbps |
| **ระยะทางส่งในที่โล่ง (Line-of-Sight)** | 10–30 เมตร | 30–80 เมตร | 10–20 เมตร | 2–10 กิโลเมตร |
| **การบริโภคพลังงาน (Power Draw)** | ต่ำมาก (10–20 mW) | สูง (300–800 mW) | ปานกลาง (50–100 mW) | ต่ำ (100–120 mW) |
| **ความพร้อมใช้งานบนฮาร์ดแวร์** | สมาร์ตโฟน 100% | สมาร์ตโฟน Android 95%+ | สมาร์ตโฟน 100% | ต้องซื้ออุปกรณ์เสริมภายนอก |
| **ความเหมาะสมกับ BANTAWAN** | **แกนหลักค้นหาโหนดและแชท** | **ช่องทางส่งรูปภาพ/ข้อมูลด่วน** | ไม่เหมาะสม (กินไฟ/จับคู่ช้า) | ไม่ตรงเป้าหมาย (ต้องการพึ่งพาเฉพาะมือถือ) |

*ข้อจำกัดเชิงวิศวกรรม:* BLE มีขีดจำกัดขนาดเพย์โหลดข้อมูลโฆษณาแบบดั้งเดิม (Legacy Advertising Packet) เพียง 31 ไบต์ ทำให้ไม่สามารถบรรจุข้อมูลข้อความแชทหรือกุญแจเข้ารหัสลับขนาดใหญ่ลงในขั้นตอนการสแกนรอบแรกได้โดยตรง

#### (ค) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในระบบ BANTAWAN ได้นำเทคโนโลยีทั้งสองมาทำงานประสานกันผ่านบริการ `NearbyService`:
1. **การควบคุมขนาด Advertised Name ไม่ให้เกิน 26 ไบต์:**
   ระบบออกแบบสตริงการโฆษณาในรูปแบบกะทัดรัด `BW:[nodeIdPrefix]:[deviceName]` (ตัดคำนำหน้า `node_` ออก และจำกัดชื่อผู้ใช้ไม่เกิน 10 ตัวอักษร) เพื่อให้ชื่อโหนดมีขนาดไม่เกิน 26 ไบต์ สามารถบรรจุลงใน Advertising Frame ขนาด 31 ไบต์ของ BLE ได้อย่างปลอดภัยโดยไม่ถูกระบบตัดทิ้ง
2. **การสลับช่องทางส่งข้อมูลตามขนาดเพย์โหลด (Hybrid Transport Switching):**
   ระบบใช้ BLE เป็นตัวตรวจจับและจัดตั้งเซสชันเริ่มต้น และให้ Nearby Connections ทำการอัปเกรดแบนด์วิดท์เป็น Wi-Fi Direct โดยอัตโนมัติเมื่อมีการส่งไฟล์ภาพถ่ายหรือคลิปเสียงสั้นที่บันทึกจากหน้าจอแชท

---

### 2.3.2 สถาปัตยกรรม Google Nearby Connections API (P2P_CLUSTER Topology และ Connection Callbacks)

#### (ก) นิยามและหลักการทำงาน
Google Nearby Connections API เป็นเฟรมเวิร์กระดับระบบของ Google Play Services ที่ช่วยจัดการความซับซ้อนของการค้นหา การจับคู่ และการส่งข้อมูลไร้สายแบบ Peer-to-Peer ระหว่างอุปกรณ์ Android ใกล้เคียง [ต้องการอ้างอิง: Google Nearby Connections API architecture and clustering protocol] โดยมีสถาปัตยกรรมการจัดโครงข่าย 3 รูปแบบ:
1. `Strategy.P2P_STAR`: โครงข่ายแบบดาว มีโหนดศูนย์กลางเพียงโหนดเดียว
2. `Strategy.P2P_POINT_TO_POINT`: การเชื่อมต่อแบบจุดต่อจุด 1 ต่อ 1 เพื่ออัตราการถ่ายโอนข้อมูลความเร็วสูงสุด
3. `Strategy.P2P_CLUSTER`: โครงข่ายแบบกลุ่มกระจายตัวแบบ $M$ ต่อ $N$ ซึ่งอนุญาตให้อุปกรณ์แต่ละเครื่องทำหน้าที่เป็นทั้ง **ผู้กระจายสัญญาณ (Advertiser)** และ **ผู้ค้นหาสัญญาณ (Discoverer)** พร้อมกันอย่างอิสระ เป็นสถาปัตยกรรมเดียวที่รองรับการสร้างโครงข่ายแบบ Ad-hoc Mesh บนอุปกรณ์พกพา

```mermaid
flowchart LR
    subgraph DiscoveryState["1. การค้นพบ (Endpoint Discovery)"]
        NodeA["โหนด A (Advertiser & Discoverer)"]
        NodeB["โหนด B (Advertiser & Discoverer)"]
        NodeA -- "onEndpointFound(endpointId, name)" --> NodeB
    end

    subgraph HandshakeState["2. การจับคู่เชื่อมต่อ (Handshake Callbacks)"]
        NodeB -- "requestConnection()" --> NodeA
        NodeA -- "onConnectionInitiated(authDigits)" --> NodeB
        NodeA & NodeB -- "acceptConnection()" --> Established["จัดตั้งท่อเชื่อมต่อสำเร็จ (Status.CONNECTED)"]
    end

    subgraph PayloadState["3. การส่งผ่านข้อมูล (Payload Callbacks)"]
        Established --> Stream["sendBytesPayload(endpointId, bytes)"]
        Stream --> Receive["onPayloadReceived(endpointId, payload)"]
    end

    DiscoveryState --> HandshakeState
    HandshakeState --> PayloadState
```
<div align="center"><b>รูปที่ 2.8: วงจรการทำงานและลำดับ Callback ของ Google Nearby Connections API ในโหมด P2P_CLUSTER</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในระบบ BANTAWAN กลไก Nearby Connections ถูกกำหนดค่าและควบคุมใน `NearbyService`:
1. **การกำหนดยุทธศาสตร์โครงข่ายแบบคลัสเตอร์:** ระบุยุทธศาสตร์ชัดเจน `Strategy.P2P_CLUSTER` ทำให้อุปกรณ์สามารถสื่อสารกับเพื่อนบ้านรอบทิศทางได้อย่างอิสระ
2. **การจำกัดเพดานการเชื่อมต่อตรง 4 โหนด:** เพื่อรักษาเสถียรภาพคลื่นวิทยุและป้องกันคอขวดของชิปเซ็ตบลูทูธ ระบบจำกัดจำนวนโหนดเชื่อมต่อตรง (Direct Peers) ไว้สูงสุดไม่เกิน 4 โหนด (`connectedDevices.length >= 4`) เมื่อครบแล้วจะเรียกคำสั่งหยุดการค้นหา (`stopDiscovery()`) ทันทีเพื่อประหยัดพลังงาน
3. **การหลีกเลี่ยงการเชื่อมต่อซ้ำซ้อน (Negative Caching & Duplicate Guard):** ใช้ฟังก์ชัน `isPeerAlreadyConnectedOrPending()` เพื่อสกัดกั้นคำขอเชื่อมต่อที่ซ้ำซ้อน และใช้ตารางหน่วงเวลา `_failedConnectionCooldowns` เว้นระยะเวลา 15–30 วินาทีก่อนพยายามเชื่อมต่อกับโหนดที่เคยล้มเหลวใหม่อีกครั้ง เพื่อกำจัดปัญหาการส่งคำขอชนกัน (Connection Collision Loop)

---

### 2.3.3 หลักการและอัลกอริทึมการกระจายข้อมูลในเครือข่ายเมช (Routing Principles in Ad-Hoc Mesh)

#### (ก) นิยามและหลักการทำงาน
เนื่องจากการส่งข้อมูลแบบจุดต่อจุดมีข้อจำกัดด้านระยะทาง การส่งข้อมูลจากโหนดต้นทาง $S$ ไปยังโหนดปลายทาง $D$ ที่อยู่นอกระยะสายตา จึงจำเป็นต้องอาศัยโหนดกลางทาง $R$ ช่วยทำหน้าที่เป็นผู้ส่งต่อข้อมูล (Relay Nodes) ผ่านการเดินทางหลายทอด (Multi-Hop Routing) [ต้องการอ้างอิง: Mobile Ad-hoc Networks (MANET) and Controlled Flooding routing] ในโครงงาน BANTAWAN ได้บูรณาการ 3 อัลกอริทึมหลักเข้าด้วยกัน:

#### 1) การส่งต่อแบบควบคุมการแพร่กระจาย (Controlled Flooding with Dynamic Hop Count)
เพื่อแก้ปัญหาพายุแพ็กเก็ต (Broadcast Storm Problem) ที่อาจทำให้ช่องสัญญาณวิทยุหนาแน่นจนเครือข่ายล่ม ระบบควบคุมการแพร่กระจายข้อมูลผ่าน 3 กลไก:
* **การลดทอนอายุแพ็กเก็ต (Time-To-Live: TTL):** แพ็กเก็ตที่ถูกสร้างขึ้นจะมีค่า TTL เริ่มต้น ($TTL_0 = 3$ สำหรับข้อความทั่วไป หรือ $TTL_0 = 5$ สำหรับสัญญาณ SOS ฉุกเฉิน) เมื่อโหนดกลางทางได้รับแพ็กเก็ตและทำการส่งต่อ ค่า TTL จะถูกหักลดลงทีละ 1 ในทุก ๆ ทอด หากค่า TTL ลดลงจนเหลือ 0 โหนดจะยุติการส่งต่อแพ็กเก็ตนั้นทันที เพื่อจำกัดรัศมีไม่ให้แพ็กเก็ตกระจายตัวไปไกลเกินจำเป็น
* **การนับระยะทางทอดแบบพลวัต (Dynamic Hop Count):** โหนดที่รับแพ็กเก็ตจะเพิ่มค่าจำนวนทอดที่ข้อความเดินทางผ่านมาขึ้นทีละ 1 เพื่อบันทึกประวัติว่าข้อความนี้ถูกส่งต่อมาแล้วกี่ทอด ช่วยให้ระบบประเมินระยะห่างของโหนดต้นทางได้
* **การตัดทิ้งแพ็กเก็ตซ้ำซ้อนด้วย LRU Cache (Deduplication Guard):** โหนดจะบันทึกรหัสประจำข้อความ (UUID v4) ลงในหน่วยความจำแคชแบบ Least Recently Used (LRU) หากพบแพ็กเก็ตที่มีรหัสซ้ำกับที่เคยประมวลผลไปแล้ว ระบบจะตัดทิ้งทันทีโดยไม่ประมวลผลและไม่ส่งต่อซ้ำ

```mermaid
flowchart LR
    A["โหนด A (ต้นทาง)\n[TTL=3, Hop=1]"] -->|"ส่งแพ็กเก็ต"| B["โหนด B (Relay 1)\n[TTL=2, Hop=2]"]
    B -->|"ส่งต่อแพ็กเก็ต"| C["โหนด C (Relay 2)\n[TTL=1, Hop=3]"]
    C -->|"ส่งถึงปลายทาง"| D["โหนด D (ปลายทาง)\n[รับข้อความสำเร็จ]"]
    C -.->|"TTL=0 (ระงับส่งต่อ)"| E["โหนด E\n(Drop Packet)"]
```
<div align="center"><b>รูปที่ 2.9: ลำดับการลดทอนค่า TTL และการเพิ่มจำนวน Hop Count ในการส่งต่อหลายทอด</b></div>

#### 2) การส่งใบเสร็จตอบรับย้อนทาง (Dynamic Reverse-Path Routing Table: RPRT Unicast ACK)
เมื่อแพ็กเก็ตเดินทางถึงโหนดปลายทาง $D$ สำเร็จ โหนดปลายทางจำเป็นต้องส่งใบเสร็จตอบรับ (Delivery ACK) กลับไปยังโหนดต้นทาง $S$ เพื่อยืนยันว่าข้อความถึงมือผู้รับแล้ว หากส่ง ACK ด้วยวิธีบรอดแคสต์จะทำให้เปลืองแบนด์วิดท์โดยใช่เหตุ ระบบจึงได้พัฒนา **ตารางบันทึกเส้นทางย้อนกลับ (Reverse-Path Routing Table: RPRT)**:
* ในขณะที่แพ็กเก็ตข้อความเดินทางจาก $A \rightarrow B \rightarrow C \rightarrow D$ โหนดกลางทางแต่ละตัวจะทำการบันทึกความสัมพันธ์ระหว่าง `messageId` กับ `incomingEndpointId` (ท่อทางเข้าที่ส่งข้อความนี้มา) ลงในตาราง RPRT ชั่วคราว
* เมื่อโหนด $D$ สร้างแพ็กเก็ต ACK ระบบจะส่ง ACK ย้อนกลับไปตามท่อทางเข้าเดิมแบบ **เจาะจงทิศทาง (Unicast Direct Routing)**: $D \rightarrow C \rightarrow B \rightarrow A$ ช่วยลดภาระการจราจรบนคลื่นวิทยุได้มากกว่า 75–80% เมื่อเทียบกับการบรอดแคสต์
* *Fallback Guard:* หากการส่งแบบ Unicast ล้มเหลวเนื่องจากโหนดกลางทางขาดการเชื่อมต่อ ระบบจะสลับไปใช้ Controlled Flooding เพื่อส่ง ACK ต่อโดยอัตโนมัติ

#### 3) อัลกอริทึมหน่วงเวลาส่งซ้ำ (Exponential Backoff with Random Jitter)
เมื่อเกิดการส่งแพ็กเก็ตล้มเหลวอันเนื่องมาจากการชนกันของคลื่นสัญญาณ (Collision) ในย่านความถี่ 2.4 GHz ระบบจะไม่ส่งซ้ำในทันที แต่จะใช้อัลกอริทึมหน่วงเวลาก่อนส่งใหม่:
* **การเพิ่มระยะเวลารอคอยแบบทวีคูณ (Exponential Backoff):** ระบบจะเริ่มต้นหน่วงเวลาที่ 500 มิลลิวินาที และเพิ่มระยะเวลารอคอยขึ้นเป็น 2 เท่าในทุกรอบที่ส่งล้มเหลวต่อเนื่อง (สูงสุดไม่เกิน 8,000 มิลลิวินาที หรือ 8 วินาที)
* **การสุ่มช่วงเวลาหน่วงเพิ่มเติม (Random Jitter):** ระบบจะสุ่มเพิ่มระยะเวลาหน่วงอีก 0 ถึง 250 มิลลิวินาทีในแต่ละอุปกรณ์ เพื่อกระจายจังหวะเวลาในการพยายามส่งซ้ำของแต่ละเครื่องไม่ให้ตรงกัน ช่วยสลายปัญหาคลื่นสัญญาณชนกันซ้ำซาก (Harmonic Collision) ได้อย่างมีประสิทธิภาพ

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในระบบ BANTAWAN อัลกอริทึมทั้งหมดถูกประกอบขึ้นใน `NearbyService`:
1. **โครงสร้างแพ็กเก็ต NearbyMessage:** ประกาศตัวแปร `id`, `ttl`, `hopCount`, `isRelayed`, `isAck`, และ `ackMessageId` รองรับการประมวลผล Multi-Hop ครบวงจร
2. **การทำงานของ LRU Cache ป้องกันแพ็กเก็ตวนลูป:** คลาส `LruMessageIdCache` กำหนดเพดานแคชสูงสุด 1,000 รายการ และตั้งเวลาล้างข้อมูลหมดอายุ (TTL) 15 นาที เพื่อป้องกันปัญหาหน่วยความจำรั่วไหล
3. **การประมวลผลตาราง RPRT:** ตัวแปร `_reversePathTable` บันทึกความสัมพันธ์ของเส้นทางย้อนกลับ และฟังก์ชัน `_sendAckPacket()` จะตรวจสอบว่ามีท่อส่งตรงย้อนกลับหรือไม่ หากมีจะส่งตรงผ่าน `sendBytesPayload()` ทันที

---

### 2.3.4 เครือข่ายแบบทนทานต่อการดีเลย์และสถาปัตยกรรมคนเดินสาร (Delay-Tolerant Networking & Data Mule)

#### (ก) นิยามและหลักการทำงาน
ในพื้นที่ประสบภัยพิบัติขนาดใหญ่ โหนดของอุปกรณ์อาจกระจายตัวอยู่ห่างไกลกันเกินกว่ารัศมีการส่งสัญญาณของคลื่นบลูทูธ (Network Partitioning) ส่งผลให้ไม่สามารถสร้างเส้นทางต่อเนื่องตั้งแต่ต้นทางถึงปลายทางได้ เครือข่ายแบบเดิมจะไม่สามารถส่งข้อมูลได้ ระบบจึงประยุกต์ใช้แนวคิด **เครือข่ายทนทานต่อการดีเลย์ (Delay-Tolerant Networking: DTN)** ตามข้อกำหนด RFC 4838 [ต้องการอ้างอิง: Delay-Tolerant Networking (DTN) architecture and Store-Carry-and-Forward RFC 4838]

หัวใจของสถาปัตยกรรมนี้คือ **หลักการกักเก็บ-ขนส่ง-และส่งมอบ (Store-Carry-and-Forward Architecture)** หรือกลไก **คนเดินสารดิจิทัล (Data Mule)**:
1. **การกักเก็บ (Store):** เมื่อผู้ส่งต้องการส่งข้อความหาโหนดเป้าหมายที่ออฟไลน์อยู่ ข้อมูลจะถูกบรรจุลงในซองจดหมายดิจิทัล (Digital Envelope) และจัดเก็บลงในฐานข้อมูลท้องถิ่น
2. **การขนส่ง (Carry):** เมื่อมีโหนดที่เป็นบุคคลที่สาม (เช่น เจ้าหน้าที่กู้ภัย หรือประชาชนที่เดินสัญจร) เคลื่อนที่เข้ามาในรัศมี โหนดต้นทางจะฝากซองจดหมายไปไว้ในกระเป๋าดิจิทัลของโหนดคนเดินสาร โหนดคนเดินสารจะพกพาซองจดหมายนี้ติดตัวข้ามพื้นที่ทางกายภาพ (Physical Mobility)
3. **การส่งมอบอัตโนมัติ (Auto-Handover):** เมื่อโหนดคนเดินสารเคลื่อนที่เข้าไปในรัศมีการสื่อสารของโหนดผู้รับปลายทาง ระบบจะทำการจับคู่และส่งมอบซองจดหมายให้ผู้รับโดยอัตโนมัติ จากนั้นจะสร้างใบเสร็จยืนยันกลับมาเพื่อให้คนเดินสารลบซองจดหมายออกจากเครื่อง

```mermaid
sequenceDiagram
    autonumber
    actor A as โหนด A (ผู้ประสบภัยต้นทาง)
    actor B as โหนด B (คนเดินสาร: Data Mule)
    actor C as โหนด C (เจ้าหน้าที่ปลายทาง)

    Note over A: ตรวจพบ C ออฟไลน์ (อยู่นอกระยะ)<br/>เข้ารหัสลับ E2EE สร้างซองจดหมาย
    A->>B: ส่งมอบซองจดหมาย (DISPATCH Packet)
    Note over B: บันทึกซองลงกระเป๋า (SQLite mule_envelopes)<br/>แสดงไอคอนกระเป๋า 🎒 และแจ้งเตือน
    B-->>A: ตอบรับการรับฝาก (DISPATCH_ACK)
    
    Note over B: โหนด B เคลื่อนที่ข้ามพื้นที่ทางกายภาพ...<br/>เดินเข้าสู่รัศมีการส่งสัญญาณของ C
    
    Note over B,C: ตรวจพบโหนดผ่าน Nearby Connections
    B->>C: ส่งมอบซองจดหมายอัตโนมัติ (DELIVER Packet)
    Note over C: ถอดรหัส E2EE สำเร็จ แสดงข้อความบนจอ
    C-->>B: ส่งใบเสร็จยืนยัน (DELIVER_ACK)
    Note over B: ลบซองออกจากกระเป๋า (Auto-Purge)
```
<div align="center"><b>รูปที่ 2.10: ลำดับขั้นตอนการทำงานของสถาปัตยกรรมคนเดินสาร (Data Mule) ในระบบ BANTAWAN</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
กลไกคนเดินสารในระบบ BANTAWAN ถูกควบคุมผ่านโมเดล `MuleEnvelope` และฐานข้อมูล SQLite V7 ใน `ChatDatabaseHelper`:
1. **โครงสร้างซองจดหมายดิจิทัลแบบ Zero-Knowledge:** เนื้อหาภายในซองจดหมายถูกเข้ารหัสลับแบบ E2EE ด้วยกุญแจสาธารณะของผู้รับปลายทาง คนเดินสารทำหน้าที่เป็นเพียงผู้รับฝากข้อมูล (Carrier) โดยไม่สามารถอ่านข้อความภายในหรือล่วงรู้พิกัดส่วนตัวของผู้ประสบภัยได้
2. **การบริหารจัดการอายุซองจดหมายและการจำกัดจำนวนทอด:**
   * `expiresAt`: กำหนดอายุซองจดหมายไว้ที่ **48 ชั่วโมง** หากพ้นกำหนดเวลา ซองจะถูกลบออกจากฐานข้อมูลโดยอัตโนมัติ เพื่อป้องกันการสิ้นเปลืองพื้นที่จัดเก็บ
   * `maxHops` และ `hopCarryCount`: จำกัดจำนวนทอดการฝากส่งระหว่างคนเดินสาร เพื่อป้องกันการวนลูปของซองจดหมายไม่รู้จบ
3. **การทำงานประสานกับสถานะผู้ใช้:** ผู้ใช้สามารถเลือกเปิด-ปิดฟังก์ชันการเป็นคนเดินสารได้จากหน้าตั้งค่า หากเปิดใช้งาน แอปพลิเคชันจะแสดงไอคอนกระเป๋าสะพาย (🎒) และรายงานจำนวนซองจดหมายที่กำลังช่วยถืออยู่ในหน่วยความจำ

---

### 2.3.5 ข้อจำกัดทางกายภาพและสภาพแวดล้อมของเครือข่ายไร้สาย (Technical & Environmental Limitations)

#### (ก) การแพร่กระจายคลื่นวิทยุและการลดทอนสัญญาณในสภาพแวดล้อมจริง
การแพร่กระจายของคลื่นวิทยุย่าน 2.4 GHz (Bluetooth และ Wi-Fi Direct) ในสภาพแวดล้อมภัยพิบัติต้องเผชิญกับข้อจำกัดทางกายภาพตามธรรมชาติ [ต้องการอ้างอิง: Free-Space Path Loss (FSPL) and RF propagation models in 2.4 GHz band]:

1. **การลดทอนตามระยะทางในพื้นที่เปิดโล่ง (Free-Space Path Loss: FSPL):**
   * คลื่นวิทยุจะสูญเสียกำลังลงอย่างรวดเร็วตามระยะทางที่ห่างออกไป โดยความแรงของสัญญาณที่ได้รับ (RSSI) จะลดลงเป็นสัดส่วนตามระยะทาง
   * ในพื้นที่เปิดโล่ง ที่ระยะห่างประมาณ 10 เมตร สัญญาณจะลดทอนลงไปแล้วประมาณ 60 dB และเมื่อระยะห่างเพิ่มเป็น 30 เมตร การลดทอนจะเพิ่มขึ้นเป็นเกือบ 70 dB ทำให้ขอบเขตการรับส่งข้อมูลของสมาร์ตโฟนทั่วไปจำกัดอยู่ที่ระยะไม่เกิน 30–40 เมตร
2. **การลดทอนเมื่อมีสิ่งกีดขวาง (Obstacle Attenuation & Shadowing):**
   * ในพื้นที่ภัยพิบัติ อาคารบ้านเรือน ซากปรักหักพัง หรือต้นไม้ จะดูดซับและสะท้อนคลื่นวิทยุอย่างรุนแรง:
     * ผนังไม้หรือประตูกระจก: ลดทอนสัญญาณลง 2–4 dB
     * กำแพงอิฐฉาบปูน: ลดทอนสัญญาณลง 8–15 dB
     * โครงสร้างคอนกรีตเสริมเหล็ก: ลดทอนสัญญาณลงมากถึง 18–28 dB
     * ร่างกายของมนุษย์ (เนื่องจากมีน้ำเป็นส่วนประกอบ): ลดทอนสัญญาณลง 3–5 dB
   * ส่งผลให้ในสภาพแวดล้อมภายในอาคารหรือพื้นที่สิ่งกีดขวางหนาแน่น ระยะรับส่งสัญญาณอาจลดลงเหลือเพียง 8–15 เมตรเท่านั้น

#### (ข) ผลกระทบต่อระบบ BANTAWAN และแนวทางบรรเทาผลกระทบ
1. **ข้อจำกัดระยะส่ง:** สัญญาณบลูทูธของสมาร์ตโฟนที่มีกำลังส่งมาตรฐาน ($0\text{ dBm}$ ถึง $+4\text{ dBm}$) จะมีระยะการสื่อสารที่มีประสิทธิภาพในอาคารเหลือเพียง **8–15 เมตร** และนอกอาคารประมาณ **20–35 เมตร**
2. **ผลกระทบจากการเคลื่อนที่ของโหนด (Node Mobility):** การที่ผู้ประสบภัยเคลื่อนที่อย่างรวดเร็วทำให้โครงสร้างเครือข่ายเมชเกิดการตัดขาดบ่อยครั้ง (Dynamic Link Breakage)
3. **แนวทางบรรเทาผลกระทบที่ออกแบบใน BANTAWAN:**
   * พัฒนาระบบ Multi-Hop Relay ช่วยทอดสัญญาณข้ามสิ่งกีดขวาง
   * ผสานระบบคนเดินสาร (Data Mule) เพื่อเชื่อมต่อกลุ่มเครือข่ายที่อยู่ห่างไกลเกินกว่าคลื่นวิทยุจะไปถึง
   * พัฒนาระบบ Liveness Ping Probe ใน `NearbyService` เพื่อตัดโหนดที่หลุดออกจากระยะภายใน 45 วินาที ป้องกันการส่งข้อมูลลงท่อสัญญาณที่ขาดการเชื่อมต่อ

---

### ตารางรายการเอกสารอ้างอิงที่ต้องสืบค้นเพิ่มเติมสำหรับหัวข้อ 2.3

<div align="center"><b>ตารางที่ 2.4: รายการเอกสารอ้างอิงทางวิชาการที่ต้องสืบค้นสำหรับหัวข้อ 2.3</b></div>

| ลำดับ | ข้อความที่ใช้อ้างอิงในเนื้อหา | คำค้น / หัวข้อสำหรับสืบค้น (Search Query) | ประเภทแหล่งข้อมูลที่แนะนำ |
|:---:|:---|:---|:---|
| **[12]** | ข้อกำหนดมาตรฐาน Bluetooth Core Specification และคุณสมบัติกายภาพ BLE ในย่านความถี่ 2.4 GHz | `Bluetooth Core Specification and BLE advertising/scanning standards` | เอกสารมาตรฐานอย่างเป็นทางการของ Bluetooth SIG |
| **[13]** | มาตรฐานเครือข่ายเฉพาะจุด Wi-Fi Direct (IEEE 802.11 P2P) และกลไกเจรจากลุ่ม Group Owner | `Wi-Fi Direct (P2P) specification and MAC layer protocols` | เอกสารมาตรฐาน Wi-Fi Alliance หรือบทความวิจัย IEEE Communications Magazine |
| **[14]** | สถาปัตยกรรม Google Nearby Connections API และการสร้างเครือข่ายแบบ P2P_CLUSTER | `Google Nearby Connections API architecture and clustering protocol` | เอกสารทางเทคนิคของ Google Developers หรือบทความการประชุมวิชาการ ACM MobiSys |
| **[15]** | โครงข่ายเฉพาะกิจเคลื่อนที่ (MANET) และอัลกอริทึมการกระจายข้อมูลแบบ Controlled Flooding | `Mobile Ad-hoc Networks (MANET) and Controlled Flooding routing` | วารสารวิชาการด้านเครือข่ายคอมพิวเตอร์ (IEEE Transactions on Wireless Communications) |
| **[16]** | สถาปัตยกรรมเครือข่ายทนทานต่อการดีเลย์ (DTN) และหลักการ Store-Carry-and-Forward (RFC 4838) | `Delay-Tolerant Networking (DTN) architecture and Store-Carry-and-Forward RFC 4838` | เอกสารมาตรฐาน IETF RFC หรือบทความวิจัยระดับนานาชาติ |
| **[17]** | แบบจำลองการแพร่กระจายคลื่นวิทยุในพื้นที่ว่างอิสระ (FSPL) และการลดทอนในย่านความถี่ 2.4 GHz | `Free-Space Path Loss (FSPL) and RF propagation models in 2.4 GHz band` | ตำราวิศวกรรมโทรคมนาคม (Wireless Communications by Rappaport) หรือบทความ IEEE |

---

## 2.4 วิทยาการรหัสลับและความมั่นคงปลอดภัยสำหรับเครือข่ายไร้ศูนย์กลาง (Cryptographic Foundations)

ในระบบเครือข่ายสื่อสารไร้สายเฉพาะกิจ (Mobile Ad-Hoc Mesh Network) ทุกโหนดที่ทำหน้าที่เป็นสะพานส่งต่อข้อมูล (Relay Node) มีศักยภาพที่จะดักจับ อ่าน หรือดัดแปลงแพ็กเก็ตข้อมูลที่เดินทางผ่านตนเองได้ อีกทั้งการแพร่กระจายสัญญาณผ่านคลื่นวิทยุ 2.4 GHz เปิดโอกาสให้ผู้โจมตีที่อยู่ในรัศมีสามารถดักฟังสัญญาณ (Eavesdropping) ได้อย่างง่ายดาย การสื่อสารข้อความฉุกเฉินและพิกัดส่วนตัวจึงต้องได้รับการปกป้องด้วยสถาปัตยกรรมการเข้ารหัสลับจากต้นทางถึงปลายทาง (End-to-End Encryption: E2EE) ที่แข็งแกร่งระดับอุตสาหกรรม โดยมีข้อมูลจำเพาะทางทฤษฎีและโครงสร้างการทำงานดังต่อไปนี้

---

### 2.4.1 การแลกเปลี่ยนกุญแจแบบชั่วคราวบนเส้นโค้งวงรี (Ephemeral-Static ECDH via Curve25519)

#### (ก) นิยามและหลักการทำงาน
การแลกเปลี่ยนกุญแจดิฟฟี-เฮลล์แมนบนเส้นโค้งวงรี (Elliptic Curve Diffie-Hellman: ECDH) เป็นโปรโตคอลเข้ารหัสแบบกุญแจอสมมาตร (Asymmetric Key Exchange) ที่เปิดโอกาสให้สองฝ่ายสามารถสังเคราะห์กุญแจลับร่วม (Shared Secret) ผ่านช่องทางการสื่อสารที่ไม่ปลอดภัยได้ โดยที่ผู้ดักฟังไม่สามารถคำนวณหากุญแจลับนั้นได้ [ต้องการอ้างอิง: Curve25519 and Elliptic Curve Cryptography specification RFC 7748]

ระบบ BANTAWAN เลือกใช้ฟังก์ชัน **X25519 บนเส้นโค้ง Curve25519** ซึ่งคิดค้นโดย Daniel J. Bernstein และได้รับการรับรองในมาตรฐาน RFC 7748 โดยทำงานบนรูปแบบเส้นโค้งมองต์โกเมอรี (Montgomery Curve) ที่มีจุดเด่นด้านความเร็วในการประมวลผลและความมั่นคงปลอดภัยระดับ 128 บิต (เทียบเท่า RSA 3072 บิต):
1. **การคูณสเกลาร์ด้วย Montgomery Ladder:** การคำนวณจุดบนเส้นโค้งใช้เวลาในการประมวลผลคงที่เสมอ (Constant-Time Execution) ป้องกันการโจมตีด้วยการวิเคราะห์เวลา (Timing Attacks)
2. **การจัดรูปกุญแจ (Clamping):** กุญแจส่วนตัวขนาด 32 ไบต์จะถูกปรับแต่งบิตตามข้อกำหนด RFC 7748 (ล้างบิต 0, 1, 2 และบิต 255 ให้เป็น 0 พร้อมตั้งบิต 254 ให้เป็น 1) เพื่อป้องกันการโจมตีแบบกลุ่มย่อยขนาดเล็ก (Small-Subgroup Attacks)
3. **การตรวจสอบจุดผิดปกติ (Low-Order Point Rejection):** ระบบจะตรวจสอบผลลัพธ์ของฟังก์ชัน X25519 หากได้ผลลัพธ์เป็นศูนย์ทั้งหมด (All-Zero Output) ซึ่งเกิดจากกุญแจสาธารณะที่ไม่ปลอดภัย ระบบจะปฏิเสธการประมวลผลทันที
4. **โปรโตคอลแบบชั่วคราว-คงที่ (Ephemeral-Static ECDH):**
   * *ผู้รับ:* ถือกุญแจคงที่ถาวรประจำเครื่อง (Static Keypair) ซึ่งเก็บรักษาไว้ในคลังปลอดภัยระดับฮาร์ดแวร์
   * *ผู้ส่ง:* ไม่ใช้กุญแจคงที่ของตนเอง แต่จะ **สุ่มสร้างคู่กุญแจชั่วคราวใหม่ทุกข้อความ (Fresh Ephemeral Keypair)** ผ่านตัวสร้างเลขสุ่มเทียมระดับความปลอดภัยสูง (CSPRNG)
   * *การสังเคราะห์ความลับร่วม (Shared Secret):* ทั้งสองฝ่ายสามารถคำนวณหา **ค่าความลับร่วม (Shared Secret)** ที่ตรงกันได้ โดยผู้ส่งนำกุญแจส่วนตัวชั่วคราวมาจับคู่กับกุญแจสาธารณะถาวรของผู้รับ และผู้รับนำกุญแจส่วนตัวถาวรของตนเองมาจับคู่กับกุญแจสาธารณะชั่วคราวของผู้ส่ง ซึ่งผลลัพธ์ทางคณิตศาสตร์ทั้งสองฝั่งจะได้ค่าตรงกันทุกประการ โดยที่โหนดอื่น ๆ ในเครือข่ายไม่สามารถล่วงรู้ความลับนี้ได้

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
<div align="center"><b>รูปที่ 2.11: ลำดับขั้นตอนการแลกเปลี่ยนกุญแจแบบ Ephemeral-Static ECDH ระหว่างผู้ส่งและผู้รับผ่านโหนดกลางทาง</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในระบบ BANTAWAN กระบวนการแลกเปลี่ยนกุญแจถูกพัฒนาขึ้นแบบ Pure Dart ภายใน `CryptoMeshService`:
1. **การสร้าง Ephemeral Key สดใหม่ต่อแพ็กเก็ต:** ในฟังก์ชัน `encryptPayload()` ระบบเรียกตัวสุ่ม `_secureRandom` เพื่อสร้าง `ephemeralPriv` ขนาด 32 ไบต์ และคำนวณ `ephemeralPub` ก่อนนำไปสังเคราะห์ `sharedSecret` กับกุญแจสาธารณะของผู้รับ
2. **การส่งแนบ Ephemeral Public Key ในส่วนหัวของแพ็กเก็ต:** กุญแจสาธารณะชั่วคราวจะถูกแปลงเป็นเลขฐานสิบหก 64 ตัวอักษร (`ephemeralPubHex`) และบรรจุไว้ในส่วนหัวของแพ็กเก็ต `ENC_V5` ทำให้ผู้รับปลายทางสามารถดึงไปคำนวณหา Shared Secret ได้ทันทีโดยไม่ต้องส่งสัญญาณจับคู่ล่วงหน้า (Asynchronous Handshake-Free)

---

### 2.4.2 ฟังก์ชันสกัดอนุพันธ์กุญแจคู่ขนาน (HKDF-SHA256 Dual Key Derivation)

#### (ก) นิยามและหลักการทำงาน
กุญแจลับร่วม (Shared Secret) ที่ได้จาก X25519 มีการกระจายตัวของบิตแบบไม่สม่ำเสมอ จึงไม่ควรนำไปใช้เป็นกุญแจเข้ารหัสลับโดยตรง ระบบจึงนำ Shared Secret เข้าสู่ฟังก์ชันสกัดอนุพันธ์ของกุญแจบนพื้นฐานของ HMAC (HMAC-based Extract-and-Expand Key Derivation Function: HKDF) ตามมาตรฐาน RFC 5869 [ต้องการอ้างอิง: HKDF cryptographic key derivation specification RFC 5869]

HKDF-SHA256 แบ่งขั้นตอนการทำงานออกเป็น 2 ขั้นตอน:
1. **ขั้นตอนการสกัด (HKDF-Extract):** นำค่าความลับร่วม (Shared Secret) ร่วมกับค่าเกลือ (Salt) มาผ่านกระบวนการแฮช เพื่อสร้างกุญแจสกัดหลอก (Pseudorandom Key: PRK) ที่มีการกระจายตัวของบิตแบบสุ่มอย่างสม่ำเสมอ
2. **ขั้นตอนการขยาย (HKDF-Expand):** นำกุญแจสกัดหลอกมารวมกับสตริงระบุบริบทข้อมูล (Context Info) เพื่อขยายขนาดกุญแจให้ได้ความยาว 64 ไบต์ตามที่ระบบต้องการ

ระบบ BANTAWAN ใช้เทคนิค **การสกัดกุญแจคู่ขนาน (Dual Key Derivation)** โดยกำหนดความยาวผลลัพธ์ 64 ไบต์ เพื่อแยกกุญแจเข้ารหัสและกุญแจตรวจสอบความสมบูรณ์ออกจากกันอย่างเด็ดขาดตามหลักการทางวิทยาการรหัสลับ:
* **กุญแจเข้ารหัสข้อความ ($K_{enc}$):** ขนาด 256 บิต (ไบต์ที่ 0–31) นำไปใช้สำหรับการเข้ารหัสข้อความด้วย AES-256
* **กุญแจตรวจสอบความสมบูรณ์ ($K_{mac}$):** ขนาด 256 บิต (ไบต์ที่ 32–63) นำไปใช้สำหรับการรับรองความถูกต้องด้วย HMAC-SHA256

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
<div align="center"><b>รูปที่ 2.12: แผนผังการสกัดกุญแจคู่ขนานแบบ Dual Key Derivation ด้วย HKDF-SHA256</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ใน `CryptoMeshService`:
1. **การผูกบริบทคู่สนทนา (Domain Separation Context):** ระบบกำหนดสตริงบริบทโดยนำตัวระบุโปรโตคอลมาร้อยเรียงเข้ากับรหัสผู้ส่ง (`senderId`) และรหัสผู้รับ (`recipientId`) เพื่อป้องกันการนำกุญแจไปสับสนหรือสลับใช้ข้ามบริบท
   * *หมายเหตุเชิงสถาปัตยกรรม:* สตริงนำหน้า `BantawanAES256GCM_v5` เป็นตัวระบุบริบทของโปรโตคอล (Protocol Domain Separator) ที่คงไว้เพื่อความเข้ากันได้ย้อนหลัง ในขณะที่อัลกอริทึมการเข้ารหัสแพ็กเก็ตจริงในชั้นไร้สายคือ AES-256-CTR ร่วมกับ HMAC-SHA256 และการเข้ารหัสแบบ AES-GCM ถูกใช้แยกต่างหากในระดับคลังเก็บกุญแจฮาร์ดแวร์ Android Keystore
2. **การตัดแบ่งกุญแจในหน่วยความจำ:** ทำการแบ่งสไลซ์ `keyMaterial.sublist(0, 32)` เป็น `aesKey` และ `keyMaterial.sublist(32, 64)` เป็น `hmacKey` โดยตรง

---

### 2.4.3 การเข้ารหัสลับแบบสมมาตรระดับบล็อก (AES-256-CTR Mode)

#### (ก) นิยามและหลักการทำงาน
มาตรฐานการเข้ารหัสลับขั้นสูง (Advanced Encryption Standard: AES) หรือ FIPS 197 เป็นอัลกอริทึมการเข้ารหัสลับแบบสมมาตรระดับบล็อกขนาด 128 บิต (16 ไบต์) สำหรับกุญแจขนาด 256 บิต ระบบจะทำการแปลงสลับข้อมูล 14 รอบตามมาตรฐาน [ต้องการอ้างอิง: NIST FIPS 197 Advanced Encryption Standard and SP 800-38A block cipher modes]

โหมดการทำงานที่เลือกใช้คือ **โหมดตัวนับ (Counter Mode: AES-CTR)** ตามมาตรฐาน NIST SP 800-38A ซึ่งแปลงบล็อกไซเฟอร์ให้ทำงานเสมือนสตรีมไซเฟอร์:
1. **การประกอบตัวนับและเวกเตอร์เริ่มต้น:** ระบบสุ่มเวกเตอร์เริ่มต้น (IV) ขนาด 12 ไบต์ (96 บิต) แล้วต่อท้ายด้วยบล็อกตัวนับลำดับเริ่มต้นขนาด 4 ไบต์ (32 บิต)
2. **การสร้างกระแสคีย์สตรีม:** นำกุญแจเข้ารหัส ($K_{enc}$) มาทำการเข้ารหัสบล็อกตัวนับทีละรอบ เพื่อสร้างกระแสข้อมูลสุ่มเทียม (Keystream)
3. **การเข้ารหัสและถอดรหัสด้วยการทำ XOR:** นำข้อความต้นฉบับมาดำเนินการทางตรรกะแบบ Exclusive-OR (XOR) เข้ากับกระแสคีย์สตรีมทีละบล็อก ทำให้ข้อความกลายเป็นไซเฟอร์เท็กซ์ที่อ่านไม่ออกอย่างรวดเร็ว โดยขนาดข้อมูลผลลัพธ์จะเท่ากับข้อความต้นฉบับพอดี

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
<div align="center"><b>รูปที่ 2.13: โครงสร้างการทำงานของ AES-256 โหมดตัวนับ (Counter Mode: CTR)</b></div>

#### (ข) การป้องกันความเสี่ยง Nonce Reuse
ความปลอดภัยของโหมด CTR ขึ้นอยู่กับข้อกำหนดสำคัญคือ **"ห้ามใช้คู่ (กุญแจ, IV) ซ้ำกันโดยเด็ดขาด"** ระบบ BANTAWAN ป้องกันความเสี่ยงนี้ผ่าน 2 กลไก:
1. *การสุ่ม IV สดใหม่:* ระบบสุ่มค่า IV ขนาด 12 ไบต์ (96 บิต) ใหม่ทุกข้อความด้วย `_secureRandom` ปริภูมิของ IV กว้างถึง $2^{96}$ รูปแบบ โอกาสเกิดการชนกันของค่า IV ต่ำกว่า $10^{-28}$
2. *การแยกกุญแจเซสชัน:* เนื่องจากกุญแจ $K_{enc}$ ถูกสกัดใหม่จาก Ephemeral Key ทุกข้อความ แม้ค่า IV จะซ้ำกันข้ามข้อความ แต่กุญแจ $K_{enc}$ เป็นคนละตัวกัน จึงกำจัดความเสี่ยงของปัญหา Two-Time Pad Collision ได้อย่างสมบูรณ์

#### (ค) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
เอนจิน AES-256 CTR ถูกพัฒนาขึ้นด้วย Pure Dart ใน `CryptoMeshService`:
* ประกอบด้วยฟังก์ชันการแปลงทางคณิตศาสตร์ 14 รอบตามมาตรฐาน FIPS 197 ได้แก่ `_subBytes`, `_shiftRows`, `_mixColumns`, `_addRoundKey`, และ `_aesKeyExpansion`
* ฟังก์ชัน `_padToBlockSize(plainBytes, 64)`: เติม Zero-Padding ให้ความยาวข้อมูลรวมเป็นทวีคูณของ 64 ไบต์ เพื่อพรางความยาวของข้อความจริง ป้องกันการโจมตีด้วยการวิเคราะห์ขนาดข้อมูล (Traffic Analysis)

---

### 2.4.4 การตรวจสอบความสมบูรณ์และการผูกบริบทข้อมูล (Generic Encrypt-then-MAC with HMAC-SHA256)

#### (ก) นิยามและหลักการทำงาน
เนื่องจากโหมด CTR เป็นการเข้ารหัสแบบสตรีมที่มีคุณสมบัติอ่อนไหวต่อการดัดแปลง (Malleable) ระบบจึงใช้รูปแบบการประกอบแบบ **Encrypt-then-MAC (EtM)** ซึ่งได้รับการพิสูจน์ความมั่นคงปลอดภัยสูงสุดโดย Bellare และ Namprempre [ต้องการอ้างอิง: Authenticated encryption security proofs and Encrypt-then-MAC paradigm]:
1. **การเข้ารหัสก่อน:** เข้ารหัสข้อความต้นฉบับให้เป็นไซเฟอร์เท็กซ์ด้วยกุญแจ $K_{enc}$
2. **การคำนวณรหัสรับรองความถูกต้อง:** นำไซเฟอร์เท็กซ์และข้อมูลบริบทเพิ่มเติม (Associated Authenticated Data: AAD) มาคำนวณรหัสรับรอง HMAC-SHA256 ด้วยกุญแจ $K_{mac}$ ขนาด 256 บิต
3. **การตรวจสอบก่อนถอดรหัส (Authenticate-then-Decrypt):** ฝั่งผู้รับตรวจสอบรหัส MAC ก่อนเป็นลำดับแรก หาก MAC ไม่ถูกต้อง ระบบจะยกเลิกการประมวลผลทันทีโดยไม่เรียกฟังก์ชันถอดรหัส ช่วยป้องกันการโจมตีแบบ Padding Oracle Attacks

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
<div align="center"><b>รูปที่ 2.14: โครงสร้างการผูกบริบท Full AAD Binding และการประกอบแพ็กเก็ตโปรโตคอล ENC_V5</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ใน `CryptoMeshService`:
1. **การผูกบริบทอย่างสมบูรณ์ (Full AAD Binding):** สตริง AAD ที่นำมาคำนวณรหัสรับรองถูกร้อยเรียงขึ้นจากข้อมูลสำคัญของแพ็กเก็ต ได้แก่ กุญแจสาธารณะชั่วคราว, เวกเตอร์เริ่มต้น, ไซเฟอร์เท็กซ์, รหัสผู้ส่ง, รหัสผู้รับ, รหัสข้อความ, และเวลาที่ส่ง การผูกมัดข้อมูลทั้งหมดเข้าด้วยกันช่วยป้องกันไม่ให้ผู้โจมตีแอบตัดต่อส่วนหัวของแพ็กเก็ต สลับตัวตนผู้รับ หรือสลับข้อความข้ามบริบทได้
2. **การเปรียบเทียบรหัส MAC แบบ Constant-Time:** ในฟังก์ชัน `_secureCompare()` การตรวจสอบความถูกต้องของค่า MAC กระทำผ่านการเปรียบเทียบระดับบิตแบบเวลาคงที่เพื่อป้องกันการโจมตีแบบ Timing Attack

---

### 2.4.5 กลไกการป้องกันการโจมตีซ้ำซ้อนระดับเครือข่าย (Anti-Replay Protection)

การโจมตีแบบส่งซ้ำ (Replay Attack) เกิดขึ้นเมื่อผู้โจมตีดักจับแพ็กเก็ตที่ถูกต้องจากคลื่นวิทยุแล้วนำมาส่งซ้ำเพื่อสร้างความสับสน [ต้องการอ้างอิง: Network security protocols and anti-replay window mechanisms] ระบบ BANTAWAN วางแนวป้องกันไว้ 3 ชั้นความปลอดภัย:
1. **หน้าต่างเวลาตรวจสอบความสดใหม่ (Timestamp Freshness Window):** ระบบตรวจสอบว่าเวลาที่ส่งข้อความต้องไม่ล้ำหน้าเกิน 2 นาที (เพื่อรองรับความคลาดเคลื่อนของนาฬิกาเครื่อง) และต้องไม่เก่าเกิน 10 นาที หากอยู่นอกกรอบเวลานี้ระบบจะปฏิเสธการประมวลผลทันที
2. **แคชหน่วยความจำ Nonce LRU:** บันทึก `ephemeralPubHex` และ `packetId` ลงในหน่วยความจำ LRU สูงสุด 2,000 รายการ พร้อม TTL 15 นาที
3. **ตารางบันทึกแพ็กเก็ตถาวรในฐานข้อมูล:** บันทึกรหัสแพ็กเก็ตลงในตาราง `processed_packets` ใน `ChatDatabaseHelper` เพื่อป้องกันการส่งซ้ำข้ามรอบการปิด-เปิดแอปพลิเคชัน

---

### 2.4.6 การจัดเก็บกุญแจอย่างปลอดภัยด้วยฮาร์ดแวร์ (Android Keystore System & TEE)

กุญแจส่วนตัวถาวร (Static Private Key: $K_{priv, recipient}$) ของผู้รับจัดเก็บผ่านแพ็กเกจ `flutter_secure_storage` ซึ่งเรียกใช้งาน **Android Keystore System** [ต้องการอ้างอิง: Android Keystore system and hardware-backed credential storage]:
* กุญแจถูกสร้างและปกป้องอยู่ภายใน Trusted Execution Environment (TEE) หรือ StrongBox Keymaster โดยใช้การเข้ารหัสแบบ AES-GCM ระดับระบบปฏิบัติการ
* แอปพลิเคชันมีนโยบาย Fail-Closed: หากไม่สามารถเข้าถึงคลังกุญแจที่ปลอดภัยได้ ระบบจะระงับการส่งข้อความ E2EE ทันที และไม่อนุญาตให้ตกกลับไปใช้ข้อความใส (Plaintext Fallback) เด็ดขาด

---

### 2.4.7 ข้อจำกัดด้านความมั่นคงปลอดภัยของโปรโตคอล (Cryptographic Limitations)

การยอมรับและระบุข้อจำกัดของระบบอย่างโปร่งใสตามหลักการทางวิชาการ มีความสำคัญต่อการประเมินความปลอดภัยของระบบ:

#### 1) ข้อจำกัดการขาดลายเซ็นดิจิทัลของผู้ส่ง (Lack of Sender Non-Repudiation)
* **ปัญหาเชิงทฤษฎี:** รหัส HMAC-SHA256 ที่คำนวณได้จาก Shared Secret ($S$) สามารถพิสูจน์ได้เพียง **บูรณภาพของข้อมูล (Data Integrity)** และพิสูจน์ว่าผู้สร้างข้อความมีเจตนาส่งหาผู้รับเป้าหมายรายนั้นจริง แต่ **ไม่สามารถพิสูจน์ตัวตนของผู้ส่งต้นทางได้อย่างแท้จริง (No Sender Authentication / Non-Repudiation)**
* **สาเหตุ:** เนื่องจากผู้ใดก็ตามที่ล่วงรู้กุญแจสาธารณะของผู้รับ ($K_{pub, recipient}$) สามารถสุ่มสร้างคู่กุญแจชั่วคราว ($e_{priv}, e_{pub}$) ขึ้นมา แล้วสังเคราะห์ Shared Secret และสร้าง HMAC ที่ถูกต้องได้เช่นกัน เนื่องจากระบบไม่ได้ใช้กุญแจส่วนตัวของผู้ส่งในการลงลายเซ็นดิจิทัล (เช่น Ed25519) กำกับ
* **บทบาทของ QR Code Fingerprint:** การสแกนรหัสคิวอาร์ในหน้าต่างตั้งค่าจึงมีหน้าที่เพื่อ **ยืนยันความถูกต้องของกุญแจสาธารณะของผู้รับปลายทางเท่านั้น (Out-of-Band Recipient Verification)** ป้องกันการโจมตีแบบสวมรอยเป็นผู้รับ (Man-in-the-Middle) แต่ไม่ได้ทำหน้าที่ยืนยันตัวตนของผู้ส่งแต่ละแพ็กเก็ต

#### 2) ข้อจำกัดการสูญเสียความลับย้อนหลัง (Not Full Bilateral PFS)
* **ข้อจำกัด:** แม้ระบบจะสุ่มสร้าง Ephemeral Key สดใหม่ทุกข้อความ แต่ **โปรโตคอลนี้ไม่ใช่ Perfect Forward Secrecy (PFS) แบบสมบูรณ์สองทิศทาง**
* **สาเหตุ:** หากในอนาคตกุญแจส่วนตัวคงที่ของผู้รับ ($K_{priv, recipient}$) เกิดการรั่วไหล ผู้โจมตีที่เคยดักบันทึกแพ็กเก็ตวิทยุในอดีต (ซึ่งมีค่า $e_{pub}$ ส่งมาอย่างเปิดเผยในส่วนหัว) จะสามารถนำ $K_{priv, recipient}$ มาคำนวณ $S = \text{X25519}(K_{priv, recipient}, e_{pub})$ ย้อนหลัง และถอดรหัสข้อความในอดีตทั้งหมดที่ส่งหาผู้รับรายนั้นได้
* **ทิศทางการแก้ไขในอนาคต:** การบรรลุ Perfect Forward Secrecy และ Post-Compromise Security อย่างสมบูรณ์ จำเป็นต้องพัฒนาต่อยอดสู่โปรโตคอล **Extended Triple Diffie-Hellman (X3DH) ร่วมกับ Double Ratchet Algorithm** ซึ่งต้องมีการวิจัยเพิ่มเติมเพื่อให้เข้ากับสถาปัตยกรรมคนเดินสาร (Data Mule) ที่ปราศจากเซิร์ฟเวอร์กลาง

---

### ตารางรายการเอกสารอ้างอิงที่ต้องสืบค้นเพิ่มเติมสำหรับหัวข้อ 2.4

<div align="center"><b>ตารางที่ 2.5: รายการเอกสารอ้างอิงทางวิชาการที่ต้องสืบค้นสำหรับหัวข้อ 2.4</b></div>

| ลำดับ | ข้อความที่ใช้อ้างอิงในเนื้อหา | คำค้น / หัวข้อสำหรับสืบค้น (Search Query) | ประเภทแหล่งข้อมูลที่แนะนำ |
|:---:|:---|:---|:---|
| **[18]** | ข้อกำหนดมาตรฐานเส้นโค้งวงรี Curve25519 และฟังก์ชัน X25519 (RFC 7748) | `Curve25519 and Elliptic Curve Cryptography specification RFC 7748` | เอกสารมาตรฐาน IETF RFC |
| **[19]** | ฟังก์ชันสกัดอนุพันธ์ของกุญแจ HMAC-based Key Derivation Function: HKDF (RFC 5869) | `HKDF cryptographic key derivation specification RFC 5869` | เอกสารมาตรฐาน IETF RFC หรือบทความวิชาการด้านการจัดการกุญแจ |
| **[20]** | มาตรฐานการเข้ารหัสลับแบบสมมาตรระดับบล็อก AES (FIPS 197) และโหมดตัวนับ CTR (NIST SP 800-38A) | `NIST FIPS 197 Advanced Encryption Standard and SP 800-38A block cipher modes` | เอกสารมาตรฐาน NIST |
| **[21]** | การพิสูจน์ความมั่นคงปลอดภัยของการเข้ารหัสลับประกอบแบบ Encrypt-then-MAC (Bellare & Namprempre) | `Authenticated encryption security proofs and Encrypt-then-MAC paradigm` | เอกสารการประชุมวิชาการด้านวิทยาการรหัสลับ (ASIACRYPT / CRYPTO) |
| **[22]** | กลไกหน้าต่างตรวจสอบและป้องกันการส่งซ้ำในระบบเครือข่ายความปลอดภัย (Anti-Replay Window) | `Network security protocols and anti-replay window mechanisms` | วารสารวิชาการด้านความมั่นคงปลอดภัยสารสนเทศ (IEEE TIFS) |
| **[23]** | สถาปัตยกรรมคลังจัดเก็บข้อมูลลับและกุญแจระดับฮาร์ดแวร์ Android Keystore System และ TEE | `Android Keystore system and hardware-backed credential storage` | เอกสารความมั่นคงปลอดภัย Android Security หรือบทความวิชาการ IEEE S&P |

---

## 2.5 ระบบสารสนเทศภูมิศาสตร์และการคำนวณตำแหน่งออฟไลน์ (Geographic Information Systems & Routing)

ในสถานการณ์ภัยพิบัติฉุกเฉิน การระบุตำแหน่งทางภูมิศาสตร์ของผู้ประสบภัยและการค้นหาเส้นทางไปยังจุดปลอดภัยหรือสถานพยาบาลที่ใกล้ที่สุดถือเป็นภารกิจระดับวิกฤติต่อการรอดชีวิต ทว่าเมื่อโครงข่ายอินเทอร์เน็ตล่มสลาย บริการแผนที่ออนไลน์กระแสหลักจะไม่สามารถดึงข้อมูลแผ่นภาพหรือประมวลผลการนำทางได้ ระบบ BANTAWAN จึงต้องออกแบบสถาปัตยกรรมระบบสารสนเทศภูมิศาสตร์ (Geographic Information Systems: GIS) ที่สามารถปฏิบัติการได้แบบไฮบริด โดยพึ่งพาการประมวลผลทางคณิตศาสตร์ภายในเครื่องสมาร์ตโฟน (Client-Side Computation) และการจัดเก็บฐานข้อมูลแผนที่แบบออฟไลน์เป็นแกนหลัก

---

### 2.5.1 แบบจำลองข้อมูลภูมิศาสตร์ OpenStreetMap (OSM Data Primitives)

#### (ก) นิยามและหลักการทำงาน
OpenStreetMap (OSM) เป็นโครงการความร่วมมือระดับนานาชาติในการสร้างฐานข้อมูลสารสนเทศภูมิศาสตร์แบบเปิด (Crowdsourced Open Geospatial Data) ภายใต้สัญญาอนุญาต Open Database License (ODbL) [ต้องการอ้างอิง: OpenStreetMap data model and geospatial crowdsourcing architecture] โครงสร้างข้อมูลเชิงพื้นที่ของ OSM จำแนกออกเป็นองค์ประกอบพื้นฐาน 3 ชนิด (Data Primitives):

1. **โหนด (Node):** จุดพิกัดทางภูมิศาสตร์จุดเดียวบนพื้นผิวโลก ระบุด้วยค่าละติจูด (Latitude: $\phi$) และลองจิจูด (Longitude: $\lambda$) บนทรงรีมาตรฐาน WGS84 ใช้แทนตำแหน่งของสถานที่เฉพาะจุด เช่น เสาไฟ หัวจ่ายดับเพลิง หรือจุดที่ตั้งของสถานพยาบาล
2. **ทางหรือเส้น (Way):** การเชื่อมโยงของรายการโหนดตั้งแต่ 2 ถึง 2,000 จุดเข้าด้วยกันเป็นเส้นโพลีไลน์ (Polyline)
   * *Open Way (เส้นเปิด):* ใช้แทนถนน ทางเดินเท้า หรือแม่น้ำ
   * *Closed Way (เส้นปิด/รูปหลายเหลี่ยม):* โหนดแรกและโหนดสุดท้ายเป็นจุดเดียวกัน ใช้แทนขอบเขตอาคารโรงพยาบาลหรือสวนสาธารณะ
3. **ความสัมพันธ์ (Relation):** โครงสร้างข้อมูลที่ใช้จัดกลุ่มและสร้างความสัมพันธ์ระหว่าง Nodes, Ways, หรือ Relations อื่นๆ เพื่ออธิบายพื้นที่ภูมิศาสตร์ที่ซับซ้อน เช่น เส้นทางเดินรถหรือกลุ่มอาคารสถานพยาบาล
4. **แท็กระบุคุณลักษณะ (Tags):** ข้อมูลเมทาดาทาในรูปแบบคู่คีย์-ค่า (`Key=Value`) ที่ผูกติดกับแต่ละ Primitive เช่น `amenity=hospital` (โรงพยาบาล) หรือ `emergency=yes` (มีแผนกฉุกเฉิน)

```mermaid
graph TD
    subgraph OSM_Primitives["แบบจำลองข้อมูลเชิงพื้นที่ OpenStreetMap (OSM)"]
        Node1["Node (จุดพิกัดเดี่ยว)\n[lat, lon]"]
        Node2["Node (จุดพิกัดเดี่ยว)\n[lat, lon]"]
        Node3["Node (จุดพิกัดเดี่ยว)\n[lat, lon]"]
        
        Way["Way (เส้นทาง/รูปหลายเหลี่ยม)\nเชื่อมต่อ [Node1, Node2, Node3]"]
        Tag["Tags (คุณลักษณะข้อมูล)\nkey=amenity, value=hospital\nkey=emergency, value=yes"]
        
        Node1 & Node2 & Node3 --> Way
        Way --- Tag
    end
```
<div align="center"><b>รูปที่ 2.15: โครงสร้างแบบจำลองข้อมูลเชิงพื้นที่ของ OpenStreetMap (Node, Way, และ Tag)</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในระบบ BANTAWAN ข้อมูลโครงสร้าง OSM ถูกนำมาใช้งานผ่านโมดูลคัดกรองข้อมูลสถานพยาบาลใน `MapProvider`:
* ทำการสืบค้นข้อมูลสถานพยาบาลผ่าน Overpass API โดยส่งคำสั่งสอบถามภาษา Overpass QL เพื่อดึงเฉพาะ Nodes และ Ways ที่มีแท็ก `amenity=hospital`, `amenity=clinic`, หรือ `amenity=pharmacy` ภายในรัศมีพิกัดของผู้ประสบภัย
* กรองข้อมูลสถานที่ด้วยชุดทดสอบการจำแนกประเภท เพื่อคัดแยกสถานที่ที่ไม่เกี่ยวข้องออก ทำให้ผู้ใช้ได้รับเฉพาะพิกัดสถานพยาบาลจริงในภาวะฉุกเฉิน

---

### 2.5.2 โครงสร้างระบบพิกัดกระเบื้องแผนที่ (Slippy Map Tile Coordinate System & EPSG:3857)

#### (ก) นิยามและหลักการทำงาน
การแสดงผลแผนที่บนหน้าจอสมาร์ตโฟนไม่สามารถโหลดข้อมูลแผนที่โลกทั้งใบขึ้นมาพร้อมกันได้ จึงต้องอาศัยสถาปัตยกรรม **กระเบื้องแผนที่ทรงสี่เหลี่ยมจัตุรัส (Tiled Web Map หรือ Slippy Map)** ตามมาตรฐานเส้นโครงแผนที่เว็บเมอร์เคเตอร์ (Web Mercator Projection: EPSG:3857) [ต้องการอ้างอิง: Slippy map tile coordinate system and Web Mercator projection EPSG 3857]

หลักการสำคัญประกอบด้วย:
1. **การฉายภาพแบบทรงกระบอกคอนฟอร์มัล (Conformal Cylindrical Projection):** แปลงพิกัดทรงกลมโลก (ละติจูด $\phi \in [-85.0511^\circ, 85.0511^\circ]$ และลองจิจูด $\lambda \in [-180^\circ, 180^\circ]$) ให้เป็นพื้นผิวสี่เหลี่ยมจัตุรัสแบนราบ โดยตัดละติจูดขั้วโลกเหนือและใต้ที่พิกัด $\approx \pm 85.0511^\circ$ เพื่อรักษาอัตราส่วนรูปร่าง $1:1$
2. **ระดับการซูมและโครงสร้างควอดทรี (Zoom Levels & Quadtree Hierarchy):**
   * ที่ระดับการซูมเริ่มต้น ($z = 0$): แผนที่โลกทั้งใบจะถูกแทนด้วยแผ่นภาพกระเบื้องขนาด $256 \times 256$ พิกเซล เพียงแผ่นเดียว
   * เมื่อผู้ใช้ซูมเข้าลึกขึ้นในแต่ละระดับ แผ่นภาพแต่ละแผ่นจะถูกแบ่งย่อยออกเป็น 4 แผ่นย่อยแบบตารางหมากรุก (Quadtree) ทำให้ความละเอียดของแผนที่เพิ่มขึ้นเป็น 4 เท่าในทุกระดับการซูม
   * พิกัดของแผ่นภาพระบุด้วยค่า 3 มิติ $(x, y, z)$ โดยที่ $z$ คือระดับความลึกในการซูม ส่วน $x$ และ $y$ คือลำดับคอลัมน์และแถวของแผ่นภาพ

```mermaid
flowchart TD
    Zoom0["Zoom 0: โลกทั้งใบ (1 แผ่นภาพ)"]
    Zoom1["Zoom 1: ซูมเข้า 2x (แบ่งเป็น 4 แผ่นย่อย)"]
    Zoom2["Zoom 2: ซูมเข้า 4x (แบ่งเป็น 16 แผ่นย่อย)"]
    ZoomN["Zoom z: ระดับยุทธวิธี (แผนที่ความละเอียดสูง)\nพิกัดระบุด้วย (X, Y, Z) ภาพขนาด 256x256 พิกเซล"]

    Zoom0 --> Zoom1 --> Zoom2 --> ZoomN
```
<div align="center"><b>รูปที่ 2.16: ลำดับชั้นแบบควอดทรีของระบบกระเบื้องแผนที่ Slippy Map ตามระดับการซูม (Zoom Levels)</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในระบบ BANTAWAN คอมโพเนนต์ `FlutterMap` ใน `MapScreen` และบริการ `MapOfflineService` ใช้ระบบพิกัด Slippy Map ในการเรนเดอร์ภาพ:
* **การโหลดแผ่นภาพออนไลน์:** เรียกดึงกระเบื้องแผ่นภาพราสเตอร์ PNG จากเซิร์ฟเวอร์มาตรฐาน `https://tile.openstreetmap.org/{z}/{x}/{y}.png`
* **การจัดเก็บแคชออฟไลน์ (Offline Raster Tile Cache):** กระเบื้องแผนที่ราสเตอร์ PNG จะถูกบันทึกลงในหน่วยความจำถาวรของสมาร์ตโฟนในโครงสร้างไดเรกทอรี `map_tiles/{z}/{x}/{y}.png` ผ่าน `OfflineFallbackTileProvider` เพื่อให้เมื่อตัดการเชื่อมต่ออินเทอร์เน็ต ผู้ใช้ยังคงสามารถเลื่อนและซูมดูแผนที่รอบจุดปลอดภัยในรัศมีที่เคยแคชไว้ได้

---

### 2.5.3 การสืบค้นและแปลงพิกัดสถานที่แบบไฮบริด (Hybrid Geocoding)

#### (ก) นิยามและหลักการทำงาน
การแปลงพิกัดทางภูมิศาสตร์ (Geocoding) คือกระบวนการแปลงข้อความชื่อสถานที่ให้กลายเป็นพิกัดละติจูดและลองจิจูด ในขณะที่การแปลงย้อนกลับ (Reverse Geocoding) คือการแปลงพิกัดตัวเลขกลับเป็นชื่อสถานที่ [ต้องการอ้างอิง: Geocoding algorithms and geographic name resolution services]

เพื่อรับมือกับความไม่แน่นอนของสัญญาณอินเทอร์เน็ต ระบบ BANTAWAN นำเสนอ **สถาปัตยกรรมการแปลงพิกัดแบบไฮบริด 4 ระดับ (Hybrid Multi-Tier Geocoding Engine)**:
1. **ระดับที่ 1 (Online Local Focus): Longdo Map API:** ให้ความสำคัญสูงสุดกับฐานข้อมูลสถานที่ในประเทศไทย ด้วยความแม่นยำของชื่อภาษาไทยและจุดสังเกตชุมชน
2. **ระดับที่ 2 (Online Global Open Source): Photon API:** ระบบแปลงพิกัดประสิทธิภาพสูงที่ขับเคลื่อนโดย Komoot บนพื้นฐานฐานข้อมูล OpenStreetMap และ Elasticsearch
3. **ระดับที่ 3 (Emergency Fallback): Nominatim API:** บริการค้นหาพิกัดมาตรฐานของมูลนิธิ OpenStreetMap สำหรับการค้นหาแบบจำเพาะเจาะจง
4. **ระดับที่ 4 (Offline Native Geocoding):** ใช้งานฐานข้อมูลแคชพิกัดและโมดูลแปลงพิกัดเนทีฟบนระบบปฏิบัติการ Android

```mermaid
flowchart TD
    Query["ผู้ใช้พิมพ์ค้นหาชื่อสถานที่ (Query String)"]
    CheckNet{"มีสัญญาณอินเทอร์เน็ตหรือไม่?"}
    
    Query --> CheckNet
    CheckNet -- "มีเน็ต" --> Tier1["ระดับ 1: ค้นหาผ่าน Longdo Map API (ข้อมูลไทยแม่นยำสูง)"]
    Tier1 --> Success1{"พบผลลัพธ์หรือไม่?"}
    Success1 -- "พบ" --> ReturnCoord["ส่งคืนพิกัด LatLng(lat, lon)\nปักหมุดและเลื่อนแผนที่ทันที"]
    Success1 -- "ไม่พบ / Timeout" --> Tier2["ระดับ 2: ค้นหาผ่าน Photon API (Komoot / OSM)"]
    
    Tier2 --> Success2{"พบผลลัพธ์หรือไม่?"}
    Success2 -- "พบ" --> ReturnCoord
    Success2 -- "ไม่พบ / ล้มเหลว" --> Tier3["ระดับ 3: ค้นหาผ่าน Nominatim OSM API"]
    
    Tier3 --> Success3{"พบผลลัพธ์หรือไม่?"}
    Success3 -- "พบ" --> ReturnCoord
    Success3 -- "ไม่พบ" --> FailOnline["สลับสู่โหมดออฟไลน์"]
    
    CheckNet -- "ไม่มีเน็ต" --> FailOnline
    FailOnline --> Tier4["ระดับ 4: ค้นหาจากฐานข้อมูลโรงพยาบาลออฟไลน์ในเครื่อง\nและเรียงลำดับด้วยสูตร Haversine"]
    Tier4 --> ReturnCoord
```
<div align="center"><b>รูปที่ 2.17: ผังลำดับการทำงานของสถาปัตยกรรมแปลงพิกัดแบบไฮบริด (Hybrid Multi-Tier Geocoding Engine)</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ใน `MapProvider` มีฟังก์ชัน `searchLocation(String query)`:
* เริ่มต้นค้นหาผ่าน Photon API ซึ่งส่งคืนพิกัดในรูป `[Longitude, Latitude]`
* หาก Photon ล้มเหลว ระบบสลับเรียกใช้ฟังก์ชันสำรอง `_searchNominatim(query)` ทันที โดยมี Timeout 5 วินาที
* หากไม่มีอินเทอร์เน็ต ระบบสลับไปดึงพิกัดจากฐานข้อมูลสถานพยาบาลฉุกเฉินที่บันทึกไว้ในเครื่องสมาร์ตโฟนโดยตรง

---

### 2.5.4 หลักการคำนวณทางคณิตศาสตร์และเส้นทางการเดินทาง (Mathematical Logic & Routing Calculations)

การทำงานในโหมดออฟไลน์จำเป็นต้องพึ่งพาตรรกะทางคณิตศาสตร์ที่คำนวณบนอุปกรณ์ของผู้ประสบภัยโดยตรง โดยมีหลักการทำงานสำคัญดังนี้:

#### 1) การคำนวณระยะทางโค้งบนทรงกลมโลก (Haversine Formula)
เนื่องจากโลกมีลักษณะเป็นทรงกลม การวัดระยะทางระหว่างพิกัดดาวเทียม GNSS สองจุดจึงไม่สามารถใช้สูตรเส้นตรงบนระนาบสองมิติ (ยูคลิด) ได้ ระบบ BANTAWAN จึงประยุกต์ใช้ **สูตรฮาเวอร์ซีน (Haversine Formula)** เพื่อคำนวณระยะทางตามแนวเส้นโค้งวงกลมใหญ่ของผิวโลก (Great-Circle Distance) [ต้องการอ้างอิง: Haversine formula and great-circle navigation algorithms]:
* **หลักการทำงาน:** นำผลต่างของละติจูดและลองจิจูดระหว่างจุดเริ่มต้นกับจุดปลายทาง มาคำนวณผ่านฟังก์ชันตรีโกณมิติส่วนโค้ง และคูณด้วยรัศมีเฉลี่ยของทรงกลมโลก (ประมาณ 6,371 กิโลเมตร หรือ 6,371,000 เมตร)
* **การนำไปใช้งาน:** ระบบใช้สูตรนี้คำนวณระยะห่างทางกายภาพจริงระหว่างผู้ประสบภัยกับจุดปลอดภัยหรือสถานพยาบาลเป้าหมาย ช่วยให้ทราบระยะทางตรงที่แม่นยำในระดับเมตรโดยไม่ต้องเชื่อมต่ออินเทอร์เน็ต

#### 2) การคำนวณมุมภาคทิศทางเรดาร์เข็มทิศ (Initial Great-Circle Bearing)
เพื่อนำทางผู้ประสบภัยไปยังจุดหมายปลายทางในโหมดตัดขาดสัญญาณ ระบบจำเป็นต้องทราบว่าเป้าหมายตั้งอยู่ทางทิศใดของตำแหน่งปัจจุบัน จึงคำนวณมุมภาคทิศทางเริ่มต้น (Forward Azimuth หรือ Initial Bearing):
* **หลักการทำงาน:** คำนวณหาทิศทางเชิงมุมเรดาร์ในช่วง 0 ถึง 360 องศาตามแนวเส้นโค้งผิวโลก โดยกำหนดให้ทิศเหนือมีค่า 0 องศา, ทิศตะวันออก 90 องศา, ทิศใต้ 180 องศา, และทิศตะวันตก 270 องศา
* **การนำไปใช้งาน:** ค่ามุมองศาที่คำนวณได้จะถูกส่งต่อไปยังโมดูลเข็มทิศดิจิทัล (Digital Compass) เพื่อหมุนลูกศรเรดาร์ชี้ทิศทางมุ่งตรงไปยังเป้าหมาย ทำให้ผู้ประสบภัยสามารถเดินเท้าตามทิศทางหัวเข็มทิศได้อย่างถูกต้องแม้จะมองไม่เห็นเส้นทางถนนจริง

#### 3) การแปลงพิกัดละติจูดและลองจิจูดเป็นตำแหน่งแผ่นภาพ (Tile Calculation Logic: X, Y, Z)
ในการแสดงผลแผนที่ออฟไลน์ แอปพลิเคชันต้องทราบว่าพิกัดปัจจุบันของผู้ใช้ตกอยู่บนแผ่นภาพกระเบื้องใด:
* **หลักการทำงาน:** ระบบนำค่าละติจูดและลองจิจูดของผู้ใช้มาแปลงผ่านสมการเส้นโครงแผนที่เว็บเมอร์เคเตอร์ (Web Mercator Projection) เพื่อหาหมายเลขคอลัมน์ $(X)$ และหมายเลขแถว $(Y)$ ของกระเบื้องแผนที่ ณ ระดับการซูม $(Z)$ ที่กำลังแสดงผล
* **การนำไปใช้งาน:** ช่วยให้ระบบสามารถดึงไฟล์ภาพแผนที่ราสเตอร์ PNG จากโฟลเดอร์จัดเก็บออฟไลน์ในเครื่อง (`map_tiles/{z}/{x}/{y}.png`) ขึ้นมาประกอบเป็นผืนแผนที่บนหน้าจอได้อย่างรวดเร็วและแม่นยำ

#### 4) การหาเส้นทางถนนด้วย OSRM และ Straight-Line Compass Fallback
* **Open Source Routing Machine (OSRM):** เมื่อมีสัญญาณอินเทอร์เน็ต ระบบส่งคำขอไปยัง OSRM Routing Engine ซึ่งทำงานบนอัลกอริทึม **Contraction Hierarchies (CH)** ร่วมกับ Dijkstra [ต้องการอ้างอิง: Open Source Routing Machine (OSRM) and Contraction Hierarchies speedup technique] เพื่อหาเส้นทางถนนจริงที่สั้นที่สุด
* **Straight-Line Compass Fallback:** เมื่อออฟไลน์ ระบบสลับอัตโนมัติมาคำนวณเส้นตรงระหว่างตำแหน่งปัจจุบันและเป้าหมาย โดยคำนวณระยะทางด้วยสูตร Haversine และแสดงลูกศรทิศทางบนเข็มทิศ

#### 5) การถอดรหัสพิกัดเส้นทางถนนแบบเดลตา (Encoded Polyline Algorithm, 5-Decimal Precision)
OSRM ส่งคืนชุดพิกัดเส้นทางถนนในรูปแบบสตริงบีบอัดด้วย **Encoded Polyline Algorithm** [ต้องการอ้างอิง: Encoded Polyline Algorithm Format specification] เพื่อลดขนาดข้อมูลที่ต้องส่งผ่านเครือข่าย:
1. นำพิกัดทศนิยมละติจูดและลองจิจูดมาคูณด้วย $10^5$ (เพื่อรักษาความแม่นยำทศนิยม 5 ตำแหน่ง) และปัดเศษเป็นจำนวนเต็ม
2. คำนวณเฉพาะผลต่างระหว่างพิกัดปัจจุบันกับพิกัดก่อนหน้า (Delta Encoding) เพื่อให้ขนาดของตัวเลขลดลงอย่างมาก
3. แปลงค่าเครื่องหมายบวก-ลบด้วย Zigzag Encoding เพื่อเปลี่ยนจำนวนเต็มลบให้กลายเป็นจำนวนเต็มบวกขนาดเล็ก
4. แบ่งบิตข้อมูลออกเป็นส่วนย่อยขนาด 5 บิต และแปลงเป็นรหัสตัวอักษรแอสกี (ASCII String) ที่สามารถส่งผ่านเครือข่ายได้
เมื่อระบบได้รับสตริงเส้นทาง จะส่งต่อให้แพ็กเกจ `flutter_polyline_points` ถอดรหัสย้อนกลับเป็นรายการพิกัด `List<LatLng>` เพื่อวาดเส้นทางนำทางบนแผนที่

```mermaid
flowchart LR
    FloatCoord["พิกัดทศนิยม LatLng\n(13.75633, 100.50176)"] --> Scale["คูณด้วย 10^5 และปัดเศษ\n(1375633, 10050176)"]
    Scale --> Delta["คำนวณผลต่างเดลตา\nDelta = P_i - P_{i-1}"]
    Delta --> Zigzag["แปลง Zigzag Bit Shifting\n(E = Delta << 1)"]
    Zigzag --> Chunks["ตัดเป็นชิ้นละ 5 บิต\nและบวกค่า ASCII 63"]
    Chunks --> EncodedStr["สตริงบีบอัดขนาดเล็ก\n(เช่น '_p~iF~ps|U_ulLnnqC')"]
```
<div align="center"><b>รูปที่ 2.18: ลำดับขั้นตอนการบีบอัดพิกัดเส้นทางถนนด้วย Encoded Polyline Algorithm</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ใน `RoutingRepositoryImpl`:
* ส่งคำขอไปยัง OSRM API พร้อมตั้งเวลา Timeout 8 วินาที
* หาก OSRM ส่งคืนข้อมูลสำเร็จ ระบบเรียกใช้ `flutter_polyline_points` ถอดรหัส Encoded Polyline กลับเป็นรายการพิกัด `List<LatLng>` นำไปวาดบนแผนที่
* หากออฟไลน์หรือล้มเหลว ระบบสลับเข้าสู่โหมด `Straight-line Fallback` อัตโนมัติ โดยสร้างเส้นตรงเชื่อมพิกัด คำนวณระยะด้วย Haversine ทำให้แอปพลิเคชันไม่หยุดชะงัก

---

### 2.5.5 ข้อจำกัดของระบบแผนที่ในสภาวะออฟไลน์ (Offline GIS Limitations)

1. **ข้อจำกัดด้านพื้นที่จัดเก็บเทียบกับระดับการซูม (Storage Budget vs. Zoom Level Trade-off):**
   * จำนวนแผ่นภาพกระเบื้องเพิ่มขึ้นแบบเอกซ์โพเนนเชียล ($4^z$) แผ่นภาพหนึ่งแผ่นมีขนาดเฉลี่ยประมาณ $15–25\text{ KB}$
   * การดาวน์โหลดแผนที่ทั้งประเทศไทยที่ระดับซูม $z = 10$ ใช้พื้นที่ประมาณ $50–100\text{ MB}$ แต่หากต้องการความละเอียดระดับตรอกซอกซอยที่ $z = 17$ จะต้องใช้แผ่นภาพกว่า 16 ล้านแผ่น ซึ่งต้องใช้พื้นที่มหาศาลกว่า 200–400 GB
   * *แนวทางแก้ไขใน BANTAWAN:* ใช้กลไกแคชเฉพาะพื้นที่ (Localized Bounded Caching) จัดเก็บล่วงหน้าเฉพาะพื้นที่รัศมีรอบจุดเสี่ยงภัยของผู้ใช้ และจำกัดระดับการซูมสูงสุดไว้ที่ระดับ $z = 15$ ในโหมดออฟไลน์
2. **ความสมบูรณ์ของข้อมูล OpenStreetMap ในพื้นที่ห่างไกล (Rural Data Completeness):**
   * ในพื้นที่ชนบทหรือแนวป่า ข้อมูลทางเดินเท้าหรือสถานีอนามัยอาจยังขาดการสำรวจ
   * *แนวทางแก้ไขใน BANTAWAN:* ระบบเปิดให้บันทึกจุดพิกัดส่วนตัว (Custom Pinning) และบรอดแคสต์พิกัดจุดขอความช่วยเหลือผ่านเครือข่ายเมชออฟไลน์ได้โดยตรง

---

### ตารางรายการเอกสารอ้างอิงที่ต้องสืบค้นเพิ่มเติมสำหรับหัวข้อ 2.5

<div align="center"><b>ตารางที่ 2.6: รายการเอกสารอ้างอิงทางวิชาการที่ต้องสืบค้นสำหรับหัวข้อ 2.5</b></div>

| ลำดับ | ข้อความที่ใช้อ้างอิงในเนื้อหา | คำค้น / หัวข้อสำหรับสืบค้น (Search Query) | ประเภทแหล่งข้อมูลที่แนะนำ |
|:---:|:---|:---|:---|
| **[24]** | แบบจำลองข้อมูลเชิงพื้นที่ OpenStreetMap (Node, Way, Relation) และระบบข้อมูลมวลชนสัมพันธ์ | `OpenStreetMap data model and geospatial crowdsourcing architecture` | หนังสือวิชาการ GIS หรือบทความ International Journal of Geographical Information Science |
| **[25]** | ระบบพิกัดกระเบื้องแผนที่ Slippy Map และเส้นโครงแผนที่ Web Mercator (EPSG:3857) | `Slippy map tile coordinate system and Web Mercator projection EPSG 3857` | เอกสารมาตรฐาน OGC หรือบทความ Cartography and Geographic Information Science |
| **[26]** | อัลกอริทึมการแปลงพิกัดทางภูมิศาสตร์และการสืบค้นชื่อสถานที่ (Geocoding & Reverse Geocoding) | `Geocoding algorithms and geographic name resolution services` | วารสารวิชาการด้านสารสนเทศภูมิศาสตร์ (Transactions in GIS) |
| **[27]** | การคำนวณระยะทางวงกลมใหญ่บนพื้นผิวโลกด้วยสูตรฮาเวอร์ซีน (Haversine Formula) | `Haversine formula and great-circle navigation algorithms` | ตำราคณิตศาสตร์การเดินเรือ หรือบทความ Journal of Navigation |
| **[28]** | สถาปัตยกรรมการหาเส้นทาง OSRM และเทคนิค Contraction Hierarchies บนกราฟถนนขนาดใหญ่ | `Open Source Routing Machine (OSRM) and Contraction Hierarchies speedup technique` | การประชุมวิชาการด้านขั้นตอนวิธีทางคอมพิวเตอร์ (ALENEX / ACM JEA) |
| **[29]** | ข้อกำหนดและขั้นตอนวิธีในการบีบอัดพิกัดเส้นทางโพลีไลน์ Encoded Polyline Algorithm Format | `Encoded Polyline Algorithm Format specification` | เอกสารข้อกำหนดทางเทคนิค Google Maps Platform Documentation |

---

## 2.6 สรีรวิทยาการแพทย์ฉุกเฉินและเทคโนโลยีการบรรเทาสาธารณภัย (Emergency Medicine & Survival Support)

ในสถานการณ์ภัยพิบัติและการบาดเจ็บขั้นวิกฤต ผู้ประสบภัยและผู้ให้ความช่วยเหลือเบื้องต้น (Bystanders) มักตกอยู่ในภาวะตื่นตระหนก ความเครียดทางอารมณ์ และความเหนื่อยล้าทางสรีรวิทยา ส่งผลให้ความสามารถในการตัดสินใจและการจดจำขั้นตอนการปฐมพยาบาลถดถอยลงอย่างรุนแรง การออกแบบแอปพลิเคชันเพื่อสนับสนุนการรอดชีวิตจึงไม่อาจจำกัดอยู่เพียงระบบโครงข่ายและการสื่อสารทางเทคนิคเท่านั้น หากแต่ต้องบูรณาการหลักการทางสรีรวิทยาการแพทย์ฉุกเฉิน จิตวิทยาการรับรู้ของผู้ประสบภัย และระบบตรวจวัดสภาพแวดล้อมทางอุตุนิยมวิทยาเข้าไว้ด้วยกันอย่างเป็นระบบ

---

### 2.6.1 หลักการช่วยฟื้นคืนชีพขั้นพื้นฐานตามแนวทาง ERC/AHA 2025 (CPR Metronome 110 bpm)

#### (ก) นิยามและหลักการทำงาน
การช่วยฟื้นคืนชีพขั้นพื้นฐาน (Basic Life Support: BLS) โดยเฉพาะการนวดหัวใจผายปอดกู้ชีพ (Cardiopulmonary Resuscitation: CPR) เป็นหัตถการฉุกเฉินที่สำคัญที่สุดในการกู้ชีพผู้ป่วยที่มีภาวะหัวใจหยุดเต้นกะทันหันนอกโรงพยาบาล (Out-of-Hospital Cardiac Arrest: OHCA) เพื่อรักษาการไหลเวียนของเลือดที่มีออกซิเจนไปยังสมองและกล้ามเนื้อหัวใจ [ต้องการอ้างอิง: AHA and ERC 2025 cardiopulmonary resuscitation guidelines and chest compression rate standards]

ตามแนวทางเวชปฏิบัติสากลล่าสุดของ American Heart Association (AHA) และ European Resuscitation Council (ERC) ประสิทธิภาพของการทำ CPR ขึ้นอยู่กับองค์ประกอบหลัก 4 ประการ:
1. **อัตราความเร็วของการกดหน้าอก (Compression Rate):** ต้องรักษาจังหวะการกดหน้าอกให้อยู่ระหว่าง **100 ถึง 120 ครั้งต่อนาที (bpm)** การกดช้ากว่า 100 bpm จะทำให้แรงดันเลือดเฉลี่ยในหลอดเลือดแดง (Coronary Perfusion Pressure: CPP) ลดลงจนไม่เพียงพอต่อการเลี้ยงสมอง ในขณะที่การกดเร็วกว่า 120 bpm จะทำให้หัวใจห้องล่างมีเวลาคลายตัวเพื่อรับเลือดกลับเข้าสู่หัวใจไม่เพียงพอ ส่งผลให้ปริมาตรเลือดบีบออกจากหัวใจ (Stroke Volume) ลดลงอย่างมาก
2. **ความลึกของการกดหน้าอก (Compression Depth):** ในผู้ใหญ่ต้องกดลึกอย่างน้อย 5 เซนติเมตร (2 นิ้ว) แต่ไม่เกิน 6 เซนติเมตร
3. **การปล่อยให้หน้าอกคืนตัวเต็มที่ (Complete Chest Recoil):** ต้องปล่อยมือให้หน้าอกขยายตัวกลับคืนสู่ตำแหน่งเดิมจนสุดในทุกจังหวะ เพื่อเปิดโอกาสให้หลอดเลือดดำไหลกลับเข้าสู่หัวใจได้อย่างเต็มที่
4. **การรบกวนจังหวะการกดหน้าอกให้น้อยที่สุด (Minimizing Interruptions):** ต้องรักษาอัตราส่วนเวลาการกดหน้าอก (Chest Compression Fraction: CCF) ให้สูงกว่า 60–80%

ในการปฏิบัติจริง ผู้ช่วยเหลือมักควบคุมจังหวะการกดหน้าอกได้ไม่คงที่เนื่องจากความตื่นเต้นและความเหนื่อยล้า จึงต้องอาศัยอุปกรณ์ให้จังหวะแบบเสียงและการสั่น (Auditory Metronome and Haptic Feedback) ซึ่งได้รับการพิสูจน์ทางการแพทย์แล้วว่าสามารถรักษาอัตราความเร็วให้อยู่ในเกณฑ์มาตรฐานได้อย่างมีนัยสำคัญ [ต้องการอ้างอิง: Auditory metronomes and haptic feedback efficacy in cardiopulmonary resuscitation]

```mermaid
flowchart TD
    CardiacArrest["ตรวจพบผู้ป่วยหมดสติ / ไม่หายใจ"] --> CallHelp["โทรแจ้งสายด่วน 1669 / ส่ง SOS ผ่าน Mesh"]
    CallHelp --> StartCPR["เริ่มทำ CPR ทันที (วางส้นมือกลางหน้าอก)"]
    
    subgraph MetronomeLoop["วงจรควบคุมจังหวะ CPR Metronome (110 BPM)"]
        Tick["สัญญาณเสียงคลิกความถี่สูง (Audio Tick)\n+ การสั่นสะเทือน Haptic Vibration (ทุก 545 ms)"]
        Compress["กดหน้าอกลึก 5-6 ซม."]
        Recoil["ปล่อยหน้าอกคืนตัวเต็มที่ (Complete Recoil)"]
        Tick --> Compress --> Recoil --> Tick
    end
    
    StartCPR --> MetronomeLoop
    MetronomeLoop --> RatioCheck{"เป็นบุคลากรที่ผ่านการอบรมหรือไม่?"}
    RatioCheck -- "ใช่ (Conventional CPR)" --> Cycle30_2["กดหน้าอก 30 ครั้ง : เป่าปากช่วยหายใจ 2 ครั้ง (30:2)"]
    RatioCheck -- "ประชาชนทั่วไป (Hands-Only CPR)" --> Continuous["กดหน้าอกต่อเนื่อง 110 ครั้ง/นาที ไม่ต้องเป่าปาก"]
```
<div align="center"><b>รูปที่ 2.19: ผังกระบวนการช่วยฟื้นคืนชีพขั้นพื้นฐานร่วมกับระบบควบคุมจังหวะ CPR Metronome</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในระบบ BANTAWAN ได้ผสานเครื่องให้จังหวะกู้ชีพเข้ากับหน้าจอคู่มือปฐมพยาบาลใน `FirstAidDetailScreen`:
* **การตั้งค่าความเร็วมาตรฐานกลาง 110 BPM:** ระบบตั้งค่าตัวจับเวลาให้ส่งสัญญาณเป็นจังหวะที่ **110 ครั้งต่อนาที (110 BPM)** ซึ่งเป็นค่ากึ่งกลางที่สมบูรณ์แบบระหว่างช่วง 100–120 bpm ตามข้อกำหนด AHA/ERC 2025
* **การส่งสัญญาณแบบคู่ขนาน (Audio & Haptic Feedback):** ในแต่ละจังหวะ (ช่วงคาบเวลา $T \approx 545.45\text{ มิลลิวินาที}$) ระบบจะส่งสัญญาณเสียงบี๊บความถี่สูง ควบคู่ไปกับการสั่งมอเตอร์สั่นของโทรศัพท์ (`HapticFeedback.heavyImpact()`) ช่วยให้ผู้ช่วยเหลือสามารถจับจังหวะการกดหน้าอกได้แม่นยำแม้จะอยู่ในสภาพแวดล้อมที่มีเสียงรบกวนภายนอก

---

### 2.6.2 หลักการสื่อสารฉุกเฉินและจิตวิทยาผู้ประสบภัย (Visual SOS, Acoustic Siren, and Thai TTS)

#### (ก) นิยามและหลักการทำงาน
เมื่อมนุษย์เผชิญกับสถานการณ์คุกคามชีวิต ระดับฮอร์โมนคอร์ติซอลและอะดรีนาลีนจะพุ่งสูงขึ้น ส่งผลให้เกิดภาวะอุโมงค์ทางสายตา (Tunnel Vision), การรับรู้เสียงผิดเพี้ยน (Auditory Exclusion), และการสูญเสียความสามารถในการประมวลผลข้อความตัวอักษรที่ซับซ้อนตาม **ทฤษฎีภาระทางปัญญา (Cognitive Load Theory)** [ต้องการอ้างอิง: Cognitive Load Theory and audio-guided emergency instructions under high-stress conditions]

การออกแบบเครื่องมือส่งสัญญาณขอความช่วยเหลือและการให้คำแนะนำปฐมพยาบาลจึงต้องอาศัยหลักการทางจิตวิทยาและสัญญาณมาตรฐานสากล:
1. **สัญญาณแสงรหัสมอร์สขอความช่วยเหลือ (Visual SOS Morse Light):**
   รหัสมอร์สสากลสำหรับสัญญาณฉุกเฉินคือ **SOS ($\cdot\cdot\cdot \ --- \ \cdot\cdot\cdot$)** ประกอบด้วยจุดสั้น (Dots) 3 ครั้ง, ขีดยาว (Dashes) 3 ครั้ง, และจุดสั้น 3 ครั้ง โดยมีอัตราส่วนช่วงเวลามาตรฐาน $1:3$ (จุดสั้น $200\text{ ms}$, ขีดยาว $600\text{ ms}$, เว้นระหว่างอักขระ $200\text{ ms}$, และเว้นระหว่างรอบ $1,200\text{ ms}$) เป็นรูปแบบแสงที่สายตามนุษย์และทีมกู้ภัยสามารถจำแนกออกจากแสงไฟตามธรรมชาติได้อย่างเด็ดขาด [ต้องการอ้างอิง: Visual emergency signaling, Morse code SOS standard, and acoustic alarm propagation]
2. **สัญญาณเสียงไซเรนบีคอนค้นหาและกู้ภัย (Acoustic Rescue Siren Beacon):**
   คลื่นเสียงเตือนภัยถูกออกแบบให้อยู่ในย่านความถี่ $1,000–3,500\text{ Hz}$ ซึ่งเป็นย่านความถี่ที่ช่องหูของมนุษย์มีความไวในการรับรู้สูงสุด เพื่อให้เสียงทำหน้าที่เป็นบีคอนนำทางเชิงเสียง (Acoustic Rescue Beacon) ทะลุผ่านเสียงลมฝนและซากปรักหักพังไปยังทีมค้นหาและกู้ภัย (Search and Rescue: SAR)
3. **การลดภาระทางปัญญาด้วยเสียงสังเคราะห์ภาษาไทย (Cognitive Load Reduction via Thai TTS):**
   การแปลงขั้นตอนการปฐมพยาบาลให้เป็นเสียงบรรยายภาษาไทยแบบสั้นและกระชับทีละขั้นตอน (Step-by-Step Voice Guidance) ช่วยให้ผู้ช่วยเหลือสามารถลงมือดูแลผู้บาดเจ็บได้ทันทีโดยไม่ต้องละสายตาไปอ่านหน้าจอ (Hands-Free Operation)

```mermaid
flowchart LR
    PanicState["ผู้ประสบภัยในสภาวะตื่นตระหนก\n(ความเครียดสูง / Tunnel Vision)"]
    
    subgraph MultiModalAssistance["การช่วยเหลือแบบหลายมิติ (Multi-Modal Assistance)"]
        AudioSiren["เสียงไซเรนบีคอนกู้ภัย (1-3.5 kHz)\nนำทางทีมค้นหาและกู้ภัย (SAR)"]
        MorseLight["ไฟฉายรหัสมอร์ส SOS (... --- ...)\nชี้เป้าพิกัดสายตาในความมืด"]
        ThaiTTS["เสียงสังเคราะห์ภาษาไทย (TTS)\nสั่งการปฐมพยาบาลทีละขั้น (Hands-Free)"]
    end
    
    PanicState --> MultiModalAssistance
    MultiModalAssistance --> ReducedLoad["ลดภาระทางปัญญา (Cognitive Load Reduction)\nเพิ่มโอกาสรอดชีวิตของผู้ประสบภัย"]
```
<div align="center"><b>รูปที่ 2.20: การลดภาระทางปัญญาของผู้ประสบภัยด้วยการช่วยเหลือฉุกเฉินแบบหลายมิติ (Multi-Modal)</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในระบบ BANTAWAN กลไกทั้งหมดถูกพัฒนาขึ้นใน 2 โมดูลหลัก:
1. **การควบคุมไฟฉายรหัสมอร์สและไซเรนใน `EmergencyToolService`:**
   * *Strobe Light:* ควบคุมไฟแฟลช LED ผ่านแพ็กเกจ `torch_light` ให้กะพริบถี่ทุก 100 มิลลิวินาที
   * *Morse SOS:* ลูปเวลา `_flashlightTimer` ส่งสัญญาณแสงรหัสมอร์ส SOS ต่อเนื่อง
   * *Acoustic Siren:* ควบคุมผ่าน `audioplayers` เล่นไฟล์เสียงไซเรนกู้ภัยความถี่สูงแบบวนซ้ำไร้รอยต่อ (Infinite Loop)
2. **ระบบเสียงบรรยายภาษาไทยใน `FirstAidDetailScreen`:**
   ใช้งานเอนจิน `flutter_tts` ในโหมดภาษาไทย (`th-TH`) เพื่ออ่านคำแนะนำปฐมพยาบาล 15 หมวดหมู่วิกฤต (เช่น การกดห้ามเลือด, การดามกระดูก, การช่วยคนสำลัก Heimlich Maneuver) ผู้ใช้สามารถกดปุ่ม "ฟังเสียงบรรยาย" เพื่อให้โทรศัพท์ออกเสียงแนะนำทีละขั้นตอน

---

### 2.6.3 ดัชนีคุณภาพอากาศและอุตุนิยมวิทยาสำหรับสถานการณ์ฉุกเฉิน (Open-Meteo API & PM2.5 AQI)

#### (ก) นิยามและหลักการทำงาน
ในภาวะภัยพิบัติทางธรรมชาติ เช่น ไฟป่า หมอกควันพิษ หรือพายุ คุณภาพอากาศและสภาพอากาศเป็นปัจจัยสำคัญต่อความปลอดภัยในการอพยพ ฝุ่นละอองขนาดเล็กไม่เกิน 2.5 ไมครอน (PM2.5) สามารถแทรกซึมลึกเข้าสู่ถุงลมปอดและกระแสเลือด ก่อให้เกิดภาวะระบบทางเดินหายใจล้มเหลวเฉียบพลัน [ต้องการอ้างอิง: Particulate matter PM2.5 health impacts and air quality index (AQI) standards in Thailand PCD / WHO]

ระบบตรวจวัดสภาพอากาศของ BANTAWAN อิงเกณฑ์มาตรฐานของกรมควบคุมมลพิษ (คพ.) ร่วมกับองค์การอนามัยโลก (WHO) โดยแบ่งระดับดัชนีคุณภาพอากาศของประเทศไทย (Thailand AQI) ดังแสดงในตารางที่ 2.7:

<div align="center"><b>ตารางที่ 2.7: เกณฑ์ค่าความเข้มข้นของฝุ่นละออง PM2.5 และระดับผลกระทบต่อสุขภาพของประเทศไทย</b></div>

| ช่วงค่า PM2.5 ($\mu\text{g/m}^3$) | ระดับคุณภาพอากาศ (AQI Level) | แถบสีสัญลักษณ์ | คำแนะนำในการปฏิบัติตนในภาวะฉุกเฉิน |
|:---:|:---:|:---:|:---|
| **0 – 15.0** | ดีมาก (Very Good) | ฟ้า | คุณภาพอากาศดีมาก สามารถทำกิจกรรมกลางแจ้งได้ตามปกติ |
| **15.1 – 25.0** | ดี (Good) | เขียว | คุณภาพอากาศดี เหมาะสำหรับกิจกรรมกลางแจ้งทั่วไป |
| **25.1 – 37.5** | ปานกลาง (Moderate) | เหลือง | ประชาชนกลุ่มเสี่ยงควรลดระยะเวลาการทำกิจกรรมกลางแจ้ง |
| **37.6 – 75.0** | เริ่มมีผลกระทบต่อสุขภาพ (Unhealthy for Sensitive Groups) | ส้ม | ควรใช้อุปกรณ์ป้องกัน (หน้ากาก N95) หลีกเลี่ยงกิจกรรมกลางแจ้ง |
| **> 75.0** | มีผลกระทบต่อสุขภาพ (Hazardous) | แดง | มีผลกระทบต่อทุกคน ต้องหลีกเลี่ยงพื้นที่โล่งแจ้งและอพยพเข้าสู่พื้นที่ปลอดภัย |

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในระบบ BANTAWAN โมดูลพยากรณ์อากาศถูกพัฒนาขึ้นใน `WeatherService`:
1. **การเชื่อมต่อ Open-Meteo Weather & Air Quality API แบบไร้กุญแจ (No-Key Open API):** ดึงข้อมูลสภาพอากาศแบบรายชั่วโมงและคาดการณ์ล่วงหน้า 7 วัน ครอบคลุมอุณหภูมิ, ความชื้นสัมพัทธ์, โอกาสเกิดฝน, ความเร็วลม, ดัชนีรังสียูวี, และค่าความเข้มข้นของฝุ่นละออง PM2.5 และ PM10
2. **ระบบแจ้งเตือนมลพิษอากาศวิกฤต:** หากค่าฝุ่นละออง PM2.5 เกินเกณฑ์ $37.5\ \mu\text{g/m}^3$ ระบบจะยิงการแจ้งเตือนระดับระบบผ่าน `NotificationService` เพื่อเตือนให้ผู้ประสบภัยสวมหน้ากากป้องกันก่อนออกเดินทางตามเส้นทางอพยพ

---

### 2.6.4 หลักการและเทคนิคระบบขอความช่วยเหลือฉุกเฉินระดับวิกฤต (Critical SOS Emergency Response & Signaling Hub)

#### (ก) นิยามและหลักการทำงาน
ระบบขอความช่วยเหลือฉุกเฉิน (Emergency Alerting System) ในสถานการณ์ภัยพิบัติและการบาดเจ็บขั้นวิกฤต จัดเป็นหัวใจสำคัญสูงสุดของระบบความปลอดภัยส่วนบุคคล (Personal Emergency Response Systems: PERS) [ต้องการอ้างอิง: Personal Emergency Response Systems standards and Dead Mans Switch fail-safe protocols] โดยมีเป้าหมายหลักคือการระบุพิกัด ส่งต่อสัญญาณเตือนภัย และส่งข้อมูลบริบทของผู้ประสบภัยไปยังบุคคลใกล้เคียงและทีมค้นหาและกู้ภัย (Search and Rescue: SAR) ให้ได้รวดเร็วและแม่นยำที่สุด ท่ามกลางสภาวะที่โครงสร้างพื้นฐานการสื่อสารหลักอาจล่มสลาย การออกแบบระบบส่งสัญญาณฉุกเฉินระดับวิกฤตบนสมาร์ตโฟนจึงต้องตั้งอยู่บนหลักการทางวิศวกรรม 5 ประการ:

1. **กลไกป้องกันการลื่นกดพลาดด้วยการหน่วงเวลาฮิสเทอรีซิส (Accidental Trigger Prevention via Hysteresis & Hold-to-Activate):**
   ในภาวะตื่นตระหนก หรือเมื่อสมาร์ตโฟนถูกเก็บไว้ในกระเป๋ากางเกง การสัมผัสหน้าจอโดยไม่ตั้งใจ (Pocket Dialing หรือ Accidental Touch) เป็นสาเหตุสำคัญที่ก่อให้เกิดสัญญาณเตือนภัยเท็จ (False Alarm) ซึ่งสร้างความตระหนกตกใจแก่ครอบครัวและสิ้นเปลืองทรัพยากรของหน่วยกู้ชีพ เพื่อขจัดปัญหานี้ ระบบจึงนำหลักการหน่วงเวลาแบบฮิสเทอรีซิส (Time-Based Hysteresis Trigger) มาใช้ โดยไม่เปิดให้ทริกเกอร์การส่งสัญญาณด้วยการแตะหน้าจอเพียงครั้งเดียว (Single Tap) แต่กำหนดให้ผู้ใช้ต้องแตะกดค้างอย่างต่อเนื่องเป็นเวลาไม่น้อยกว่า 1.2 วินาที (Hold-to-Activate) ควบคู่กับการแสดงวงแหวนความคืบหน้านับถอยหลังเชิงภาพ (Radial Progress Indicator) และการส่งแรงสั่นเตือนสะท้อนกลับแบบหนักแน่น (Heavy Impact Haptic Feedback) หากผู้ใช้ปล่อยมือก่อนที่เวลาจะครบกำหนด ระบบจะยกเลิกกระบวนการและย้อนคืนสถานะเริ่มต้นทันที (Instant Rollback) ป้องกันการส่งสัญญาณฉุกเฉินโดยไม่ได้เจตนาได้อย่างสมบูรณ์

2. **กลไกตรวจจับความปลอดภัยอัตโนมัติแบบสวิตช์คนตาย (Dead Man's Switch & Periodic Inactivity Safety Check-in):**
   ในกรณีเลวร้ายที่สุดที่ผู้ประสบภัยติดอยู่ใต้ซากปรักหักพัง ได้รับบาดเจ็บสาหัส หมดสติ หรือตกอยู่ในภาวะจำยอมทางกายภาพจนไม่สามารถหยิบสมาร์ตโฟนขึ้นมากดปุ่มขอความช่วยเหลือได้ ระบบได้ประยุกต์ใช้ทฤษฎีกลไกความปลอดภัยแบบสวิตช์คนตาย (Dead Man's Switch Fail-Safe Mechanism) โดยเปิดโอกาสให้ผู้ใช้ตั้งเวลานับถอยหลังตรวจความปลอดภัย (Safety Check-in Countdown) เช่น ทุก 30 นาที, 1 ชั่วโมง หรือก่อนเดินเข้าสู่พื้นที่เสี่ยง หากเวลาหมดลงโดยผู้ใช้ไม่สามารถกดยืนยันสถานะ "ฉันปลอดภัย" ได้ ระบบจะเริ่มส่งสัญญาณเตือนภัยระยะอันตราย (Warning Phase) ด้วยเสียงไซเรนและการสั่นเตือนความถี่สูงเพื่อกระตุ้นให้ผู้ใช้รู้สึกตัว และหากยังคงไม่มีการตอบสนองภายในเวลาที่กำหนด ระบบจะทริกเกอร์การส่งสัญญาณขอความช่วยเหลือฉุกเฉินโดยอัตโนมัติ (Automated SOS Dispatch) ทันที

3. **สถาปัตยกรรมกระจายสัญญาณแบบช่องทางคู่ขนาน (Dual-Channel SOS Dispatch Paradigm):**
   ในสภาวะภัยพิบัติ สภาพความพร้อมของโครงข่ายการสื่อสารมีความผันผวนสูง บางพื้นที่เสาสัญญาณเซลลูลาร์อาจใช้การไม่ได้เลย ขณะที่บางพื้นที่สัญญาณอาจขาดหายเป็นช่วง ๆ หรือโทรออกไม่ได้แต่ยังคงส่งข้อความสั้นได้ ระบบจึงใช้การกระจายสัญญาณแบบช่องทางคู่ขนานเพื่อความทนทานสูงสุด:
   * *ช่องทางโครงข่ายโทรศัพท์เคลื่อนที่ (Cellular SMS Channel):* สร้างข้อความสั้นฉุกเฉินมาตรฐาน (SMS Protocol) ที่บรรจุพิกัดละติจูด/ลองจิจูด และลิงก์แผนที่นำทาง ส่งตรงไปยังกลุ่มหมายเลขโทรศัพท์ของผู้ติดต่อฉุกเฉิน (In Case of Emergency: ICE Contacts) โดยใช้ช่องสัญญาณควบคุม (Signaling/Control Channel) ของระบบเซลลูลาร์ ซึ่งมีโอกาสส่งผ่านได้สำเร็จสูงกว่าการส่งข้อมูลอินเทอร์เน็ตความเร็วสูงในภาวะโครงข่ายหนาแน่น
   * *ช่องทางโครงข่ายเมชไร้สายเฉพาะกิจ (Decentralized Ad-Hoc Mesh Broadcast):* สัญญาณขอความช่วยเหลือจะถูกแปลงเป็นแพ็กเก็ตบรอดแคสต์ฉุกเฉินพิเศษ กระจายผ่านคลื่นวิทยุ BLE และ Wi-Fi Direct ไปยังอุปกรณ์ทุกเครื่องในระยะโดยรอบแบบไร้ศูนย์กลาง โดยกำหนดธงระบุประเภทข้อมูลฉุกเฉิน (`isSOS = true`) และกำหนดอายุขัยแพ็กเก็ตพิเศษเป็น 5 ทอด (TTL = 5 hops) ซึ่งสูงกว่าข้อความสนทนาทั่วไป เพื่อให้สัญญาณเตือนภัยสามารถกระจายทะลุผ่านอุปกรณ์ของประชาชนและทีมค้นหากู้ภัยในพื้นที่ได้อย่างกว้างขวางที่สุด

4. **โครงสร้างข้อมูลเพย์โหลดฉุกเฉินและการแพทย์ส่วนบุคคล (Emergency Telemetry & Medical ID Payload):**
   การส่งสัญญาณฉุกเฉินที่มีประสิทธิภาพไม่ได้มีเพียงข้อความแจ้งเตือน แต่ต้องแนบข้อมูลบริบทสำคัญในการเอาชีวิตรอด (Mission-Critical Telemetry) ไปในเพย์โหลดเดียวกัน ได้แก่:
   * *พิกัดทางภูมิศาสตร์ GNSS:* ละติจูด ลองจิจูด ความแม่นยำระดับเมตร และเวลาที่บันทึกพิกัด เพื่อให้ทีมกู้ภัยสามารถปักหมุดตำแหน่งและวางแผนค้นหาได้ทันที
   * *โทรมาตรสถานะอุปกรณ์ (Device Telemetry):* ระดับพลังงานแบตเตอรี่ที่เหลืออยู่ของสมาร์ตโฟน ช่วยให้ทีมกู้ภัยประเมินเวลาจำกัดที่เหลืออยู่ก่อนที่อุปกรณ์ของผู้ประสบภัยจะดับสนิท
   * *ข้อมูลเวชระเบียนฉุกเฉินส่วนบุคคล (Medical ID / ICE Profile):* หมู่เลือด (ABO และ Rh Factor), ภาวะโรคประจำตัว, ยารักษาโรคที่ต้องใช้เป็นประจำ, ประวัติการแพ้ยาหรือสารเคมีรุนแรง, และชื่อพร้อมหมายเลขโทรศัพท์ของผู้ติดต่อใกล้ชิด ช่วยให้ทีมแพทย์ฉุกเฉินประเมินการให้ยาและเตรียมโลหิตสำรองล่วงหน้าก่อนเคลื่อนย้ายผู้ป่วย

```mermaid
flowchart TD
    subgraph TriggerSource ["แหล่งกำเนิดสัญญาณฉุกเฉิน (Trigger Mechanisms)"]
        ManualSOS["ผู้ประสบภัยกดปุ่ม SOS\n(แตะค้างต่อเนื่อง 1.2 วินาที)"]
        DeadManSwitch["สวิตช์คนตาย (Safety Check-in)\nนับถอยหลังหมดเวลา / ไร้การตอบสนอง"]
    end

    ManualSOS --> TriggerCheck{"ผ่านเงื่อนไข\nความปลอดภัย?"}
    DeadManSwitch --> WarningPhase["ระยะเตือนภัย Warning Phase\nไซเรนความถี่สูง + การสั่นสะเทือน"]
    WarningPhase -->|ไม่กดฉันปลอดภัย| TriggerCheck

    TriggerCheck -- "ใช่ (ผ่านเกณฑ์)" --> GatherData["รวบรวมข้อมูลโทรมาตรฉุกเฉิน (Telemetry Aggregation)\n1. พิกัด GNSS (Lat, Lng) ผ่าน Location Provider\n2. ระดับพลังงานแบตเตอรี่ Device Health\n3. ข้อมูลการแพทย์ฉุกเฉิน Medical ID (หมู่เลือด, แพ้ยา)"]

    subgraph DualChannelDispatch ["การกระจายสัญญาณแบบช่องทางคู่ขนาน (Dual-Channel Dispatch)"]
        GatherData --> Ch1["ช่องทางที่ 1: เครือข่ายโทรศัพท์เคลื่อนที่\n(Cellular SMS Dispatch)"]
        GatherData --> Ch2["ช่องทางที่ 2: โครงข่ายเมชไร้สายเฉพาะกิจ\n(P2P Mesh Broadcast Dispatch)"]

        Ch1 --> SMSAction["สร้าง SMS พร้อมพิกัดและ Google Maps Link\nส่งตรงถึงกลุ่มหมายเลข ICE Contacts"]
        Ch2 --> MeshAction["สร้างแพ็กเก็ตฉุกเฉิน isSOS=true (TTL 5 Hops)\nบรอดแคสต์ผ่าน BLE 2.4 GHz / Wi-Fi Direct"]
    end

    SMSAction --> RescueResponse["ทีมกู้ชีพ / ญาติผู้ประสบภัยรับทราบพิกัดและข้อมูลเวชระเบียน"]
    MeshAction --> RescueResponse
```
<div align="center"><b>รูปที่ 2.21: ผังกระบวนการส่งสัญญาณขอความช่วยเหลือฉุกเฉินระดับวิกฤตและการกระจายสัญญาณแบบช่องทางคู่ขนาน (Dual-Channel Critical SOS Architecture)</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในระบบ BANTAWAN สถาปัตยกรรมระบบ SOS ถูกพัฒนาขึ้นอย่างเป็นระบบผ่านการผสานการทำงานของ 4 โมดูลหลัก:
1. **ศูนย์สั่งการฉุกเฉิน `SosScreen`:** ออกแบบด้วยธีมสีมืดสนิทและปุ่มสัญญาณสีแดงเด่นชัด ควบคุมการกดค้างด้วย `AnimationController` ที่ระยะเวลา 1,200 มิลลิวินาที เมื่อผู้ใช้กดค้างครบกำหนด ฟังก์ชัน `_finalSOS()` จะสั่งสั่นเครื่องด้วย `HapticFeedback.heavyImpact()` ดึงพิกัดตำแหน่งล่าสุดผ่าน `Geolocator.getCurrentPosition()` และเรียกใช้ `EmergencyContactService` เพื่อสร้าง `sms:` URI scheme นำส่งพิกัดและลิงก์แผนที่ฉุกเฉินไปยังผู้ติดต่อ ICE
2. **ระบบตรวจเช็กความปลอดภัยอัตโนมัติ `SafetyCheckService`:** ทำงานในรูปแบบสวิตช์คนตาย (Dead Man's Switch) โดยมีตัวนับเวลาถอยหลังที่จัดเก็บค่าเป้าหมายลงใน `SharedPreferences` เพื่อให้ระบบยังคงจำเวลาและทำงานต่อได้แม้แอปพลิเคชันจะถูกระบบปฏิบัติการปิดไป เมื่อเวลาหมดลงจะส่งการแจ้งเตือนระดับสูงผ่าน `FlutterLocalNotificationsPlugin` พร้อมเสียงและแรงสั่น และหากยังไม่มีการตอบสนอง ระบบจะเรียกเมธอด `_triggerSOS()` โดยอัตโนมัติ
3. **บริการเครือข่ายเมชฉุกเฉิน `NearbyService`:** เมื่อเกิดการทริกเกอร์ SOS ไม่ว่าจะจากการกดปุ่มด้วยตนเองหรือระบบอัตโนมัติ ระบบจะเรียกใช้เมธอด `sendLocalSOS()` เพื่อสร้างแพ็กเก็ต `NearbyMessage` ที่มีค่าแฟล็ก `isSOS: true` และกำหนดจำนวนทอดในการส่งต่อข้อมูลเป็นพิเศษถึง 5 ทอด (`ttl: 5`) สูงกว่าแพ็กเก็ตสนทนาทั่วไป ส่งผลให้สัญญาณขอความช่วยเหลือถูกกระจายผ่านโหนดเครือข่ายข้างเคียงเป็นลำดับความสำคัญสูงสุด
4. **ระบบข้อมูลเวชระเบียนส่วนบุคคล `MedicalIdService`:** จัดเก็บข้อมูลหมู่เลือด โรคประจำตัว ยาที่แพ้ และข้อมูลผู้ติดต่อฉุกเฉินลงในฐานข้อมูลบนเครื่อง ทำให้ผู้ประสบภัยสามารถพกพาเวชระเบียนติดตัวได้ตลอดเวลาโดยไม่ต้องพึ่งพาระบบคลาวด์

---

### ตารางรายการเอกสารอ้างอิงที่ต้องสืบค้นเพิ่มเติมสำหรับหัวข้อ 2.6

<div align="center"><b>ตารางที่ 2.8: รายการเอกสารอ้างอิงทางวิชาการที่ต้องสืบค้นสำหรับหัวข้อ 2.6</b></div>

| ลำดับ | ข้อความที่ใช้อ้างอิงในเนื้อหา | คำค้น / หัวข้อสำหรับสืบค้น (Search Query) | ประเภทแหล่งข้อมูลที่แนะนำ |
|:---:|:---|:---|:---|
| **[30]** | แนวทางเวชปฏิบัติการช่วยฟื้นคืนชีพขั้นพื้นฐานและอัตราความเร็วการกดหน้าอก AHA/ERC 2025 | `AHA and ERC 2025 cardiopulmonary resuscitation guidelines and chest compression rate standards` | วารสารทางการแพทย์ด้านเวชศาสตร์ฉุกเฉิน (Circulation / Resuscitation Journal) |
| **[31]** | ประสิทธิผลของการใช้อุปกรณ์ให้จังหวะเสียงและการสั่นสะเทือนต่อความแม่นยำในการทำ CPR | `Auditory metronomes and haptic feedback efficacy in cardiopulmonary resuscitation` | วารสารวิชาการด้านการกู้ชีพ (The American Journal of Emergency Medicine) |
| **[32]** | ทฤษฎีภาระทางปัญญา (Cognitive Load Theory) และการออกแบบคำแนะนำด้วยเสียงในภาวะตื่นตระหนก | `Cognitive Load Theory and audio-guided emergency instructions under high-stress conditions` | วารสารวิชาการจิตวิทยาและปัจจัยมนุษย์ (Human Factors / Ergonomics in Design) |
| **[33]** | สัญญาณขอความช่วยเหลือทางแสง รหัสมอร์สสากล SOS และการแพร่กระจายของคลื่นเสียงไซเรน | `Visual emergency signaling, Morse code SOS standard, and acoustic alarm propagation` | เอกสารมาตรฐานทางทะเล IMO หรือบทความวิชาการด้านระบบสัญญาณเตือนภัย |
| **[34]** | ผลกระทบต่อสุขภาพของฝุ่นละอองขนาดเล็ก PM2.5 และมาตรฐานดัชนีคุณภาพอากาศของประเทศไทย คพ./WHO | `Particulate matter PM2.5 health impacts and air quality index (AQI) standards in Thailand PCD / WHO` | รายงานทางการของกรมควบคุมมลพิษ หรือบทความวิจัยด้านสิ่งแวดล้อมและระบาดวิทยา |
| **[35]** | มาตรฐานระบบแจ้งเหตุฉุกเฉินส่วนบุคคล (PERS), กลไกสวิตช์คนตาย (Dead Man's Switch), และโปรโตคอลระบุข้อมูลการแพทย์ฉุกเฉิน (ICE Protocol) | `Personal Emergency Response Systems standards and Dead Mans Switch fail-safe protocols` | มาตรฐานความปลอดภัยระดับสากล (ANSI/UL 1635 / ISO 22320) หรือบทความวิชาการด้านระบบเตือนภัยฉุกเฉิน |

---

## 2.7 การประหยัดพลังงานและการจัดการทรัพยากรฮาร์ดแวร์บนสมาร์ตโฟน (Resource & Power Optimization)

ในสถานการณ์ภัยพิบัติหรือภาวะฉุกเฉิน ทรัพยากรที่มีค่าและจำกัดที่สุดของสมาร์ตโฟนคือพลังงานไฟฟ้าจากแบตเตอรี่ เนื่องจากโครงสร้างพื้นฐานด้านพลังงานไฟฟ้ามักถูกตัดขาด ผู้ประสบภัยอาจต้องดำรงชีพและรอคอยความช่วยเหลือเป็นเวลาหลายวัน การออกแบบสถาปัตยกรรมซอฟต์แวร์ระบบความปลอดภัยจึงจำเป็นต้องคำนึงถึงประสิทธิภาพการใช้พลังงาน (Energy Efficiency) และการบริหารจัดการทรัพยากรฮาร์ดแวร์อย่างเข้มงวด หัวข้อนี้อธิบายหลักการทางวิศวกรรมที่ระบบ BANTAWAN นำมาประยุกต์ใช้ในการลดอัตราการบริโภคพลังงาน การควบคุมเซ็นเซอร์ และการป้องกันการรั่วไหลของหน่วยความจำ

---

### 2.7.1 การประหยัดพลังงานจอแสดงผลบนแผงวงจร AMOLED (AMOLED Display Power Optimization)

#### (ก) นิยามและหลักการทำงาน
จอแสดงผลบนสมาร์ตโฟนจัดเป็นฮาร์ดแวร์ที่บริโภคพลังงานสูงสุดอันดับต้น ๆ ของตัวเครื่อง (คิดเป็นร้อยละ 30 ถึง 50 ของการใช้พลังงานรวมขณะหน้าจอเปิดทำงาน) [ต้องการอ้างอิง: Power Modeling and Optimization for OLED Displays on Mobile Devices] โดยในปัจจุบันเทคโนโลยีจอแสดงผลหลักที่ใช้งานบนอุปกรณ์เคลื่อนที่แบ่งออกเป็น 2 สถาปัตยกรรมหลัก:

1. **จอแสดงผลคริสตัลเหลว (Liquid Crystal Display: LCD):** ใช้แผงไฟส่องสว่างด้านหลัง (Backlight Unit: BLU) เปล่งแสงสีขาวอยู่ตลอดเวลาทั่วทั้งหน้าจอ แล้วอาศัยการบิดตัวของผลึกเหลวเพื่อกั้นหรือปล่อยให้แสงทะลุผ่านฟิลเตอร์สี แม้ว่าหน้าจอจะแสดงภาพพื้นหลังเป็นสีดำสนิท หลอดไฟส่องหลังก็ยังคงต้องเปิดทำงานสว่างเต็มที่เพื่อเลี้ยงระบบ ส่งผลให้อัตราการสิ้นเปลืองพลังงานไฟฟ้าของจอ LCD มีค่าคงที่และอยู่ในระดับสูงตลอดเวลา ไม่ว่าจะแสดงผลโทนสีสว่างหรือโทนสีมืดก็ตาม
2. **จอแสดงผลไดโอดเปล่งแสงสารอินทรีย์เมทริกซ์แอกทิฟ (Active-Matrix OLED / AMOLED):** เม็ดพิกเซลย่อย (Sub-pixels) แต่ละเม็ดผลิตจากสารกึ่งตัวนำอินทรีย์ที่เปล่งแสงได้ด้วยตัวเองเมื่อได้รับกระแสไฟฟ้ากระตุ้น โดยไม่มีการใช้แผงไฟส่องสว่างด้านหลัง จุดเด่นสำคัญคือเมื่อพิกเซลใดต้องการแสดงผลเป็นสีดำสนิท วงจรควบคุมจะตัดการจ่ายกระแสไฟฟ้าไปยังเม็ดพิกเซลนั้นโดยสมบูรณ์ ส่งผลให้พิกเซลดับสนิทและไม่กินพลังงานไฟฟ้าจากแบตเตอรี่เลย

ด้วยคุณสมบัติดังกล่าว การบริโภคพลังงานรวมของจอ AMOLED จึงแปรผันตรงกับจำนวนพิกเซลที่สว่างและระดับความเข้มของแสงในแต่ละพิกเซล หากระบบแสดงผลส่วนติดต่อผู้ใช้ด้วยธีมสีสว่าง เม็ดพิกเซลนับล้านจะต้องส่องสว่างพร้อมกัน ทำให้สิ้นเปลืองพลังงานไฟฟ้าอย่างมาก ในทางตรงกันข้าม หากเปลี่ยนมาใช้ธีมสีมืดสนิท (Pure Black) เม็ดพิกเซลส่วนใหญ่บนหน้าจอจะถูกปิดการทำงาน คงเหลือเพียงกระแสไฟฟ้าพื้นฐานสำหรับเลี้ยงวงจรควบคุมการแสดงผล (Display Driver IC) เท่านั้น ซึ่งผลการศึกษาพบว่าสามารถลดอัตราการบริโภคพลังงานของหน้าจอลงได้ถึงร้อยละ 40 ถึง 63 ในระดับความสว่างปกติ

```mermaid
flowchart TD
    subgraph LCD_Architecture ["สถาปัตยกรรม LCD (Liquid Crystal Display)"]
        BL[หลอดไฟ Backlight ส่องสว่างตลอดเวลา\nกินกระแสไฟฟ้า 80 - 150 mA] --> LC[ชั้นผลึกเหลว Liquid Crystal\nบิดขวางแสงเพื่อสร้างสีดำ]
        LC --> ScreenLCD[หน้าจอแสดงผล\nสิ้นเปลืองพลังงานแม้ฉากหลังเป็นสีดำ]
    end

    subgraph AMOLED_Architecture ["สถาปัตยกรรม AMOLED (Active-Matrix OLED)"]
        SubRGB[ซับพิกเซลเปล่งแสงอิสระ RGB\nขับด้วยวงจร Thin-Film Transistor]
        SubRGB -->|สีดำสนิท RGB 0,0,0| OffPixel[ปิดวงจรกระแสไฟฟ้าพิกเซล\nกินกระแสไฟฟ้าเข้าใกล้ 0 mA]
        SubRGB -->|สีอื่น ๆ| LightPixel[จ่ายกระแสไฟฟ้าตามระดับความสว่าง]
        OffPixel --> ScreenOLED[หน้าจอแสดงผล\nลดการใช้พลังงานแบตเตอรี่สูงสุด 63%]
    end
```
<div align="center"><b>รูปที่ 2.22: การเปรียบเทียบสถาปัตยกรรมการใช้พลังงานระหว่างจอแสดงผล LCD และ AMOLED</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ระบบ BANTAWAN นำทฤษฎีการเปล่งแสงของจอ AMOLED มาประยุกต์ใช้ผ่านแนวทางการออกแบบส่วนต่อประสานผู้ใช้ทางยุทธวิธี (Tactical UI Engineering):
1. **จานสีมืดสนิททางยุทธวิธี (Tactical Dark Palette):** กำหนดค่าสีพื้นหลังหลักของทุกหน้าจอในระบบให้เป็นสีดำสนิทหรือเกือบสนิท เช่น `Colors.black` (`0xFF000000`), `Color(0xFF050510)`, และ `Color(0xFF0F0F23)` ในหน้าจอ `SurvivalToolsScreen`, `NearbyChatScreen`, `SosScreen`, และ `SafetyCheckScreen`
2. **การระงับการเปลี่ยนหน้าจอแบบเคลื่อนไหว (Zero-Animation Page Transition):** กำหนด `pageTransitionsTheme` ด้วย `_NoAnimationPageTransitionsBuilder()` บนทุกแพลตฟอร์ม เพื่อปิดแอนิเมชันการสไลด์หรือการเฟดข้ามหน้าจอทั้งหมด ช่วยลดรอบการเรนเดอร์ภาพของ GPU ที่อัตรา 60 ถึง 120 เฟรมต่อวินาที ช่วยรักษาประจุไฟฟ้าของแบตเตอรี่ในสถานการณ์ฉุกเฉิน

---

### 2.7.2 การบริหารจัดการพลังงานเซ็นเซอร์ (Adaptive Location Tracking & Sensor Throttling)

#### (ก) นิยามและหลักการทำงาน
เซ็นเซอร์ตรวจวัดตำแหน่งผ่านดาวเทียม (GNSS เช่น GPS) และเซ็นเซอร์เข็มทิศดิจิทัลวัดสนามแม่เหล็กโลก (Magnetometer) เป็นอุปกรณ์ต่อพ่วงที่สิ้นเปลืองกระแสไฟฟ้าสูง:
* ชิปเซ็ต GNSS กินกระแสไฟฟ้าระหว่าง 50 ถึง 150 mA ขณะค้นหาและล็อกสัญญาณดาวเทียม
* การอ่านค่าเซ็นเซอร์ความถี่สูงต่อเนื่อง (High-Frequency Event Streaming เช่น $> 50\text{ Hz}$) จะขัดจังหวะการทำงานของ CPU ส่งผลให้ CPU ไม่สามารถเข้าสู่โหมดหลับลึก (Deep Sleep State) ได้ เกิดปัญหาแบตเตอรี่หมดอย่างรวดเร็ว [ต้องการอ้างอิง: An Analysis of Power Consumption in a Smartphone]

การควบคุมพลังงานเซ็นเซอร์ใช้วิธีการปรับอัตราการสุ่มข้อมูลแบบแปรผัน (Adaptive Sensor Throttling) และการกรองระยะทางขั้นต่ำ (Distance Filtering) เพื่อจำกัดจำนวนเหตุการณ์ที่ถูกส่งขึ้นมายังแอปพลิเคชัน

```mermaid
stateDiagram-v2
    [*] --> NormalState : ระดับแบตเตอรี่ >= 15%

    state NormalState {
        direction TB
        GPS_High : GPS ความแม่นยำสูง (High Accuracy)
        GPS_Filter : ตัวกรองระยะทาง 5 เมตร (DistanceFilter = 5m)
        Compass_Active : ตรวจจับเข็มทิศเฉพาะหน้าจอที่เปิดใช้งาน
    }

    NormalState --> CriticalLowBattery : แบตเตอรี่ < 15% (DeviceHealthService)
    
    state CriticalLowBattery {
        direction TB
        Notify_Alert : แจ้งเตือนด่วนผ่าน Local Notification
        Throttle_Beacon : ชะลออัตราการกระจายสัญญาณ Beacon
        Prevent_Spam : ธงป้องกันการแจ้งเตือนซ้ำ (_hasNotifiedLowBattery)
    }

    CriticalLowBattery --> NormalState : เสียบสายชาร์จ (แบตเตอรี่ >= 15%)
```
<div align="center"><b>รูปที่ 2.23: แผนภาพสถานะการควบคุมพลังงานเซ็นเซอร์แบบปรับตัวตามระดับแบตเตอรี่ (Adaptive Sensor Throttling)</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ระบบ BANTAWAN บริหารจัดการพลังงานของเซ็นเซอร์และสถานะอุปกรณ์ผ่าน 2 โมดูลหลัก:
1. **บริการตรวจวัดสุขภาพและสถานะอุปกรณ์ (`DeviceHealthService`):**
   * ดักฟังสตรีมระดับแบตเตอรี่ผ่าน `battery_plus` แบบเรียลไทม์ เมื่อแบตเตอรี่ต่ำกว่าร้อยละ 15 (`level < 15`) ระบบจะสั่งส่งการแจ้งเตือนด่วนผ่าน `NotificationService`
   * ควบคุมการแจ้งเตือนด้วยธงบูลีน `_hasNotifiedLowBattery` เพื่อป้องกันปัญหาการแจ้งเตือนซ้ำซ้อน และรีเซ็ตเมื่อประจุกลับมาเกิน 15%
   * ดักฟังสตรีมสถานะ GPS ผ่าน `Geolocator.getServiceStatusStream()` เพื่อแจ้งเตือนหากโมดูล GPS ถูกปิด
2. **การปรับแต่งพารามิเตอร์ GPS และเข็มทิศ (`SurvivalToolsScreen`):**
   * กำหนด `accuracy: LocationAccuracy.high` (ลดทอนจาก `best` เพื่อประหยัดพลังงาน) และกำหนด `distanceFilter: 5` เมตร เพื่อให้โมดูล GPS ระงับการส่งพิกัดเมื่อผู้ประสบภัยหยุดนิ่ง ป้องกันการประมวลผลซ้ำซ้อนของ CPU
   * ตรวจสอบความพร้อมของ Magnetometer ก่อนเริ่มต้นใช้งาน หากอุปกรณ์ไม่รองรับหรือผู้ใช้ปฏิเสธสิทธิ์ ระบบจะระงับการทำงานของสตรีมทันที ไม่เปิดโพลลิงค้างไว้

---

### 2.7.3 การจัดการวงจรชีวิตหน่วยความจำและการป้องกันการรั่วไหล (Memory Lifecycle & Leak Prevention)

#### (ก) นิยามและหลักการทำงาน
Dart VM จัดการหน่วยความจำผ่านระบบจัดเก็บขยะอัตโนมัติ (Generational Garbage Collection: GC) แบ่งออกเป็น New Generation และ Old Generation [ต้องการอ้างอิง: Dart VM Memory Management and Generational Garbage Collection Specification]

ในระบบสื่อสาร Ad-hoc Mesh ความเสี่ยงสูงสุดต่อเสถียรภาพของหน่วยความจำเกิดจาก 2 สาเหตุ:
1. **การรั่วไหลของสตรีม (Unclosed Stream Subscriptions):** เมื่อเปิดรับฟังเหตุการณ์ (`StreamSubscription`) แต่ไม่ได้ยกเลิก (`cancel()`) เมื่อปิดหน้าจอ ออบเจกต์จะถูกถือครองการอ้างอิงค้างไว้ ทำให้ GC ไม่สามารถกวาดคืนพื้นที่หน่วยความจำได้ ส่งผลให้เกิด Memory Leak
2. **การเติบโตอย่างไร้ขีดจำกัดของข้อมูลในหน่วยความจำ (Unbounded Memory Collections):** ในการกระจายแพ็กเก็ตแบบ Controlled Flooding แอปพลิเคชันต้องจำรหัสข้อความที่เคยส่งต่อแล้ว หากจัดเก็บในคอลเลกชันธรรมดา ขนาดจะโตขึ้นตามจำนวนแพ็กเก็ต ($O(N)$) จนระบบปฏิบัติการ Android อาจส่งคำสั่ง Low Memory Killer (OOM Kill) บังคับปิดแอปพลิเคชัน

ทางออกทางวิศวกรรมคือการนำโครงสร้างข้อมูลแบบ **แคชจำกัดขนาดตามการเข้าถึงล่าสุด (Bounded Least Recently Used Cache: LRU Cache)** ร่วมกับ **อายุขัยของข้อมูล (Time-To-Live: TTL)** มาประยุกต์ใช้ [ต้องการอ้างอิง: Bounded Cache Eviction and Memory Safety in Mobile Wireless Networks]

```mermaid
classDiagram
    class LruMessageIdCache {
        -int _maxEntries = 1000
        -Duration _ttl = 15 นาที
        -Map~String, DateTime~ _cache
        +bool contains(String id)
        +void add(String id)
        -void _cleanExpired()
        +void clear()
    }

    class LruNonceCache {
        -int _maxEntries = 2000
        -Duration _ttl = 15 นาที
        -Map~String, DateTime~ _cache
        +bool contains(String nonce)
        +void add(String nonce)
        -void _cleanExpired()
    }

    LruMessageIdCache --> "ควบคุมเพดานหน่วยความจำ" NearbyService : ตรวจจับแพ็กเก็ตซ้ำใน Mesh
    LruNonceCache --> "ควบคุมเพดานหน่วยความจำ" CryptoMeshService : ป้องกัน Replay Attack
```
<div align="center"><b>รูปที่ 2.24: ผังคลาสของโครงสร้างข้อมูล Bounded LRU Cache สำหรับควบคุมเพดานหน่วยความจำ</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
1. **โครงสร้างข้อมูล `LruMessageIdCache` ใน `NearbyService`:** จำกัดความจุสูงสุด `_maxEntries = 1000` รายการ และตั้งค่าอายุใช้งาน `_ttl = Duration(minutes: 15)` มีการขับระเบียนที่เก่าที่สุดออกทันที (FIFO/LRU Eviction) เมื่อแตะเพดาน ทำให้หน่วยความจำมีขนาดจำกัดคงที่ ($O(1)$ Memory Bound) ตลอดเวลา
2. **โครงสร้างข้อมูล `LruNonceCache` ใน `CryptoMeshService`:** เก็บค่า Nonce ทางวิทยาการรหัสลับ กำหนดเพดานขนาด 2,000 รายการ และอายุ TTL 15 นาที
3. **การปลดปล่อยทรัพยากรสตรีมและไทเมอร์:** ทุกคลาสที่มีการสร้างสตรีม (เช่น `DeviceHealthService` และ `SurvivalToolsScreen`) มีการเรียกคำสั่งปิดสตรีม (`cancel()`) และ `dispose()` ทันทีเมื่อผู้ใช้ออกจากหน้าจอ ป้องกันการเกิด Orphan Listeners
4. **การลงทะเบียนบริการ Singleton ด้วย `ChangeNotifierProvider.value` ใน `main.dart`:** บริการแกนกลาง (`NearbyService`, `EmergencyToolService`, `DeviceHealthService`, `MapOfflineService`) ถูกสร้างเป็น Singleton Object และลงทะเบียนด้วย `.value` เพื่อป้องกันไม่ให้ Flutter Framework สั่ง `dispose()` เมื่อ Widget Tree ถูก Rebuild ช่วยรักษาการทำงานของบริการเครือข่ายและ WakeLock ให้ต่อเนื่องตลอดเวลา

---

### ตารางรายการเอกสารอ้างอิงที่ต้องสืบค้นเพิ่มเติมสำหรับหัวข้อ 2.7

<div align="center"><b>ตารางที่ 2.9: รายการเอกสารอ้างอิงทางวิชาการที่ต้องสืบค้นสำหรับหัวข้อ 2.7</b></div>

| ลำดับ | ข้อความที่ใช้อ้างอิงในเนื้อหา | คำค้น / หัวข้อสำหรับสืบค้น (Search Query) | ประเภทแหล่งข้อมูลที่แนะนำ |
|:---:|:---|:---|:---|
| **[36]** | แบบจำลองการบริโภคพลังงานของจอแสดงผล OLED และ LCD บนอุปกรณ์เคลื่อนที่ | `Power Modeling and Optimization for OLED Displays on Mobile Devices` | วารสารวิชาการด้านการประมวลผลบนมือถือ (IEEE Transactions on Mobile Computing) |
| **[37]** | การวิเคราะห์การบริโภคพลังงานของเซ็นเซอร์และโมดูลนำทาง GPS บนสมาร์ตโฟน | `An Analysis of Power Consumption in a Smartphone` | การประชุมวิชาการระบบคอมพิวเตอร์ (USENIX ATC) |
| **[38]** | สถาปัตยกรรมการจัดการหน่วยความจำและการเก็บขยะใน Dart VM | `Dart VM Memory Management and Generational Garbage Collection Specification` | เอกสารทางเทคนิค Dart SDK Overview หรือการประชุม ACM VEE |
| **[39]** | การออกแบบโครงสร้างข้อมูล Bounded LRU Cache ในระบบเครือข่ายไร้สาย | `Bounded Cache Eviction and Memory Safety in Mobile Wireless Networks` | ตำราวิศวกรรมเครือข่ายคอมพิวเตอร์ (Computer Networks by Tanenbaum) |

---

## 2.8 งานวิจัยและระบบที่เกี่ยวข้อง (Related Work & State-of-the-Art Systems)

การพัฒนาระบบสนับสนุนความปลอดภัยและการสื่อสารในภาวะฉุกเฉินได้รับความสนใจอย่างกว้างขวางทั้งในภาควิชาการและภาคอุตสาหกรรม โดยมีแนวทางการพัฒนาที่หลากหลายตั้งแต่การประยุกต์ใช้โปรโตคอลไร้สายบนสมาร์ตโฟน ไปจนถึงการประดิษฐ์อุปกรณ์ฮาร์ดแวร์คลื่นวิทยุเฉพาะทาง อย่างไรก็ดี แต่ละระบบล้วนมีสมมติฐาน ข้อได้เปรียบ และข้อจำกัดที่แตกต่างกันอย่างมีนัยสำคัญ หัวข้อนี้ทำการทบทวนวรรณกรรม วิเคราะห์เปรียบเทียบระบบที่มีอยู่ในปัจจุบัน และระบุช่องว่างงานวิจัย (Research Gaps) ที่ระบบ BANTAWAN มุ่งเน้นแก้ไข

---

### 2.8.1 ระบบสื่อสารโครงข่ายเมชบนสมาร์ตโฟน (Smartphone Mesh Communication Systems)

#### (ก) นิยามและหลักการทำงาน
ระบบสื่อสารเมชบนสมาร์ตโฟนคือซอฟต์แวร์แอปพลิเคชันที่ใช้ฮาร์ดแวร์บลูทูธและ Wi-Fi ที่มีอยู่แล้วในเครื่องสมาร์ตโฟน เพื่อสร้างเครือข่ายสื่อสารแบบกระจายศูนย์ (Decentralized Ad-hoc Network) โดยไม่ต้องพึ่งพาโครงสร้างพื้นฐานของผู้ให้บริการเครือข่ายมือถือ ระบบที่สำคัญในกลุ่มนี้ประกอบด้วย:

1. **Briar Project [ต้องการอ้างอิง: Briar Secure P2P Messaging]:**
   * แอปพลิเคชันสื่อสารไร้ศูนย์กลางแบบโอเพนซอร์ส ออกแบบมาสำหรับนักกิจกรรมและผู้สื่อข่าวที่ตกอยู่ภายใต้การสอดแนมหรือการปิดกั้นอินเทอร์เน็ต
   * สื่อสารระหว่างอุปกรณ์ในระยะใกล้ผ่านบลูทูธและ Wi-Fi ท้องถิ่น และสามารถส่งข้อมูลระยะไกลผ่าน Tor Network เมื่อมีอินเทอร์เน็ต
   * ใช้สถาปัตยกรรม Bramble Synchronization Protocol ซิงโครไนซ์ข้อมูลข้อความระหว่างโหนดที่เป็นเพื่อนกัน (Pairwise Contacts)
   * การรักษาความปลอดภัยใช้การเข้ารหัสแบบหลายชั้น (Multi-layer Onion-style Encryption) และยืนยันตัวตนแบบเห็นหน้ากันผ่านรหัสคิวอาร์
2. **Bridgefy [ต้องการอ้างอิง: Analysis of Bridgefy Mesh Messaging Vulnerabilities]:**
   * แอปพลิเคชันสื่อสารเมชเชิงพาณิชย์ (Proprietary Software) ที่ใช้ Bluetooth Low Energy (BLE) Mesh ส่งต่อข้อความแบบหลายทอด (Multi-hop Forwarding) ทั้งในโหมด Broadcast และ Direct P2P
   * ในอดีตได้รับการตรวจสอบจากนักวิจัยความปลอดภัยและพบช่องโหว่หลายประการ เช่น การเปิดเผยหมายเลขระบุตัวตนของอุปกรณ์ (Predictable Device Identifiers) ที่ทำให้ผู้โจมตีสามารถแกะรอยตำแหน่งทางกายภาพของผู้ใช้ได้ และช่องโหว่การขาดการผูกมัดผู้รับที่รัดกุม แม้ว่าจะมีการปรับปรุงในเวอร์ชันถัดมา แต่ด้วยความเป็นซอฟต์แวร์รหัสปิดทำให้ไม่สามารถตรวจสอบการทำงานได้อย่างโปร่งใส
3. **Serval Mesh (The Serval Project) [ต้องการอ้างอิง: The Serval Project: Practical Wireless Ad-Hoc Mobile Telecommunications]:**
   * โครงการวิจัยบุกเบิกด้านการสื่อสารฉุกเฉินในพื้นที่ภัยพิบัติ พัฒนาระบบ Batphone และโปรโตคอลกระจายข้อมูล Rhizome
   * รองรับการโทรศัพท์เสียงแบบเมช (Mesh VoIP Telephony) และการกระจายไฟล์/ข้อความผ่าน Wi-Fi Ad-hoc Mode (IBSS)
   * อาศัยหมายเลขโทรศัพท์เสมือน (Subscriber Identity Modular: DID) ในการกำหนดเส้นทาง

#### (ข) การนำมาประยุกต์ใช้และข้อจำกัดเชิงระบบ
เมื่อนำระบบข้างต้นมาวิเคราะห์เทียบกับบริบทการใช้งานจริงในภัยพิบัติ พบข้อจำกัดสำคัญ:
* Briar ถูกออกแบบมาสำหรับเครือข่ายเพื่อนสนิท (Contact-based Graph) ไม่เหมาะสำหรับการกระจายสัญญาณแจ้งเตือนภัยฉุกเฉินแก่ชุมชนรอบข้างในรัศมีใกล้เคียงได้อย่างอิสระโดยไม่ต้องจับคู่เป็นเพื่อนล่วงหน้า
* Bridgefy เป็นซอฟต์แวร์ปิด และระบบการส่งต่อแพ็กเก็ตแบบ BLE ล้วนมีข้อจำกัดด้านแบนด์วิดท์ (Data Throughput ต่ำกว่า 100 kbps) ไม่สามารถส่งต่อข้อมูลขนาดใหญ่ เช่น แผ่นภาพแผนที่ หรือพิกัดเส้นทางหลบภัยความละเอียดสูงได้
* Serval Mesh พึ่งพา Wi-Fi Ad-hoc Mode ซึ่งระบบปฏิบัติการ Android ยุคใหม่ (Android 8.0 ขึ้นไป) ได้ตัดการสนับสนุนในระดับเคอร์เนล ทำให้ Serval Mesh จำเป็นต้องเข้าถึงสิทธิ์ผู้ดูแลระบบสูงสุด (Root Access) จึงไม่สามารถใช้งานบนสมาร์ตโฟนทั่วไปได้

ระบบ BANTAWAN แก้ไขจุดอ่อนเหล่านี้ด้วยการเลือกใช้ **Google Nearby Connections API** ที่ทำงานภายใต้สิทธิ์ผู้ใช้มาตรฐาน ไม่ต้องการการรูทเครื่อง รองรับการสลับสถาปัตยกรรมกายภาพระหว่าง BLE และ Wi-Fi Direct แบบไฮบริดอย่างราบรื่น ทำให้ได้ทั้งระยะการค้นพบที่รวดเร็วและแบนด์วิดท์สูงสำหรับการส่งต่อแพ็กเก็ต

---

### 2.8.2 อุปกรณ์สื่อสารทางวิทยุเฉพาะกิจภายนอก (Dedicated Off-Grid Hardware Radios)

#### (ก) นิยามและหลักการทำงาน
อีกแนวทางหนึ่งคือการใช้อุปกรณ์ฮาร์ดแวร์ภายนอกที่บรรจุชิปเซ็ตวิทยุเฉพาะทางเพื่อสื่อสารระยะไกลโดยไม่ต้องมีสัญญาณโทรศัพท์:

1. **goTenna Mesh [ต้องการอ้างอิง: Aspen Grove Mesh Networking Protocol Whitepaper]:**
   * อุปกรณ์แปลงสัญญาณพกพาที่ใช้คลื่นวิทยุย่าน UHF 900 MHz ISM Band กำลังส่ง 1 วัตต์
   * สื่อสารกับสมาร์ตโฟนผ่านบลูทูธ (Bluetooth Tethering) และใช้อัลกอริทึม Aspen Grove Mesh Protocol
   * มีระยะการส่งข้อมูล 1 ถึง 5 กิโลเมตรในแนวสายตา (Line-of-Sight) และขยายระยะทางผ่านโหนดทวนสัญญาณได้สูงสุด 6 ทอด
2. **Meshtastic (LoRa Mesh Network) [ต้องการอ้างอิง: Meshtastic Open Source Off-Grid Decentralized Communication]:**
   * โครงการโอเพนซอร์สที่ใช้เทคโนโลยีการกล้ำสัญญาณวิทยุระยะไกลแบบ LoRa (ย่านความถี่ 433 MHz, 868 MHz หรือ 915 MHz)
   * ทำงานบนไมโครคอนโทรลเลอร์ขนาดเล็ก เช่น ESP32 หรือ Nordic nRF52 ร่วมกับโมดูลรับส่งวิทยุ Semtech SX1262
   * ส่งแพ็กเก็ตข้อความและพิกัด GPS ได้ระยะทางไกล (10 ถึง 50 กิโลเมตรในพื้นที่โล่ง) ด้วยกำลังส่งต่ำมาก ผ่านการกระจายสัญญาณแบบ Flood Routing

#### (ข) การนำมาประยุกต์ใช้และข้อจำกัดเชิงระบบ
แม้ว่า goTenna และ Meshtastic จะมีความโดดเด่นในด้านระยะทางของคลื่นวิทยุ แต่มีข้อจำกัดสำคัญ:
1. **อุปสรรคด้านฮาร์ดแวร์ภายนอก (Hardware Barrier):** ประชาชนทั่วไปร้อยละ 99 ไม่ได้พกพาอุปกรณ์วิทยุ goTenna หรือบอร์ด Meshtastic ติดตัวในชีวิตประจำวัน หากเกิดภัยพิบัติฉับพลัน ระบบที่ต้องพึ่งพาฮาร์ดแวร์ภายนอกจะไม่สามารถใช้งานได้ทันท่วงที
2. **คอขวดด้านแบนด์วิดท์อย่างรุนแรงของ LoRa (Severe Bandwidth Bottleneck):** เทคโนโลยี LoRa มีอัตราการรับส่งข้อมูลเพียงไม่กี่ร้อยบิตถึงไม่กี่กิโลบิตต่อวินาที ($0.3 - 5.4\text{ kbps}$) ทำให้ Meshtastic ส่งได้เพียงข้อความสั้นและพิกัดตัวเลขเท่านั้น ไม่สามารถรับส่งฐานข้อมูลสารสนเทศ แผนที่ หรือไฟล์เสียงได้
3. **ต้นทุนทางเศรษฐกิจ:** อุปกรณ์อย่าง goTenna Mesh มีราคาสูง ทำให้เป็นไปไม่ได้ในทางปฏิบัติที่จะแจกจ่ายให้แก่ประชาชนในพื้นที่เสี่ยงภัยได้อย่างทั่วถึง

ระบบ BANTAWAN ยึดถือหลักการ **สถาปัตยกรรมไร้การพึ่งพาฮาร์ดแวร์เพิ่มเติม (Zero-Additional-Hardware Architecture)** เพื่อให้สมาร์ตโฟนทุกเครื่องที่ประชาชนมีอยู่ในมือสามารถทำหน้าที่เป็นโหนดสื่อสารและเครื่องมือกู้ภัยได้ทันที

---

### 2.8.3 ตารางเปรียบเทียบคุณสมบัติเชิงเทคนิค (Comparative Feature Matrix)

เพื่อแสดงให้เห็นถึงจุดยืนทางเทคโนโลยีและสมรรถนะของระบบ BANTAWAN เมื่อเปรียบเทียบกับงานวิจัยและผลิตภัณฑ์ชั้นนำในระดับสากล ตารางที่ 2.10 สรุปคุณสมบัติทางเทคนิคเชิงเปรียบเทียบ:

<div align="center"><b>ตารางที่ 2.10: การเปรียบเทียบคุณสมบัติเชิงเทคนิคระหว่างระบบ BANTAWAN และระบบสื่อสารเฉพาะกิจชั้นนำ</b></div>

| คุณสมบัติเชิงเทคนิค | BANTAWAN (โครงงานนี้) | Briar Project [40] | Bridgefy [41] | Serval Mesh [42] | goTenna Mesh [43] | Meshtastic [44] |
|:---|:---:|:---:|:---:|:---:|:---:|:---:|
| **1. ข้อกำหนดฮาร์ดแวร์เพิ่มเติม** | **ไม่ต้องมี (Zero Hardware)** | ไม่ต้องมี | ไม่ต้องมี | ไม่ต้องมี | ต้องมีฮาร์ดแวร์ goTenna | ต้องมีบอร์ด LoRa |
| **2. สิทธิ์การทำงานบน Android** | **สิทธิ์ผู้ใช้ทั่วไป (No Root)** | สิทธิ์ทั่วไป | สิทธิ์ทั่วไป | **ต้องรูทเครื่อง (Rooted)** | สิทธิ์ทั่วไป | สิทธิ์ทั่วไป |
| **3. เทคโนโลยีเชื่อมต่อไร้สาย** | **BLE + Wi-Fi Direct (Nearby)** | BLE + Wi-Fi + Tor | BLE Mesh | Wi-Fi Ad-hoc (IBSS) | UHF Radio (900 MHz) | LoRa (433/868/915 MHz) |
| **4. อัตราส่งผ่านข้อมูล (Throughput)** | **สูง (1 – 20 Mbps)** | ปานกลาง (< 1 Mbps) | ต่ำ (< 100 kbps) | สูง (5 – 54 Mbps) | ต่ำมาก (< 10 kbps) | ต่ำยิ่งยวด (0.3 – 5.4 kbps) |
| **5. โทโพโลยีการส่งต่อข้อมูล** | **P2P Cluster Multi-hop + RPRT** | Pairwise Sync | Flooding Mesh | Rhizome Store-Forward | Aspen Grove Mesh | Flood Routing |
| **6. กลไกความมั่นคงปลอดภัย** | **Ephemeral-Static ECDH + CTR + HMAC** | Bramble Encrypted | AES-CBC (Closed-source) | Curve25519 + Salsa20 | Custom Encryption | AES-128 / AES-256 |
| **7. การยืนยันความถูกต้องข้อความ** | **Encrypt-then-MAC (AAD Binding)** | Bramble Auth | ไม่สมบูรณ์ในอดีต | มีระบบเซ็นชื่อดิจิทัล | มีระบบเซ็นชื่อ | มี Hash Checksum |
| **8. รองรับ Data Mule (DTN)** | **รองรับ (Store-Carry-Forward)** | รองรับ | ไม่รองรับ | รองรับ (Rhizome) | ไม่รองรับ | รองรับเฉพาะข้อความสั้น |
| **9. ระบบแผนที่ออฟไลน์** | **มีในตัว (OSM Raster Tiles + Cache)** | ไม่มี | ไม่มี | ไม่มี | มีเฉพาะในแอปพลิเคชัน | มีเฉพาะพิกัดจุดเดี่ยว |
| **10. เครื่องมือเอาชีวิตรอด/การแพทย์** | **มีครบ (CPR, Morse, AQI, Tools)** | ไม่มี | ไม่มี | มีเฉพาะ VoIP | ไม่มี | ไม่มี |
| **11. รูปแบบซอร์สโค้ดและสัญญาอนุญาต** | **โอเพนซอร์ส (Open Source)** | โอเพนซอร์ส (GPLv3) | ซอฟต์แวร์ปิด (Proprietary) | โอเพนซอร์ส (GPLv3) | ซอฟต์แวร์ปิด | โอเพนซอร์ส (GPLv3) |

```mermaid
quadrantChart
    title แผนภาพเปรียบเทียบความพร้อมใช้งานทันที (Accessibility) กับขีดความสามารถการบูรณาการระบบ (Capability)
    x-axis "ต้องพึ่งพาฮาร์ดแวร์ภายนอก (High Hardware Barrier)" --> "พร้อมใช้งานบนสมาร์ตโฟนทั่วไป (Zero Hardware Barrier)"
    y-axis "ฟังก์ชันจำกัดเฉพาะข้อความสั้น (Text-Only)" --> "บูรณาการครบวงจร (Mesh + Offline GIS + Emergency Tools)"
    quadrant-1 "ผู้นำด้านการบูรณาการไร้ข้อผูกมัดฮาร์ดแวร์"
    quadrant-2 "ระบบเฉพาะทางฮาร์ดแวร์สูง"
    quadrant-3 "ระบบวิทยุส่งข้อความสั้นเฉพาะทาง"
    quadrant-4 "แอปพลิเคชันสื่อสารทั่วไป"
    "BANTAWAN (โครงงานนี้)": [0.88, 0.92]
    "Briar Project": [0.85, 0.40]
    "Bridgefy": [0.80, 0.30]
    "Serval Mesh (Requires Root)": [0.55, 0.35]
    "Meshtastic (LoRa)": [0.25, 0.28]
    "goTenna Mesh": [0.20, 0.32]
```
<div align="center"><b>รูปที่ 2.25: แผนภาพเปรียบเทียบความพร้อมใช้งานทันที (Accessibility) กับขีดความสามารถการบูรณาการระบบ (Capability)</b></div>

---

### 2.8.4 ช่องว่างงานวิจัยและข้อเสนอเชิงนวัตกรรมของโครงงาน (Research Gaps & Project Contributions)

จากการวิเคราะห์ระบบที่เกี่ยวข้อง สามารถระบุช่องว่างทางเทคโนโลยีและงานวิจัยที่สำคัญได้ 3 ประการ:

#### 1. ช่องว่างที่ 1: อุปสรรคของข้อกำหนดฮาร์ดแวร์กับการเข้าถึงในภาวะภัยพิบัติฉับพลัน (Hardware Dependency vs. Disaster Accessibility)
* **ช่องว่าง:** อุปกรณ์วิทยุอย่าง goTenna และ Meshtastic มีระยะส่งที่ดีแต่มีอุปสรรคด้านการเข้าถึงสูง (Hardware Cost and Availability Barrier) ทำให้ประชาชนส่วนใหญ่ไม่สามารถเข้าถึงอุปกรณ์เหล่านี้ได้ในสถานการณ์จริง ส่วนงานวิจัยด้าน Ad-hoc Wi-Fi จำนวนมากยังคงติดข้อจำกัดเรื่องการต้องการสิทธิ์ Root บน Android
* **ข้อเสนอเชิงนวัตกรรมของ BANTAWAN:** ออกแบบระบบบนสถาปัตยกรรม Zero-Hardware Dependency ที่ใช้ Google Nearby Connections API บริหารจัดการการเชื่อมต่อ BLE และ Wi-Fi Direct แบบไฮบริดภายใต้สิทธิ์ผู้ใช้มาตรฐาน ทำให้สมาร์ตโฟน Android ทั่วไปสามารถเป็นโหนดกระจายสัญญาณฉุกเฉินได้ทันทีโดยไม่ต้องดัดแปลงระบบ

#### 2. ช่องว่างที่ 2: ความแปลกแยกของระบบสื่อสารกับสารสนเทศภูมิศาสตร์และการกู้ชีพ (Isolation of Communication Layer from Tactical Survival Context)
* **ช่องว่าง:** แอปพลิเคชันสื่อสารออฟไลน์ส่วนใหญ่วางตำแหน่งตนเองเป็นเพียงแอปพลิเคชันแชท โดยละเลยความต้องการเชิงพื้นที่ของผู้ประสบภัย (ศูนย์อพยพอยู่ที่ไหน? เส้นทางใดปลอดภัย?) รวมถึงคำแนะนำทางการแพทย์เพื่อรักษาชีวิต (การกดหน้าอกทำ CPR อย่างถูกต้อง) การสลับแอปพลิเคชันไปมาสร้างภาระทางปัญญาและสิ้นเปลืองแบตเตอรี่
* **ข้อเสนอเชิงนวัตกรรมของ BANTAWAN:** บูรณาการสถาปัตยกรรมแบบองค์รวมทางยุทธวิธี (All-in-One Tactical Architecture) ที่ผนวกรวมระบบส่งข้อความเมช เข้ากับระบบแผนที่กระเบื้องราสเตอร์ออฟไลน์ OpenStreetMap, ระบบนำทางเข็มทิศความแม่นยำสูง, ระบบเครื่องเคาะจังหวะ CPR มาตรฐานสากล, และระบบส่งสัญญาณรหัสมอร์ส SOS ไว้ภายใต้แอปพลิเคชันเดียว

#### 3. ช่องว่างที่ 3: ความท้าทายด้านความมั่นคงปลอดภัยบนเครือข่ายเมชแบบไร้โครงสร้างพื้นฐาน (Zero-Trust Security in Zero-Infrastructure Environments)
* **ช่องว่าง:** การสื่อสาร Ad-hoc Mesh บนสมาร์ตโฟนมักเผชิญทางสองแพร่ง: หากไม่เข้ารหัสข้อมูลจะถูกดักรับได้ง่าย หากใช้กุญแจสมมาตรร่วมกันทั้งกลุ่มจะไม่สามารถป้องกันโหนดประสงค์ร้ายภายในเครือข่ายได้ ในขณะที่การใช้ระบบ PKI แบบดั้งเดิมก็ไม่สามารถทำได้ในพื้นที่ที่ตัดขาดจากอินเทอร์เน็ต
* **ข้อเสนอเชิงนวัตกรรมของ BANTAWAN:** พัฒนาสถาปัตยกรรมความมั่นคงปลอดภัยแบบกระจายศูนย์บนวิทยาการรหัสลับเส้นโค้งวงรี Curve25519:
  * ใช้ **Ephemeral-Static ECDH** ผสานกับการสร้างกุญแจย่อยแบบคู่ด้วย HKDF-SHA256
  * ใช้กลไก **Generic Encrypt-then-MAC (AES-256-CTR + HMAC-SHA256)** ผูกมัดข้อมูลส่วนหัว (Full AAD Binding) ป้องกันการโจมตีแบบ Replay Attack และสลับผู้รับ
  * เสริมด้วยกลไก **Out-of-band QR Verification** เพื่อให้ผู้ใช้สามารถตรวจสอบความถูกต้องของกุญแจสาธารณะของผู้รับได้ด้วยตนเองอย่างโปร่งใส

---

### ตารางรายการเอกสารอ้างอิงที่ต้องสืบค้นเพิ่มเติมสำหรับหัวข้อ 2.8

<div align="center"><b>ตารางที่ 2.11: รายการเอกสารอ้างอิงทางวิชาการที่ต้องสืบค้นสำหรับหัวข้อ 2.8</b></div>

| ลำดับ | ข้อความที่ใช้อ้างอิงในเนื้อหา | คำค้น / หัวข้อสำหรับสืบค้น (Search Query) | ประเภทแหล่งข้อมูลที่แนะนำ |
|:---:|:---|:---|:---|
| **[40]** | สถาปัตยกรรมการสื่อสารไร้ศูนย์กลาง Bramble Protocol และแบบจำลองความปลอดภัยของ Briar | `Briar Secure P2P Messaging for Activists and Journalists` | เอกสารข้อกำหนดทางเทคนิค Briar Project |
| **[41]** | การวิเคราะห์ช่องโหว่ความปลอดภัย การแกะรอยอุปกรณ์ และข้อจำกัดด้านการพิสูจน์ตัวตนใน Bridgefy | `Analysis of Bridgefy Mesh Messaging Vulnerabilities USENIX Security` | การประชุมวิชาการความมั่นคงปลอดภัยไซเบอร์ (USENIX Security Symposium) |
| **[42]** | สถาปัตยกรรมเครือข่ายไร้สายเฉพาะกิจ Serval Rhizome และการสื่อสารฉุกเฉินระดับชุมชน | `The Serval Project: Practical Wireless Ad-Hoc Mobile Telecommunications` | การประชุมวิชาการ IEEE Global Humanitarian Technology Conference |
| **[43]** | การทำงานของโหนดทวนสัญญาณวิทยุ UHF และสถาปัตยกรรมตาข่าย goTenna Mesh | `Aspen Grove Mesh Networking Protocol Whitepaper goTenna` | เอกสารทางเทคนิค goTenna Technical Publications |
| **[44]** | การทำงานของโครงข่ายวิทยุ LoRa Mesh อัตราการส่งข้อมูลต่ำ และข้อจำกัดด้านแบนด์วิดท์ | `Meshtastic Open Source Off-Grid Decentralized Communication` | เอกสารคู่มือสถาปัตยกรรม Meshtastic Documentation |
| **[45]** | สถาปัตยกรรมเครือข่ายทนทานต่อการดีเลย์ (DTN) และการส่งต่อแบบ Store-Carry-and-Forward | `A Delay-Tolerant Network Architecture for Challenged Internets SIGCOMM` | การประชุมวิชาการระดับนานาชาติ ACM SIGCOMM |

---

## 2.9 สรุปบทที่ 2 (Chapter Summary)

บทที่ 2 ได้นำเสนอการทบทวนวรรณกรรม กรอบแนวคิดทางทฤษฎี และหลักการทางวิศวกรรมคอมพิวเตอร์ที่เกี่ยวข้อง ซึ่งเป็นรากฐานสำคัญในการออกแบบและพัฒนาระบบสนับสนุนความปลอดภัยส่วนบุคคลบนสมาร์ตโฟน (BANTAWAN) การทำความเข้าใจในคุณลักษณะเฉพาะของสถานการณ์ภัยพิบัติทำให้เห็นได้อย่างชัดเจนว่า การพัฒนาแอปพลิเคชันสำหรับภาวะฉุกเฉินต้องอาศัยการบูรณาการวิทยาการหลากหลายสาขา ทั้งระบบเครือข่ายไร้สายเฉพาะกิจ วิทยาการรหัสลับแบบกระจายศูนย์ ระบบสารสนเทศภูมิศาสตร์ออฟไลน์ การแพทย์ฉุกเฉิน และวิศวกรรมการประหยัดพลังงานระดับฮาร์ดแวร์

เพื่อสังเคราะห์ความเชื่อมโยงระหว่างความท้าทายในสภาวะวิกฤตกับแนวทางวิศวกรรมที่ระบบ BANTAWAN ได้รับการออกแบบขึ้น ตารางที่ 2.12 สรุปความสัมพันธ์ระหว่างปัญหา กรอบทฤษฎี และการนำมาสร้างเป็นนวัตกรรมซอฟต์แวร์ในโครงงาน:

<div align="center"><b>ตารางที่ 2.12: การสังเคราะห์ความท้าทายในภาวะภัยพิบัติ สู่แนวทางวิศวกรรมและการแก้ปัญหาในระบบ BANTAWAN</b></div>

| ความท้าทายในภาวะวิกฤต (Crisis Challenges) | กรอบแนวคิดทางทฤษฎี (Theoretical Framework) | การนำมาประยุกต์ใช้ในระบบ BANTAWAN (Engineered Implementation) | หัวข้อย่อยที่เกี่ยวข้อง |
|:---|:---|:---|:---:|
| **1. โครงสร้างพื้นฐานโทรคมนาคมล่มสลาย**<br>(Cellular & Internet Blackout) | ทฤษฎีเครือข่ายไร้สายเฉพาะกิจ (MANET), ทฤษฎีการลดทอนสัญญาณในอวกาศเสรี (FSPL), และเครือข่ายทนทานต่อการดีเลย์ (DTN) | ใช้งาน Google Nearby Connections บนสถาปัตยกรรม `P2P_CLUSTER` ไฮบริด BLE และ Wi-Fi Direct, อัลกอริทึม Multi-hop Controlled Flooding พร้อม Dynamic Hop Count และ RPRT ย้อนรอยส่ง ACK, เสริมด้วยโมเดล Asynchronous Data Mule (Store-Carry-and-Forward) | หัวข้อ 2.3 |
| **2. ความเสี่ยงด้านความมั่นคงปลอดภัยบนเครือข่ายเปิด**<br>(Eavesdropping, Tampering, Replay) | วิทยาการรหัสลับเส้นโค้งวงรี (ECC Curve25519), การแลกเปลี่ยนกุญแจ Ephemeral-Static ECDH, และสถาปัตยกรรม Generic Encrypt-then-MAC | ผูกมัดข้อมูลส่วนหัว (Full AAD Binding) บน AES-256-CTR ร่วมกับ HMAC-SHA256, แคชตรวจจับ Replay Attack (LRU Nonce), จัดเก็บกุญแจลับบน Android Keystore/TEE, และยืนยันตัวตนผ่าน Out-of-band QR Fingerprint | หัวข้อ 2.4 |
| **3. การควบคุมกระบวนการทำงานเบื้องหลังของ Android**<br>(Doze Mode & App Standby Restrictions) | สถาปัตยกรรม Android OS, Linux Kernel Power Management, และระบบ Background Services | ยกระดับการประมวลผลเป็น Foreground Service พร้อมป้ายแจ้งเตือนถาวร, ถือครอง `PARTIAL_WAKE_LOCK` ในจังหวะวิกฤต, และจัดการสิทธิ์เครือข่ายระยะใกล้ตามมาตรฐาน Android ยุคใหม่ | หัวข้อ 2.2 |
| **4. การตัดขาดจากแผนที่และระบบนำทางออนไลน์**<br>(Cloud GIS & Map Tiles Unavailable) | ระบบพิกัดกระเบื้องแผนที่ Slippy Map (EPSG:3857), สูตรตรีโกณมิติทรงกลม Haversine, และการเข้ารหัสเส้นทาง Polyline | ดาวน์โหลดกระเบื้องแผนที่ราสเตอร์ PNG ของ OpenStreetMap ล่วงหน้าตามขอบเขต Bounding Box จัดเก็บลงไดเรกทอรีเครื่อง (`map_tiles/{z}/{x}/{y}.png`), นำทางออฟไลน์ด้วย Haversine Distance และ Initial Bearing, บันทึกรอยทางเดิน GPS | หัวข้อ 2.5 |
| **5. ภาวะหัวใจหยุดเต้นและการติดค้างในที่มืด**<br>(Cardiac Arrest & Entrapment) | แนวทางเวชปฏิบัติการกู้ชีพสากล AHA/ERC 2025, รหัสมอร์สสากล ITU-R M.1677-1, และดัชนีคุณภาพอากาศ AQI | ระบบเครื่องเคาะจังหวะ CPR Metronome 110 bpm ผสานคลื่นเสียงและระบบสั่น Haptic Feedback, ไฟฉายกระพริบสัญญาณ Morse SOS, เสียงไซเรนความถี่สูงสำหรับบีคอนนำทางทีมค้นหาและกู้ภัย (SAR), ระบบแจ้งเตือนสภาพอากาศและฝุ่น PM2.5 | หัวข้อ 2.6 |
| **6. แบตเตอรี่และหน่วยความจำของเครื่องมีจำกัด**<br>(Severe Power & Memory Constraints) | ฟิสิกส์การเปล่งแสงของจอ AMOLED, การควบคุมเซ็นเซอร์แบบแปรผัน, และโครงสร้างข้อมูล Bounded LRU Cache | จานสีมืดสนิท Tactical Dark Palette ลดการใช้พลังงานจอภาพเมื่อแสดงผลสีดำสนิท, ปิดแอนิเมชันสลับหน้าจอ, Adaptive GPS Throttling (`distanceFilter: 5m`), มอนิเตอร์แบตเตอรี่ใน `DeviceHealthService`, และแคชจำกัดหน่วยความจำ `LruMessageIdCache` (1,000 รายการ) | หัวข้อ 2.7 |
| **7. ข้อจำกัดด้านการเข้าถึงฮาร์ดแวร์พิเศษ**<br>(Mass Accessibility Barrier) | การประเมินระบบที่เกี่ยวข้อง (Briar, Bridgefy, Serval, goTenna, Meshtastic) และการวิเคราะห์ช่องว่างงานวิจัย | สถาปัตยกรรม Zero-Additional-Hardware บน Android มาตรฐาน ไม่ต้องรูทเครื่อง พัฒนาด้วย Flutter บนโมเดล Feature-First ผสานการจัดการสถานะ Provider ทำให้ทำงานได้บนสมาร์ตโฟนหลากหลายระดับ | หัวข้อ 2.1, 2.8 |

องค์ความรู้ทั้งหมดที่ได้สังเคราะห์ไว้ในบทที่ 2 นี้ จะถูกนำไปใช้เป็นข้อกำหนดทางวิศวกรรม (Engineering Specifications) และพิมพ์เขียวในการออกแบบสถาปัตยกรรมระบบจริง ซึ่งจะกล่าวถึงในรายละเอียดเชิงปฏิบัติการและระเบียบวิธีวิจัยใน **บทที่ 3: วิธีการดำเนินงานและการออกแบบสถาปัตยกรรมระบบ (Methodology & System Architecture Design)** ต่อไป

---
