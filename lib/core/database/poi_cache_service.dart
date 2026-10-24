// ============================================================================
// 💾 BANTAWAN Offline Cache Service: PoiCacheService
// 
// ┌─────────────────────────────────────────────────────────┐
// │                     BANTAWAN App                        │
// │            (Offline Survival & Navigation)              │
// ├─────────────────────────────────────────────────────────┤
// │                  PoiRepositoryImpl                      │
// ├─────────────────────────────────────────────────────────┤
// │                  PoiCacheService                        │
// │  ┌───────────────────────┬───────────────────────────┐  │
// │  │   SharedPreferences   │   Haversine Distance Calc │  │
// │  │ (JSON Serialization)  │    (Geographic Filtering) │  │
// │  └───────────────────────┴───────────────────────────┘  │
// └─────────────────────────────────────────────────────────┘
// 
// บริการจัดการแคชข้อมูลสถานที่ออฟไลน์ (POI Cache Service)
// รับผิดชอบการบันทึก อ่าน และตรวจสอบความสดใหม่ของข้อมูลสถานพยาบาลลงในเครื่อง
// พร้อมระบบ Cache Invalidation (หมดอายุ 24 ชม. และ Eviction เกิน 7 วัน)
// รองรับการคำนวณระยะห่างด้วย Haversine Formula เมื่อไม่มีอินเทอร์เน็ต
// ============================================================================

import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/facility_type.dart';
import '../../models/medical_facility.dart';
import '../../models/cache_metadata.dart';
import '../utils/medical_facility_classifier.dart';

/// 🏛️ คลาสบริการบันทึกและจัดการแคชข้อมูลสถานพยาบาลแบบออฟไลน์ (PoiCacheService)
/// ทำงานร่วมกับ SharedPreferences ในการจัดเก็บข้อมูล JSON และตรวจสอบสถานะแคช
class PoiCacheService {
  /// 🔑 คีย์สำหรับจัดเก็บรายการสถานพยาบาลทั้งหมดใน SharedPreferences (v5 ป้องกันการดึงร้านค้า/เซเว่นข้าง รพ.)
  static const String _storageKey = 'cached_poi_facilities_v5';

  /// 🔑 คีย์สำหรับจัดเก็บประวัติและ Metadata ของการค้นหา (พิกัด, รัศมี, เวลาบันทึก)
  static const String _metadataKey = 'cached_poi_metadata_v5';

  // ============================================================================
  // 📥 Section 1: การบันทึกและจัดการข้อมูลแคช (Cache Storage & Eviction)
  // ============================================================================

