# API Documentation — ข้อกำหนดการเชื่อมต่อ External REST APIs

**โครงการ**: BANTAWAN (Personal Safety Support & Emergency Communication System)  
**หมายเหตุด้านสถาปัตยกรรม**: BANTAWAN เป็นแอปพลิเคชันแบบ **Client-Only Offline-First** (ไม่มี Backend Server กลาง) โดยเรียกใช้ External REST APIs จากภายนอกเฉพาะขณะมีสัญญาณอินเทอร์เน็ต และมีกลไก **Local Cache / Offline Fallback** รองรับทุก Endpoint

---

## สารบัญ API Endpoints ทั้งหมด

| ลำดับ | บริการ (Service) | Endpoint | Method | Auth | ไฟล์ซอร์สโค้ด |
| :---: | :--- | :--- | :---: | :---: | :--- |
| 1 | Longdo Nearby POI Search | `https://api.longdo.com/POIService/json/search` | `GET` | API Key | `longdo_service.dart` |
| 2 | Longdo POI Details | `https://api.longdo.com/map/services/poi/get` | `GET` | API Key | `longdo_service.dart` |
| 3 | Longdo Traffic Incidents | `https://api.longdo.com/map/services/rest/traffic` | `GET` | API Key | `longdo_service.dart` |
| 4 | OSM Overpass API (4 Mirrors) | `https://overpass-api.de/api/interpreter` (+3 Mirrors) | `POST` | None | `overpass_service.dart` |
| 5 | Project OSRM Driving Route | `https://router.project-osrm.org/route/v1/driving/{coords}` | `GET` | None | `routing_repository_impl.dart` |
| 6 | Open-Meteo Weather Forecast | `https://api.open-meteo.com/v1/forecast` | `GET` | None | `weather_service.dart` |
| 7 | Open-Meteo Air Quality (PM2.5) | `https://air-quality-api.open-meteo.com/v1/air-quality` | `GET` | None | `weather_service.dart` |
| 8 | Photon & Nominatim Geocoding | `https://photon.komoot.io/api/` \| `nominatim.openstreetmap.org/search` | `GET` | User-Agent | `poi_repository_impl.dart` |

> 🔐 **การส่ง API Key**: `LONGDO_API_KEY` อ่านจาก Compile-time Environment (`--dart-define-from-file=config/secrets.json`) ผ่าน `AppSecrets.longdoApiKey` เท่านั้น ไม่ฝังในซอร์สโค้ด หากไม่มีคีย์ ระบบจะข้าม Longdo และสลับไปใช้ OSM Overpass + แคชในเครื่องโดยอัตโนมัติ

---

## 1. Longdo Map REST APIs (`lib/features/map/services/longdo_service.dart`)

### 1.1 ค้นหาสถานพยาบาลใกล้เคียง (Nearby POI Search)
- **URL**: `GET https://api.longdo.com/POIService/json/search`
- **Timeout**: `15 วินาที`
- **Query Parameters**:

| พารามิเตอร์ | ชนิด | บังคับ | ค่าเริ่มต้น / ตัวอย่าง | คำอธิบาย |
| :--- | :---: | :---: | :--- | :--- |
| `key` | `String` | ใช่ | `<LONGDO_API_KEY>` | คีย์ยืนยันตัวตน Longdo Map |
| `lat` | `double` | ใช่ | `7.0086` | ละติจูดจุดศูนย์กลางค้นหา |
| `lon` | `double` | ใช่ | `100.4747` | ลองจิจูดจุดศูนย์กลางค้นหา |
| `span` | `String` | ไม่ | `50km` | รัศมีค้นหา |
| `limit` | `int` | ไม่ | `100` (clamp `1..100`) | จำนวนผลลัพธ์สูงสุด |
| `tag` | `String` | ไม่ | `hospital` / `clinic` / `pharmacy` | หมวดหมู่สถานที่ |
| `keyword` | `String` | ไม่ | `โรงพยาบาล` | คำค้นหาเพิ่มเติม |

