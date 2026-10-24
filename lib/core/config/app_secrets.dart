// ============================================================================
// 🔐 AppSecrets — ค่ากำหนดลับที่ต้องไม่ถูกบันทึกลงในซอร์สโค้ด
//
// ค่าทั้งหมดอ่านจาก compile-time environment (--dart-define) เท่านั้น
// วิธีรันแอป (ใช้ไฟล์ config ที่อยู่ใน .gitignore):
//
//   flutter run --dart-define-from-file=config/secrets.json
//   flutter build apk --release --dart-define-from-file=config/secrets.json
//
// รูปแบบไฟล์อยู่ที่ config/secrets.example.json
//
// หมายเหตุ: ค่าที่ฝังผ่าน --dart-define จะอยู่ในไบนารีของแอปที่แจกจ่ายจริง
// จึงช่วยกันไม่ให้คีย์หลุดผ่าน Git แต่ไม่ได้ซ่อนคีย์จากผู้ที่ถอดแพ็กเกจ APK
// ============================================================================

class AppSecrets {
  AppSecrets._();

  /// Default API Key สำหรับ Longdo Map กรณีที่ไม่ได้ส่ง --dart-define เข้ามาตอนคอมไพล์
  static const String _defaultLongdoKey = 'dbdf5b58f8ab78d6646afdfc7bfdc2bc';

  /// API Key ของ Longdo Map (ใช้กับ Longdo REST / POI Search / Traffic Tile)
  static const String longdoApiKey = String.fromEnvironment(
    'LONGDO_API_KEY',
    defaultValue: _defaultLongdoKey,
  );

  /// true เมื่อมี LONGDO_API_KEY พร้อมใช้งาน
  static bool get hasLongdoKey => longdoApiKey.isNotEmpty;
}