  /// 📌 บันทึกและผสาน (Merge) ข้อมูล POIs ใหม่ลงในแคชของเครื่อง พร้อมบันทึกประวัติ Metadata
  /// - [newFacilities]: รายการสถานพยาบาลใหม่ที่ได้จากการค้นหาผ่านเครือข่าย
  /// - [centerLat]: ละติจูดของจุดศูนย์กลางการค้นหา
  /// - [centerLng]: ลองจิจูดของจุดศูนย์กลางการค้นหา
  /// - [radiusKm]: รัศมีการค้นหา (กิโลเมตร)
  static Future<void> saveFacilities(
    List<MedicalFacility> newFacilities, {
    required double centerLat,
    required double centerLng,
    required double radiusKm,
  }) async {
    try {
      // 1. เข้าถึง SharedPreferences ของเครื่อง
      final prefs = await SharedPreferences.getInstance();

      // 2. ดึงข้อมูลสถานพยาบาลเดิมที่มีอยู่ในเครื่องออกมาเตรียมผสาน
      final List<MedicalFacility> cached = await getRawCachedFacilities();

      // 3. ผสานรายการเดิมกับรายการใหม่ พร้อมกำจัดข้อมูลที่ซ้ำซ้อนโดยใช้ ID เป็นคีย์
      final Map<String, MedicalFacility> unique = {};
      for (var f in cached) {
        if (MedicalFacilityClassifier.isValidFacility(f)) {
          unique[f.id] = f; // ใส่ข้อมูลเดิมเฉพาะที่ผ่านการตรวจสอบ
        }
      }
      for (var f in newFacilities) {
        if (MedicalFacilityClassifier.isValidFacility(f)) {
          unique[f.id] = f; // ข้อมูลใหม่อัปเดตทับข้อมูลเดิมที่มี ID ตรงกัน
        }
      }

      // 4. แปลงข้อมูลทั้งหมดเป็น JSON List แล้วบันทึกลง SharedPreferences
      final List<Map<String, dynamic>> jsonList =
          unique.values.map((f) => _facilityToJson(f)).toList();
      await prefs.setString(_storageKey, json.encode(jsonList));

      // 5. ดึงรายการ Metadata เดิมที่เคยบันทึกไว้
      final String? metaDataStr = prefs.getString(_metadataKey);
      List<CacheMetadata> metadataList = [];
      if (metaDataStr != null) {
        final List<dynamic> decoded = json.decode(metaDataStr);
        metadataList =
            decoded.map((e) => CacheMetadata.fromJson(Map<String, dynamic>.from(e))).toList();
      }

      final now = DateTime.now(); // เวลาปัจจุบันสำหรับคำนวณอายุแคช

      // 6. กลไก Cache Eviction: ล้างประวัติการแคชที่เก่าเกิน 7 วันออก เพื่อประหยัดเนื้อที่
      metadataList.removeWhere((meta) => now.difference(meta.lastUpdated).inDays >= 7);

      // 7. เพิ่มประวัติ Metadata ของการค้นหาครั้งล่าสุดนี้เข้าไป
      metadataList.add(CacheMetadata(
        lastUpdated: now,
        latitude: centerLat,
        longitude: centerLng,
        radiusKm: radiusKm,
      ));

      // 8. บันทึก Metadata ทั้งหมดกลับสู่ SharedPreferences
      final List<Map<String, dynamic>> metaJson =
          metadataList.map((m) => m.toJson()).toList();
      await prefs.setString(_metadataKey, json.encode(metaJson));
    } catch (_) {
      // ดักจับข้อยกเว้นกรณีการเข้าถึง Storage ขัดข้อง เพื่อไม่ให้แอปพลิเคชันหยุดทำงาน
    }
  }

