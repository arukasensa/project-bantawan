# บทที่ 2 ทฤษฎีและงานวิจัยที่เกี่ยวข้อง
## 2.5 ระบบสารสนเทศภูมิศาสตร์และการคำนวณตำแหน่งออฟไลน์ (Geographic Information Systems & Routing)

ในสถานการณ์ภัยพิบัติฉุกเฉิน การระบุตำแหน่งทางภูมิศาสตร์ของผู้ประสบภัยและการค้นหาเส้นทางไปยังจุดปลอดภัยหรือสถานพยาบาลที่ใกล้ที่สุดถือเป็นภารกิจระดับวิกฤติต่อการรอดชีวิต ทว่าเมื่อโครงข่ายอินเทอร์เน็ตล่มสลาย บริการแผนที่ออนไลน์กระแสหลัก (เช่น Google Maps หรือ Apple Maps) จะไม่สามารถดึงข้อมูลแผ่นภาพหรือประมวลผลการนำทางได้ ระบบ BANTAWAN จึงต้องออกแบบสถาปัตยกรรมระบบสารสนเทศภูมิศาสตร์ (Geographic Information Systems: GIS) ที่สามารถปฏิบัติการได้แบบไฮบริด โดยพึ่งพาการประมวลผลทางคณิตศาสตร์ภายในเครื่องสมาร์ตโฟน (Client-Side Computation) และการจัดเก็บฐานข้อมูลแผนที่แบบออฟไลน์เป็นแกนหลัก

---

### 2.5.1 แบบจำลองข้อมูลภูมิศาสตร์ OpenStreetMap (OSM Data Primitives)

#### (ก) นิยามและหลักการทำงาน
OpenStreetMap (OSM) เป็นโครงการความร่วมมือระดับนานาชาติในการสร้างฐานข้อมูลสารสนเทศภูมิศาสตร์แบบเปิด (Crowdsourced Open Geospatial Data) ภายใต้สัญญาอนุญาต Open Database License (ODbL) [ต้องการอ้างอิง: OpenStreetMap data model and geospatial crowdsourcing architecture] โครงสร้างข้อมูลเชิงพื้นที่ของ OSM ไม่ได้จัดเก็บเป็นรูปภาพ แต่ถูกจำแนกออกเป็นองค์ประกอบพื้นฐาน 3 ชนิด (Data Primitives):

1. **โหนด (Node):**
   * เป็นจุดพิกัดทางภูมิศาสตร์จุดเดียวบนพื้นผิวโลก ระบุด้วยค่าละติจูด (Latitude: $\phi$) และลองจิจูด (Longitude: $\lambda$) บนทรงรีมาตรฐาน WGS84
   * ใช้แทนตำแหน่งของสถานที่เฉพาะจุด เช่น เสาไฟ, หัวจ่ายดับเพลิง, หรือจุดที่ตั้งของสถานพยาบาลและคลินิก
2. **ทางหรือเส้น (Way):**
   * เป็นการเชื่อมโยงของรายการโหนดตั้งแต่ 2 ถึง 2,000 จุดเข้าด้วยกันเป็นเส้นโพลีไลน์ (Polyline)
   * *Open Way (เส้นเปิด):* ใช้แทนถนน, ทางเดินเท้า, แม่น้ำ, หรือแนวสายส่งไฟฟ้า
   * *Closed Way (เส้นปิด/รูปหลายเหลี่ยม):* โหนดแรกและโหนดสุดท้ายเป็นจุดเดียวกัน ใช้แทนขอบเขตอาคารโรงพยาบาล, ทะเลสาบ, หรือสวนสาธารณะ
3. **ความสัมพันธ์ (Relation):**
   * โครงสร้างข้อมูลที่ใช้จัดกลุ่มและสร้างความสัมพันธ์ระหว่าง Nodes, Ways, หรือ Relations อื่นๆ เข้าด้วยกัน เพื่ออธิบายพื้นที่ภูมิศาสตร์ที่ซับซ้อน เช่น เส้นทางรถประจำทาง, เขตการปกครอง, หรือกลุ่มอาคารโรงพยาบาลที่มีหลายตึก