- **ตัวอย่าง Request**:
```http
GET https://api.longdo.com/POIService/json/search?key=<LONGDO_API_KEY>&lat=7.0086&lon=100.4747&span=50km&limit=100&tag=hospital
```
- **ตัวอย่าง Response (`200 OK`)**:
```json
{
  "meta": { "hasmore": false, "start": 0, "end": 2 },
  "data": [
    {
      "id": "A00874523",
      "name": "โรงพยาบาลสงขลานครินทร์",
      "lat": 7.0086,
      "lon": 100.4980,
      "address": "15 ถ.กาญจนวณิชย์ ต.คอหงส์ อ.หาดใหญ่ จ.สงขลา",
      "tel": "074-455000",
      "tag": ["hospital"]
    }
  ]
}
```
- **ตัวอย่างการเรียกใช้ใน Dart**:
```dart
final results = await LongdoService.searchNearbyPOI(
  tag: 'hospital',
  lat: 7.0086,
  lon: 100.4747,
  limit: 100,
  span: '50km',
);
```

### 1.2 ดึงรายละเอียดสถานที่เจาะจง (POI Details)
- **URL**: `GET https://api.longdo.com/map/services/poi/get`
- **Query Parameters**: `key` (String), `id` (String — เช่น `A00874523`)
- **ตัวอย่าง Request**:
```http
GET https://api.longdo.com/map/services/poi/get?key=<LONGDO_API_KEY>&id=A00874523
```
- **ตัวอย่าง Response (`200 OK`)**:
```json
{
  "id": "A00874523",
  "name": "โรงพยาบาลสงขลานครินทร์",
  "tel": "074-455000",
  "url": "https://medinfo.psu.ac.th",
  "address": "15 ถ.กาญจนวณิชย์ อ.หาดใหญ่ จ.สงขลา 90110"
}
```

### 1.3 รายงานอุบัติเหตุและสภาพจราจร (Traffic Incidents)
- **URL**: `GET https://api.longdo.com/map/services/rest/traffic`
- **Query Parameters**: `key` (String), `type=incident`
- **ตัวอย่าง Request**:
```http
GET https://api.longdo.com/map/services/rest/traffic?key=<LONGDO_API_KEY>&type=incident
```
- **ตัวอย่าง Response (`200 OK`)**:
```json
[
  {
    "title": "อุบัติเหตุรถชน ถนนกาญจนวณิชย์",
    "description": "กีดขวางช่องทางซ้าย การจราจรชะลอตัว",
    "lat": 7.0124,
    "lon": 100.4892,
    "type": 1
  }
]
```
*(รหัส `type`: `1` = อุบัติเหตุ, `2` = ก่อสร้าง/ซ่อมถนน, `3` = จราจรติดขัด)*

---

## 2. OpenStreetMap Overpass API (`lib/features/map/services/overpass_service.dart`)

ใช้ทำงานคู่ขนานกับ Longdo Map และทำหน้าที่เป็นแหล่งข้อมูลหลักเมื่อไม่มี Longdo API Key โดยใช้เทคนิค **True First-Win Mirror Racing** ยิงคำขอพร้อมกัน 4 Mirrors และคืนผลจากเครื่องที่ตอบเร็วที่สุดทันที

- **Mirror Endpoints (4 แห่ง)**:
  1. `https://overpass-api.de/api/interpreter`
  2. `https://lz4.overpass-api.de/api/interpreter`
  3. `https://overpass.kumi.systems/api/interpreter`
  4. `https://overpass.private.coffee/api/interpreter`
- **Method**: `POST` (`Content-Type: application/x-www-form-urlencoded`, Body key: `data`)
- **Timeout**: `12 วินาที` (Server-side) / `17 วินาที` (HTTP Client) — จำกัดรัศมี `1.0..10.0 km`
- **Query Strategy**: แบ่งเป็น 3 คำขอคู่ขนาน (`amenity`, `healthcare`, `building=hospital`) แล้วรวมผล De-duplicate ด้วย `osm_{id}` พร้อมตัดคลินิกสัตว์ (`veterinary`) ออกผ่าน `MedicalFacilityClassifier`