  /// 📌 ดึงข้อมูลสถานพยาบาลทั้งหมดที่ถูกแคชไว้ในเครื่อง (ยังไม่ผ่านการกรองระยะหรือประเภท)
  /// ส่งคืนรายการ [MedicalFacility] ทั้งหมดใน Local Storage หรือคืนค่า List ว่างหากไม่มีข้อมูล
  static Future<List<MedicalFacility>> getRawCachedFacilities() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? data = prefs.getString(_storageKey);
      if (data != null) {
        // ถอดรหัส JSON String เป็น List ของ Map แล้วแปลงเป็น Object
        final List<dynamic> decoded = json.decode(data);
        return decoded.map((e) => _jsonToFacility(Map<String, dynamic>.from(e))).toList();
      }
    } catch (_) {
      // หากเกิดข้อผิดพลาดในการแปลงไฟล์ JSON ส่งคืนค่าว่าง
    }
    return [];
  }

  // ============================================================================
  // 🔍 Section 2: การตรวจสอบความถูกต้องและการกรองข้อมูล (Validation & Querying)
  // ============================================================================

  /// 📌 ตรวจสอบความถูกต้องและความครอบคลุมของแคชตามพิกัดและเวลา (Cache Invalidation)
  /// - [userLat]: ละติจูดตำแหน่งปัจจุบันของผู้ใช้
  /// - [userLng]: ลองจิจูดตำแหน่งปัจจุบันของผู้ใช้
  /// - [radiusKm]: รัศมีที่ต้องการค้นหา
  /// ส่งคืน true หากมีข้อมูลแคชที่สดใหม่ (ไม่เกิน 24 ชม.) และครอบคลุมรัศมีที่ระบุ
  static Future<bool> isCacheValid({
    required double userLat,
    required double userLng,
    required double radiusKm,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? metaDataStr = prefs.getString(_metadataKey);
      if (metaDataStr == null) return false; // ไม่มีประวัติแคชมาก่อน

      final List<dynamic> decoded = json.decode(metaDataStr);
      final List<CacheMetadata> metadataList =
          decoded.map((e) => CacheMetadata.fromJson(Map<String, dynamic>.from(e))).toList();

      final now = DateTime.now();
      for (var meta in metadataList) {
        // 1. ตรวจสอบอายุของแคช: ต้องอัปเดตไม่เกิน 24 ชั่วโมง
        final age = now.difference(meta.lastUpdated);
        if (age.inHours >= 24) continue; // หากเก่าเกิน 24 ชม. ข้ามรายการนี้ไป

        // 2. คำนวณความครอบคลุมของพื้นที่พิกัด (Geometric Enclosure Check)
        // ระยะห่างจากจุดปัจจุบันไปยังศูนย์กลางแคชเดิม + รัศมีใหม่ ต้องไม่เกินรัศมีของแคชเดิม (+เผื่อ Margin 10%)
        final double distanceToMeta = _calculateDistance(userLat, userLng, meta.latitude, meta.longitude);
        if (distanceToMeta + radiusKm <= meta.radiusKm * 1.1) {
          // ตรวจสอบว่าแคชที่มีอยู่ไม่ใช่แคชผิดพลาด/ว่างเปล่าจากการยิง API ล้มเหลวก่อนหน้า
          final cached = await getRawCachedFacilities();
          if (cached.length < 15) return false;
          return true; // แคชเดิมครอบคลุมพื้นที่ที่กำลังค้นหา และมีข้อมูลเพียงพอ
        }
      }
    } catch (_) {}
    return false; // ไม่พบแคชที่ครอบคลุมหรือเกิดข้อผิดพลาด
  }

  /// 📌 กรองและดึงข้อมูลสถานพยาบาลตามรัศมีและประเภทสถานที่ (ใช้สำหรับกรณี Offline Mode)
  /// - [userLat]: ละติจูดของผู้ใช้งาน
  /// - [userLng]: ลองจิจูดของผู้ใช้งาน
  /// - [radiusKm]: รัศมีค้นหา (กิโลเมตร)
  /// - [type]: ประเภทสถานพยาบาลที่ต้องการกรอง (hospital, clinic, pharmacy) หรือ null เพื่อดึงทั้งหมด
  /// ส่งคืนรายการ [MedicalFacility] ที่ตรงตามเงื่อนไขและอยู่ในรัศมี
  static Future<List<MedicalFacility>> getCachedFacilities({
    required double userLat,
    required double userLng,
    required double radiusKm,
    FacilityType? type,
  }) async {
    // 1. โหลดข้อมูลสถานที่ทั้งหมดในเครื่อง
    final List<MedicalFacility> all = await getRawCachedFacilities();
    final List<MedicalFacility> filtered = [];

    for (var f in all) {
      // 2. กรองสถานที่ที่ไม่ใช่สถานพยาบาลมนุษย์แท้จริงออก
      if (!MedicalFacilityClassifier.isValidFacility(f)) continue;

      // จำแนกและอัปเดตประเภทให้ถูกต้องแม่นยำ (เช่น รพ.สต. -> hospital)
      final classifiedType = MedicalFacilityClassifier.classify(
        name: f.name,
        amenity: f.source == 'osm' ? f.type : null,
      );
      if (classifiedType == null) continue;

      final facility = MedicalFacility(
        id: f.id,
        name: f.name,
        type: classifiedType, // อัปเดตประเภทให้ถูกต้องแม่นยำ
        address: f.address,
        latitude: f.latitude,
        longitude: f.longitude,
        phone: f.phone,
        isOpen24Hours: f.isOpen24Hours || classifiedType == 'hospital',
        imageUrl: f.imageUrl,
        source: f.source,
        website: f.website,
        operator: f.operator,
        hasEmergency: f.hasEmergency,
        wheelchair: f.wheelchair,
        openingHours: f.openingHours,
        email: f.email,
        description: f.description,
      );

      // 3. ตรวจสอบเงื่อนไขการกรองประเภทสถานพยาบาล
      if (type != null) {
        final fType = facility.type.toLowerCase();
        if (type == FacilityType.hospital && fType != 'hospital') continue;
        if (type == FacilityType.clinic && fType != 'clinic') continue;
        if (type == FacilityType.pharmacy && fType != 'pharmacy') continue;
      }

      // 4. ตรวจสอบพิกัดระยะทางจริงจากผู้ใช้โดยใช้สูตร Haversine
      final distance = facility.distanceFrom(userLat, userLng);
      if (distance <= radiusKm) {
        filtered.add(facility); // บรรจุลงรายการหากอยู่ในรัศมีที่กำหนด
      }
    }

    return filtered;
  }

  // ============================================================================
  // 🧮 Section 3: ฟังก์ชันช่วยเหลือและการคำนวณระยะทาง (Helpers & Mathematical Models)
  // ============================================================================

  /// 📌 คำนวณระยะห่างระหว่างพิกัด 2 จุดบนผิวโลกด้วยสูตร Haversine Formula (กิโลเมตร)
  /// - [lat1], [lng1]: พิกัดจุดที่ 1
  /// - [lat2], [lng2]: พิกัดจุดที่ 2
  static double _calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    const double earthRadius = 6371; // รัศมีเฉลี่ยของโลก (กิโลเมตร)
    double dLat = (lat2 - lat1) * pi / 180; // แปลงผลต่างละติจูดเป็นเรเดียน
    double dLon = (lng2 - lng1) * pi / 180; // แปลงผลต่างลองจิจูดเป็นเรเดียน

    // คำนวณส่วนโค้งทรงกลม (Spherical Trigonometry)
    double a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1 * pi / 180) *
            cos(lat2 * pi / 180) *
            sin(dLon / 2) *
            sin(dLon / 2);

    double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c; // ระยะทางจริงบนผิวโลกเป็นกิโลเมตร
  }

  /// 📌 แปลงอ็อบเจกต์ [MedicalFacility] ให้กลายเป็น Map JSON เพื่อจัดเก็บลง Local Storage
  static Map<String, dynamic> _facilityToJson(MedicalFacility f) {
    return {
      'id': f.id,
      'name': f.name,
      'type': f.type,
      'address': f.address,
      'latitude': f.latitude,
      'longitude': f.longitude,
      'phone': f.phone,
      'isOpen24Hours': f.isOpen24Hours,
      'imageUrl': f.imageUrl,
      'source': f.source,
      'website': f.website,
      'operator': f.operator,
      'hasEmergency': f.hasEmergency,
      'wheelchair': f.wheelchair,
      'openingHours': f.openingHours,
      'email': f.email,
      'description': f.description,
    };
  }

  /// 📌 แปลง Map JSON จาก Local Storage กลับเป็นอ็อบเจกต์ [MedicalFacility]
  static MedicalFacility _jsonToFacility(Map<String, dynamic> json) {
    return MedicalFacility(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? 'hospital',
      address: json['address'] ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      phone: json['phone'] ?? '',
      isOpen24Hours: json['isOpen24Hours'] ?? false,
      imageUrl: json['imageUrl'],
      source: json['source'] ?? 'osm',
      website: json['website'],
      operator: json['operator'],
      hasEmergency: json['hasEmergency'] ?? false,
      wheelchair: json['wheelchair'],
      openingHours: json['openingHours'],
      email: json['email'],
      description: json['description'],
    );
  }

  // ============================================================================
  // 🚨 Section 4: Emergency Offline Pre-seeded Medical Facilities (Fallback Dataset)
  // ============================================================================

  /// 🏥 ฐานข้อมูลสถานพยาบาลฉุกเฉินระดับภูมิภาค (ฝังมากับแอปพลิเคชัน)
  /// ใช้เป็นเกราะป้องกันสุดท้าย (Ultimate Fail-safe) เพื่อให้แอปพลิเคชันไม่มีวันแสดง 0 แห่ง
  /// แม้ติดตั้งแอปครั้งแรกกลางป่า/พื้นที่ภัยพิบัติที่ไม่มีสัญญาณอินเทอร์เน็ตเลย
  static final List<MedicalFacility> _emergencySeedFacilities = [
    // --- อำเภอหาดใหญ่และจังหวัดสงขลา (พื้นที่นำร่องหลักของงานวิจัย) ---
    MedicalFacility(
      id: 'seed_hosp_psu',
      name: 'โรงพยาบาลสงขลานครินทร์ (ม.อ. หาดใหญ่)',
      type: 'hospital',
      address: '15 ถนนกาญจนวณิชย์ ต.คอหงส์ อ.หาดใหญ่ จ.สงขลา 90110',
      latitude: 7.0086,
      longitude: 100.4980,
      phone: '074-455000',
      isOpen24Hours: true,
      hasEmergency: true,
      source: 'offline_seed',
    ),
    MedicalFacility(
      id: 'seed_hosp_hatyai',
      name: 'โรงพยาบาลหาดใหญ่',
      type: 'hospital',
      address: '182 ถนนรัถการ ต.หาดใหญ่ อ.หาดใหญ่ จ.สงขลา 90110',
      latitude: 7.0142,
      longitude: 100.4688,
      phone: '074-273100',
      isOpen24Hours: true,
      hasEmergency: true,
      source: 'offline_seed',
    ),
    MedicalFacility(
      id: 'seed_hosp_mittraphap',
      name: 'โรงพยาบาลมิตรภาพสามัคคี (ท่งเซียเซี่ยงตึ๊ง)',
      type: 'hospital',
      address: 'ถนนศุภสารรังสรรค์ ต.หาดใหญ่ อ.หาดใหญ่ จ.สงขลา 90110',
      latitude: 7.0042,
      longitude: 100.4735,
      phone: '074-252111',
      isOpen24Hours: true,
      hasEmergency: true,
      source: 'offline_seed',
    ),
    MedicalFacility(
      id: 'seed_hosp_bkk_hy',
      name: 'โรงพยาบาลกรุงเทพหาดใหญ่',
      type: 'hospital',
      address: '75 ซอย 15 ถนนเพชรเกษม ต.หาดใหญ่ อ.หาดใหญ่ จ.สงขลา 90110',
      latitude: 7.0012,
      longitude: 100.4856,
      phone: '074-272800',
      isOpen24Hours: true,
      hasEmergency: true,
      source: 'offline_seed',
    ),
    MedicalFacility(
      id: 'seed_hosp_sikarin',
      name: 'โรงพยาบาลศิครินทร์ หาดใหญ่',
      type: 'hospital',
      address: '169 ถนนนิพัทธ์สงเคราะห์ 1 ต.หาดใหญ่ อ.หาดใหญ่ จ.สงขลา 90110',
      latitude: 7.0028,
      longitude: 100.4682,
      phone: '074-310310',
      isOpen24Hours: true,
      hasEmergency: true,
      source: 'offline_seed',
    ),
    MedicalFacility(
      id: 'seed_hosp_rajyindee',
      name: 'โรงพยาบาลราษฎร์ยินดี',
      type: 'hospital',
      address: '119 ถนนราษฎร์ยินดี ต.หาดใหญ่ อ.หาดใหญ่ จ.สงขลา 90110',
      latitude: 7.0035,
      longitude: 100.4812,
      phone: '074-200200',
      isOpen24Hours: true,
      hasEmergency: true,
      source: 'offline_seed',
    ),
    MedicalFacility(
      id: 'seed_hosp_songkhla',
      name: 'โรงพยาบาลสงขลา (เกาะยอ)',
      type: 'hospital',
      address: 'ถนนสงขลา-ระโนด ต.พะวง อ.เมืองสงขลา จ.สงขลา 90100',
      latitude: 7.1521,
      longitude: 100.5982,
      phone: '074-338100',
      isOpen24Hours: true,
      hasEmergency: true,
      source: 'offline_seed',
    ),
    MedicalFacility(
      id: 'seed_hosp_psych_sk',
      name: 'โรงพยาบาลจิตเวชสงขลาราชนครินทร์',
      type: 'hospital',
      address: 'ต.พะวง อ.เมืองสงขลา จ.สงขลา 90100',
      latitude: 7.1786,
      longitude: 100.6148,
      phone: '074-317100',
      isOpen24Hours: true,
      hasEmergency: true,
      source: 'offline_seed',
    ),
    MedicalFacility(
      id: 'seed_hosp_military_senanarong',
      name: 'โรงพยาบาลค่ายเสนาณรงค์',
      type: 'hospital',
      address: 'ค่ายเสนาณรงค์ ต.คอหงส์ อ.หาดใหญ่ จ.สงขลา 90110',
      latitude: 7.0345,
      longitude: 100.5052,
      phone: '074-586666',
      isOpen24Hours: true,
      hasEmergency: true,
      source: 'offline_seed',
    ),
    MedicalFacility(
      id: 'seed_hosp_namom',
      name: 'โรงพยาบาลนาหม่อม',
      type: 'hospital',
      address: 'อ.นาหม่อม จ.สงขลา 90310',
      latitude: 6.9845,
      longitude: 100.5857,
      phone: '074-383166',
      isOpen24Hours: true,
      hasEmergency: true,
      source: 'offline_seed',
    ),
    MedicalFacility(
      id: 'seed_hosp_klonghoikhong',
      name: 'โรงพยาบาลคลองหอยโข่ง',
      type: 'hospital',
      address: 'อ.คลองหอยโข่ง จ.สงขลา 90230',
      latitude: 6.8921,
      longitude: 100.4215,
      phone: '074-297055',
      isOpen24Hours: true,
      hasEmergency: true,
      source: 'offline_seed',
    ),
    MedicalFacility(
      id: 'seed_hosp_singhanakhon',
      name: 'โรงพยาบาลสิงหนคร',
      type: 'hospital',
      address: 'อ.สิงหนคร จ.สงขลา 90280',
      latitude: 7.2341,
      longitude: 100.5489,
      phone: '074-331000',
      isOpen24Hours: true,
      hasEmergency: true,
      source: 'offline_seed',
    ),
    MedicalFacility(
      id: 'seed_clinic_phetkasem',
      name: 'ศูนย์บริการสาธารณสุขเทศบาลนครหาดใหญ่ (เพชรเกษม)',
      type: 'clinic',
      address: 'ถนนเพชรเกษม ต.หาดใหญ่ อ.หาดใหญ่ จ.สงขลา 90110',
      latitude: 7.0125,
      longitude: 100.4721,
      phone: '074-243285',
      isOpen24Hours: false,
      hasEmergency: false,
      source: 'offline_seed',
    ),
    MedicalFacility(
      id: 'seed_clinic_khuanlang',
      name: 'รพ.สต.บ้านหน้าควนลัง',
      type: 'hospital',
      address: 'ต.ควนลัง อ.หาดใหญ่ จ.สงขลา 90110',
      latitude: 6.9950,
      longitude: 100.4412,
      phone: '074-251122',
      isOpen24Hours: false,
      hasEmergency: false,
      source: 'offline_seed',
    ),
    MedicalFacility(
      id: 'seed_pharm_osoth',
      name: 'ร้านขายยาโอสถศาลา หาดใหญ่',
      type: 'pharmacy',
      address: 'ถนนศุภสารรังสรรค์ ต.หาดใหญ่ อ.หาดใหญ่ จ.สงขลา 90110',
      latitude: 7.0075,
      longitude: 100.4715,
      phone: '074-234567',
      isOpen24Hours: false,
      hasEmergency: false,
      source: 'offline_seed',
    ),
    MedicalFacility(
      id: 'seed_pharm_boots',
      name: 'บู๊ทส์ (Boots Pharmacy) ลีการ์เดนส์ หาดใหญ่',
      type: 'pharmacy',
      address: 'ถนนประชาธิปัตย์ ต.หาดใหญ่ อ.หาดใหญ่ จ.สงขลา 90110',
      latitude: 7.0062,
      longitude: 100.4712,
      phone: '074-239100',
      isOpen24Hours: false,
      hasEmergency: false,
      source: 'offline_seed',
    ),

    // --- กรุงเทพมหานครและปริมณฑล (ศูนย์การแพทย์ฉุกเฉินส่วนกลาง) ---
    MedicalFacility(
      id: 'seed_hosp_siriraj',
      name: 'โรงพยาบาลศิริราช',
      type: 'hospital',
      address: '2 ถนนวังหลัง แขวงศิริราช เขตบางกอกน้อย กรุงเทพฯ 10700',
      latitude: 13.7558,
      longitude: 100.4857,
      phone: '02-4191000',
      isOpen24Hours: true,
      hasEmergency: true,
      source: 'offline_seed',
    ),
    MedicalFacility(
      id: 'seed_hosp_chula',
      name: 'โรงพยาบาลจุฬาลงกรณ์ สภากาชาดไทย',
      type: 'hospital',
      address: '1874 ถนนพระราม 4 แขวงปทุมวัน เขตปทุมวัน กรุงเทพฯ 10330',
      latitude: 13.7314,
      longitude: 100.5340,
      phone: '02-2564000',
      isOpen24Hours: true,
      hasEmergency: true,
      source: 'offline_seed',
    ),
    MedicalFacility(
      id: 'seed_hosp_ramathibodi',
      name: 'โรงพยาบาลรามาธิบดี',
      type: 'hospital',
      address: '270 ถนนพระราม 6 แขวงทุ่งพญาไท เขตราชเทวี กรุงเทพฯ 10400',
      latitude: 13.7667,
      longitude: 100.5269,
      phone: '02-2011000',
      isOpen24Hours: true,
      hasEmergency: true,
      source: 'offline_seed',
    ),
    MedicalFacility(
      id: 'seed_hosp_rajavithi',
      name: 'โรงพยาบาลราชวิถี',
      type: 'hospital',
      address: '2 ถนนพญาไท แขวงทุ่งพญาไท เขตราชเทวี กรุงเทพฯ 10400',
      latitude: 13.7650,
      longitude: 100.5375,
      phone: '02-3548108',
      isOpen24Hours: true,
      hasEmergency: true,
      source: 'offline_seed',
    ),
  ];

  /// 📌 ดึงรายการสถานพยาบาลฉุกเฉินชุด Seed สำรองตามพิกัดและประเภท
  static List<MedicalFacility> getEmergencySeedFacilities({
    required double userLat,
    required double userLng,
    required double radiusKm,
    FacilityType? type,
  }) {
    List<MedicalFacility> filtered = [];
    for (final f in _emergencySeedFacilities) {
      if (type != null) {
        final fType = f.type.toLowerCase();
        if (type == FacilityType.hospital && fType != 'hospital') continue;
        if (type == FacilityType.clinic && fType != 'clinic') continue;
        if (type == FacilityType.pharmacy && fType != 'pharmacy') continue;
      }

      final dist = _calculateDistance(userLat, userLng, f.latitude, f.longitude);
      // หากอยู่ในรัศมีขยาย (เผื่อระยะ x 3 เท่าในกรณีฉุกเฉิน)
      if (dist <= radiusKm * 3.0) {
        filtered.add(f);
      }
    }

    // หากไม่อยู่ในรัศมีที่ใกล้เคียง ให้คืนค่าสถานพยาบาลทั้งหมดที่ตรงประเภท เรียงตามระยะทาง
    if (filtered.isEmpty) {
      filtered = _emergencySeedFacilities.where((f) {
        if (type == null) return true;
        final fType = f.type.toLowerCase();
        if (type == FacilityType.hospital && fType != 'hospital') return false;
        if (type == FacilityType.clinic && fType != 'clinic') return false;
        if (type == FacilityType.pharmacy && fType != 'pharmacy') return false;
        return true;
      }).toList();
    }

    // เรียงลำดับตามระยะทางจากผู้ใช้
    filtered.sort((a, b) {
      final distA = _calculateDistance(userLat, userLng, a.latitude, a.longitude);
      final distB = _calculateDistance(userLat, userLng, b.latitude, b.longitude);
      return distA.compareTo(distB);
    });

    return filtered;
  }
}