4. **แท็กระบุคุณลักษณะ (Tags):**
   ข้อมูลเมทาดาทาในรูปแบบคู่คีย์-ค่า (`Key=Value`) ที่ผูกติดอยู่กับแต่ละ Primitive เพื่อระบุประเภททางกายภาพ เช่น `amenity=hospital` (โรงพยาบาล), `emergency=yes` (มีแผนกฉุกเฉิน), หรือ `highway=primary` (ถนนสายหลัก)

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
<div align="center"><b>รูปที่ 2.18: โครงสร้างแบบจำลองข้อมูลเชิงพื้นที่ของ OpenStreetMap (Node, Way, และ Tag)</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในระบบ BANTAWAN ข้อมูลโครงสร้าง OSM ถูกนำมาใช้งานผ่านโมดูลคัดกรองข้อมูลสถานพยาบาลใน [lib/providers/map_provider.dart](file:///f:/flutter1/flutter1/lib/providers/map_provider.dart):
* ระบบทำการสืบค้นข้อมูลสถานพยาบาลผ่าน Overpass API โดยส่งคำสั่งสอบถามภาษา Overpass QL เพื่อดึงเฉพาะ Nodes และ Ways ที่มีแท็ก `amenity=hospital`, `amenity=clinic`, หรือ `amenity=pharmacy` ภายในรัศมีพิกัดของผู้ประสบภัย
* มีการกรองข้อมูลด้วยตรรกะ [medical_facility_classifier_test.dart](file:///f:/flutter1/flutter1/test/medical_facility_classifier_test.dart) เพื่อคัดแยกสถานที่ที่ไม่เกี่ยวข้อง (เช่น ร้านสะดวกซื้อหรือลานจอดรถหน้าโรงพยาบาล) ออกจากรายการ เพื่อให้ผู้ใช้ได้รับเฉพาะพิกัดสถานพยาบาลจริงในภาวะฉุกเฉิน

---

### 2.5.2 โครงสร้างระบบพิกัดกระเบื้องแผนที่ (Slippy Map Tile Coordinate System & EPSG:3857)

#### (ก) นิยามและหลักการทำงาน
การแสดงผลแผนที่บนหน้าจอสมาร์ตโฟนไม่สามารถโหลดข้อมูลแผนที่โลกทั้งใบขึ้นมาประมวลผลพร้อมกันได้ จึงต้องอาศัยสถาปัตยกรรม **กระเบื้องแผนที่ทรงสี่เหลี่ยมจัตุรัส (Tiled Web Map หรือ Slippy Map)** ซึ่งพัฒนาขึ้นตามมาตรฐานเส้นโครงแผนที่เว็บเมอร์เคเตอร์ (Web Mercator Projection: EPSG:3857) [ต้องการอ้างอิง: Slippy map tile coordinate system and Web Mercator projection EPSG 3857]

หลักการสำคัญของระบบ Slippy Map ประกอบด้วย:
1. **การฉายภาพแบบทรงกระบอกคอนฟอร์มัล (Conformal Cylindrical Projection):** แปลงพิกัดทรงกลมโลก (ละติจูด $\phi \in [-85.0511^\circ, 85.0511^\circ]$ และลองจิจูด $\lambda \in [-180^\circ, 180^\circ]$) ให้เป็นพื้นผิวสี่เหลี่ยมจัตุรัสแบนราบ โดยตัดละติจูดขั้วโลกเหนือและใต้ที่พิกัด $\approx \pm 85.0511^\circ$ ทิ้งเพื่อรักษาอัตราส่วนรูปร่างสี่เหลี่ยมจัตุรัส $1:1$
2. **ระดับการซูมและการแตกสาขาแบบควอดทรี (Zoom Levels & Quadtree Hierarchy):**
   * ที่ระดับการซูม $z = 0$: แผนที่โลกทั้งใบจะถูกแทนด้วยแผ่นภาพกระเบื้องขนาด $256 \times 256\text{ พิกเซล}$ เพียงแผ่นเดียว ($1 \times 1$)
   * เมื่อระดับการซูมเพิ่มขึ้น 1 ขั้น ($z \rightarrow z+1$): แผ่นภาพกระเบื้องแต่ละแผ่นจะถูกแบ่งออกเป็น 4 แผ่นย่อย ทำให้จำนวนแผ่นกระเบื้องทั้งหมดของโลกที่ระดับซูม $z$ มีค่าเท่ากับ:
     $$N_{\text{tiles}}(z) = 4^z = 2^z \times 2^z$$
   * พิกัดของแผ่นภาพจะถูกระบุด้วยทูเพิล 3 ตัวแปร $(x, y, z)$ โดยที่ $x, y \in [0, 2^z - 1]$

```mermaid
flowchart TD
    Zoom0["Zoom 0: โลกทั้งใบ (1 กระเบื้อง: 4^0)"]
    Zoom1["Zoom 1: ซูมเข้า 2x (4 กระเบื้อง: 4^1)"]
    Zoom2["Zoom 2: ซูมเข้า 4x (16 กระเบื้อง: 4^2)"]
    ZoomN["Zoom z: ระดับยุทธวิธี (4^z กระเบื้อง)\nพิกัดระบุด้วย (X, Y, Z) ขนาด 256x256 พิกเซล"]

    Zoom0 --> Zoom1 --> Zoom2 --> ZoomN
```
<div align="center"><b>รูปที่ 2.18: ลำดับชั้นแบบควอดทรีของระบบกระเบื้องแผนที่ Slippy Map ตามระดับการซูม (Zoom Levels)</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในระบบ BANTAWAN คอมโพเนนต์ `FlutterMap` ใน [lib/features/map/screens/map_screen.dart](file:///f:/flutter1/flutter1/lib/features/map/screens/map_screen.dart) และ [lib/features/map/services/map_offline_service.dart](file:///f:/flutter1/flutter1/lib/features/map/services/map_offline_service.dart) ใช้ระบบพิกัด Slippy Map ในการเรนเดอร์ภาพ:
* **การโหลดแผ่นภาพออนไลน์:** เรียกดึงกระเบื้องแผ่นภาพจากเซิร์ฟเวอร์มาตรฐาน `https://tile.openstreetmap.org/{z}/{x}/{y}.png`
* **การจัดเก็บแคชออฟไลน์ (Offline Tile Provider):** เมื่อมีการเลื่อนดูแผนที่ แผ่นกระเบื้องจะถูกบันทึกลงในหน่วยความจำถาวรของสมาร์ตโฟนผ่าน `OfflineFallbackTileProvider` เพื่อให้เมื่อตัดการเชื่อมต่ออินเทอร์เน็ต ผู้ใช้ยังคงสามารถเลื่อนและซูมดูแผนที่รอบจุดปลอดภัยในรัศมีที่เคยแคชไว้ได้

---

### 2.5.3 การสืบค้นและแปลงพิกัดสถานที่แบบไฮบริด (Hybrid Geocoding)

#### (ก) นิยามและหลักการทำงาน
การแปลงพิกัดทางภูมิศาสตร์ (Geocoding) คือกระบวนการแปลงข้อความชื่อสถานที่หรือที่อยู่ (เช่น "โรงพยาบาลสงขลา") ให้กลายเป็นพิกัดทางภูมิศาสตร์ละติจูดและลองจิจูด $(\phi, \lambda)$ ในทางกลับกัน การแปลงย้อนกลับ (Reverse Geocoding) คือการแปลงพิกัดตัวเลขให้กลายเป็นชื่อสถานที่ที่มนุษย์เข้าใจได้ [ต้องการอ้างอิง: Geocoding algorithms and geographic name resolution services]

เพื่อรับมือกับความไม่แน่นอนของสัญญาณอินเทอร์เน็ต ระบบ BANTAWAN จึงนำเสนอ **สถาปัตยกรรมการแปลงพิกัดแบบไฮบริด 4 ระดับ (Hybrid Multi-Tier Geocoding Engine)**:
1. **ระดับที่ 1 (Online Local Focus): Longdo Map API:** ให้ความสำคัญสูงสุดกับฐานข้อมูลสถานที่ในประเทศไทย ด้วยความแม่นยำของชื่อภาษาไทยและจุดสังเกตชุมชน
2. **ระดับที่ 2 (Online Global Open Source): Photon API:** ระบบแปลงพิกัดประสิทธิภาพสูงที่ขับเคลื่อนโดย Komoot บนพื้นฐานฐานข้อมูล OpenStreetMap และ Elasticsearch
3. **ระดับที่ 3 (Emergency Fallback): Nominatim API:** บริการค้นหาพิกัดมาตรฐานของมูลนิธิ OpenStreetMap สำหรับการค้นหาแบบจำเพาะเจาะจง
4. **ระดับที่ 4 (Offline Native Geocoding):** ใช้งานฐานข้อมูลแคชพิกัดและโมดูล `geocoding` เนทีฟบนระบบปฏิบัติการ Android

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
<div align="center"><b>รูปที่ 2.19: ผังลำดับการทำงานของสถาปัตยกรรมแปลงพิกัดแบบไฮบริด (Hybrid Multi-Tier Geocoding Engine)</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ใน [lib/providers/map_provider.dart](file:///f:/flutter1/flutter1/lib/providers/map_provider.dart) บรรทัดที่ 575–670 มีการพัฒนาฟังก์ชัน `searchLocation(String query)`:
* เริ่มต้นค้นหาผ่าน Photon API (`https://photon.komoot.io/api/?q=...`) ซึ่งส่งคืนพิกัดในรูป `[Longitude, Latitude]`
* หาก Photon ล้มเหลวหรือค้นหาไม่พบ โค้ดจะสลับเรียกใช้ฟังก์ชันสำรอง `_searchNominatim(query)` ทันที โดยกำหนดค่า Timeout ไว้ที่ 5 วินาที เพื่อป้องกันหน้าจอค้าง
* หากไม่มีอินเทอร์เน็ต ระบบจะสลับไปดึงพิกัดจากฐานข้อมูลสถานพยาบาลฉุกเฉินที่บันทึกไว้ในเครื่องสมาร์ตโฟนโดยตรง

---

### 2.5.4 หลักการคำนวณทางคณิตศาสตร์และเส้นทางการเดินทาง (Mathematical Logic & Routing Calculations)

การทำงานในโหมดออฟไลน์จำเป็นต้องพึ่งพาตรรกะทางคณิตศาสตร์ที่คำนวณบนอุปกรณ์ของผู้ประสบภัยโดยตรง โครงงาน BANTAWAN ได้บรรจุสมการและอัลกอริทึมหลัก 5 ประการดังนี้:

#### 1) การคำนวณระยะทางโค้งบนทรงกลมโลก (Haversine Formula)
เนื่องจากพื้นผิวโลกมีลักษณะเป็นทรงกลมแป้น การคำนวณระยะทางแบบยูคลิดดั้งเดิม ($\sqrt{\Delta x^2 + \Delta y^2}$) จะเกิดความคลาดเคลื่อนสูงมาก ระบบจึงคำนวณระยะทางวงกลมใหญ่ (Great-Circle Distance) ด้วย **สูตรฮาเวอร์ซีน (Haversine Formula)** [ต้องการอ้างอิง: Haversine formula and great-circle navigation algorithms]:
กำหนดให้พิกัดเริ่มต้นคือ $(\phi_1, \lambda_1)$ และพิกัดปลายทางคือ $(\phi_2, \lambda_2)$ ในหน่วยเรเดียน ($\text{rad} = \text{deg} \times \frac{\pi}{180}$):
$$\Delta \phi = \phi_2 - \phi_1, \quad \Delta \lambda = \lambda_2 - \lambda_1$$
คำนวณสัดส่วนมุมคอร์ดฮาเวอร์ซีน ($a$):
$$a = \sin^2\left(\frac{\Delta \phi}{2}\right) + \cos(\phi_1) \cdot \cos(\phi_2) \cdot \sin^2\left(\frac{\Delta \lambda}{2}\right)$$
คำนวณระยะเชิงมุมของส่วนโค้ง ($c$):
$$c = 2 \cdot \text{atan2}\left(\sqrt{a}, \ \sqrt{1 - a}\right)$$
ระยะทางขจัดบนพื้นผิวโลก ($d$):
$$d = R \cdot c$$
โดยที่ $R \approx 6,371,000\text{ เมตร}$ คือรัศมีเฉลี่ยของทรงกลมโลก

#### 2) การคำนวณมุมภาคทิศทางเรดาร์เข็มทิศ (Initial Great-Circle Bearing Formula)
เพื่อนำทางผู้ประสบภัยไปยังสถานพยาบาลหรือจุดนัดพบในโหมดออฟไลน์ ระบบคำนวณมุมทิศเริ่มต้น (Forward Azimuth / Initial Bearing: $\theta$) จากพิกัดปัจจุบันไปยังพิกัดเป้าหมาย:
$$y = \sin(\Delta \lambda) \cdot \cos(\phi_2)$$
$$x = \cos(\phi_1) \cdot \sin(\phi_2) - \sin(\phi_1) \cdot \cos(\phi_2) \cdot \cos(\Delta \lambda)$$
$$\theta = \text{atan2}(y, \ x)$$
แปลงผลลัพธ์จากเรเดียนเป็นองศาและปรับให้อยู่ในช่วง $[0^\circ, 360^\circ)$:
$$\text{Bearing (Degrees)} = \left(\theta \times \frac{180}{\pi} + 360\right) \pmod{360}$$
ค่ามุมที่ได้จะถูกนำไปขับเคลื่อนเข็มทิศเรดาร์ (Tactical Radar Compass) เพื่อชี้ทิศทางเป้าหมายโดยตรง

#### 3) การแปลงพิกัดละติจูด/ลองจิจูดเป็นตำแหน่งแผ่นภาพ (Tile Calculation Logic: $X, Y, Z$)
เมื่อระบบต้องการทราบว่าพิกัดปัจจุบัน $(\phi, \lambda)$ ตกอยู่บนแผ่นกระเบื้องหมายเลขใดที่ระดับการซูม $z$ ระบบจะใช้สมการแปลงพิกัด Slippy Map:
$$X = \left\lfloor \frac{\lambda + 180}{360} \cdot 2^z \right\rfloor$$
$$Y = \left\lfloor \left(1 - \frac{\ln\left(\tan\left(\frac{\pi}{4} + \frac{\phi}{2}\right)\right)}{\pi}\right) \cdot 2^{z-1} \right\rfloor$$
โดยที่ $\phi$ มีหน่วยเป็นเรเดียน และ $\lambda$ มีหน่วยเป็นองศา การคำนวณนี้ทำให้ระบบทราบตำแหน่งไฟล์แคชในเครื่องได้ทันทีโดยไม่ต้องค้นหาทั้งไดเรกทอรี

#### 4) การหาเส้นทางถนนด้วย OSRM (Project OSRM) และ Straight-Line Compass Fallback
* **Open Source Routing Machine (OSRM):** เมื่อมีสัญญาณอินเทอร์เน็ต ระบบจะส่งคำขอเส้นทางไปยัง OSRM Routing Engine ซึ่งทำงานบนอัลกอริทึม **Contraction Hierarchies (CH)** ร่วมกับ Dijkstra's Algorithm [ต้องการอ้างอิง: Open Source Routing Machine (OSRM) and Contraction Hierarchies speedup technique] เพื่อหาเส้นทางถนนจริงที่สั้นที่สุด พร้อมขั้นตอนการเลี้ยวแบบ Turn-by-Turn
* **Straight-Line Compass Fallback:** เมื่อออฟไลน์และไม่มีบริการ OSRM ระบบจะสลับอัตโนมัติมาคำนวณเส้นตรง (Straight-Line Azimuth Path) ระหว่างตำแหน่งปัจจุบันและเป้าหมาย โดยคำนวณระยะทางด้วย Haversine และแสดงเส้นทางทิศทางบนเข็มทิศนำทาง

#### 5) การถอดรหัสพิกัดเส้นทางถนนแบบเดลตา (Encoded Polyline Algorithm, 5-Decimal Precision)
OSRM ส่งคืนชุดพิกัดเส้นทางถนนในรูปแบบข้อความสตริงที่บีบอัดด้วย **Encoded Polyline Algorithm** ของ Google เพื่อลดขนาดข้อมูลที่ต้องส่งผ่านเครือข่าย [ต้องการอ้างอิง: Encoded Polyline Algorithm Format specification] อัลกอริทึมมีขั้นตอนทางคณิตศาสตร์ดังนี้:
1. ค่าพิกัดทศนิยมจะถูกคูณด้วย $10^5$ (ความแม่นยำระดับ 5 ตำแหน่งทศนิยม) และปัดเป็นจำนวนเต็ม
2. คำนวณหาผลต่างแบบเดลตา (Delta Encoding) เทียบกับพิกัดจุดก่อนหน้า: $\Delta = P_i - P_{i-1}$
3. แปลงค่าเครื่องหมายบวก-ลบด้วย Zigzag Encoding: เลื่อนบิตไปทางซ้าย 1 บิต ($E = \Delta \ll 1$) หากค่าเดิมเป็นลบจะทำการกลับบิตทางตรรกะ ($E = \sim E$)
4. แบ่งข้อมูลออกเป็นชิ้นละ 5 บิต (5-bit Chunks) จากบิตต่ำสุด หากยังมีชิ้นข้อมูลถัดไปจะทำการ OR ด้วยค่า $0\text{x}20$
5. บวกด้วยค่าคงที่ 63 (เพื่อให้ตกในช่วงรหัสแอสกีที่พิมพ์ได้ตั้งแต่ตัวอักษร '?' ถึง '~') และแปลงเป็นอักขระสตริง

```mermaid
flowchart LR
    FloatCoord["พิกัดทศนิยม LatLng\n(13.75633, 100.50176)"] --> Scale["คูณด้วย 10^5 และปัดเศษ\n(1375633, 10050176)"]
    Scale --> Delta["คำนวณผลต่างเดลตา\nDelta = P_i - P_{i-1}"]
    Delta --> Zigzag["แปลง Zigzag Bit Shifting\n(E = Delta << 1)"]
    Zigzag --> Chunks["ตัดเป็นชิ้นละ 5 บิต\nและบวกค่า ASCII 63"]
    Chunks --> EncodedStr["สตริงบีบอัดขนาดเล็ก\n(เช่น '_p~iF~ps|U_ulLnnqC')"]
```
<div align="center"><b>รูปที่ 2.20: ลำดับขั้นตอนการบีบอัดพิกัดเส้นทางถนนด้วย Encoded Polyline Algorithm</b></div>

#### (ข) การนำมาประยุกต์ใช้ในระบบ BANTAWAN
ในระบบ BANTAWAN อัลกอริทึมการคำนวณเส้นทางทั้งหมดถูกพัฒนาขึ้นใน [lib/repositories/routing_repository_impl.dart](file:///f:/flutter1/flutter1/lib/repositories/routing_repository_impl.dart):
* บรรทัดที่ 54–65: เรียกใช้งาน OSRM API `https://router.project-osrm.org/route/v1/driving/{lon1},{lat1};{lon2},{lat2}?overview=full&geometries=polyline&steps=true` พร้อมตั้งเวลา Timeout ไว้ที่ 8 วินาที
* บรรทัดที่ 77–100: หาก OSRM ส่งคืนข้อมูลสำเร็จ ระบบจะเรียกใช้แพ็กเกจ `flutter_polyline_points: ^3.1.0` เพื่อถอดรหัส Encoded Polyline กลับเป็นรายการพิกัด `List<LatLng>` นำไปวาดเป็นเส้นทางสีแดงบนหน้าจอแผนที่
* บรรทัดที่ 105–130: หากเกิดข้อผิดพลาดหรือไม่มีสัญญาณอินเทอร์เน็ต ระบบจะสลับเข้าสู่โหมด `Straight-line Fallback` โดยอัตโนมัติ โดยสร้างเส้นตรงเชื่อมพิกัด คำนวณระยะขจัดด้วย Haversine และส่งคืนผลลัพธ์ให้หน้าจอโดยที่แอปไม่เกิดการแครช

---

### 2.5.5 ข้อจำกัดของระบบแผนที่ในสภาวะออฟไลน์ (Offline GIS Limitations)

การนำระบบสารสนเทศภูมิศาสตร์มาใช้งานบนสมาร์ตโฟนในสภาวะออฟไลน์มีข้อจำกัดทางวิศวกรรมที่สำคัญ 2 ประการ:

1. **ข้อจำกัดด้านพื้นที่จัดเก็บเทียบกับระดับการซูม (Storage Budget vs. Zoom Level Trade-off):**
   * จำนวนแผ่นภาพกระเบื้องเพิ่มขึ้นแบบเอกซ์โพเนนเชียล ($4^z$) แผ่นภาพหนึ่งแผ่นมีขนาดเฉลี่ยประมาณ $15–25\text{ KB}$
   * การดาวน์โหลดแผนที่ทั้งประเทศไทยที่ระดับการซูม $z = 10$ (ระดับจังหวัด) ต้องใช้พื้นที่ประมาณ $50–100\text{ MB}$ แต่หากต้องการความละเอียดถึงระดับถนนและตรอกซอกซอยที่ระดับ $z = 17$ จะต้องใช้แผ่นภาพมากกว่า 16 ล้านแผ่น ซึ่งต้องใช้พื้นที่จัดเก็บมหาศาลกว่า **200–400 GB** ซึ่งเกินกว่าขีดความสามารถของหน่วยความจำสมาร์ตโฟนทั่วไป
   * *แนวทางแก้ไขใน BANTAWAN:* ระบบใช้กลไกแคชแบบเฉพาะพื้นที่ (Localized Bounded Caching) โดยจัดเก็บล่วงหน้าเฉพาะพื้นที่รัศมีรอบจุดเสี่ยงภัยของผู้ใช้ และจำกัดระดับการซูมสูงสุดไว้ที่ระดับ $z = 15$ ในโหมดออฟไลน์
2. **ความสมบูรณ์ของข้อมูล OpenStreetMap ในพื้นที่ห่างไกล (Rural Data Completeness):**
   * ฐานข้อมูล OpenStreetMap ในเขตเมืองใหญ่หรือแหล่งท่องเที่ยวของประเทศไทยมีความละเอียดสูงมาก แต่ในพื้นที่ชนบท หุบเขา หรือแนวชายแดน ข้อมูลทางเดินเท้า แหล่งน้ำธรรมชาติ หรือสถานีอนามัยชุมชนอาจยังขาดการสำรวจ (Data Incompleteness)
   * *แนวทางแก้ไขใน BANTAWAN:* ระบบได้สร้างระบบเพิ่มจุดพิกัดส่วนตัว (Custom Pinning) และการบรอดแคสต์พิกัดจุดขอความช่วยเหลือผ่านเครือข่ายเมชออฟไลน์ เพื่อให้ผู้ประสบภัยสามารถแชร์ตำแหน่งจุดปลอดภัยใหม่แก่เพื่อนบ้านได้โดยไม่ต้องรอให้มีข้อมูลใน OSM

---

### ตารางรายการเอกสารอ้างอิงที่ต้องสืบค้นเพิ่มเติมสำหรับหัวข้อ 2.5

<div align="center"><b>ตารางที่ 2.6: รายการเอกสารอ้างอิงทางวิชาการที่ต้องสืบค้นสำหรับหัวข้อ 2.5</b></div>

| ลำดับ | ข้อความที่ใช้อ้างอิงในเนื้อหา | คำค้น / หัวข้อสำหรับสืบค้น (Search Query) | ประเภทแหล่งข้อมูลที่แนะนำ |
|:---:|:---|:---|:---|
| **[26]** | แบบจำลองข้อมูลเชิงพื้นที่ OpenStreetMap (Node, Way, Relation) และระบบข้อมูลมวลชนสัมพันธ์ | `OpenStreetMap data model and geospatial crowdsourcing architecture` | หนังสือวิชาการ GIS (OpenStreetMap in GIScience) หรือบทความ International Journal of Geographical Information Science |
| **[27]** | ระบบพิกัดกระเบื้องแผนที่ Slippy Map และเส้นโครงแผนที่ Web Mercator (EPSG:3857) | `Slippy map tile coordinate system and Web Mercator projection EPSG 3857` | เอกสารมาตรฐาน Open Geospatial Consortium (OGC) หรือบทความ Cartography and Geographic Information Science |
| **[28]** | อัลกอริทึมการแปลงพิกัดทางภูมิศาสตร์และการสืบค้นชื่อสถานที่ (Geocoding & Reverse Geocoding) | `Geocoding algorithms and geographic name resolution services` | วารสารวิชาการด้านสารสนเทศภูมิศาสตร์ (Transactions in GIS / Computers & Geosciences) |
| **[29]** | การคำนวณระยะทางวงกลมใหญ่บนพื้นผิวโลกด้วยสูตรฮาเวอร์ซีน (Haversine Formula) และทฤษฎีการเดินเรือ | `Haversine formula and great-circle navigation algorithms` | ตำราดาราศาสตร์และคณิตศาสตร์การเดินเรือ หรือบทความ Journal of Navigation |
| **[30]** | สถาปัตยกรรมการหาเส้นทาง OSRM และเทคนิค Contraction Hierarchies บนกราฟถนนขนาดใหญ่ | `Open Source Routing Machine (OSRM) and Contraction Hierarchies speedup technique` | การประชุมวิชาการด้านขั้นตอนวิธีทางคอมพิวเตอร์ (ALENEX / ACM Journal of Experimental Algorithmics) |
| **[31]** | ข้อกำหนดและขั้นตอนวิธีในการบีบอัดพิกัดเส้นทางโพลีไลน์ Encoded Polyline Algorithm Format | `Encoded Polyline Algorithm Format specification` | เอกสารข้อกำหนดทางเทคนิค Google Maps Platform Documentation |

---