- **ตัวอย่าง Request Payload (`data`)**:
```text
[out:json][timeout:12];
(
  node["amenity"~"hospital|clinic|pharmacy|doctors|health_post|nursing_home"](around:10000,7.0086,100.4747);
  way["amenity"~"hospital|clinic|pharmacy|doctors|health_post|nursing_home"](around:10000,7.0086,100.4747);
);
out tags center qt 150;
```
- **ตัวอย่าง Response (`200 OK`)**:
```json
{
  "elements": [
    {
      "type": "way",
      "id": 123456789,
      "center": { "lat": 7.19255, "lon": 100.59953 },
      "tags": {
        "name:th": "โรงพยาบาลฐานทัพเรือสงขลา",
        "amenity": "hospital",
        "emergency": "yes",
        "opening_hours": "24/7",
        "phone": "074-311100"
      }
    }
  ]
}
```
- **Normalized Output ในแอป**:
```json
{
  "id": "osm_123456789",
  "name": "โรงพยาบาลฐานทัพเรือสงขลา",
  "type": "hospital",
  "lat": 7.19255,
  "lon": 100.59953,
  "address": "ข้อมูลใน OpenStreetMap",
  "tel": "074-311100",
  "source": "osm",
  "opening_hours": "24/7",
  "emergency": "yes"
}
```

---

## 3. Project OSRM Routing API (`lib/repositories/routing_repository_impl.dart`)

- **URL**: `GET https://router.project-osrm.org/route/v1/driving/{lon1},{lat1};{lon2},{lat2}`
- **Timeout**: `8 วินาที`
- **Query Parameters**: `overview=full`, `geometries=polyline`, `steps=true`
- **ตัวอย่าง Request**:
```http
GET https://router.project-osrm.org/route/v1/driving/100.59953,7.19255;100.61020,7.18510?overview=full&geometries=polyline&steps=true
```
- **ตัวอย่าง Response (`200 OK`)**:
```json
{
  "code": "Ok",
  "routes": [
    {
      "geometry": "q}ek@_tgdR...",
      "distance": 2610.4,
      "duration": 242.5,
      "legs": [
        {
          "steps": [
            {
              "distance": 450.2,
              "duration": 45.0,
              "name": "ถนนชลาทัศน์",
              "maneuver": { "type": "turn", "modifier": "left" }
            }
          ]
        }
      ]
    }
  ]
}
```
- **Offline / Error Fallback**: หากไม่มีอินเทอร์เน็ตหรือ Timeout แอปจะไม่ Crash แต่คืนค่า `RouteResult` แบบ **Direct-Line Bearing** (คำนวณระยะทาง Geodesic ด้วย `Geolocator.distanceBetween` และประเมินเวลาเดินเท้าที่ความเร็ว 5 กม./ชม.)

---

## 4. Open-Meteo Weather & Air Quality APIs (`lib/features/weather/services/weather_service.dart`)

เรียกใช้งานทั้ง 2 Endpoints **พร้อมกันแบบ Parallel (`Future.wait`)** โดยไม่ต้องใช้ API Key

### 4.1 พยากรณ์สภาพอากาศปัจจุบัน รายชั่วโมง 24 ชม. และรายวัน 7 วัน
- **URL**: `GET https://api.open-meteo.com/v1/forecast`
- **ตัวอย่าง Request**:
```http
GET https://api.open-meteo.com/v1/forecast?latitude=7.19255&longitude=100.59953&current=temperature_2m,relative_humidity_2m,apparent_temperature,is_day,precipitation,weather_code,surface_pressure,wind_speed_10m&hourly=temperature_2m,precipitation_probability,weather_code&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max,uv_index_max,sunrise,sunset&timezone=auto&forecast_days=7
```
- **ตัวอย่าง Response (`200 OK`)**:
```json
{
  "current": {
    "temperature_2m": 25.0,
    "relative_humidity_2m": 97,
    "apparent_temperature": 30.1,
    "is_day": 1,
    "precipitation": 0.2,
    "weather_code": 51,
    "surface_pressure": 1011.4,
    "wind_speed_10m": 9.0
  },
  "hourly": {
    "time": ["2026-11-27T20:00", "2026-11-27T21:00"],
    "temperature_2m": [25.0, 25.0],
    "precipitation_probability": [81, 75],
    "weather_code": [51, 51]
  },
  "daily": {
    "time": ["2026-11-27"],
    "weather_code": [51],
    "temperature_2m_max": [31.2],
    "temperature_2m_min": [24.0],
    "precipitation_probability_max": [85],
    "uv_index_max": [8.3],
    "sunrise": ["2026-11-27T06:15"],
    "sunset": ["2026-11-27T18:04"]
  }
}
```

### 4.2 ตรวจวัดฝุ่น PM2.5 และคุณภาพอากาศ (Air Quality API)
- **URL**: `GET https://air-quality-api.open-meteo.com/v1/air-quality`
- **ตัวอย่าง Request**:
```http
GET https://air-quality-api.open-meteo.com/v1/air-quality?latitude=7.19255&longitude=100.59953&current=pm2_5,pm10,carbon_monoxide,nitrogen_dioxide,ozone,us_aqi&hourly=pm2_5&timezone=auto&forecast_days=1
```
- **ตัวอย่าง Response (`200 OK`)**:
```json
{
  "current": {
    "pm2_5": 6.9,
    "pm10": 12.4,
    "carbon_monoxide": 185.0,
    "nitrogen_dioxide": 6.2,
    "ozone": 38.0,
    "us_aqi": 28
  },
  "hourly": {
    "pm2_5": [6.9, 7.1, 7.4, 6.8]
  }
}
```
- **ตัวอย่างการเรียกใช้ใน Dart**:
```dart
final weather = await WeatherService.getRealTimeWeather(7.19255, 100.59953);
if (weather != null) {
  await WeatherService.checkAndNotify(weather); // แจ้งเตือนเมื่อ PM2.5 > 50 หรือมีพายุใน 1-2 ชม.
}
```

---

## 5. Geocoding APIs (ค้นหาพิกัดจากชื่อสถานที่)

| ผู้ให้บริการ | Endpoint & ตัวอย่าง Request | หมายเหตุ |
| :--- | :--- | :--- |
| **Photon (Komoot)** | `GET https://photon.komoot.io/api/?q=หาดใหญ่&lat=7.0086&lon=100.4747&limit=1` | ให้ความสำคัญสถานที่ใกล้พิกัดผู้ใช้ปัจจุบัน |
| **Nominatim (OSM)** | `GET https://nominatim.openstreetmap.org/search?q=หาดใหญ่&format=json&limit=1&addressdetails=1` | ต้องแนบ Header `User-Agent: Bantawan Survival App` |

---

## 6. การจัดการข้อผิดพลาดและนโยบาย Fallback (Error Handling Matrix)

| สถานะ HTTP / ข้อผิดพลาด | พฤติกรรมของระบบ BANTAWAN |
| :--- | :--- |
| `TimeoutException` / `SocketException` | ไม่แสดงหน้า Crash; สลับใช้ Local Cache (`PoiCacheService`), Pre-seeded 20 โรงพยาบาล, หรือ Direct-Line Bearing อัตโนมัติ |
| `401 / 403` (Longdo API Key ว่างหรือหมดอายุ) | ข้ามผลลัพธ์จาก Longdo และใช้ข้อมูลจาก OSM Overpass (4 Mirrors) + Local Cache แทนอย่างโปร่งใส |
| `429 Too Many Requests` (Overpass Mirror ตัวใดตัวหนึ่ง) | ระบบ First-Win Racing ยิงคู่ขนาน 4 Mirrors ทำให้ยังคงได้รับผลจาก Mirror อื่นที่ว่างอยู่ |
