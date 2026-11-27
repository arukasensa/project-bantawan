import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:nearby_connections/nearby_connections.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter1/features/home/services/profile_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/mesh_peer.dart';
import '../models/mesh_notice.dart';
import '../models/mule_envelope.dart';
import 'crypto_mesh_service.dart';
import 'identity_service.dart';
import 'chat_database_helper.dart';
import 'package:flutter1/features/notifications/models/app_notification.dart';
import 'package:flutter1/features/notifications/services/notification_service.dart';

/// ============================================================================
/// 🏗️ BANTAWAN Layered Network & Security Architecture
/// 
/// ┌─────────────────────────────────────────────────────────┐
/// │                     BANTAWAN App                        │
/// │      (UI / Offline Chat / SOS Alert / Location Pin)     │
/// ├─────────────────────────────────────────────────────────┤
/// │                   E2EE Security Layer                   │
/// │   (CryptoMeshService: Ephemeral-Static ECDH + HKDF + AES-256-CTR + HMAC-SHA256) │
/// ├─────────────────────────────────────────────────────────┤
/// │                BANTAWAN Mesh Routing Engine             │
/// │   (NearbyService: Multi-hop Relay + TTL + RPRT + Dedup)  │
/// ├─────────────────────────────────────────────────────────┤
/// │            Transport Layer (Nearby Connections)          │
/// │        (Google Nearby P2P Cluster: BLE + Wi-Fi Direct)   │
/// └─────────────────────────────────────────────────────────┘
/// 
/// 📦 1. Data Structure Model: NearbyMessage
/// โครงสร้างข้อมูลแพ็กเก็ตข้อความสำหรับการส่งผ่านเครือข่ายไร้สายออฟไลน์ (Offline Mesh Network)
/// ============================================================================
class NearbyMessage {
  final String id;             // ไอดีประจำข้อความ (สุ่ม UUID v4)
  final String senderId;       // ไอดี/ชื่ออุปกรณ์ผู้ส่งต้นทาง
  final String senderName;     // ชื่อผู้ส่งที่จะแสดงบนหน้าจอ
  final String? recipientId;   // ไอดีผู้รับเป้าหมาย (หากเป็น null หรือ 'ALL' หมายถึง Broadcast สาธารณะ)
  final String? recipientName; // ชื่อผู้รับเป้าหมาย
  final String content;        // เนื้อหาข้อความ (หากเข้ารหัสไว้ จะเป็น String CipherText)
  final DateTime timestamp;    // เวลาที่ส่งข้อความ
  final double? latitude;      // พิกัดละติจูด (กรณีแชร์พิกัดฉุกเฉิน)
  final double? longitude;     // พิกัดลองจิจูด (กรณีแชร์พิกัดฉุกเฉิน)
  final bool isLocation;       // ธงระบุว่าเป็นแพ็กเก็ตแชร์พิกัดหรือไม่
  final bool isSOS;            // ธงระบุว่าเป็นสัญญาณเตือนภัยฉุกเฉิน SOS หรือไม่
  final bool isEncrypted;      // ธงระบุว่าข้อความนี้ถูกเข้ารหัสแบบ End-to-End (E2EE) หรือไม่
  final int ttl;               // Time-To-Live: จำนวนทอดสูงสุดที่ข้อความสามารถรีเลย์ข้ามโหนดไปได้
  final bool isRelayed;        // ธงระบุว่าแพ็กเก็ตนี้เดินทางผ่านโหนดกลางทาง (Relay Node) มาหรือไม่

  // --- ฟิลด์สำหรับข้อความสื่อ (Voice / Photo Attachments) ---
  final String? mediaPath;      // พาธไฟล์สื่อบนเครื่องท้องถิ่น (.jpg, .m4a)
  final String? mediaType;      // ประเภทสื่อ: 'IMAGE', 'AUDIO', 'NONE'
  final int? durationSeconds;   // ความยาวคลิปเสียง (วินาที)
  final String? base64Data;     // ข้อมูลไฟล์ Base64 สำหรับส่งผ่านเครือข่าย

  // --- ฟิลด์สำหรับ Mesh Peer Discovery & Profile Sharing ---
  final bool isPeerAnnounce;   // ธงระบุว่าเป็นแพ็กเก็ตประกาศการมีอยู่ของโหนดใน Mesh
  final String? peerPublicKey; // X25519 Public Key ของโหนดเจ้าของประกาศ
  final int hopCount;          // จำนวนทอดระยะห่างจากโหนดต้นทาง (1 = Direct, 2+ = Relayed)
  final Map<String, String>? profileData; // ข้อมูลโปรไฟล์ทางการแพทย์ฉุกเฉิน (ICE Medical Data)
  final String? signature;     // 🔏 ลายเซ็นดิจิทัลสำหรับยืนยันความถูกต้องของข้อมูล (Digital Signature)

  // --- ฟิลด์สำหรับติดตามสถานะข้อความและการตอบรับ (Reverse Mesh ACK) ---
  final String status;         // สถานะข้อความ: 'SENDING' (กำลังส่ง), 'DELIVERED' (ส่งถึงเครื่องรับ), 'READ' (อ่านแล้ว)
  final bool isAck;            // ธงระบุว่าเป็นแพ็กเก็ตตอบรับ ACK หรือไม่ (ไม่ใช่ข้อความแชททั่วไป)
  final String? ackMessageId;  // ไอดีของข้อความต้นทางที่แพ็กเก็ต ACK นี้กำลังตอบกลับ
  final String? ackType;       // ประเภท ACK: 'DELIVERY' (ส่งถึงแล้ว) หรือ 'READ' (อ่านแล้ว)

  NearbyMessage({
    String? id,
    required this.senderId,
    required this.senderName,
    this.recipientId,
    this.recipientName,
    required this.content,
    required this.timestamp,
    this.latitude,
    this.longitude,
    this.isLocation = false,
    this.isSOS = false,
    this.isEncrypted = false,
    this.ttl = 3,
    this.isRelayed = false,
    this.mediaPath,
    this.mediaType,
    this.durationSeconds,
    this.base64Data,
    this.isPeerAnnounce = false,
    this.peerPublicKey,
    this.hopCount = 1,
    this.profileData,
    this.signature,
    this.status = 'SENDING',
    this.isAck = false,
    this.ackMessageId,
    this.ackType,
  }) : id = id ?? generateUuidV4();

  /// 🆔 สุ่มสร้าง UUID v4 มาตรฐานสากล (RFC 4122) ป้องกันไอดีแพ็กเก็ตชนกัน 100%
  static String generateUuidV4() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));

    // กำหนด RFC 4122 Version 4 (0100) และ Variant (10)
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;

    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20, 32)}';
  }

  /// เมธอดสำหรับคัดลอกและสร้างอินสแตนซ์ใหม่พร้อมอัปเดตฟิลด์บางส่วน (Immutable State Pattern)
  NearbyMessage copyWith({
    String? id,
    String? senderId,
    String? senderName,
    String? recipientId,
    String? recipientName,
    String? content,
    DateTime? timestamp,
    double? latitude,
    double? longitude,
    bool? isLocation,
    bool? isSOS,
    bool? isEncrypted,
    int? ttl,
    bool? isRelayed,
    String? mediaPath,
    String? mediaType,
    int? durationSeconds,
    String? base64Data,
    bool? isPeerAnnounce,
    String? peerPublicKey,
    int? hopCount,
    Map<String, String>? profileData,
    String? signature,
    String? status,
    bool? isAck,
    String? ackMessageId,
    String? ackType,
  }) {
    return NearbyMessage(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      recipientId: recipientId ?? this.recipientId,
      recipientName: recipientName ?? this.recipientName,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isLocation: isLocation ?? this.isLocation,
      isSOS: isSOS ?? this.isSOS,
      isEncrypted: isEncrypted ?? this.isEncrypted,
      ttl: ttl ?? this.ttl,
      isRelayed: isRelayed ?? this.isRelayed,
      mediaPath: mediaPath ?? this.mediaPath,
      mediaType: mediaType ?? this.mediaType,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      base64Data: base64Data ?? this.base64Data,
      isPeerAnnounce: isPeerAnnounce ?? this.isPeerAnnounce,
      peerPublicKey: peerPublicKey ?? this.peerPublicKey,
      hopCount: hopCount ?? this.hopCount,
      profileData: profileData ?? this.profileData,
      signature: signature ?? this.signature,
      status: status ?? this.status,
      isAck: isAck ?? this.isAck,
      ackMessageId: ackMessageId ?? this.ackMessageId,
      ackType: ackType ?? this.ackType,
    );
  }

  /// แปลงออบเจกต์ NearbyMessage ให้เป็น Map (JSON Object) สำหรับแปลงเป็นไบต์ก่อนส่งผ่าน Bluetooth/Wi-Fi
  Map<String, dynamic> toJson() => {
    'id': id,
    'senderId': senderId,
    'senderName': senderName,
    'recipientId': recipientId,
    'recipientName': recipientName,
    'content': content,
    'timestamp': timestamp.toIso8601String(),
    'latitude': latitude,
    'longitude': longitude,
    'isLocation': isLocation,
    'isSOS': isSOS,
    'isEncrypted': isEncrypted,
    'ttl': ttl,
    'isRelayed': isRelayed,
    if (mediaType != null) 'mediaType': mediaType,
    if (durationSeconds != null) 'durationSeconds': durationSeconds,
    if (base64Data != null) 'base64Data': base64Data,
    'isPeerAnnounce': isPeerAnnounce,
    'peerPublicKey': peerPublicKey,
    'hopCount': hopCount,
    if (profileData != null) 'profileData': profileData,
    if (signature != null) 'signature': signature,
    'status': status,
    'isAck': isAck,
    'ackMessageId': ackMessageId,
    'ackType': ackType,
  };

  /// แปลงข้อมูล JSON ที่ได้รับจากโครงข่ายคลื่นวิทยุไร้สายกลับเป็นออบเจกต์ NearbyMessage
  factory NearbyMessage.fromJson(Map<String, dynamic> json) => NearbyMessage(
    id: json['id'] ?? '',
    senderId: json['senderId'] ?? 'unknown',
    senderName: json['senderName'] ?? 'Survivor',
    recipientId: json['recipientId'],
    recipientName: json['recipientName'],
    content: json['content'] ?? '',
    timestamp: json['timestamp'] != null
        ? DateTime.parse(json['timestamp'])
        : DateTime.now(),
    latitude: (json['latitude'] as num?)?.toDouble(),
    longitude: (json['longitude'] as num?)?.toDouble(),
    isLocation: json['isLocation'] ?? false,
    isSOS: json['isSOS'] ?? false,
    isEncrypted: json['isEncrypted'] ?? false,
    ttl: json['ttl'] ?? 3,
    isRelayed: json['isRelayed'] ?? false,
    mediaPath: json['mediaPath'],
    mediaType: json['mediaType'],
    durationSeconds: json['durationSeconds'],
    base64Data: json['base64Data'],
    isPeerAnnounce: json['isPeerAnnounce'] ?? false,
    peerPublicKey: json['peerPublicKey'],
    hopCount: json['hopCount'] ?? 1,
    profileData: json['profileData'] != null
        ? Map<String, String>.from(json['profileData'])
        : null,
    signature: json['signature'],
    status: json['status'] ?? 'SENDING',
    isAck: json['isAck'] ?? false,
    ackMessageId: json['ackMessageId'],
    ackType: json['ackType'],
  );
}

/// 🛡️ True LRU + TTL Bounded Cache Engine:
/// ระบบบริหารจัดการหน่วยความจำแคช Message ID ควบคุมขนาดเมมโมรีไม่ให้โตเกินขีดจำกัด (Bounded Memory Safety)
/// ทำการตัดลบไอดีเก่าสุด (LRU Eviction) เมื่อจำนวนเกิน 1,000 รายการ และล้างไอดีที่อายุเกิน 15 นาทีอัตโนมัติ (TTL Purge)
class LruMessageIdCache {
  static const int _maxEntries = 1000;
  static const Duration _ttl = Duration(minutes: 15);
  final Map<String, DateTime> _cache = {};

  bool contains(String id) {
    _cleanExpired();
    final timestamp = _cache.remove(id);
    if (timestamp != null) {
      _cache[id] = timestamp; // เลื่อนมาเป็น Most Recently Used
      return true;
    }
    return false;
  }

  void add(String id) {
    _cleanExpired();
    if (_cache.containsKey(id)) {
      _cache.remove(id);
    } else if (_cache.length >= _maxEntries) {
      _cache.remove(_cache.keys.first); // Evict Least Recently Used
    }
    _cache[id] = DateTime.now();
  }

  void _cleanExpired() {
    final now = DateTime.now();
    _cache.removeWhere((_, timestamp) => now.difference(timestamp) > _ttl);
  }

  void clear() => _cache.clear();
}


/// ============================================================================
/// 🌐 2. Core Service Engine: NearbyService
/// ตัวจัดการการสื่อสารออฟไลน์ระดับแอปพลิเคชัน (Singleton Pattern + Provider State Management)
/// ============================================================================
class NearbyService extends ChangeNotifier {
  // สร้าง Singleton Instance ให้เรียกใช้งานออบเจกต์ตัวเดียวตรงกันทั่วทั้งแอปพลิเคชัน
  static final NearbyService _instance = NearbyService._internal();
  factory NearbyService() => _instance;
  NearbyService._internal();

  /// ยุทธศาสตร์การสื่อสาร (Strategy Pattern):
  /// ใช้ Strategy.P2P_CLUSTER ซึ่งสนับสนุนเครือข่ายออฟไลน์แบบ Peer-to-Peer Ad-hoc Cluster (M2M)
  /// อนุญาตให้แต่ละอุปกรณ์ทำหน้าที่เป็นทั้งโหนดค้นหา (Discoverer) และโหนดโฆษณาสัญญาณ (Advertiser)
  final Strategy strategy = Strategy.P2P_CLUSTER;

  /// โควต้าจำนวนสายเชื่อมต่อตรง (Direct BLE Links) สูงสุดต่อ 1 เครื่อง
  /// จำกัดไว้ที่ 3 โหนดเพื่อให้เกิด Cluster Degree ที่เสถียรที่สุดบนชิป Android
  static const int maxDirectConnections = 3;

  String deviceName = "Survivor"; // ชื่อเรียกประจำอุปกรณ์ (Device Callsign)

  /// 🏷️ ชื่อที่ใช้ประกาศผ่าน Google Nearby BLE/Wi-Fi (Advertised Name)
  /// รูปแบบ: `BW:[nodeIdPrefix]:[safeName]` (เช่น `BW:a1b2c3d4e5f6:Surv`)
  /// ควบคุมขนาดไม่ให้เกิน 24 ไบต์เด็ดขาด เพื่อให้บรรจุใน Single BLE Legacy Advertising Frame (< 31B)
  String get advertisedName {
    final cleanId = nodeId.replaceFirst('node_', '');
    // 🛡️ ป้องกัน BLE Legacy Advertising Packet Overflow (>31 Bytes):
    // Prefix 'BW:$cleanId:' ใช้ 16 Bytes ดังนั้นชื่อ safeName ต้องไม่เกิน 8 Bytes (UTF-8)
    // เพื่อให้ขนาดรวมไม่เกิน 24 Bytes บรรจุลงกรอบ BLE 31 Bytes ได้อย่างปลอดภัย 100%
    String safeName = deviceName.trim();
    if (safeName.isEmpty) safeName = 'Node';
    List<int> bytes = utf8.encode(safeName);
    if (bytes.length > 8) {
      while (bytes.length > 8 && safeName.isNotEmpty) {
        safeName = safeName.substring(0, safeName.length - 1);
        bytes = utf8.encode(safeName);
      }
    }
    if (safeName.isEmpty) {
      safeName = cleanId.substring(0, min(4, cleanId.length));
    }
    return 'BW:$cleanId:$safeName';
  }

  /// 🧩 แยกวิเคราะห์รูปแบบชื่อ Advertised Name ที่สแกนพบ
  /// รองรับทั้งโหนดรุ่นใหม่ (BW:nodeIdPrefix:deviceName) และโหนดรุ่นเดิม (deviceName ปกติ)
  static ({String? peerNodeId, String peerName}) parseAdvertisedName(String rawName) {
    if (rawName.startsWith('BW:')) {
      final parts = rawName.split(':');
      if (parts.length >= 3) {
        final cleanId = parts[1].replaceFirst('node_', '');
        final name = parts.sublist(2).join(':');
        return (peerNodeId: 'node_$cleanId', peerName: name.isNotEmpty ? name : 'node_$cleanId');
      }
    }
    return (peerNodeId: null, peerName: rawName);
  }

  /// ⚠️ ข้อความแจ้งเตือนสถานะฮาร์ดแวร์ (null หากระบบพร้อม)
  String? hardwareWarningMessage;
  /// 💡 ข้อความแนะนำประสิทธิภาพฮาร์ดแวร์ (เช่น แนะนำให้เปิด Wi-Fi ควบคู่บลูทูธ)
  String? hardwareTipMessage;
  bool isLocationServiceEnabled = true;
  bool isWifiEnabled = true;

  /// 🛑 สถานะการหยุด Discovery ชั่วคราว (เมื่อ Direct Connections เต็ม 4/4 เพื่อประหยัดแบนด์วิดท์)
  bool isDiscoveryPaused = false;

  /// 🛑 ธงระบุว่าผู้ใช้สั่งหยุดเครือข่ายฉุกเฉินด้วยตนเอง (User Explicit Stop)
  /// ป้องกัน Zombie Auto-Reconnect ลูปแอบปลุกสแกนเนอร์ขึ้นมาเองเมื่อผู้ใช้สั่งปิด
  bool _isManuallyStopped = false;

  /// ⏱️ ตารางบันทึกเวลามีการเคลื่อนไหวของข้อมูลล่าสุดในระดับ Endpoint (endpointId -> DateTime)
  /// ใช้สำหรับ Liveness Watchdog ตรวจจับโหนดที่ปิดบลูทูธเงียบๆ เพื่อตัด Ghost Node ทิ้งทันที
  final Map<String, DateTime> _endpointLastActivity = {};

  /// ⏳ Negative Caching: ตารางหน่วงเวลาสำหรับ Endpoint ที่เชื่อมต่อล้มเหลว (endpointId -> expireAt)
  /// ป้องกันการยิงคำขอเชื่อมต่อซ้ำรัวๆ รบกวนช่องสัญญาณ BLE
  final Map<String, DateTime> _failedConnectionCooldowns = {};

  /// 🏷️ แคชชื่อของ Endpoint ที่อยู่ระหว่าง Handshake (endpointId -> peerDisplayName)
  final Map<String, String> _pendingPeerNames = {};

  /// 🏷️ แคช Node ID ของ Endpoint ที่อยู่ระหว่าง Handshake (endpointId -> peerNodeId)
  final Map<String, String> _pendingPeerNodeIds = {};

  /// 📜 ชุดบันทึกไอดีซองจดหมายคนเดินสารที่ส่งมอบถึงมือผู้รับแล้ว เพื่อรอแจ้งใบเสร็จให้ผู้ส่งต้นทาง
  final Set<String> _deliveredMuleReceipts = {};

  /// 🛡️ แคชกันยิง Data Mule ซ้ำทุก 6 วินาทีในเซสชันเชื่อมต่อเดียวกัน (Anti-Relay Storm)
  /// บันทึก peerNodeId -> Set ของ envelopeId ที่ส่ง MULE_RELAY / DELIVERY_RECEIPT ให้แล้ว
  final Map<String, Set<String>> _relayedMuleEnvelopesToPeer = {};
  final Map<String, Set<String>> _sentMuleReceiptsToPeer = {};

  /// ⏱️ หน่วงเวลารอบการส่งมอบตรง (DELIVER) ต่อคู่ (peerNodeId::envelopeId) ป้องกันการยิงซ้ำถี่ทุก 6 วิ
  final Map<String, DateTime> _lastMuleDeliverAttempt = {};
  static const Duration _muleDeliverRetryCooldown = Duration(seconds: 15);

  @visibleForTesting
  bool shouldRelayMuleToPeer(String peerNodeId, String envelopeId) {
    final sentSet = _relayedMuleEnvelopesToPeer[peerNodeId];
    return sentSet == null || !sentSet.contains(envelopeId);
  }

  @visibleForTesting
  void recordMuleRelayedToPeer(String peerNodeId, String envelopeId) {
    _relayedMuleEnvelopesToPeer.putIfAbsent(peerNodeId, () => <String>{}).add(envelopeId);
  }

  @visibleForTesting
  bool shouldSendMuleReceiptToPeer(String peerNodeId, String envelopeId) {
    final sentSet = _sentMuleReceiptsToPeer[peerNodeId];
    return sentSet == null || !sentSet.contains(envelopeId);
  }

  @visibleForTesting
  void recordMuleReceiptSentToPeer(String peerNodeId, String envelopeId) {
    _sentMuleReceiptsToPeer.putIfAbsent(peerNodeId, () => <String>{}).add(envelopeId);
  }

  @visibleForTesting
  void clearMuleSyncCacheForPeer(String peerNodeId) {
    _relayedMuleEnvelopesToPeer.remove(peerNodeId);
    _sentMuleReceiptsToPeer.remove(peerNodeId);
    _lastMuleDeliverAttempt.removeWhere((k, _) => k.startsWith('$peerNodeId::'));
  }

  DateTime? _lastForceRescanTime;

  /// ⏱️ ขีดจำกัดเวลาเงียบเพื่อพิจารณาว่าสายเชื่อมต่อเดิมขาดจริง (Stale Link Timeout)
  /// ตั้งไว้ที่ 25 วินาที เพื่อให้ครอบคลุมรอบ Heartbeat (ทุก 6s) และ Active Ping Probe (ที่ 15s)
  /// ป้องกันไม่ให้การสแกนพบ Beacon จากเครื่องเดิมในอากาศมาสั่งตัดสายเชื่อมต่อที่ยังทำงานได้ดีอยู่
  static const int defaultStaleLinkTimeoutSeconds = 25;
  int staleLinkTimeoutSeconds = defaultStaleLinkTimeoutSeconds;

  /// 🛡️ ตรวจสอบว่ามีเพื่อนโหนดนี้เชื่อมต่ออยู่แล้ว หรืออยู่ระหว่างขอเชื่อมต่อหรือไม่
  /// ป้องกัน Duplicate Connection Request ซ้ำซ้อน ซึ่งเป็นสาเหตุหลักที่ทำให้คลัสเตอร์ 3 โหนดหลุดล้มระเนระนาด
  @visibleForTesting
  bool isPeerAlreadyConnectedOrPending({
    String? peerNodeId,
    required String peerDisplayName,
    required String endpointId,
  }) {
    if (connectedDevices.containsKey(endpointId)) return true;
    if (_pendingConnectionEndpoints.contains(endpointId)) return true;
    if (peerNodeId != null) {
      final existingPeer = discoveredMeshPeers[peerNodeId];
      if (existingPeer != null &&
          existingPeer.hopCount == 1 &&
          existingPeer.directEndpoint != null &&
          connectedDevices.containsKey(existingPeer.directEndpoint)) {
        if (existingPeer.directEndpoint == endpointId) return true;
        final lastAct = _endpointLastActivity[existingPeer.directEndpoint!] ?? existingPeer.lastSeen;
        // 🛡️ ป้องกันตัดสายผิดพลาด: เฉพาะเมื่อโหนดเดิมเงียบสนิทเกิน 25 วินาที (หลุดจริง) จึงจะยอมรับ Endpoint ใหม่
        if (DateTime.now().difference(lastAct).inSeconds > staleLinkTimeoutSeconds) {
          debugPrint('[Nearby Reconnect] 🔄 Stale link ${existingPeer.directEndpoint} for $peerNodeId silent >${staleLinkTimeoutSeconds}s. Superseding with $endpointId.');
          try {
            Nearby().disconnectFromEndpoint(existingPeer.directEndpoint!).catchError((_) => 0);
          } catch (_) {}
          _handleEndpointDisconnected(existingPeer.directEndpoint!, source: 'StaleLinkSuperseded');
          return false;
        }
        return true;
      }
    }
    // สำหรับชื่อที่ไม่ใช่ชื่อ Default Callsign ทั่วไป
    final lower = peerDisplayName.toLowerCase();
    final isGeneric = lower == 'survivor' ||
        lower == 'nearby peer' ||
        lower.startsWith('survivor_') ||
        lower.startsWith('survivor #');
    if (!isGeneric) {
      if (connectedDevices.containsValue(peerDisplayName)) {
        // ⚡ ตรวจสอบ Stale Link สำหรับชื่อแสดงผลเฉพาะบุคคล (Custom Callsign)
        final oldEpEntry = connectedDevices.entries
            .where((e) => e.value.toLowerCase() == lower && e.key != endpointId)
            .firstOrNull;
        if (oldEpEntry != null && _endpointLastActivity.containsKey(oldEpEntry.key)) {
          final lastAct = _endpointLastActivity[oldEpEntry.key]!;
          if (DateTime.now().difference(lastAct).inSeconds > staleLinkTimeoutSeconds) {
            debugPrint('[Nearby Reconnect] 🔄 Stale name link ${oldEpEntry.key} for $peerDisplayName silent >${staleLinkTimeoutSeconds}s. Superseding with $endpointId.');
            try {
              Nearby().disconnectFromEndpoint(oldEpEntry.key).catchError((_) => 0);
            } catch (_) {}
            _handleEndpointDisconnected(oldEpEntry.key, source: 'StaleNameLinkSuperseded');
            return false;
          }
        }
        return true;
      }
      if (_pendingPeerNames.containsValue(peerDisplayName)) return true;
    }
    return false;
  }

  bool _isPeerAlreadyConnectedOrPending({
    String? peerNodeId,
    required String peerDisplayName,
    required String endpointId,
  }) => isPeerAlreadyConnectedOrPending(
    peerNodeId: peerNodeId,
    peerDisplayName: peerDisplayName,
    endpointId: endpointId,
  );

  /// 🔍 ตรวจสอบความพร้อมของฮาร์ดแวร์ก่อนเปิดสแกน
  /// ป้องกัน Silent Failure บน Android เมื่อ GPS/Location Services ถูกปิดที่ระดับระบบ
  /// และแนะนำให้เปิด Wi-Fi ควบคู่บลูทูธเพื่อความเร็วสูงสุดในการจับคู่ Nearby Connections
  Future<bool> checkHardwareReadiness() async {
    try {
      isLocationServiceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isLocationServiceEnabled) {
        hardwareWarningMessage = 'บริการตำแหน่ง (GPS) ปิดอยู่ กรุณาเปิดเพื่อให้บลูทูธค้นหาอุปกรณ์ได้';
      } else {
        hardwareWarningMessage = null;
      }

      // 📶 ตรวจสอบสถานะ Wi-Fi: หากปิดอยู่ ให้แนะนำผู้ใช้เพื่อเพิ่มสปีดการจับคู่ 3-5 เท่า
      try {
        final connResults = await Connectivity().checkConnectivity();
        isWifiEnabled = connResults.contains(ConnectivityResult.wifi);
        if (!isWifiEnabled) {
          hardwareTipMessage = 'เปิด Wi-Fi ควบคู่บลูทูธ ช่วยให้ค้นหาและจับคู่เครื่องได้เร็วขึ้น 3-5 เท่า (ไม่จำเป็นต้องต่ออินเทอร์เน็ต)';
        } else {
          hardwareTipMessage = null;
        }
      } catch (_) {}

      notifyListeners();
      return isLocationServiceEnabled;
    } catch (e) {
      debugPrint('[Nearby Hardware] Error checking hardware readiness: $e');
      return true;
    }
  }

  void _setFailedCooldown(String endpointId) {
    _failedConnectionCooldowns[endpointId] =
        DateTime.now().add(const Duration(seconds: 3));
  }

  Map<String, String> connectedDevices = {}; // ตารางเก็บอุปกรณ์ที่เชื่อมต่อโดยตรง (endpointId -> deviceName)
  List<NearbyMessage> messages = [];         // รายการข้อความแชททั้งหมดในเซสชัน

  /// 📌 รายการประกาศฉุกเฉินสาธารณะออฟไลน์ (Offline Notice Board @ #mesh)
  List<MeshNotice> notices = [];

  /// 🌐 ตารางจัดเก็บข้อมูลโหนดที่ค้นพบในเครือข่าย Multi-hop Mesh (peerId -> MeshPeer)
  final Map<String, MeshPeer> discoveredMeshPeers = {};
  Timer? _peerAnnounceTimer;

  /// 🌐 ตรวจสอบสถานะการเชื่อมต่อจริงของโหนดในโครงข่าย Mesh แบบ Real-time
  /// ป้องกัน Ghost Node (สถานะค้าง): หากเครื่องเราไม่มีอุปกรณ์เชื่อมต่อตรงเหลืออยู่เลย
  /// หรือโหนดเงียบหายไปเกินเกณฑ์เวลา Heartbeat Timeout จะถือว่า Offline ทันที
  PeerConnectionStatus getPeerConnectionStatus(MeshPeer peer) {
    // 1. หากเครื่องเราไม่มีบลูทูธเชื่อมต่อกับอุปกรณ์ใดๆ เลย หรือโหนดถูกระบุว่าหลุด (hopCount >= 99) ต้องเป็น Offline ทันที
    if (connectedDevices.isEmpty || peer.hopCount >= 99 || !peer.isReachable) {
      return PeerConnectionStatus.offline;
    }

    final diff = DateTime.now().difference(peer.lastSeen);

    // 2. 🟢 Direct Link Priority Guard:
    // หากมี directEndpoint อยู่ใน connectedDevices แสดงว่าเป็น 1 Hop ต่อตรงแน่นอน 100%
    if (peer.directEndpoint != null && connectedDevices.containsKey(peer.directEndpoint)) {
      if (diff.inSeconds <= 45) {
        return PeerConnectionStatus.direct;
      }
    }

    final rEndpoint = _reversePathTable[peer.peerId];

    // กรณีเป็น Direct BLE Node (1 hop)
    if (peer.hopCount == 1) {
      if (diff.inSeconds > 45) {
        return PeerConnectionStatus.offline;
      }
      if (peer.directEndpoint != null && connectedDevices.containsKey(peer.directEndpoint)) {
        return PeerConnectionStatus.direct;
      }
      // ตรวจสอบกับชื่ออุปกรณ์ต่อตรง (กรณีโหนดต่อตรงแต่ Endpoint ID เปลี่ยน)
      if (connectedDevices.containsValue(peer.peerName)) {
        return PeerConnectionStatus.direct;
      }
      // หากสายต่อตรงหลุดไปแล้ว แต่มีเส้นทางผ่านโหนดสะพานที่เชื่อมต่ออยู่ ให้ปรับเป็น Relayed
      if (rEndpoint != null && connectedDevices.containsKey(rEndpoint)) {
        return PeerConnectionStatus.relayed;
      }
      return PeerConnectionStatus.offline;
    }

    // 3. 🟣 Multi-hop Relayed Node (2+ hops)
    if (peer.isReachable) {
      if (diff.inSeconds > 60) {
        return PeerConnectionStatus.offline;
      }
      // ตรวจสอบว่าเส้นทาง Reverse Path สำหรับโหนดนี้ยังชี้ไปยังโหนดตรงที่เชื่อมต่ออยู่หรือไม่
      final nextHopEndpoint = rEndpoint ?? (peer.hopCount > 1 ? peer.directEndpoint : null);
      if (nextHopEndpoint != null && connectedDevices.containsKey(nextHopEndpoint)) {
        return PeerConnectionStatus.relayed;
      }
      return PeerConnectionStatus.offline;
    }

    return PeerConnectionStatus.offline;
  }

  @visibleForTesting
  void clearReversePathsForTesting() {
    _reversePathTable.clear();
  }

  /// 🧭 ดึงค่า Reverse Path Endpoint สำหรับโหนดปลายทาง
  String? getReversePath(String peerId) => _reversePathTable[peerId];

  /// 🛡️ ตารางบันทึก Endpoint ที่กำลังอยู่ระหว่าง Handshake / Request Connection
  /// ป้องกัน Dual-Initiator Collision เมื่อทั้ง 2 ฝั่งค้นพบกันพร้อมกัน
  final Set<String> _pendingConnectionEndpoints = {};

  /// 🛡️ ป้องกัน Broadcast Storming (LRU + TTL Bounded Deduplication Check):
  /// ใช้ LruMessageIdCache ควบคุมขนาดหน่วยความจำคงที่ จำกัด 1,000 ไอดี ล้างไอดีเก่าเกิน 15 นาที
  final LruMessageIdCache _processedMessageIds = LruMessageIdCache();

  /// 🧭 Dynamic Reverse Path Routing Table (RPRT):
  /// บันทึกเส้นทางย้อนกลับ (Message ID / Sender ID -> Endpoint ID ที่ส่งข้อมูลมา)
  /// ใช้ส่งแพ็กเก็ต ACK ย้อนกลับแบบ Unicast โดยไม่ต้องสุ่ม Flood ทั้งเครือข่าย
  final Map<String, String> _reversePathTable = {};

  // --- 🛰️ Tactical Mesh Relay Real-time Metrics & Diagnostics ---
  int relayedPacketCount = 0;
  int relayedPublicCount = 0;
  int relayedPrivateCount = 0;
  DateTime? lastRelayedPacketTime;
  String? lastRelayedPacketInfo;
  String? lastTraceAckResult;

  /// ตรวจสอบว่าเครื่องเรากำลังทำหน้าที่เป็นโหนดสะพานรีเลย์ (Relay Bridge) อยู่หรือไม่
  /// ต้องเชื่อมต่อตั้งแต่ 2 โหนดขึ้นไป และมีโหนดในเครือข่ายที่ต้องพึ่งพาการรีเลย์ หรือเพิ่งมีการ Forward ข้อมูลจริง
  bool get isRelayBridgeActive {
    if (connectedDevices.length < 2) return false;

    // 1) มีโหนดในตารางค้นพบที่เป็นมัลติฮอป (hopCount > 1) และต้องพึ่งพาการรีเลย์
    final hasRelayedPeers = discoveredMeshPeers.values.any((p) {
      return p.hopCount > 1 && getPeerConnectionStatus(p) == PeerConnectionStatus.relayed;
    });
    if (hasRelayedPeers) return true;

    // 2) หรือเพิ่งมีการ Forward / Relay แพ็กเก็ตจริงในเครือข่ายภายใน 60 วินาทีที่ผ่านมา
    if (lastRelayedPacketTime != null &&
        DateTime.now().difference(lastRelayedPacketTime!).inSeconds <= 60) {
      return true;
    }

    return false;
  }



  void recordRelayedPacket({required bool isPrivate, required String info}) {
    relayedPacketCount++;
    if (isPrivate) {
      relayedPrivateCount++;
    } else {
      relayedPublicCount++;
    }
    lastRelayedPacketTime = DateTime.now();
    lastRelayedPacketInfo = info;
    notifyListeners();
  }

  @visibleForTesting
  void setReversePathForTesting(String peerId, String endpointId) {
    _reversePathTable[peerId] = endpointId;
  }

  @visibleForTesting
  void setEndpointActivityForTesting(String endpointId, DateTime time) {
    _endpointLastActivity[endpointId] = time;
  }

  bool isAdvertising = false; // สถานะกำลังกระจายสัญญาณ
  bool isDiscovering = false; // สถานะกำลังสแกนหาสัญญาณ

  /// 💬 ห้องแชทส่วนตัวที่กำลังเปิดอยู่ในขณะนี้ (peerId) เพื่อไม่ให้แจ้งเตือนซ้ำหากกำลังคุยกันอยู่
  String? activeChatPeerId;

  // --- 🎒 Data Mule (Store-Carry-and-Forward Mesh Carrier) ---
  bool isDataMuleEnabled = true;
  List<MuleEnvelope> carriedEnvelopes = [];
  Future<void> loadCarriedEnvelopes() async {
    carriedEnvelopes = await ChatDatabaseHelper.instance.getAllCarriedEnvelopes();
    notifyListeners();
  }
  void toggleDataMule(bool enabled) {
    isDataMuleEnabled = enabled;
    notifyListeners();
  }
  Future<void> deleteCarriedEnvelope(String envelopeId) async {
    await ChatDatabaseHelper.instance.deleteMuleEnvelope(envelopeId);
    await loadCarriedEnvelopes();
  }

  /// 🐕 Watchdog Timer สำหรับตรวจสอบและฟื้นฟู Discovery หากไม่พบโหนดนานผิดปกติ
  Timer? _discoveryWatchdogTimer;

  // --- 🚦 Anti-Flood & Rate Limiting System ---
  /// บันทึกเวลาที่ส่งข้อความตัวอักษร 5 ครั้งล่าสุด เพื่อคำนวณ Rate limit (Sliding Window: สูงสุด 5 ข้อความ ใน 5 วินาที)
  final List<DateTime> _recentTextTimestamps = [];

  /// บันทึกเวลาส่ง SOS ครั้งล่าสุด (Cooldown 3 วินาที)
  DateTime? _lastSosTime;

  /// บันทึกเวลาส่งมีเดีย/เสียง/รูปภาพ ครั้งล่าสุด (Cooldown 4 วินาที)
  DateTime? _lastMediaTime;

  /// ความยาวสูงสุดของข้อความตัวอักษร (1,000 ตัวอักษร)
  static const int maxMessageLength = 1000;

  /// 🚦 ตรวจสอบว่าสามารถส่งข้อความประเภทนี้ได้หรือไม่ (คืนค่า null หากส่งได้ หรือคืนข้อความเตือนหากติด Rate Limit)
  String? checkRateLimit({
    required String type, // 'TEXT', 'SOS', 'MEDIA', 'LOCATION'
    String? content,
  }) {
    final now = DateTime.now();

    if (type == 'TEXT') {
      if (content != null && content.length > maxMessageLength) {
        return 'ข้อความยาวเกินกำหนด (สูงสุด $maxMessageLength ตัวอักษร)';
      }
      // ทำความสะอาด timestamps ที่เก่ากว่า 5 วินาที
      _recentTextTimestamps.removeWhere((t) => now.difference(t).inSeconds >= 5);
      if (_recentTextTimestamps.length >= 5) {
        return 'ส่งข้อความถี่เกินไป กรุณารอสักครู่ (จำกัด 5 ข้อความ/5 วินาที)';
      }
    } else if (type == 'SOS') {
      if (_lastSosTime != null && now.difference(_lastSosTime!).inSeconds < 3) {
        final remaining = 3 - now.difference(_lastSosTime!).inSeconds;
        return 'กรุณารอ $remaining วินาทีก่อนส่งสัญญาณ SOS ซ้ำ';
      }
    } else if (type == 'MEDIA') {
      if (_lastMediaTime != null && now.difference(_lastMediaTime!).inSeconds < 4) {
        final remaining = 4 - now.difference(_lastMediaTime!).inSeconds;
        return 'กรุณารอ $remaining วินาทีก่อนส่งไฟล์สื่อ/เสียงซ้ำ';
      }
    }
    return null;
  }

  void _recordSendTimestamp({required String type}) {
    final now = DateTime.now();
    if (type == 'TEXT') {
      _recentTextTimestamps.add(now);
    } else if (type == 'SOS') {
      _lastSosTime = now;
    } else if (type == 'MEDIA') {
      _lastMediaTime = now;
    }
  }

  // --- 🛡️ Ingress & Relay Rate Limiter (ป้องกัน Flood/DoS Attack ฝั่งรับและรีเลย์) ---
  /// บันทึกประวัติเวลาที่ได้รับแพ็กเก็ตจากแต่ละ senderId (senderId -> List of Timestamps)
  final Map<String, List<DateTime>> _ingressTimestamps = {};

  /// บันทึกรายการ senderId ที่ถูกระงับชั่วคราวเนื่องจากพยายาม Flood (senderId -> expireAt)
  final Map<String, DateTime> _ingressBlacklist = {};

  /// 🛡️ ตรวจสอบว่าแพ็กเก็ตจาก senderId นี้ได้รับอนุญาตให้ประมวลผลและรีเลย์หรือไม่
  /// - จำกัดไม่เกิน 10 แพ็กเก็ตใน 5 วินาที ต่อ 1 senderId (เฉพาะ Live User Message)
  /// - หากเป็น Historical Sync หรือ Control Packet (Ack/Announce/SOS) จะไม่ถูกจำกัด
  /// - หากเกิน 20 แพ็กเก็ตใน 5 วินาที จะถูก Blacklist ชั่วคราว 60 วินาที
  bool _checkIngressRateLimit(String senderId, {bool isSystemOrHistorical = false}) {
    if (senderId.isEmpty || isSystemOrHistorical) return true;
    final now = DateTime.now();

    // 1. ตรวจสอบสถานะ Blacklist ชั่วคราว
    final blacklistedUntil = _ingressBlacklist[senderId];
    if (blacklistedUntil != null) {
      if (now.isBefore(blacklistedUntil)) {
        debugPrint('[INGRESS GUARD] 🚫 Sender $senderId is in cooldown blacklist. Dropped packet.');
        return false;
      } else {
        _ingressBlacklist.remove(senderId); // พ้นกำหนดโทษแบน
      }
    }

    // 2. ตรวจสอบ Sliding Window 5 วินาที
    final timestamps = _ingressTimestamps.putIfAbsent(senderId, () => []);
    timestamps.removeWhere((t) => now.difference(t).inSeconds >= 5);

    if (timestamps.length >= 20) {
      // พยายาม Flood รุนแรง -> แบน 60 วินาที
      _ingressBlacklist[senderId] = now.add(const Duration(seconds: 60));
      debugPrint('[INGRESS GUARD] 🚨 Excessive flooding from $senderId! Blacklisted for 60s.');
      return false;
    }

    if (timestamps.length >= 10) {
      // เกินเพดาน 10 msg/5s -> ดรอปทิ้ง
      debugPrint('[INGRESS GUARD] ⚠️ Rate limit exceeded from $senderId (${timestamps.length} pkts/5s). Dropped.');
      return false;
    }

    timestamps.add(now);
    return true;
  }

  // ระบบแจ้งเตือนภายในเครื่อง (Local System Notification)
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  /// 🆔 รหัสประจำตัวโหนดถาวร (Persistent Cryptographic Node ID)
  String get nodeId => CryptoMeshService.nodeId;

  /// 🚀 เริ่มต้นการทำงานของระบบแจ้งเตือน โหลดข้อมูลโปรไฟล์ และเตรียม X25519 Keys
  Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);
    await _notifications.initialize(initializationSettings);

    // เตรียม Cryptographic Keys ก่อนเพื่อนำ nodeId มาใช้สร้าง Callsign เริ่มต้น
    await CryptoMeshService.initKeys();
    await IdentityService.instance.init();
    await updateProfileInfo();

    // 🧹 ลบข้อความสาธารณะที่เก่าเกิน 24 ชั่วโมง และข้อความออฟไลน์/แพ็กเก็ตที่หมดอายุก่อนโหลดขึ้น RAM
    await ChatDatabaseHelper.instance.purgeExpiredPublicMessages();
    ChatDatabaseHelper.instance.purgeExpiredPending();
    ChatDatabaseHelper.instance.purgeExpiredProcessedPackets();
    await ChatDatabaseHelper.instance.purgeExpiredNotices();
    await loadNotices();
    await ChatDatabaseHelper.instance.purgeExpiredMuleEnvelopes();
    await ChatDatabaseHelper.instance.purgeExpiredMuleReceipts();
    await loadCarriedEnvelopes();
    final persistedReceipts = await ChatDatabaseHelper.instance.getActiveMuleReceipts();
    _deliveredMuleReceipts.addAll(persistedReceipts);

    // 📦 โหลดประวัติข้อความล่าสุดทั้งแชทสาธารณะและแชทส่วนตัวจากฐานข้อมูล SQLite (ควบคุมขนาด Memory)
    final storedMessages = await ChatDatabaseHelper.instance.getRecentMessages(
      publicLimit: 100,
      privateLimit: 300,
    );
    if (storedMessages.isNotEmpty) {
      mergeLoadedMessages(storedMessages);
      notifyListeners();
    }
  }

  /// 📖 โหลดประวัติแชทส่วนตัวของคู่สนทนาเฉพาะห้องจาก SQLite เข้าสู่ RAM (สำหรับข้อความเก่ากว่าโควตาตอนเปิดแอป)
  Future<void> loadPrivateConversationHistory(
    String peerId, {
    int limit = 200,
  }) async {
    final stored = await ChatDatabaseHelper.instance.getMessagesByConversation(
      'PEER_$peerId',
      limit: limit,
    );
    if (stored.isNotEmpty) {
      final changed = mergeLoadedMessages(stored);
      if (changed) {
        notifyListeners();
      }
    }
  }

  /// 🧩 รวมข้อความที่โหลดจาก SQLite เข้ากับ `messages` ใน RAM โดยไม่ให้ซ้ำซ้อนและเรียงเวลาใหม่สุดขึ้นก่อน
  @visibleForTesting
  bool mergeLoadedMessages(List<NearbyMessage> loaded) {
    if (loaded.isEmpty) return false;
    final existingIds = messages.map((m) => m.id).toSet();
    bool addedAny = false;
    for (final msg in loaded) {
      if (!existingIds.contains(msg.id)) {
        messages.add(msg);
        existingIds.add(msg.id);
        addedAny = true;
      }
    }
    if (addedAny) {
      messages.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    }
    return addedAny;
  }

  /// 🏷️ สร้างนามเรียกขานฉุกเฉินตามด้วยตัวเลข (เช่น "Survivor #1234")
  /// คำนวณรหัสตัวเลข 4 หลักจาก nodeId แบบ Deterministic เพื่อให้อุปกรณ์เดิมได้หมายเลขเดิมเสมอ
  static String generateTacticalCallsign(String nodeId) {
    if (nodeId.isEmpty) return 'Survivor #1000';
    int hash = 0;
    for (int i = 0; i < nodeId.length; i++) {
      hash = (hash * 31 + nodeId.codeUnitAt(i)) & 0x7FFFFFFF;
    }
    final numSuffix = (hash % 9000) + 1000;
    return 'Survivor #$numSuffix';
  }

  /// 👤 ดึงข้อมูลชื่อผู้ใช้จาก ProfileService เพื่อตั้งเป็น Callsign และอัปเดตข้อมูลทางการแพทย์ในเครือข่าย Mesh
  Future<void> updateProfileInfo() async {
    final profile = await ProfileService.getProfile();
    final name = profile['name'] ?? '';
    final isAnonymous = profile['anonymousMode'] == 'true';
    final oldName = deviceName;

    final defaultCallsign = generateTacticalCallsign(nodeId);

    // 👤 ตรวจสอบโหมดไม่ระบุตัวตน (Anonymous / Ghost Mode)
    if (isAnonymous) {
      deviceName = defaultCallsign;
    } else if (name.trim().isNotEmpty) {
      deviceName = name.trim();
    } else {
      deviceName = defaultCallsign;
    }

    // ล้างรายชื่อเครื่องตนเองชื่อเก่าออกจากรายการอุปกรณ์เชื่อมต่อ ป้องกันชื่อซ้ำ
    if (oldName != deviceName) {
      connectedDevices.removeWhere(
        (id, peerName) => peerName == oldName || peerName == deviceName,
      );
    }

    // สร้าง Emergency Profile ตามการตั้งค่า Privacy Controls
    final sanitizedProfile = _buildSanitizedProfile(profile);

    // อัปเดตข้อมูลโหนดเครื่องตนเองใน discoveredMeshPeers ทันที
    discoveredMeshPeers[nodeId] = MeshPeer(
      peerId: nodeId,
      peerName: deviceName,
      publicKeyHex: CryptoMeshService.myPublicKeyHex,
      hopCount: 1,
      lastSeen: DateTime.now(),
      emergencyProfile: sanitizedProfile,
    );

    notifyListeners();

    // 🔄 หากชื่อเปลี่ยนไป และกำลังเปิด Advertising อยู่ ให้รีสตาร์ท Advertising ด้วยชื่อใหม่ทันที
    if (oldName != deviceName && isAdvertising) {
      await _restartAdvertisingInternal();
    }

    // หากเปิดระบบ Mesh อยู่ ให้กระจายข้อมูลโปรไฟล์ใหม่ให้เพื่อนในเครือข่ายรับทราบทันที
    if (isAdvertising || isDiscovering || connectedDevices.isNotEmpty) {
      broadcastPeerAnnounce();
    }
  }

  /// 🛡️ สร้าง Map ข้อมูลโปรไฟล์ทางการแพทย์ฉุกเฉินสำหรับส่งผ่าน Mesh (Privacy Filtered)
  Map<String, String> _buildSanitizedProfile(Map<String, String> profile) {
    final shareMedical = profile['shareMedicalInfo'] != 'false'; // default true
    final minimalMedical = profile['minimalMedicalInfo'] == 'true'; // default false

    // 🔒 โหมดปิดการแชร์ข้อมูลการแพทย์ทั้งหมด (Complete Privacy Protection)
    if (!shareMedical) {
      return {
        'name': deviceName,
        'isPrivacyProtected': 'true',
      };
    }

    // 🩺 โหมดแชร์เฉพาะข้อมูลกู้ชีพวิกฤต (Minimal First-Aid: เฉพาะกรุ๊ปเลือด + แพ้ยา)
    if (minimalMedical) {
      return {
        'name': deviceName,
        if (profile['bloodType'] != null && profile['bloodType']!.isNotEmpty)
          'bloodType': profile['bloodType']!,
        if (profile['allergies'] != null && profile['allergies']!.isNotEmpty)
          'allergies': profile['allergies']!,
        'isMinimalShared': 'true',
      };
    }

    // 📋 โหมดมาตรฐาน: แชร์ข้อมูลสุขภาพครบถ้วนเพื่อการช่วยเหลือยามฉุกเฉิน
    return {
      'name': deviceName,
      if (profile['bloodType'] != null && profile['bloodType']!.isNotEmpty)
        'bloodType': profile['bloodType']!,
      if (profile['allergies'] != null && profile['allergies']!.isNotEmpty)
        'allergies': profile['allergies']!,
      if (profile['conditions'] != null && profile['conditions']!.isNotEmpty)
        'conditions': profile['conditions']!,
      if (profile['hospitalPref'] != null && profile['hospitalPref']!.isNotEmpty)
        'hospitalPref': profile['hospitalPref']!,
      if (profile['organDonor'] != null && profile['organDonor']!.isNotEmpty)
        'organDonor': profile['organDonor']!,
      if (profile['age'] != null && profile['age']!.isNotEmpty)
        'age': profile['age']!
      else if (profile['dob'] != null && profile['dob']!.isNotEmpty)
        'age': ProfileService.calculateAge(profile['dob']!),
      if (profile['weight'] != null && profile['weight']!.isNotEmpty)
        'weight': profile['weight']!,
      if (profile['height'] != null && profile['height']!.isNotEmpty)
        'height': profile['height']!,
      if (profile['insurance'] != null && profile['insurance']!.isNotEmpty)
        'insurance': profile['insurance']!,
    };
  }


  /// 🔑 ร้องขอสิทธิ์ในการใช้บลูทูธ, ตำแหน่ง GPS, และการแจ้งเตือน (จำเป็นสำหรับแจ้งเตือนข้อความฉุกเฉินและ BLE)
  Future<bool> checkPermissions() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.location,
      Permission.bluetoothScan,
      Permission.bluetoothAdvertise,
      Permission.bluetoothConnect,
      Permission.nearbyWifiDevices,
      Permission.notification,
    ].request();

    bool isLocationGranted = statuses[Permission.location]?.isGranted ?? false;
    if (!isLocationGranted) return false;

    bool bluetoothGranted =
        (statuses[Permission.bluetoothScan]?.isGranted ?? true) &&
        (statuses[Permission.bluetoothAdvertise]?.isGranted ?? true) &&
        (statuses[Permission.bluetoothConnect]?.isGranted ?? true);

    return isLocationGranted && bluetoothGranted;
  }

  /// 📶 เปิดสวิตช์เครือข่ายฉุกเฉินออฟไลน์ (เริ่มต้นทั้ง Advertising และ Discovery)
  /// พร้อม Jitter, Cool-down, และ Auto-Retry Loop ป้องกัน BLE Packet Collision & Android Throttling
  Future<void> startEmergencyNetwork() async {
    // 🔍 ตรวจสอบความพร้อมของระบบตำแหน่งและบลูทูธก่อนเริ่มสแกน
    await checkHardwareReadiness();

    final hasPerm = await checkPermissions();
    if (!hasPerm) {
      debugPrint("Nearby: Missing permissions");
      return;
    }

    try {
      if (isAdvertising || isDiscovering) {
        await stopEmergencyNetwork();
      }
      _isManuallyStopped = false;

      // ⏳ Warm-up Delay 300ms ให้ระบบปฏิบัติการ Android และชิป Bluetooth เคลียร์ GATT Server ให้เรียบร้อย
      await Future.delayed(const Duration(milliseconds: 300));

      // 🎲 1. Randomized Startup Jitter (80ms - 200ms) ป้องกันสองเครื่องชนกันในเสี้ยววินาทีเดียวกัน
      final jitterMs = 80 + Random().nextInt(120);
      await Future.delayed(Duration(milliseconds: jitterMs));

      // ----------------------------------------------------------------------
      // Step 1: Start Advertising (ลองเปิดโฆษณาสัญญาณด้วย Retry Loop 4 ครั้ง)
      // ----------------------------------------------------------------------
      await _startAdvertisingInternal();

      // ⏳ หน่วงเวลา 200ms ระหว่าง Advertising และ Discovery เพื่อให้ BLE Radio พร้อมทำงาน
      await Future.delayed(const Duration(milliseconds: 200));

      // ----------------------------------------------------------------------
      // Step 2: Start Discovery (ลองเปิดสแกนค้นหาด้วย Retry Loop 4 ครั้ง)
      // ----------------------------------------------------------------------
      await _startDiscoveryInternal();

      _startPeerAnnounceTimer();
      _startDiscoveryWatchdog();
      notifyListeners();
    } catch (e) {
      debugPrint("Nearby Start Error: $e");
    }
  }

  /// 📡 เริ่มโฆษณาสัญญาณ BLE/Nearby ภายใน พร้อม Callback จับคู่ (Auto-Retry 4 ครั้ง)
  Future<bool> _startAdvertisingInternal() async {
    bool adSuccess = false;
    for (int attempt = 1; attempt <= 4; attempt++) {
      try {
        await Nearby().startAdvertising(
          advertisedName,
          strategy,
          onConnectionInitiated: (id, info) {
            _pendingConnectionEndpoints.add(id);
            final parsed = parseAdvertisedName(info.endpointName);
            _pendingPeerNames[id] = parsed.peerName;
            if (parsed.peerNodeId != null) {
              _pendingPeerNodeIds[id] = parsed.peerNodeId!;
            }
            _onConnectionInitiated(id, info);
          },
          onConnectionResult: (id, status) {
            _pendingConnectionEndpoints.remove(id);
            if (status == Status.CONNECTED) {
              _endpointLastActivity[id] = DateTime.now();
              _failedConnectionCooldowns.remove(id);
              final pName = _pendingPeerNames.remove(id) ?? connectedDevices[id] ?? 'Nearby Peer';
              final pNodeId = _pendingPeerNodeIds.remove(id);
              connectedDevices[id] = pName;
              if (pNodeId != null) {
                _reversePathTable[pNodeId] = id;
                if (discoveredMeshPeers.containsKey(pNodeId)) {
                  final existing = discoveredMeshPeers[pNodeId]!;
                  discoveredMeshPeers[pNodeId] = existing.copyWith(
                    hopCount: 1,
                    directEndpoint: id,
                    lastSeen: DateTime.now(),
                  );
                }
              }
              syncPeersToNewNode(id);

              // 🚀 Burst Handshake รอบที่ 1: ยิงทันทีหลังเชื่อมต่อสำเร็จ
              broadcastPeerAnnounce(targetEndpointId: id);
              _sendPingProbe(id);

              // 🚀 Burst Handshake รอบที่ 2: ยิงซ้ำหลัง 500ms เพื่อป้องกัน BLE Initial Frame Drop
              Future.delayed(const Duration(milliseconds: 500), () {
                if (connectedDevices.containsKey(id)) {
                  broadcastPeerAnnounce(targetEndpointId: id);
                  _sendPingProbe(id);
                  debugPrint('[Nearby Advertiser] 🚀 Handshake burst (round 2) sent to $id');
                }
              });

              _broadcastMeshUpdateToExistingNodes(id);
              _notifyProximity(id, pName);
              debugPrint('[Nearby Advertiser] ✅ Connected: $id ($pName)');
              // 📬 ส่ง Pending Messages คืนให้ Peer ที่เพิ่ง Connect เข้ามา
              Future.delayed(const Duration(milliseconds: 1500), () {
                final peerNodeId = discoveredMeshPeers.entries
                    .where((e) => e.value.directEndpoint == id)
                    .map((e) => e.key)
                    .firstOrNull;
                if (peerNodeId != null) {
                  _deliverPendingMessages(id, peerNodeId);
                  _deliverMuleEnvelopes(id, peerNodeId);
                }
              });
              _checkAndAdjustDiscoveryState();
              notifyListeners();
            } else {
              // เชื่อมต่อไม่สำเร็จ — เอา id ออก และตั้ง Negative Cache Cooldown
              _endpointLastActivity.remove(id);
              _pendingPeerNames.remove(id);
              _pendingPeerNodeIds.remove(id);
              connectedDevices.remove(id);
              _setFailedCooldown(id);
              debugPrint('[Nearby Advertiser] ❌ Connection failed: $id status=$status');
              notifyListeners();
            }
          },
          onDisconnected: (id) {
            _handleEndpointDisconnected(id, source: 'Advertiser');
          },
          serviceId: "com.bantawan.emergency",
        );
        adSuccess = true;
        break;
      } catch (e) {
        debugPrint("[Nearby Advertising Attempt $attempt Failed]: $e");
        await Future.delayed(Duration(milliseconds: 300 * attempt));
      }
    }
    isAdvertising = adSuccess;
    return adSuccess;
  }

  /// 🔄 รีสตาร์ท Advertising สั้นๆ เพื่ออัปเดต Advertised Name ใหม่บน BLE
  Future<void> _restartAdvertisingInternal() async {
    if (_isManuallyStopped) return;
    try {
      debugPrint('[Nearby] 🔄 Refreshing BLE advertising beacon with: $advertisedName');
      await Nearby().stopAdvertising();
      await Future.delayed(const Duration(milliseconds: 200));
      if (_isManuallyStopped) return;
      await _startAdvertisingInternal();
    } catch (e) {
      debugPrint('[Nearby] Error restarting advertising: $e');
    }
  }

  /// 📡 เริ่มสแกนหาสัญญาณ Discovery ภายใน พร้อม Callback จับคู่ (Auto-Retry 4 ครั้ง)
  Future<void> _startDiscoveryInternal() async {
    // หากหยุดชั่วคราวเพราะสล็อตเต็ม ให้ข้าม
    if (isDiscoveryPaused || connectedDevices.length >= maxDirectConnections) {
      debugPrint('[Nearby Discovery] 🛑 Discovery paused: direct peer slots full (${connectedDevices.length}/$maxDirectConnections)');
      return;
    }

    for (int attempt = 1; attempt <= 4; attempt++) {
      try {
        await Nearby().startDiscovery(
          advertisedName,
          strategy,
          onEndpointFound: (id, name, serviceId) {
            final parsed = parseAdvertisedName(name);
            final peerNodeId = parsed.peerNodeId;
            final peerDisplayName = parsed.peerName;

            // ✅ Fix 1: ข้ามเครื่องตัวเอง (ตรวจจาก Node ID ถาวร หรือ Advertised Name ตัวเอง)
            if (name == advertisedName ||
                (peerNodeId != null && peerNodeId == nodeId)) {
              debugPrint('[Nearby Discovery] ⚠️ Dropped self-endpoint: $name (id: $id, myNodeId: $nodeId)');
              return;
            }

            // ✅ Fix 2: ตรวจสอบโควต้า Direct Connections (จำกัด maxDirectConnections โหนดต่อตรง)
            if (connectedDevices.length >= maxDirectConnections) {
              debugPrint('[Nearby Discovery] 🛑 Direct peer quota full ($maxDirectConnections/$maxDirectConnections). Pausing discovery.');
              _checkAndAdjustDiscoveryState();
              return;
            }

            // 🧭 Topology Governor: หากมีสายต่อตรง 2 เส้นขึ้นไปแล้ว และโหนดนี้สามารถเข้าถึงได้ผ่าน Mesh อยู่แล้ว ให้ข้ามเพื่อไม่ให้แย่งต่อตรงซ้ำซ้อน
            if (connectedDevices.length >= 2 && peerNodeId != null) {
              final knownPeer = discoveredMeshPeers[peerNodeId];
              if (knownPeer != null && knownPeer.isReachable && knownPeer.hopCount > 1) {
                debugPrint('[Nearby Discovery] 🧭 Peer $peerDisplayName ($peerNodeId) already reachable via Mesh (${knownPeer.hopCount} hops). Skipping direct collision.');
                return;
              }
            }

            // ✅ Fix 3: ตรวจสอบ Negative Caching Cooldown (ป้องกัน retry loop รัวๆ)
            final cooldown = _failedConnectionCooldowns[id];
            if (cooldown != null) {
              if (DateTime.now().isBefore(cooldown)) {
                debugPrint('[Nearby Discovery] ⏳ Endpoint $id is in negative cache cooldown. Skipping retry.');
                return;
              } else {
                _failedConnectionCooldowns.remove(id);
              }
            }

            // ✅ Fix 4: หากเชื่อมต่ออยู่แล้ว หรืออยู่ระหว่างขอเชื่อมต่อ ให้ข้าม (ป้องกันชน 3 เครื่อง)
            if (_isPeerAlreadyConnectedOrPending(
              peerNodeId: peerNodeId,
              peerDisplayName: peerDisplayName,
              endpointId: id,
            )) {
              debugPrint('[Nearby Discovery] ⚠️ Already connected or pending with $id ($peerDisplayName, nodeId: $peerNodeId), skipping duplicate request.');
              return;
            }

            debugPrint('[Nearby Discovery] 🔍 Found endpoint: $id ($peerDisplayName, nodeId: $peerNodeId)');

            // 🛡️ Deterministic Master/Responder Protocol:
            // - หากมี peerNodeId: โหนดที่มี Node ID มากกว่า (Lexicographically) จะเป็น Master (Initiator)
            // - หากเป็นรุ่นเดิมที่ไม่มี prefix: ใช้ deviceName เปรียบเทียบ หากเสมอกันให้ใช้ endpoint ID hash
            final bool shouldInitiateImmediately = peerNodeId != null
                ? nodeId.compareTo(peerNodeId) > 0
                : (deviceName.compareTo(peerDisplayName) != 0
                    ? deviceName.compareTo(peerDisplayName) > 0
                    : id.hashCode % 2 == 0);

            // ⚡ Master (Initiator): ยิงคำขอเชื่อมต่อทันทีหลัง Fast Jitter 20-50ms
            // ⏳ Responder: รอรับคำขอสั้นๆ 350-450ms (หาก Master ยังสแกนไม่เจอเรา จะยิงทันทีเพื่อไม่ให้เสียโอกาส)
            final delayMs = shouldInitiateImmediately
                ? (20 + Random().nextInt(30))
                : (350 + Random().nextInt(100));

            if (!shouldInitiateImmediately) {
              debugPrint('[Nearby Discovery] ⏳ Responder role: Waiting ${delayMs}ms for Master peer ($peerDisplayName) or fallback...');
            } else {
              debugPrint('[Nearby Discovery] ⚡ Master role: Initiating fast connection in ${delayMs}ms to $peerDisplayName...');
            }

            Future.delayed(Duration(milliseconds: delayMs), () {
              _initiateConnection(id, peerDisplayName, peerNodeId);
            });
          },
          onEndpointLost: (id) {
            _failedConnectionCooldowns.remove(id);
            debugPrint('[Nearby Discovery] 📡 Endpoint lost: $id');
          },
          serviceId: "com.bantawan.emergency",
        );
        isDiscovering = true;
        break;
      } catch (e) {
        debugPrint("[Nearby Discovery Attempt $attempt Failed]: $e");
        await Future.delayed(Duration(milliseconds: 600 * attempt));
      }
    }
  }

  /// 🤝 ดำเนินการยิงคำขอเชื่อมต่อไปยัง Endpoint เป้าหมาย พร้อม Callback จัดการผลลัพธ์และ Auto-Retry
  void _initiateConnection(
    String id,
    String peerDisplayName,
    String? peerNodeId, {
    int retryAttempt = 0,
  }) {
    if (_isPeerAlreadyConnectedOrPending(
          peerNodeId: peerNodeId,
          peerDisplayName: peerDisplayName,
          endpointId: id,
        ) ||
        !isDiscovering ||
        connectedDevices.length >= maxDirectConnections) {
      return;
    }
    _pendingConnectionEndpoints.add(id);
    _pendingPeerNames[id] = peerDisplayName;
    debugPrint('[Nearby Discovery] 🚀 Requesting connection to: $id ($peerDisplayName) [Attempt: ${retryAttempt + 1}]');

    Nearby().requestConnection(
      advertisedName,
      id,
      onConnectionInitiated: (connId, info) {
        _pendingConnectionEndpoints.add(connId);
        final p = parseAdvertisedName(info.endpointName);
        _pendingPeerNames[connId] = p.peerName;
        if (p.peerNodeId != null) {
          _pendingPeerNodeIds[connId] = p.peerNodeId!;
        } else if (peerNodeId != null) {
          _pendingPeerNodeIds[connId] = peerNodeId;
        }
        _onConnectionInitiated(connId, info);
      },
      onConnectionResult: (connResultId, status) {
        _pendingConnectionEndpoints.remove(connResultId);
        if (status == Status.CONNECTED) {
          _endpointLastActivity[connResultId] = DateTime.now();
          _failedConnectionCooldowns.remove(connResultId);
          final actualName = _pendingPeerNames.remove(connResultId) ?? peerDisplayName;
          final pNodeId = _pendingPeerNodeIds.remove(connResultId) ?? peerNodeId;
          connectedDevices[connResultId] = actualName;
          if (pNodeId != null) {
            _reversePathTable[pNodeId] = connResultId;
            if (discoveredMeshPeers.containsKey(pNodeId)) {
              final existing = discoveredMeshPeers[pNodeId]!;
              discoveredMeshPeers[pNodeId] = existing.copyWith(
                hopCount: 1,
                directEndpoint: connResultId,
                lastSeen: DateTime.now(),
              );
            }
          }
          syncPeersToNewNode(connResultId);
          broadcastPeerAnnounce(targetEndpointId: connResultId);
          _sendPingProbe(connResultId);

          // 🚀 Burst Handshake รอบที่ 2: ยิงซ้ำหลัง 500ms เพื่อป้องกัน BLE Initial Frame Drop
          Future.delayed(const Duration(milliseconds: 500), () {
            if (connectedDevices.containsKey(connResultId)) {
              broadcastPeerAnnounce(targetEndpointId: connResultId);
              _sendPingProbe(connResultId);
              debugPrint('[Nearby Discovery] 🚀 Handshake burst (round 2) sent to $connResultId');
            }
          });

          _broadcastMeshUpdateToExistingNodes(connResultId);
          _notifyProximity(peerNodeId ?? connResultId, actualName);
          debugPrint('[Nearby Discovery] ✅ Connected: $connResultId ($actualName)');
          // 📬 ส่ง Pending Messages คืนให้ Peer ที่เพิ่ง Connect เข้ามา
          Future.delayed(const Duration(milliseconds: 1500), () {
            final pNodeId = discoveredMeshPeers.entries
                .where((e) => e.value.directEndpoint == connResultId)
                .map((e) => e.key)
                .firstOrNull;
            if (pNodeId != null) {
              _deliverPendingMessages(connResultId, pNodeId);
              _deliverMuleEnvelopes(connResultId, pNodeId);
            }
          });
          _checkAndAdjustDiscoveryState();
          notifyListeners();
        } else {
          // เชื่อมต่อไม่สำเร็จ — ล้าง id ออก และตั้ง Negative Cache Cooldown
          _endpointLastActivity.remove(connResultId);
          _pendingPeerNames.remove(connResultId);
          _pendingPeerNodeIds.remove(connResultId);
          connectedDevices.remove(connResultId);
          _setFailedCooldown(connResultId);
          debugPrint('[Nearby Discovery] ❌ Connection failed: $connResultId ($peerDisplayName) status=$status');
          notifyListeners();

          // 🔄 Auto-Retry คืนโอกาสเชื่อมต่อ ไม่ทิ้ง Endpoint ให้หลุดไปตลอดกาล (สูงสุด 3 ครั้ง)
          if (retryAttempt < 3) {
            _scheduleConnectionRetry(
              endpointId: connResultId,
              peerDisplayName: peerDisplayName,
              peerNodeId: peerNodeId,
              attempt: retryAttempt + 1,
            );
          }
        }
      },
      onDisconnected: (discId) {
        _handleEndpointDisconnected(discId, source: 'Discovery');
      },
    ).catchError((e) {
      _pendingConnectionEndpoints.remove(id);
      _pendingPeerNames.remove(id);
      _setFailedCooldown(id);
      debugPrint('[Nearby Discovery] ⚠️ requestConnection error: $e');

      // 🔄 Auto-Retry คืนโอกาสเชื่อมต่อเมื่อเกิด Error
      if (retryAttempt < 3) {
        _scheduleConnectionRetry(
          endpointId: id,
          peerDisplayName: peerDisplayName,
          peerNodeId: peerNodeId,
          attempt: retryAttempt + 1,
        );
      }
      return false;
    });
  }

  /// 🔄 จัดคิว Auto-Retry เพื่อเชื่อมต่อ Endpoint ซ้ำเมื่อเกิดข้อผิดพลาดชั่วคราว
  void _scheduleConnectionRetry({
    required String endpointId,
    required String peerDisplayName,
    String? peerNodeId,
    required int attempt,
  }) {
    if (_isManuallyStopped || !isDiscovering || connectedDevices.length >= maxDirectConnections) return;
    final delayMs = 400 * attempt + Random().nextInt(200);
    Future.delayed(Duration(milliseconds: delayMs), () {
      if (_isManuallyStopped || !isDiscovering || connectedDevices.length >= maxDirectConnections) return;
      if (_isPeerAlreadyConnectedOrPending(
            peerNodeId: peerNodeId,
            peerDisplayName: peerDisplayName,
            endpointId: endpointId,
          )) {
        return;
      }
      debugPrint('[Nearby Discovery] 🔄 Active auto-retry ($attempt/3) for $endpointId ($peerDisplayName)...');
      _initiateConnection(
        endpointId,
        peerDisplayName,
        peerNodeId,
        retryAttempt: attempt,
      );
    });
  }

  /// 🌐 กระจายข้อมูลให้โหนดเดิมใน Mesh ทราบว่ามีโหนดใหม่เชื่อมต่อเข้ามา (Instant Mesh Discovery Propagation)
  Future<void> _broadcastMeshUpdateToExistingNodes(String newEndpointId) async {
    // หน่วงเวลา 600ms ให้ Node Announce ของโหนดใหม่เดินทางมาถึงและบันทึกใน discoveredMeshPeers เรียบร้อย
    await Future.delayed(const Duration(milliseconds: 600));
    final newPeerEntry = discoveredMeshPeers.entries
        .where((e) => e.value.directEndpoint == newEndpointId)
        .firstOrNull;

    if (newPeerEntry != null) {
      final newPeer = newPeerEntry.value;
      final announceMsg = NearbyMessage(
        senderId: newPeer.peerId,
        senderName: newPeer.peerName,
        content: 'PEER_ANNOUNCE',
        timestamp: DateTime.now(),
        isPeerAnnounce: true,
        peerPublicKey: newPeer.publicKeyHex,
        hopCount: 2, // โหนดอื่นใน Mesh จะเห็นเป็น 2 ทอด (ผ่านเครื่องเรา)
        profileData: newPeer.emergencyProfile,
        ttl: 4, // ส่งต่อข้ามสะพานไปอีกฝั่งได้สูงสุดถึง 5 ทอด
        isRelayed: true,
      );
      _processedMessageIds.add(announceMsg.id);
      final bytes = utf8.encode(jsonEncode(announceMsg.toJson()));
      for (var existingEndpoint in connectedDevices.keys.toList()) {
        if (existingEndpoint != newEndpointId) {
          try {
            await Nearby().sendBytesPayload(existingEndpoint, bytes);
            debugPrint('[Mesh Propagate] 📡 Announced new peer ${newPeer.peerName} to existing peer $existingEndpoint');
          } catch (e) {
            debugPrint('[Mesh Propagate] ⚠️ Error announcing new peer to $existingEndpoint: $e');
          }
        }
      }
    }
  }

  /// 🔌 จัดการเมื่อการเชื่อมต่อกับ Endpoint ขาดหาย (Fast Topology Reconvergence & Route Poisoning)
  Future<void> _handleEndpointDisconnected(String endpointId, {String source = 'Nearby'}) async {
    _pendingConnectionEndpoints.remove(endpointId);
    _pendingPeerNames.remove(endpointId);
    _pendingPeerNodeIds.remove(endpointId);
    _failedConnectionCooldowns.remove(endpointId);
    _endpointLastActivity.remove(endpointId);
    connectedDevices.remove(endpointId);

    // 1. บันทึกและปรับสถานะโหนดที่เคยต่อตรง หรือพึ่งพาเส้นทางผ่าน endpoint นี้เป็น Offline (hopCount = 99)
    final lostPeerIds = <String>[];
    for (final entry in discoveredMeshPeers.entries.toList()) {
      final peer = entry.value;
      final isDirectOnLostEndpoint = peer.directEndpoint == endpointId;
      final isRelayedViaLostEndpoint = !isDirectOnLostEndpoint &&
          _reversePathTable[entry.key] == endpointId &&
          (peer.directEndpoint == null || !connectedDevices.containsKey(peer.directEndpoint));
      if (isDirectOnLostEndpoint || isRelayedViaLostEndpoint) {
        lostPeerIds.add(entry.key);
        discoveredMeshPeers[entry.key] = peer.copyWith(
          hopCount: 99,
          clearDirectEndpoint: true,
          lastSeen: DateTime.fromMillisecondsSinceEpoch(0),
        );
      }
    }
    _reversePathTable.removeWhere((_, endpoint) => endpoint == endpointId);
    for (final lostId in lostPeerIds) {
      clearMuleSyncCacheForPeer(lostId);
    }
    debugPrint('[Nearby $source] 🔌 Disconnected: $endpointId (Lost peers: ${lostPeerIds.join(', ')})');
    notifyListeners();

    // ☠️ Route Poisoning (Disconnect Tombstone): ส่งแจ้งเพื่อนบ้านที่เหลือว่าโหนดเหล่านี้หลุดแล้ว
    // ป้องกัน Count-to-Infinity หรือการสะท้อนกลับมาเป็น Hop 3+ จากเพื่อนบ้าน (Phantom Echo)
    if (lostPeerIds.isNotEmpty && connectedDevices.isNotEmpty) {
      for (final lostId in lostPeerIds) {
        final poisonMsg = NearbyMessage(
          senderId: lostId,
          senderName: 'UNREACHABLE',
          content: 'PEER_UNREACHABLE',
          timestamp: DateTime.now(),
          isPeerAnnounce: true,
          hopCount: 99,
          ttl: 5, // ครอบคลุมรัศมี 5-hop Mesh Discovery
          isRelayed: true,
        );
        _processedMessageIds.add(poisonMsg.id);
        final poisonBytes = utf8.encode(jsonEncode(poisonMsg.toJson()));
        for (final remainingEp in connectedDevices.keys.toList()) {
          try {
            await Nearby().sendBytesPayload(remainingEp, poisonBytes);
          } catch (_) {}
        }
      }
      debugPrint('[Route Poisoning] ☠️ Broadcasted PEER_UNREACHABLE for ${lostPeerIds.length} nodes to remaining neighbors.');
    }

    // 🛑 ตรวจสอบการหยุดทำงาน: หากผู้ใช้สั่งปิด หรือเครือข่ายไม่ได้ทำงานอยู่
    // ให้หยุดทันที ไม่ทำการ auto-reconnect หรือปลุกสแกนเนอร์ขึ้นมาเอง (แก้ปัญหา Zombie Reconnect)
    if (_isManuallyStopped || (!isAdvertising && !isDiscovering)) {
      debugPrint('[Nearby $source] 🛑 Network is stopped or inactive. Skipping auto-reconnect.');
      return;
    }

    // 2. ⚡ Fast Mesh Reconvergence: หากยังมีอุปกรณ์อื่นเชื่อมต่ออยู่
    // ให้กระจายสัญญาณประกาศตนเอง ซิงก์บริดจ์ และยิง REQUEST_BRIDGE_SYNC ทันทีโดยไม่ต้องรอรอบ Timer
    if (connectedDevices.isNotEmpty) {
      debugPrint('[Nearby $source] ⚡ Remaining active connections: ${connectedDevices.length}. Triggering fast peer announce and bridge sync probe.');
      await broadcastPeerAnnounce();
      await syncBridgeAnnounces();

      // 🚀 Instant Re-Convergence Probe: ขอรายชื่อโหนดจากทุก Endpoint ที่ยังต่ออยู่ทันทีในระดับเสี้ยววินาที!
      final probeMsg = NearbyMessage(
        senderId: nodeId,
        senderName: deviceName,
        content: 'REQUEST_BRIDGE_SYNC',
        timestamp: DateTime.now(),
        isPeerAnnounce: true,
        ttl: 1,
      );
      final probeBytes = utf8.encode(jsonEncode(probeMsg.toJson()));
      for (final ep in connectedDevices.keys.toList()) {
        try {
          await Nearby().sendBytesPayload(ep, probeBytes);
        } catch (_) {}
      }
    }

    // 3. ปรับสถานะสล็อตเชื่อมต่อ หากเคย Pause Discovery ไว้ ให้ปลุกขึ้นมาใหม่
    await _checkAndAdjustDiscoveryState();

    // 4. เริ่มสแกนค้นหาใหม่เฉพาะเมื่อไม่มีอุปกรณ์ใดเชื่อมต่ออยู่เลย (ป้องกันการกระทบโหนดอื่นในคลัสเตอร์)
    if (connectedDevices.isEmpty) {
      _triggerFastDiscoveryRestart();
    }
  }

  /// 🛑 ตรวจสอบและสลับสถานะการสแกน Discovery ตามจำนวน Direct Connections (Slot Management)
  /// - หากเชื่อมต่อตรงครบ maxDirectConnections โหนด: สั่ง Nearby().stopDiscovery() พักการสแกนเพื่อรักษาแบนด์วิดท์
  /// - หากลดลงต่ำกว่า maxDirectConnections โหนด: ปลุกการสแกนกลับมาทันที (Resume Discovery)
  Future<void> _checkAndAdjustDiscoveryState() async {
    if (!isAdvertising && !isDiscovering && !isDiscoveryPaused) return;

    if (connectedDevices.length >= maxDirectConnections) {
      if (isDiscovering && !isDiscoveryPaused) {
        debugPrint('[Nearby Slots] 🔒 Direct peer slots full ($maxDirectConnections/$maxDirectConnections). Pausing discovery to preserve bandwidth.');
        try {
          await Nearby().stopDiscovery();
          isDiscovering = false;
          isDiscoveryPaused = true;
          notifyListeners();
        } catch (e) {
          debugPrint('[Nearby Slots] Error pausing discovery: $e');
        }
      }
    } else {
      if (isDiscoveryPaused) {
        debugPrint('[Nearby Slots] 🔓 Direct peer slot available (${connectedDevices.length}/$maxDirectConnections). Resuming discovery.');
        isDiscoveryPaused = false;
        await _startDiscoveryInternal();
        notifyListeners();
      }
    }
  }

  /// 🚀 บังคับรีเฟรชการสแกนบลูทูธทันที (Force Rescan) พร้อมเคลียร์ Cooldown และตรวจสอบความพร้อมของระบบ
  /// มีระบบ Rate Limit 2-4 วินาที เพื่อป้องกัน Android BLE Scan Throttling
  Future<bool> forceRescan() async {
    final now = DateTime.now();
    final cooldownLimit = connectedDevices.isEmpty ? 2 : 4;
    if (_lastForceRescanTime != null &&
        now.difference(_lastForceRescanTime!).inSeconds < cooldownLimit) {
      final remaining = cooldownLimit - now.difference(_lastForceRescanTime!).inSeconds;
      debugPrint('[Nearby Force Rescan] ⏳ Rate limited. Please wait $remaining s.');
      return false;
    }
    _lastForceRescanTime = now;

    // 1. ตรวจสอบสถานะฮาร์ดแวร์ GPS/Location
    await checkHardwareReadiness();

    // 2. เคลียร์ Cooldown แคชเพื่อเปิดโอกาสเชื่อมต่อใหม่
    _failedConnectionCooldowns.clear();
    _pendingConnectionEndpoints.clear();
    _pendingPeerNames.clear();

    // 3. หากระบบปิดอยู่ ให้เริ่มใหม่ทั้งหมด
    if (!isAdvertising && !isDiscovering) {
      await startEmergencyNetwork();
      return true;
    }

    // 4. หากระบบเปิดอยู่ ให้ Refresh ทั้ง Discovery และ Advertising (หากไม่มี peer ต่อตรง)
    try {
      isDiscoveryPaused = false;
      await Nearby().stopDiscovery();
      if (connectedDevices.isEmpty && isAdvertising) {
        await Nearby().stopAdvertising();
        await Future.delayed(const Duration(milliseconds: 150));
        await _startAdvertisingInternal();
      }
      await Future.delayed(const Duration(milliseconds: 200));
      await _startDiscoveryInternal();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('[Nearby Force Rescan] Error: $e');
      return false;
    }
  }

  DateTime? _lastDiscoveryRestartTime;

  /// 🔄 กระตุ้นการรีสตาร์ท Discovery และ Advertising สั้นๆ เพื่อล้างแคช Bluetooth GATT Stack ของ Android
  void _triggerFastDiscoveryRestart() {
    if (_isManuallyStopped || (!isDiscovering && !isAdvertising)) return;

    final now = DateTime.now();
    if (_lastDiscoveryRestartTime != null &&
        now.difference(_lastDiscoveryRestartTime!).inSeconds < 4) {
      return; // Cooldown 4 วินาที ป้องกันวนซ้ำถี่เกินไป (ป้องกัน Android BLE scan throttle)
    }
    _lastDiscoveryRestartTime = now;
    Future.delayed(const Duration(milliseconds: 300), () async {
      if (_isManuallyStopped) return;
      // รีเฟรชได้เสมอหากอุปกรณ์เชื่อมต่อตรงยังไม่เต็มโควต้า (< maxDirectConnections โหนด)
      if (connectedDevices.length < maxDirectConnections && !isDiscoveryPaused) {
        debugPrint('[Nearby] 🔄 Auto-recovering: Fast cycling discovery scanner & beacon...');
        try {
          if (isDiscovering) {
            await Nearby().stopDiscovery();
          }
          if (connectedDevices.isEmpty && isAdvertising) {
            await Nearby().stopAdvertising();
            await Future.delayed(const Duration(milliseconds: 150));
            if (_isManuallyStopped) return;
            await _startAdvertisingInternal();
          }
          await Future.delayed(const Duration(milliseconds: 150));
          if (_isManuallyStopped) return;
          await _startDiscoveryInternal();
        } catch (e) {
          debugPrint('[Nearby] Error during fast discovery restart: $e');
        }
      }
    });
  }

  /// 🐕 เริ่มระบบ Watchdog ตรวจสอบสถานะทุก 60 วินาที
  /// ป้องกัน BLE Scanner หลับหรือค้างบน Android โดยไม่เรียก Stop/Start ถี่เกินไป (Anti-Throttling)
  void _startDiscoveryWatchdog() {
    _discoveryWatchdogTimer?.cancel();
    _discoveryWatchdogTimer = Timer.periodic(const Duration(seconds: 60), (_) async {
      if (_isManuallyStopped || (!isAdvertising && !isDiscovering)) return;
      // หากสล็อตเต็มแล้ว ไม่ต้องปลุกสแกนเนอร์
      if (isDiscoveryPaused) return;

      // 1. ฟื้นฟูระบบเฉพาะกรณี Discovery หลุดการทำงานจริงๆ (เช่น หลังเปิด-ปิดบลูทูธบนเครื่อง)
      if (!isDiscovering) {
        debugPrint('[Nearby Watchdog] Discovery was inactive. Reviving discovery scanner...');
        await _startDiscoveryInternal();
        return;
      }

      // 2. Gentle cycling: ทำเมื่อยังมีสล็อตเชื่อมต่อว่างอยู่ เพื่อปลุก BLE Scanner ของ Android ให้มองเห็นเครื่องใหม่
      // เว้นระยะอย่างน้อย 60 วินาทีเพื่อไม่ให้ชนเพดาน BLE scan rate limit ของ Android
      if (connectedDevices.length < maxDirectConnections && _pendingConnectionEndpoints.isEmpty) {
        debugPrint('[Nearby Watchdog] Gentle cycling BLE discovery scanner to discover new arriving peers...');
        try {
          await Nearby().stopDiscovery();
          await Future.delayed(const Duration(milliseconds: 300));
          if (_isManuallyStopped) return;
          await _startDiscoveryInternal();
        } catch (e) {
          debugPrint('[Nearby Watchdog] Error cycling discovery: $e');
        }
      }
    });
  }

  /// ⏹️ ปิดการทำงานของเครือข่ายฉุกเฉินและล้างค่าเซสชัน พร้อมแจ้งเตือนตัดการเชื่อมต่อไปยังโหนดข้างเคียงทันที
  Future<void> stopEmergencyNetwork() async {
    _isManuallyStopped = true;
    _peerAnnounceTimer?.cancel();
    _peerAnnounceTimer = null;
    _discoveryWatchdogTimer?.cancel();
    _discoveryWatchdogTimer = null;

    // 📢 ส่งสัญญาณแจ้งเตือนบอกลา (Graceful Leave Notice) ให้โหนดอื่นทราบทันทีก่อนตัดการเชื่อมต่อ
    if (connectedDevices.isNotEmpty) {
      final leaveMsg = NearbyMessage(
        senderId: nodeId,
        senderName: deviceName,
        content: 'LEAVE_MESH',
        timestamp: DateTime.now(),
        ttl: 1,
      );
      final leaveBytes = utf8.encode(jsonEncode(leaveMsg.toJson()));
      for (final endpointId in connectedDevices.keys.toList()) {
        try {
          await Nearby().sendBytesPayload(endpointId, leaveBytes);
        } catch (_) {}
      }
      // ⏳ หน่วงเวลาสั้นๆ 120ms ให้ฮาร์ดแวร์บลูทูธฟลัชแพ็กเก็ต LEAVE_MESH ออกอากาศก่อนตัดท่อ
      await Future.delayed(const Duration(milliseconds: 120));
    }

    try {
      await Nearby().stopAdvertising();
      await Nearby().stopDiscovery();
      await Nearby().stopAllEndpoints();
    } catch (e) {
      debugPrint('[Nearby Stop Error]: $e');
    }
    _pendingConnectionEndpoints.clear();
    _pendingPeerNames.clear();
    _failedConnectionCooldowns.clear();
    _endpointLastActivity.clear();
    _reversePathTable.clear();
    _relayedMuleEnvelopesToPeer.clear();
    _sentMuleReceiptsToPeer.clear();
    _lastMuleDeliverAttempt.clear();
    connectedDevices.clear();
    discoveredMeshPeers.clear();
    _processedMessageIds.clear();
    isAdvertising = false;
    isDiscovering = false;
    isDiscoveryPaused = false;
    notifyListeners();
    // ⏳ หน่วงเวลา Cool-down 350ms ให้ระบบปฏิบัติการ Android Bluetooth Stack เคลียร์ซ็อกเก็ต GATT ให้เรียบร้อย
    await Future.delayed(const Duration(milliseconds: 350));
  }

  /// 💾 บันทึกไฟล์สื่อ Base64 ที่ได้รับลงพื้นที่เก็บข้อมูลของอุปกรณ์
  Future<String?> _saveReceivedMedia({
    required String base64Data,
    required String mediaType,
    required String msgId,
  }) async {
    try {
      final bytes = base64Decode(base64Data);
      final dir = await getApplicationDocumentsDirectory();
      final mediaDir = Directory('${dir.path}/chat_media');
      if (!await mediaDir.exists()) {
        await mediaDir.create(recursive: true);
      }
      final ext = mediaType == 'IMAGE' ? 'jpg' : 'm4a';
      final file = File('${mediaDir.path}/${msgId}_$ext');
      await file.writeAsBytes(bytes);
      return file.path;
    } catch (e) {
      debugPrint('Error saving received media file: $e');
      return null;
    }
  }

  /// 🤝 Callback ขั้นตอนการ Handshake สถาปนาการเชื่อมต่อแบบไร้สาย และการรับข้อมูล Payload
  void _onConnectionInitiated(String id, ConnectionInfo info) {
    final parsed = parseAdvertisedName(info.endpointName);

    // ✅ Fix 1: ปฏิเสธการเชื่อมต่อกับตัวเอง (ตรวจสอบจาก Node ID ถาวร หรือ Advertised Name ของเครื่องตนเอง)
    final isSelf = (parsed.peerNodeId != null && parsed.peerNodeId == nodeId) ||
        info.endpointName == advertisedName;
    if (isSelf) {
      debugPrint('[Nearby] 🚫 Rejected connection attempt from self: $id (${info.endpointName})');
      Nearby().rejectConnection(id);
      return;
    }

    // 🔄 Fast Reconnection Handover: หากโหนดนี้กำลังเชื่อมต่อเข้ามาด้วย endpoint ใหม่
    // แปลว่าโหนดปลายทางเพิ่งเปิดระบบใหม่หรือสลับบลูทูธ ให้ตัดท่อเดิมที่ค้างอยู่ทิ้งทันที และรับท่อใหม่
    if (parsed.peerNodeId != null) {
      final existingPeer = discoveredMeshPeers[parsed.peerNodeId];
      if (existingPeer != null &&
          existingPeer.directEndpoint != null &&
          existingPeer.directEndpoint != id &&
          connectedDevices.containsKey(existingPeer.directEndpoint)) {
        final oldEp = existingPeer.directEndpoint!;
        debugPrint('[Nearby Handshake] 🔄 Peer ${parsed.peerNodeId} reconnecting on new endpoint $id. Purging stale $oldEp...');
        try {
          Nearby().disconnectFromEndpoint(oldEp);
        } catch (_) {}
        _handleEndpointDisconnected(oldEp, source: 'IncomingReconnectionHandover');
      }
    } else {
      // ตรวจสอบจากชื่อ (กรณี legacy)
      final lower = parsed.peerName.toLowerCase();
      final isGeneric = lower == 'survivor' || lower == 'nearby peer' || lower.startsWith('survivor_') || lower.startsWith('survivor #');
      if (!isGeneric && connectedDevices.containsValue(parsed.peerName)) {
        final oldEp = connectedDevices.entries
            .where((e) => e.value.toLowerCase() == lower && e.key != id)
            .map((e) => e.key)
            .firstOrNull;
        if (oldEp != null) {
          debugPrint('[Nearby Handshake] 🔄 Peer with name "${parsed.peerName}" reconnecting on new endpoint $id. Purging stale $oldEp...');
          try {
            Nearby().disconnectFromEndpoint(oldEp);
          } catch (_) {}
          _handleEndpointDisconnected(oldEp, source: 'IncomingNameHandover');
        }
      }
    }

    // ✅ Fix 2: ปฏิเสธหากโควต้าเชื่อมต่อตรงเต็มขีดจำกัด
    if (connectedDevices.length >= maxDirectConnections) {
      debugPrint('[Nearby] 🚫 Direct peer slots full ($maxDirectConnections/$maxDirectConnections). Rejecting incoming connection: $id');
      Nearby().rejectConnection(id);
      return;
    }

    // ✅ Fix 3: ไม่เพิ่ม connectedDevices ตรงนี้ — รอให้ onConnectionResult (CONNECTED) เป็นผู้เพิ่ม
    // เพื่อป้องกันสถานะ count ผิดพลาดเมื่อ connection สุดท้าย reject/timeout
    debugPrint('[Nearby] 🤝 Connection initiated with: $id (${parsed.peerName})');

    // ยอมรับการเชื่อมต่อ (Accept Connection)
    Nearby().acceptConnection(
      id,
      onPayLoadRecieved: (endpointId, payload) async {
        _refreshPeerLiveness(endpointId);
        // เมื่อได้รับแพ็กเก็ตข้อมูลประเภท Byte Payload
        if (payload.type == PayloadType.BYTES) {
          final str = utf8.decode(payload.bytes!);
          try {
            final json = jsonDecode(str);

            // 💓 ตรวจสอบว่าเป็นแพ็กเก็ตกระตุ้นสัญญาณ (MESH_PING) หรือไม่
            if (json is Map<String, dynamic> && json['isPing'] == true) {
              debugPrint('[Nearby] 💓 Received MESH_PING probe from $endpointId. Replying with MESH_PONG...');
              _sendPongReply(endpointId);
              _refreshPeerLiveness(endpointId);
              return;
            }

            // 🏓 ตรวจสอบว่าเป็นแพ็กเก็ตตอบรับกระตุ้นสัญญาณ (MESH_PONG) หรือไม่
            if (json is Map<String, dynamic> && json['isPong'] == true) {
              debugPrint('[Nearby] 🏓 Received MESH_PONG reply from $endpointId. Link is confirmed healthy.');
              _refreshPeerLiveness(endpointId);
              return;
            }

            // 🎒 ตรวจสอบว่าเป็นแพ็กเก็ตคนส่งสาร (Data Mule Envelope) หรือไม่
            if (json is Map<String, dynamic> && json['isMuleEnvelope'] == true) {
              await _handleIncomingMulePayload(json, endpointId);
              return;
            }

            // 📌 ตรวจสอบว่าเป็นแพ็กเก็ตกระดานประกาศฉุกเฉินออฟไลน์ (Offline Mesh Notice) หรือไม่
            if (json is Map<String, dynamic> && json['isNotice'] == true) {
              await _handleIncomingNotice(json, endpointId);
              return;
            }

            final msg = NearbyMessage.fromJson(json);

            // ------------------------------------------------------------------
            // 🛡️ 1. Anti-Replay Timestamp Window Check (ตรวจสอบอายุแพ็กเก็ต)
            // ------------------------------------------------------------------
            final now = DateTime.now();
            final packetAge = now.difference(msg.timestamp);

            // ปฏิเสธแพ็กเก็ตที่หมดอายุ (เกิน 72 ชม. เพื่อรองรับ Store-and-Forward / Chat History Sync) หรือเวลาเพี้ยน
            if (packetAge.inHours > 72 || packetAge.inSeconds < -300) {
              debugPrint(
                '[REPLAY GUARD] Rejected expired packet ${msg.id} with age ${packetAge.inHours}h',
              );
              return;
            }

            // ------------------------------------------------------------------
            // 🛡️ 2. Unique Message ID & Nonce Tracking (ป้องกันวงกลม/แพ็กเก็ตซ้ำ & Persistent Anti-Replay)
            // ------------------------------------------------------------------
            if (_processedMessageIds.contains(msg.id) ||
                await ChatDatabaseHelper.instance.isPacketProcessed(msg.id)) {
              return; // หากเคยได้รับแพ็กเก็ตไอดีนี้แล้ว ให้ทิ้งทันที
            }
            _processedMessageIds.add(msg.id);
            ChatDatabaseHelper.instance.markPacketProcessed(msg.id);

            // ------------------------------------------------------------------
            // 🛡️ 2.5 Ingress & Relay Rate Limiter Guard (ป้องกัน DoS / Mesh Flooding)
            // ------------------------------------------------------------------
            final isSystemOrHistorical = packetAge.inSeconds > 5 ||
                msg.isAck ||
                msg.isPeerAnnounce ||
                msg.isSOS;
            if (!_checkIngressRateLimit(msg.senderId, isSystemOrHistorical: isSystemOrHistorical)) {
              return;
            }

            // ------------------------------------------------------------------
            // 🧭 บันทึก Reverse Path Routing Table สำหรับ Unicast ACK
            // ------------------------------------------------------------------
            _reversePathTable[msg.id] = endpointId;
            final existingSender = discoveredMeshPeers[msg.senderId];
            final bool hasDirectSenderLink = existingSender != null &&
                existingSender.directEndpoint != null &&
                connectedDevices.containsKey(existingSender.directEndpoint);
            if (!hasDirectSenderLink || !msg.isRelayed) {
              _reversePathTable[msg.senderId] = endpointId;
            }
            if (_reversePathTable.length > 2000) {
              _reversePathTable.remove(_reversePathTable.keys.first);
            }

            // ------------------------------------------------------------------
            // 🚪 1.2 Graceful Leave Notification (เมื่อโหนดคู่สนทนาปิดระบบ Mesh)
            // ------------------------------------------------------------------
            if (msg.content == 'LEAVE_MESH') {
              debugPrint('[Nearby] 🚪 Peer ${msg.senderName} (${msg.senderId}) sent LEAVE_MESH notice.');
              await _handleEndpointDisconnected(endpointId, source: 'GracefulLeave');
              return;
            }

            // ------------------------------------------------------------------
            // 📢 1.5. Mesh Peer Discovery & Public Key Exchange Logic (Gap 1)
            // ------------------------------------------------------------------
            if (msg.isPeerAnnounce) {
              if (msg.content == 'REQUEST_BRIDGE_SYNC') {
                debugPrint('[Nearby] 🌉 Received REQUEST_BRIDGE_SYNC from $endpointId. Replying with instant bridge sync.');
                await syncPeersToNewNode(endpointId);
                await syncBridgeAnnounces();
                return;
              }
              await _handlePeerAnnounce(msg, endpointId);
              return;
            }

            // ------------------------------------------------------------------
            // 📬 2. ACK Packet Interception Logic (การจัดการแพ็กเก็ตใบตอบรับสถานะ)
            // ------------------------------------------------------------------
            if (msg.isAck && msg.ackMessageId != null) {
              final bool isAckForMe =
                  msg.recipientId == nodeId || msg.recipientId == deviceName;
              debugPrint(
                '[ACK RECEIVED] Message ${msg.ackMessageId} status -> ${msg.ackType} via $deviceName (forMe: $isAckForMe)',
              );

              // 🛰️ ตรวจสอบว่าเป็นการตอบรับการทดสอบเส้นทาง (Trace Route Probe ACK) ที่ส่งถึงเราโดยตรงหรือไม่
              if (isAckForMe && msg.ackType == 'TRACE_ACK') {
                lastTraceAckResult = '🛰️ ยืนยันเส้นทางสำเร็จ! ได้รับการตอบกลับจาก ${msg.senderName} (${msg.senderId})';
                notifyListeners();
              }

              // ค้นหาข้อความต้นทางในรายการ แล้วอัปเดตสถานะเป็น 'DELIVERED' หรือ 'READ'
              if (isAckForMe) {
                final targetIndex = messages.indexWhere(
                  (m) => m.id == msg.ackMessageId,
                );
                final newStatus = msg.ackType == 'READ' ? 'READ' : 'DELIVERED';
                if (targetIndex != -1) {
                  final old = messages[targetIndex];
                  if (old.status != 'READ') {
                    messages[targetIndex] = old.copyWith(status: newStatus);
                    ChatDatabaseHelper.instance.updateMessageStatus(old.id, newStatus);
                    notifyListeners(); // แจ้งเตือน UI ให้เปลี่ยนไอคอนติ๊กถูก
                  }
                } else if (msg.ackType != 'TRACE_ACK') {
                  // อัปเดตใน SQLite ด้วย กรณีข้อความเก่าไม่ได้อยู่ใน RAM ขณะนี้
                  ChatDatabaseHelper.instance.updateMessageStatus(
                    msg.ackMessageId!,
                    newStatus,
                  );
                }
              }

              // Multi-hop Reverse Path ACK Routing: ส่งต่อแพ็กเก็ต ACK ย้อนกลับแบบ Unicast Direct (เฉพาะเมื่อยังไม่ใช่ปลายทาง)
              if (!isAckForMe && msg.ttl > 1) {
                final relayedAck = msg.copyWith(
                  ttl: msg.ttl - 1,
                  isRelayed: true,
                );
                final ackBytes = utf8.encode(jsonEncode(relayedAck.toJson()));

                // ค้นหา Reverse Path ใน Routing Table
                final targetEndpoint = _reversePathTable[msg.ackMessageId] ??
                    _reversePathTable[msg.recipientId];

                if (targetEndpoint != null &&
                    connectedDevices.containsKey(targetEndpoint) &&
                    targetEndpoint != endpointId) {
                  // 🎯 Unicast Direct ACK Delivery (เจาะจงส่งตรงผ่านท่อเดียว ไม่เปลืองแบนด์วิดท์)
                  debugPrint('[ACK UNICAST] Relaying ACK directly to $targetEndpoint');
                  try {
                    await Nearby().sendBytesPayload(targetEndpoint, ackBytes);
                  } catch (e) {
                    debugPrint('[ACK UNICAST] Error relaying ACK to $targetEndpoint: $e');
                  }
                } else {
                  // 🔄 Flooding Fallback (กรณีโหนดสายขาด หรือหาเส้นทางตรงไม่เจอ)
                  for (var otherEndpointId in connectedDevices.keys.toList()) {
                    if (otherEndpointId != endpointId) {
                      try {
                        await Nearby().sendBytesPayload(otherEndpointId, ackBytes);
                      } catch (e) {
                        debugPrint('[ACK FLOOD] Error relaying ACK to $otherEndpointId: $e');
                      }
                    }
                  }
                }
              }
              return; // ไม่นำแพ็กเก็ต ACK ไปแสดงผลเป็นกล่องข้อความบน UI
            }

            // ------------------------------------------------------------------
            // 🎯 3. Recipient Verification Logic (ตรวจสอบเป้าหมายผู้รับ)
            // ------------------------------------------------------------------
            final bool isForMe =
                msg.recipientId == null ||
                msg.recipientId == 'ALL' ||
                msg.recipientId == nodeId ||
                msg.recipientId == deviceName ||
                msg.senderId == nodeId ||
                msg.senderId == deviceName;
            final bool isPrivateToMe =
                msg.recipientId == nodeId || msg.recipientId == deviceName;

            // 🛰️ Trace Route Probe Interception: หากเป็นแพ็กเก็ตทดสอบเส้นทาง ให้ตอบกลับ TRACE_ACK ทันที
            if (msg.content == 'TRACE_PROBE' && isPrivateToMe) {
              debugPrint('[TRACE ROUTE] 🛰️ Received TRACE_PROBE from ${msg.senderId}. Replying with TRACE_ACK.');
              await sendAck(
                ackMessageId: msg.id,
                recipientId: msg.senderId,
                ackType: 'TRACE_ACK',
              );
              return;
            }

            if (isForMe) {
              // หากเป็นข้อความแชทส่วนตัวที่ถูกเข้ารหัส (E2EE) ให้ทำการถอดรหัสและ Unpack ข้อมูลลับเฉพาะ
              NearbyMessage processedMsg = msg;

              if (msg.isEncrypted && isPrivateToMe) {
                final decryptedContent = CryptoMeshService.decryptPayload(
                  cipherText: msg.content,
                  recipientId: nodeId,
                  senderId: msg.senderId,
                );

                // หากเนื้อหาเป็น Inner Private JSON Payload ให้ดึงพิกัด ข้อมูลสื่อ และชื่อผู้ส่งกลับมา
                if (decryptedContent.startsWith('{') && decryptedContent.endsWith('}')) {
                  try {
                    final innerJson = jsonDecode(decryptedContent);
                    String? savedMediaPath;
                    final String? base64Str = innerJson['base64Data'];
                    final String? mType = innerJson['mediaType'];
                    if (base64Str != null && mType != null) {
                      savedMediaPath = await _saveReceivedMedia(
                        base64Data: base64Str,
                        mediaType: mType,
                        msgId: msg.id,
                      );
                    }

                    processedMsg = msg.copyWith(
                      content: innerJson['content'] as String? ?? decryptedContent,
                      senderName: innerJson['senderName'] as String? ?? msg.senderName,
                      latitude: (innerJson['latitude'] as num?)?.toDouble() ?? msg.latitude,
                      longitude: (innerJson['longitude'] as num?)?.toDouble() ?? msg.longitude,
                      mediaType: mType ?? msg.mediaType,
                      durationSeconds: innerJson['durationSeconds'] as int? ?? msg.durationSeconds,
                      mediaPath: savedMediaPath ?? msg.mediaPath,
                    );
                  } catch (_) {
                    processedMsg = msg.copyWith(content: decryptedContent);
                  }
                } else {
                  processedMsg = msg.copyWith(content: decryptedContent);
                }
              } else if (!msg.isEncrypted && msg.base64Data != null && msg.mediaType != null) {
                // สำหรับแชทสาธารณะ Public Mesh ที่มี Base64 Media
                final savedMediaPath = await _saveReceivedMedia(
                  base64Data: msg.base64Data!,
                  mediaType: msg.mediaType!,
                  msgId: msg.id,
                );
                processedMsg = msg.copyWith(
                  mediaPath: savedMediaPath,
                  base64Data: null,
                );
              }

              messages.insert(0, processedMsg);
              ChatDatabaseHelper.instance.insertMessage(
                processedMsg,
                myNodeId: nodeId,
                myDeviceName: deviceName,
              );

              final displaySenderName = resolvePeerDisplayName(msg.senderId, fallbackName: msg.senderName);

              // แสดงสัญญาณเตือนตามประเภทข้อความ
              if (msg.isSOS) {
                _showSOSAlert(displaySenderName, msg.content);
              } else if (isPrivateToMe) {
                // แจ้งเตือนข้อความส่วนตัว (หากไม่ได้เปิดแชทกับคนนี้อยู่ตรงหน้า)
                if (activeChatPeerId != msg.senderId) {
                  _showPrivateMessageAlert(displaySenderName, processedMsg.content);
                }

                // 📬 ส่งสัญญาณ DELIVERY ACK ตอบกลับไปยังผู้ส่งต้นทาง (Reverse Mesh)
                sendAck(
                  ackMessageId: msg.id,
                  recipientId: msg.senderId,
                  ackType: 'DELIVERY',
                );
              } else {
                // ข้อความแชทสาธารณะ (Public Mesh Message) แจ้งเตือนข้อความเข้า
                _showPublicMessageAlert(displaySenderName, processedMsg.content);
              }
              notifyListeners();
            } else {
              // 🤫 Silent Relay: หากข้อความนี้ส่งถึงคนอื่น เครื่องของเราทำหน้าที่เป็นเพียงสะพานรีเลย์ข้อมูลเงียบๆ
              // โดยจะไม่แสดงข้อความบน UI และไม่สามารถอ่านเนื้อหาที่เข้ารหัสไว้ได้
              debugPrint(
                '[SILENT RELAY] Message ${msg.id} targeted for ${msg.recipientId}. Relaying silently through $deviceName...',
              );
            }

            // ------------------------------------------------------------------
            // 🔄 4. Multi-hop Silent Relay Engine (กระบวนการรีเลย์ข้อมูลด้วย TTL Sanitization)
            // ------------------------------------------------------------------
            // หากข้อความส่วนตัวนี้ส่งถึงเราโดยตรง (ปลายทางคือเรา) ไม่จำเป็นต้องรีเลย์ต่อ
            // รีเลย์เฉพาะข้อความที่ส่งถึงคนอื่น หรือข้อความ Broadcast / SOS สาธารณะ
            if (!isPrivateToMe) {
              final effectiveTtl = min(msg.ttl, 5);
              if (effectiveTtl > 1) {
                final relayedMsg = msg.copyWith(
                  ttl: effectiveTtl - 1,
                  isRelayed: true,
                );
                final relayBytes = utf8.encode(jsonEncode(relayedMsg.toJson()));

                // 🎯 Smart Routing: หากเป็นข้อความส่วนตัว ตรวจสอบทั้ง Direct Endpoint ที่เชื่อมต่ออยู่จริง และ Reverse Path Table
                final isTargetDesignated = msg.recipientId != null && msg.recipientId != 'ALL';
                String? nextHopForRecipient;

                if (isTargetDesignated) {
                  // 1. ตรวจสอบว่าโหนดปลายทางเชื่อมต่อตรงอยู่กับเครื่องเราหรือไม่
                  final targetPeer = discoveredMeshPeers[msg.recipientId];
                  final directEp = targetPeer?.directEndpoint;
                  if (directEp != null && connectedDevices.containsKey(directEp) && directEp != endpointId) {
                    nextHopForRecipient = directEp;
                  }
                  // 2. หากไม่ได้ต่อตรง ให้ค้นจากตาราง Reverse Path
                  nextHopForRecipient ??= _reversePathTable[msg.recipientId];
                }

                bool relaySuccess = false;
                if (nextHopForRecipient != null &&
                    connectedDevices.containsKey(nextHopForRecipient) &&
                    nextHopForRecipient != endpointId) {
                  try {
                    debugPrint('[SILENT RELAY UNICAST] Relaying message ${msg.id} directly to $nextHopForRecipient for ${msg.recipientId}');
                    await Nearby().sendBytesPayload(nextHopForRecipient, relayBytes);
                    relaySuccess = true;
                  } catch (e) {
                    debugPrint('[SILENT RELAY UNICAST] Error forwarding payload to $nextHopForRecipient: $e');
                  }
                }

                if (!relaySuccess) {
                  // 🔄 Flooding Relay: ส่งต่อไปยังทุกโหนดที่เชื่อมต่ออยู่ ยกเว้นโหนดที่เพิ่งส่งมา
                  for (var otherEndpointId in connectedDevices.keys.toList()) {
                    if (otherEndpointId != endpointId) {
                      try {
                        await Nearby().sendBytesPayload(otherEndpointId, relayBytes);
                        relaySuccess = true;
                      } catch (e) {
                        debugPrint('[SILENT RELAY FLOOD] Error forwarding payload to $otherEndpointId: $e');
                      }
                    }
                  }
                }

                if (relaySuccess) {
                  recordRelayedPacket(
                    isPrivate: isTargetDesignated,
                    info: 'Msg ${msg.id.substring(0, min(8, msg.id.length))} (${msg.senderName} ➔ ${msg.recipientName ?? "MESH"}) TTL: ${relayedMsg.ttl}',
                  );
                }
              }
            }

          } catch (e) {
            debugPrint("Payload Parse Error: $e");
          }
        }
      },
      onPayloadTransferUpdate: (endpointId, payloadTransferUpdate) {
        if (payloadTransferUpdate.status == PayloadStatus.FAILURE) {
          debugPrint('[Nearby Payload Guard] ⚠️ Payload transfer to $endpointId failed. Sending active ping probe to check link health.');
          _sendPingProbe(endpointId);
        }
      },
    );
  }

  /// 🌐 1.5 จัดการแพ็กเก็ตแจ้งตัวตนในโครงข่าย Mesh (Peer Discovery Packet Processing)
  Future<void> _handlePeerAnnounce(NearbyMessage msg, String fromEndpointId) async {
    if (msg.senderId == nodeId || msg.senderId == deviceName) return; // ไม่ประมวลผลประกาศของตนเอง

    // ☠️ Route Poisoning Interception: หากเป็นแพ็กเก็ตแจ้งว่าโหนดหลุด ให้ปรับสถานะและส่งต่อข้ามหลายทอดตาม TTL
    if (msg.content == 'PEER_UNREACHABLE' || msg.hopCount >= 99) {
      final existing = discoveredMeshPeers[msg.senderId];
      final hasActiveDirect = existing != null &&
          existing.directEndpoint != null &&
          connectedDevices.containsKey(existing.directEndpoint);
      if (hasActiveDirect) {
        // เครื่องเรายังต่อตรงกับโหนดนี้อยู่จริง ไม่ต้องมาร์กออฟไลน์และไม่ส่งต่อข่าวหลุดที่คลาดเคลื่อน
        return;
      }

      final currentRouteEp = _reversePathTable[msg.senderId];
      final hasAlternateRoute = currentRouteEp != null &&
          currentRouteEp != fromEndpointId &&
          connectedDevices.containsKey(currentRouteEp);

      if (existing != null && !hasAlternateRoute) {
        discoveredMeshPeers[msg.senderId] = existing.copyWith(
          hopCount: 99,
          clearDirectEndpoint: true,
          lastSeen: DateTime.fromMillisecondsSinceEpoch(0),
        );
        _reversePathTable.remove(msg.senderId);
        debugPrint('[PEER UNREACHABLE] 🔌 Peer ${msg.senderId} marked offline via Route Poisoning.');
        notifyListeners();
      }

      // 🔄 Multi-Hop Route Poisoning Relay: ส่งต่อ PEER_UNREACHABLE ข้ามทอดให้โหนดห่างไกลรู้ตัวทันที
      final effectiveTtl = min(msg.ttl, 5);
      if (!hasAlternateRoute && effectiveTtl > 1) {
        final relayedPoison = msg.copyWith(
          ttl: effectiveTtl - 1,
          hopCount: 99,
          isRelayed: true,
        );
        final poisonBytes = utf8.encode(jsonEncode(relayedPoison.toJson()));
        for (final otherEndpointId in connectedDevices.keys.toList()) {
          if (otherEndpointId != fromEndpointId) {
            try {
              await Nearby().sendBytesPayload(otherEndpointId, poisonBytes);
            } catch (e) {
              debugPrint('[PEER UNREACHABLE RELAY] Error forwarding to $otherEndpointId: $e');
            }
          }
        }
      }
      return;
    }

    // 1. 🛡️ Cryptographic Identity Binding Check (ยืนยัน Node ID ตรงกับ Public Key จริง)
    if (msg.peerPublicKey != null && msg.peerPublicKey!.isNotEmpty) {
      if (!CryptoMeshService.verifyPeerNodeId(msg.senderId, msg.peerPublicKey!)) {
        debugPrint('[PEER DISCOVERY Guard] Spoofed Node ID detected! ${msg.senderId} does not match Public Key. Rejected.');
        return;
      }
      CryptoMeshService.registerPeerPublicKey(msg.senderId, msg.peerPublicKey!);
      IdentityService.instance.registerPeerIfNew(
        peerId: msg.senderId,
        displayName: msg.senderName.isNotEmpty ? msg.senderName : msg.senderId,
        publicKeyHex: msg.peerPublicKey!,
      );
    }

    // 1.5 🔏 Digital Signature Verification (ป้องกัน Relay Node ดัดแปลงชื่อ / ข้อมูลสุขภาพระหว่างทาง)
    Map<String, String>? trustedProfile = msg.profileData;
    if (msg.peerPublicKey != null && msg.signature != null) {
      final announceData = CryptoMeshService.computePeerAnnounceSignatureData(
        msg.senderId,
        msg.senderName,
        msg.peerPublicKey!,
        msg.profileData,
      );
      final isValidSig = CryptoMeshService.verifyDataSignature(
        data: announceData,
        signature: msg.signature,
        publicKeyHex: msg.peerPublicKey!,
        senderId: msg.senderId,
      );
      if (!isValidSig) {
        debugPrint('[PEER ANNOUNCE GUARD] 🚨 Signature verification failed for ${msg.senderId}! Tampered medical profile detected. Stripping profile.');
        trustedProfile = null;
      }
    }

    // 2. 🧭 Routing Engine Hop Count & TTL Control (คำนวณระยะทอดอย่างถูกต้อง ไม่เชื่อตัวเลขลอยๆ)
    final existingPeer = discoveredMeshPeers[msg.senderId];
    final bool isDirectLink = connectedDevices.containsKey(fromEndpointId);

    // 🛡️ Anti-Resurrection Guard: ป้องกันการฟื้นชีพโหนดที่หลุดไปแล้วให้กลายเป็น Hop 3+ (Phantom Echo Loop)
    if (existingPeer != null && existingPeer.hopCount >= 99 && msg.isRelayed && msg.hopCount > 2) {
      debugPrint('[PEER ANNOUNCE GUARD] 🛑 Rejected phantom echo for offline peer ${msg.senderId} with ${msg.hopCount} hops.');
      return;
    }

    // 🛡️ ตรวจสอบว่าเรามีสายต่อตรงทางกายภาพ (Direct BLE Link) กับโหนดนี้อยู่แล้วหรือไม่
    final bool hasActiveDirectLink = existingPeer != null &&
        existingPeer.directEndpoint != null &&
        connectedDevices.containsKey(existingPeer.directEndpoint);

    int bestHop;
    String? effectiveDirectEndpoint;

    if (hasActiveDirectLink) {
      // 🛡️ Direct Link Priority Guard: หากเรามีสายต่อตรงกับโหนดนี้อยู่แล้ว ให้ยึด 1 Hop ต่อตรงเสมอ
      // ห้ามให้แพ็กเก็ตที่รีเลย์มาจากโหนดอื่น (msg.isRelayed) มาลดระดับหรือเขียนทับ directEndpoint เด็ดขาด
      bestHop = 1;
      effectiveDirectEndpoint = existingPeer.directEndpoint;
    } else if (!msg.isRelayed && isDirectLink) {
      // ได้รับแพ็กเก็ตต่อตรงจากโหนดนี้เอง (Direct BLE Link)
      bestHop = 1;
      effectiveDirectEndpoint = fromEndpointId;
    } else {
      // โหนดนี้มาจากการรีเลย์ผ่านโหนดสะพาน (Multi-hop Relayed Peer 2+ Hops)
      bestHop = max(2, msg.hopCount);
      effectiveDirectEndpoint = null;
    }

    final rawSenderName = msg.senderName.trim();
    final parsedRaw = parseAdvertisedName(rawSenderName);
    final effectiveRawName = parsedRaw.peerName;
    final profileName = trustedProfile?['name']?.trim() ?? '';
    final String chosenName = (profileName.isNotEmpty &&
            !profileName.startsWith('node_') &&
            !profileName.startsWith('Survivor_') &&
            !profileName.startsWith('Survivor #') &&
            profileName.toLowerCase() != 'survivor')
        ? profileName
        : effectiveRawName;

    final isUgly = chosenName.isEmpty ||
        chosenName.startsWith('node_') ||
        chosenName.toLowerCase() == 'survivor' ||
        chosenName.toLowerCase() == 'unknown' ||
        chosenName.toLowerCase().startsWith('survivor ') ||
        chosenName.toLowerCase().startsWith('survivor_') ||
        chosenName.toLowerCase().startsWith('survivor #');
    final cleanSenderName = !isUgly
        ? chosenName
        : (existingPeer != null &&
                !existingPeer.peerName.startsWith('node_') &&
                existingPeer.peerName.toLowerCase() != 'survivor' &&
                existingPeer.peerName.toLowerCase() != 'unknown' &&
                !existingPeer.peerName.toLowerCase().startsWith('survivor ') &&
                !existingPeer.peerName.toLowerCase().startsWith('survivor_') &&
                !existingPeer.peerName.toLowerCase().startsWith('survivor #') &&
                existingPeer.peerName.trim().isNotEmpty)
            ? existingPeer.peerName
            : NearbyService.generateTacticalCallsign(msg.senderId);

    // อัปเดตข้อมูลโหนดเดิมที่มีอยู่แล้ว หรือเพิ่มโหนดใหม่ (โดยยึด senderId / nodeId ถาวรเป็นหลัก)
    discoveredMeshPeers[msg.senderId] = MeshPeer(
      peerId: msg.senderId,
      peerName: cleanSenderName,
      publicKeyHex: msg.peerPublicKey ?? existingPeer?.publicKeyHex ?? '',
      hopCount: bestHop,
      directEndpoint: effectiveDirectEndpoint,
      lastSeen: DateTime.now(),
      emergencyProfile: trustedProfile ?? existingPeer?.emergencyProfile,
    );

    // ซิงก์ชื่อใน connectedDevices เฉพาะเมื่อได้รับแพ็กเก็ตต่อตรงจากโหนดนี้เองเท่านั้น (ป้องกันชื่อสลับกัน)
    if (!msg.isRelayed && isDirectLink && fromEndpointId.isNotEmpty) {
      connectedDevices[fromEndpointId] = cleanSenderName;
      _notifyProximity(msg.senderId, cleanSenderName);
    }

    // บันทึก Routing Table ชี้ทางกลับไปยังโหนดผู้ส่ง
    if (hasActiveDirectLink) {
      _reversePathTable[msg.senderId] = existingPeer.directEndpoint!;
    } else {
      _reversePathTable[msg.senderId] = fromEndpointId;
    }

    debugPrint(
      '[PEER DISCOVERY] Discovered peer ${msg.senderName} (${msg.senderId}) via endpoint $fromEndpointId with $bestHop hops (Status: ${discoveredMeshPeers[msg.senderId]?.connectionStatus})',
    );
    notifyListeners();

    // 📬 ส่งข้อความส่วนตัวที่ฝากไว้ในคิว (Store-and-Forward) ให้โหนดนี้ทันทีที่ค้นพบ
    _deliverPendingMessages(fromEndpointId, msg.senderId);

    // 🎒 ตรวจสอบและส่งมอบซองจดหมายคนเดินสาร (Data Mule Auto-Handover) ให้โหนดนี้ทันทีที่ค้นพบ
    _deliverMuleEnvelopes(fromEndpointId, msg.senderId);

    // 3. Multi-hop Silent Relay Engine (คำนวณ TTL Sanitization ป้องกันวนลูป)
    final effectiveTtl = min(msg.ttl, 5);
    if (effectiveTtl > 1) {
      final relayedAnnounce = msg.copyWith(
        ttl: effectiveTtl - 1,
        hopCount: bestHop + 1,
        isRelayed: true,
      );
      final announceBytes = utf8.encode(jsonEncode(relayedAnnounce.toJson()));
      for (var otherEndpointId in connectedDevices.keys.toList()) {
        if (otherEndpointId != fromEndpointId) {
          try {
            await Nearby().sendBytesPayload(otherEndpointId, announceBytes);
          } catch (e) {
            debugPrint('[PEER ANNOUNCE RELAY] Error forwarding to $otherEndpointId: $e');
          }
        }
      }
    }
  }

  /// 📢 ส่งกระจายสัญญาณประกาศตนเองในเครือข่าย Mesh เพื่อแลกเปลี่ยนชื่อ, X25519 Public Key
  Future<void> broadcastPeerAnnounce({String? targetEndpointId}) async {
    final pubKey = CryptoMeshService.myPublicKeyHex;
    final profile = await ProfileService.getProfile();

    // 🛡️ Privacy Filter: ส่งข้อมูลสุขภาพทางการแพทย์ฉุกเฉินชุดสมบูรณ์
    final Map<String, String> sanitizedProfile = _buildSanitizedProfile(profile);

    // 🔏 สร้าง Digital Signature ประจำแพ็กเก็ตป้องกันการแอบแก้ไขชื่อ/ข้อมูลสุขภาพระหว่างส่ง
    final announcePayload = CryptoMeshService.computePeerAnnounceSignatureData(
      nodeId,
      deviceName,
      pubKey,
      sanitizedProfile,
    );
    final signature = CryptoMeshService.signData(announcePayload);

    final announceMsg = NearbyMessage(
      senderId: nodeId,
      senderName: deviceName,
      content: 'PEER_ANNOUNCE',
      timestamp: DateTime.now(),
      isPeerAnnounce: true,
      peerPublicKey: pubKey,
      hopCount: 1,
      profileData: sanitizedProfile,
      signature: signature,
      ttl: 5, // กระจายผ่าน Relay ข้ามโหนดได้สูงสุด 5 ทอด (สอดคล้องกับ E2EE Private Chat, Data Mule & SOS)
    );

    _processedMessageIds.add(announceMsg.id);
    final bytes = utf8.encode(jsonEncode(announceMsg.toJson()));

    if (targetEndpointId != null) {
      try {
        await Nearby().sendBytesPayload(targetEndpointId, bytes);
      } catch (e) {
        debugPrint('[PeerAnnounce] ⚠️ Error sending announce to $targetEndpointId: $e');
      }
    } else {
      for (var endpointId in connectedDevices.keys.toList()) {
        try {
          await Nearby().sendBytesPayload(endpointId, bytes);
        } catch (e) {
          debugPrint('[PeerAnnounce] ⚠️ Error sending announce to $endpointId: $e');
        }
      }
    }
  }

  /// 🔄 ซิงก์ข้อมูลโหนดทั้งหมดและประวัติข้อความสาธารณะให้โหนดใหม่ที่เพิ่งเชื่อมต่อรับทราบทันที (Instant Mesh Sync)
  Future<void> syncPeersToNewNode(String targetEndpointId) async {
    // 1. ส่งประกาศของตนเองให้โหนดใหม่
    await broadcastPeerAnnounce(targetEndpointId: targetEndpointId);

    // 2. ส่งต่อรายชื่อโหนดอื่นๆ ที่ยังออนไลน์อยู่ให้โหนดใหม่
    for (var peer in discoveredMeshPeers.values) {
      if (peer.peerId != nodeId && peer.peerId != deviceName && peer.isReachable) {
        // 🛡️ Split Horizon Guard: ไม่ส่งโฆษณาเส้นทางย้อนกลับไปยัง Endpoint ที่เป็นคนแนะนำโหนดนี้มาให้เรา
        if (_reversePathTable[peer.peerId] == targetEndpointId ||
            peer.directEndpoint == targetEndpointId) {
          continue;
        }

        final syncMsg = NearbyMessage(
          senderId: peer.peerId,
          senderName: peer.peerName,
          content: 'PEER_ANNOUNCE',
          timestamp: DateTime.now(),
          isPeerAnnounce: true,
          peerPublicKey: peer.publicKeyHex,
          hopCount: peer.hopCount + 1,
          profileData: peer.emergencyProfile,
          ttl: max(1, 6 - (peer.hopCount + 1)), // คำนวณ TTL ที่เหลือให้ขยายผลค้นพบได้สูงสุด 5 ทอด
          isRelayed: true,
        );
        _processedMessageIds.add(syncMsg.id);
        final bytes = utf8.encode(jsonEncode(syncMsg.toJson()));
        try {
          await Nearby().sendBytesPayload(targetEndpointId, bytes);
        } catch (e) {
          debugPrint('[Mesh Sync] ⚠️ Error syncing peer ${peer.peerName} to $targetEndpointId: $e');
        }
      }
    }

    // 3. 📢 ซิงก์ประวัติข้อความสาธารณะล่าสุด (Public Mesh Chat History Sync) ให้โหนดใหม่เห็นข้อความย้อนหลังทันที
    try {
      final recentMsgs = await ChatDatabaseHelper.instance.getPublicMessages(limit: 20);
      for (var recent in recentMsgs.reversed) {
        if (!recent.isPeerAnnounce && !recent.isAck) {
          final syncBytes = utf8.encode(jsonEncode(recent.toJson()));
          await Nearby().sendBytesPayload(targetEndpointId, syncBytes);
        }
      }
      debugPrint('[Mesh Sync] ✅ Synced ${recentMsgs.length} public messages to new node $targetEndpointId');
    } catch (e) {
      debugPrint('[Mesh Sync] Public messages sync error: $e');
    }

    // 4. 📌 ซิงก์ประกาศฉุกเฉินสาธารณะที่ยังไม่หมดอายุ (Active Offline Notices Sync)
    try {
      final activeNotices = await ChatDatabaseHelper.instance.getActiveNotices();
      for (var notice in activeNotices) {
        if (!notice.isExpired) {
          final noticeBytes = utf8.encode(jsonEncode(notice.toJson()));
          await Nearby().sendBytesPayload(targetEndpointId, noticeBytes);
        }
      }
      debugPrint('[Mesh Sync] 📌 Synced ${activeNotices.length} active notices to new node $targetEndpointId');
    } catch (e) {
      debugPrint('[Mesh Sync] Notices sync error: $e');
    }
  }


  /// 🌉 Active Relay Bridge Sync: หากเครื่องเราเชื่อมต่อกับอุปกรณ์ตั้งแต่ 2 เครื่องขึ้นไป (ทำหน้าที่เป็น Node B / สะพานกลาง)
  /// ให้ส่งประกาศบอกแต่ละฝั่งว่าอีกฝั่งยังเชื่อมต่ออยู่กับเราอย่างต่อเนื่อง เพื่อรักษาเส้นทาง 2-hop ไม่ให้หลุด
  Future<void> syncBridgeAnnounces() async {
    if (connectedDevices.length < 2) return;

    for (final directPeer in discoveredMeshPeers.values) {
      final isDirectlyConnected = directPeer.hopCount == 1 &&
          directPeer.directEndpoint != null &&
          connectedDevices.containsKey(directPeer.directEndpoint);

      if (isDirectlyConnected && directPeer.peerId != nodeId) {
        final bridgeAnnounce = NearbyMessage(
          senderId: directPeer.peerId,
          senderName: directPeer.peerName,
          content: 'PEER_ANNOUNCE',
          timestamp: DateTime.now(),
          isPeerAnnounce: true,
          peerPublicKey: directPeer.publicKeyHex,
          hopCount: 2, // ฝั่งตรงข้ามจะเห็นเป็น 2 ทอดผ่านเครื่องเรา
          profileData: directPeer.emergencyProfile,
          ttl: 4, // ฝั่งตรงข้ามเห็นเป็น hop 2 และส่งต่อได้อีกจนครบ 5 hops
          isRelayed: true,
        );
        _processedMessageIds.add(bridgeAnnounce.id);
        final bytes = utf8.encode(jsonEncode(bridgeAnnounce.toJson()));

        // ส่งให้โหนดอื่นๆ ทั้งหมดยกเว้นโหนดที่เป็นเจ้าของประกาศนี้เอง
        for (final otherEndpoint in connectedDevices.keys) {
          if (otherEndpoint != directPeer.directEndpoint) {
            try {
              await Nearby().sendBytesPayload(otherEndpoint, bytes);
            } catch (_) {}
          }
        }
      }
    }
  }

  /// ⏱️ ตัวตั้งเวลาส่งสัญญาณประกาศตัวตนเป็นระยะเพื่อรักษา Heartbeat ของโหนดใน Mesh
  void _startPeerAnnounceTimer() {
    _peerAnnounceTimer?.cancel();
    // ⚡ ปรับเป็นทุก 6 วินาที เพื่อให้ Dynamic Mesh สลับ 1-hop / 2-hop ตอบสนองรวดเร็วในภาคสนาม
    _peerAnnounceTimer = Timer.periodic(const Duration(seconds: 6), (_) async {
      if (_isManuallyStopped || (!isAdvertising && !isDiscovering && connectedDevices.isEmpty)) return;

      if (isAdvertising || isDiscovering || connectedDevices.isNotEmpty) {
        await broadcastPeerAnnounce();
        await syncBridgeAnnounces();

        // 🧹 Active Dead-Peer & Ghost-Link Pruning (ป้องกันหลุดง่ายด้วย Active Ping Probe + 45s Timeout):
        // 1. ตรวจสอบระดับ Endpoint ใน connectedDevices ทุกตัว โดยอิงจาก _endpointLastActivity
        final now = DateTime.now();
        final staleEndpoints = <String>[];
        for (final endpointId in connectedDevices.keys.toList()) {
          final lastAct = _endpointLastActivity[endpointId] ?? now;
          final silenceSec = now.difference(lastAct).inSeconds;

          // ⚡ Active Ping Probe: หากเงียบเกิน 15 วินาที ส่ง MESH_PING ไปกระตุ้น Endpoint
          if (silenceSec > 15 && silenceSec <= 45) {
            _sendPingProbe(endpointId);
          }

          // ⚠️ หากเงียบเกิน 45 วินาที (พลาด Heartbeat 4 รอบ) ค่อยตัดการเชื่อมต่อ
          if (silenceSec > 45) {
            staleEndpoints.add(endpointId);
          }
        }
        for (final staleId in staleEndpoints) {
          debugPrint('[Liveness Watchdog] ⚠️ Endpoint $staleId silent for >45s (Ghost Node). Purging connection.');
          try {
            await Nearby().disconnectFromEndpoint(staleId);
          } catch (_) {}
          await _handleEndpointDisconnected(staleId, source: 'LivenessWatchdog');
        }

        // 2. ตรวจสอบโหนดใน discoveredMeshPeers (Heartbeat timeout 45 วินาที)
        for (final peer in discoveredMeshPeers.values.toList()) {
          if (peer.peerId != nodeId && peer.directEndpoint != null) {
            final silentSec = now.difference(peer.lastSeen).inSeconds;
            if (silentSec > 45) {
              debugPrint('[Heartbeat Watchdog] ⚠️ Peer ${peer.peerName} (${peer.directEndpoint}) silent for ${silentSec}s. Purging stale link.');
              try {
                await Nearby().disconnectFromEndpoint(peer.directEndpoint!);
              } catch (_) {}
              await _handleEndpointDisconnected(peer.directEndpoint!, source: 'HeartbeatWatchdog');
            }
          }
        }
      }
    });
  }

  /// 💓 ส่งสัญญาณ Ping สั้นๆ ไปกระตุ้น Endpoint เพื่อตรวจสอบ Liveness และรักษาช่องสัญญาณ
  void _sendPingProbe(String endpointId) {
    try {
      final pingBytes = utf8.encode(jsonEncode({
        'isPing': true,
        'senderId': nodeId,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      }));
      Nearby().sendBytesPayload(endpointId, pingBytes);
    } catch (_) {}
  }

  /// 🏓 ส่งสัญญาณ Pong ตอบกลับ Ping เพื่อยืนยัน Liveness สองทิศทาง
  void _sendPongReply(String endpointId) {
    try {
      final pongBytes = utf8.encode(jsonEncode({
        'isPong': true,
        'senderId': nodeId,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      }));
      Nearby().sendBytesPayload(endpointId, pongBytes);
    } catch (_) {}
  }

  /// 🔄 ฟื้นฟูสถานะความสดใหม่ของ Endpoint และ MeshPeer ที่เกี่ยวข้อง (Liveness Refresh)
  void _refreshPeerLiveness(String endpointId) {
    final now = DateTime.now();
    _endpointLastActivity[endpointId] = now;
    for (final peer in discoveredMeshPeers.values.toList()) {
      if (peer.directEndpoint == endpointId) {
        discoveredMeshPeers[peer.peerId] = peer.copyWith(lastSeen: now);
        break;
      }
    }
  }

  /// ✉️ ส่งสัญญาณ ACK ตอบรับสถานะกลับไปยังผู้ส่ง (Reverse Mesh Routing)
  Future<void> sendAck({
    required String ackMessageId,
    required String recipientId,
    required String ackType,
  }) async {
    final ackMsg = NearbyMessage(
      senderId: nodeId,
      senderName: deviceName,
      recipientId: recipientId,
      content: 'ACK::$ackType',
      timestamp: DateTime.now(),
      isAck: true,
      ackMessageId: ackMessageId,
      ackType: ackType,
      ttl: 5,
    );

    _processedMessageIds.add(ackMsg.id);
    final json = jsonEncode(ackMsg.toJson());
    final bytes = utf8.encode(json);

    // 🎯 Unicast Smart Routing: ส่งย้อนกลับทาง Reverse Path ถ้ามี
    final targetEndpoint = _reversePathTable[ackMessageId] ?? _reversePathTable[recipientId];
    if (targetEndpoint != null && connectedDevices.containsKey(targetEndpoint)) {
      try {
        await Nearby().sendBytesPayload(targetEndpoint, bytes);
        debugPrint('[Ack] 🎯 Sent $ackType ACK directly to $targetEndpoint for $recipientId');
        return;
      } catch (e) {
        debugPrint('[Ack] ⚠️ Failed direct ACK to $targetEndpoint: $e');
      }
    }

    // Fallback: Flooding
    for (var endpointId in connectedDevices.keys.toList()) {
      try {
        await Nearby().sendBytesPayload(endpointId, bytes);
      } catch (e) {
        debugPrint('[Ack] ⚠️ Error sending ACK to $endpointId: $e');
      }
    }
  }

  /// 👁️ ส่งสัญญาณ READ ACK เมื่อผู้ใช้งานเปิดหน้าจอเข้าดูแชทส่วนตัวกับ peerId
  Future<void> sendReadAckForPeer(String peerId) async {
    bool hasChanges = false;
    for (int i = 0; i < messages.length; i++) {
      final msg = messages[i];
      if (msg.senderId == peerId &&
          (msg.recipientId == nodeId || msg.recipientId == deviceName) &&
          msg.status != 'READ') {
        messages[i] = msg.copyWith(status: 'READ');
        ChatDatabaseHelper.instance.updateMessageStatus(msg.id, 'READ');
        hasChanges = true;
        sendAck(
          ackMessageId: msg.id,
          recipientId: peerId,
          ackType: 'READ',
        );
      }
    }
    if (hasChanges) {
      notifyListeners();
    }
  }

  /// 📢 ส่งข้อความแชทสาธารณะหาทุกคนในระยะ Mesh Network (Broadcast Message)
  /// คืนค่า String? หากติด Rate Limit / ข้อความยาวเกิน หรือ null หากส่งสำเร็จ
  Future<String?> sendMessage(String content) async {
    final rateLimitError = checkRateLimit(type: 'TEXT', content: content);
    if (rateLimitError != null) {
      debugPrint('[RateLimit] ⚠️ $rateLimitError');
      return rateLimitError;
    }
    _recordSendTimestamp(type: 'TEXT');

    final msg = NearbyMessage(
      senderId: nodeId,
      senderName: deviceName,
      content: content,
      timestamp: DateTime.now(),
      ttl: 3, // ข้อความทั่วไปรีเลย์ได้ 3 ทอด
    );

    _processedMessageIds.add(msg.id);
    messages.insert(0, msg);
    ChatDatabaseHelper.instance.insertMessage(
      msg,
      myNodeId: nodeId,
      myDeviceName: deviceName,
    );
    notifyListeners();

    final json = jsonEncode(msg.toJson());
    final bytes = utf8.encode(json);

    for (var endpointId in connectedDevices.keys.toList()) {
      try {
        await Nearby().sendBytesPayload(endpointId, bytes);
      } catch (e) {
        debugPrint('[BroadcastMsg] ⚠️ Error sending message to $endpointId: $e');
      }
    }
    return null;
  }

  /// 🔒 ส่งข้อความส่วนตัวเข้ารหัส (E2EE Private Direct Message) หาผู้รับปลายทางเฉพาะเจาะจง
  /// หาก Peer ไม่ได้อยู่ในเครือข่ายตอนนี้ จะฝากข้อความไว้ในคิว (Store-and-Forward) และส่งอัตโนมัติเมื่อเขากลับมา Online
  /// คืนค่า String? หากติด Rate Limit / ข้อความยาวเกิน หรือ null หากส่งสำเร็จ
  /// 🔍 ค้นหา Persistent Node ID (node_xxx) และดึง Public Key ของปลายทาง
  String _resolveTargetNodeId({
    required String recipientId,
    required String recipientName,
  }) {
    String targetNodeId = recipientId;
    if (!CryptoMeshService.hasPeerPublicKey(targetNodeId)) {
      for (var peer in discoveredMeshPeers.values) {
        if (peer.peerId == recipientId ||
            peer.peerName == recipientName ||
            peer.directEndpoint == recipientId) {
          if (CryptoMeshService.hasPeerPublicKey(peer.peerId)) {
            targetNodeId = peer.peerId;
            break;
          } else if (peer.publicKeyHex.isNotEmpty) {
            CryptoMeshService.registerPeerPublicKey(peer.peerId, peer.publicKeyHex);
            targetNodeId = peer.peerId;
            break;
          }
        }
      }
    }

    if (!CryptoMeshService.hasPeerPublicKey(targetNodeId) || !targetNodeId.startsWith('node_')) {
      for (var trust in IdentityService.instance.allTrustedPeers) {
        if (trust.peerId == recipientId ||
            trust.displayName == recipientName ||
            trust.displayName == recipientId) {
          if (trust.publicKeyHex.isNotEmpty) {
            CryptoMeshService.registerPeerPublicKey(trust.peerId, trust.publicKeyHex);
          }
          targetNodeId = trust.peerId;
          break;
        }
      }
    }

    return targetNodeId;
  }

  /// 🧭 ตรวจสอบว่าข้อความส่วนตัวถึงปลายทางควรถูกฝากลงคิวออฟไลน์ (`pending_messages`) หรือส่งสดผ่าน Mesh
  /// คืนค่า `true` เมื่อบังคับฝากคิว, ไม่มีอุปกรณ์เชื่อมต่อรอบตัว, หรือเป้าหมายออฟไลน์/พ้นระยะ Mesh
  @visibleForTesting
  bool shouldQueuePrivateMessageOffline(
    String targetNodeId, {
    bool forceQueueOffline = false,
  }) {
    if (forceQueueOffline || connectedDevices.isEmpty) return true;
    final targetPeer = discoveredMeshPeers[targetNodeId];
    if (targetPeer == null) return true;
    return getPeerConnectionStatus(targetPeer) == PeerConnectionStatus.offline;
  }

  Future<String?> sendPrivateMessage({
    required String recipientId,
    required String recipientName,
    required String content,
    bool forceQueueOffline = false,
  }) async {
    final rateLimitError = checkRateLimit(type: 'TEXT', content: content);
    if (rateLimitError != null) {
      debugPrint('[RateLimit] ⚠️ $rateLimitError');
      return rateLimitError;
    }
    _recordSendTimestamp(type: 'TEXT');

    try {
      // 0. Recipient Node ID Resolution Guard: แปลงและค้นหา Node ID ถาวรของปลายทาง
      final targetNodeId = _resolveTargetNodeId(
        recipientId: recipientId,
        recipientName: recipientName,
      );

      // ตรวจสอบว่าเป้าหมายออนไลน์อยู่ในโครงข่ายปัจจุบันหรือไม่
      final targetPeer = discoveredMeshPeers[targetNodeId];
      final shouldQueueOffline = shouldQueuePrivateMessageOffline(
        targetNodeId,
        forceQueueOffline: forceQueueOffline,
      );

      // 1. แพ็กรวมข้อมูลลับเฉพาะ (Inner Private Payload) ลง JSON
      final innerPayload = jsonEncode({
        "content": content,
        "senderName": deviceName,
        "senderId": nodeId,
      });

      // 2. เข้ารหัสข้อมูลทั้งหมดด้วย AES-256-CTR (+ HMAC-SHA256 Encrypt-then-MAC) + Ephemeral-Static ECDH
      final encryptedContent = CryptoMeshService.encryptPayload(
        plainText: innerPayload,
        recipientId: targetNodeId,
        senderId: nodeId,
      );

      final msg = NearbyMessage(
        senderId: nodeId,
        senderName: deviceName,
        recipientId: targetNodeId,
        recipientName: recipientName,
        content: encryptedContent,
        timestamp: DateTime.now(),
        isEncrypted: true,
        ttl: 5,
      );

      _processedMessageIds.add(msg.id);
      final jsonStr = jsonEncode(msg.toJson());
      final bytes = utf8.encode(jsonStr);

      // 🛑 กรณีปลายทางออฟไลน์/พ้นระยะ Mesh หรือผู้ใช้เลือกฝากคิวรอส่งเอง:
      // บันทึกลงตาราง pending_messages ทันที เพื่อรอส่งอัตโนมัติเมื่อพบกัน (Direct Store-and-Forward)
      if (shouldQueueOffline) {
        debugPrint('[PrivateMsg] 📤 Target $targetNodeId is offline/queued — storing message ${msg.id} in pending_messages.');
        await ChatDatabaseHelper.instance.insertPendingMessage(
          id: msg.id,
          recipientNodeId: targetNodeId,
          payload: jsonStr,
        );
        final localDisplayMsg = msg.copyWith(
          content: content,
          status: 'PENDING',
        );
        messages.insert(0, localDisplayMsg);
        await ChatDatabaseHelper.instance.insertMessage(
          localDisplayMsg,
          myNodeId: nodeId,
          myDeviceName: deviceName,
        );
        notifyListeners();
        return null;
      }

      // 🟢 กรณีเป้าหมายออนไลน์อยู่ในเครือข่าย:
      final localDisplayMsg = msg.copyWith(
        content: content,
        status: 'SENDING',
      );
      messages.insert(0, localDisplayMsg);
      await ChatDatabaseHelper.instance.insertMessage(
        localDisplayMsg,
        myNodeId: nodeId,
        myDeviceName: deviceName,
      );
      notifyListeners();

      // 3. ตรวจสอบว่ามีโหนดใดรู้จักเส้นทางไปหาผู้รับได้หรือไม่
      bool sent = false;
      final directEp = (targetPeer != null && targetPeer.hopCount == 1)
          ? targetPeer.directEndpoint
          : null;
      final validDirect = (directEp != null && connectedDevices.containsKey(directEp)) ? directEp : null;
      final nextHop = validDirect ?? _reversePathTable[targetNodeId];
      if (nextHop != null && connectedDevices.containsKey(nextHop)) {
        try {
          await Nearby().sendBytesPayload(nextHop, bytes);
          sent = true;
          debugPrint('[PrivateMsg] 🎯 Direct/Relay routed message ${msg.id} via next-hop $nextHop to $targetNodeId');
        } catch (e) {
          debugPrint('[PrivateMsg] ⚠️ Failed sending to nextHop $nextHop: $e');
        }
      }
      if (!sent) {
        for (var endpointId in connectedDevices.keys.toList()) {
          try {
            await Nearby().sendBytesPayload(endpointId, bytes);
            sent = true;
          } catch (_) {}
        }
      }

      if (!sent) {
        // ❌ หากส่งไม่สำเร็จ (เช่น สัญญาณหลุดกะทันหัน) — ตกกลับมาฝากข้อความไว้ในคิว (Store-and-Forward)
        debugPrint('[PrivateMsg] 📤 Transmission failed to $targetNodeId — fallback queuing message ${msg.id}.');
        await ChatDatabaseHelper.instance.insertPendingMessage(
          id: msg.id,
          recipientNodeId: targetNodeId,
          payload: jsonStr,
        );
        // อัปเดตสถานะบน UI เป็น PENDING
        final idx = messages.indexWhere((m) => m.id == localDisplayMsg.id);
        if (idx != -1) {
          messages[idx] = messages[idx].copyWith(status: 'PENDING');
          ChatDatabaseHelper.instance.updateMessageStatus(msg.id, 'PENDING');
          notifyListeners();
        }
      }
      return null;
    } catch (e) {
      // 🛑 Fail Closed Pattern: หยุดการส่งทันที + แจ้ง Error แสดงผลบน UI
      debugPrint('[E2EE Fail-Closed Guard] Encryption failed, aborting payload transmission: $e');
      final errorMsg = NearbyMessage(
        senderId: 'SYSTEM',
        senderName: 'ระบบความปลอดภัย (E2EE Guard)',
        recipientId: nodeId,
        recipientName: deviceName,
        content: '🚨 [Fail Closed] การเข้ารหัสขัดข้อง ระบบได้ยกเลิกการส่งข้อความส่วนตัวแล้ว ($e)',
        timestamp: DateTime.now(),
        status: 'FAILED',
      );
      messages.insert(0, errorMsg);
      notifyListeners();
      return 'การเข้ารหัสขัดข้อง: $e';
    }
  }

  /// 🛰️ ส่งแพ็กเก็ตทดสอบเส้นทาง (Trace Route Probe) เพื่อทดสอบการเดินทางของแพ็กเก็ตผ่าน Relay
  Future<bool> sendTraceRouteProbe(String targetPeerId) async {
    if (connectedDevices.isEmpty) return false;
    lastTraceAckResult = null;
    notifyListeners();

    final probeId = 'trace_${DateTime.now().millisecondsSinceEpoch}';
    final probeMsg = NearbyMessage(
      id: probeId,
      senderId: nodeId,
      senderName: deviceName,
      recipientId: targetPeerId,
      content: 'TRACE_PROBE',
      timestamp: DateTime.now(),
      ttl: 5,
    );
    _processedMessageIds.add(probeId);
    final jsonStr = jsonEncode(probeMsg.toJson());
    final bytes = utf8.encode(jsonStr);

    final targetPeer = discoveredMeshPeers[targetPeerId];
    final directEp = (targetPeer != null && targetPeer.hopCount == 1) ? targetPeer.directEndpoint : null;
    final validDirect = (directEp != null && connectedDevices.containsKey(directEp)) ? directEp : null;
    final nextHop = validDirect ?? _reversePathTable[targetPeerId];

    if (nextHop != null && connectedDevices.containsKey(nextHop)) {
      try {
        await Nearby().sendBytesPayload(nextHop, bytes);
        debugPrint('[TRACE ROUTE] 🚀 Sent probe directly to nextHop $nextHop for $targetPeerId');
        return true;
      } catch (e) {
        debugPrint('[TRACE ROUTE] ⚠️ Failed sending to nextHop $nextHop: $e');
      }
    }
    bool sent = false;
    for (var ep in connectedDevices.keys.toList()) {
      try {
        await Nearby().sendBytesPayload(ep, bytes);
        sent = true;
      } catch (_) {}
    }
    return sent;
  }

  // ===========================================================================
  // 📬 Store-and-Forward: ส่งข้อความที่ค้างอยู่ในคิวเมื่อ Peer กลับมา Online
  // ===========================================================================

  /// 📬 ดึงข้อความที่ค้างอยู่ในคิวแล้วส่งให้ Peer ที่เพิ่ง Connect เข้ามาทันที
  /// เรียกจาก onConnectionResult หลัง status == CONNECTED
  Future<void> _deliverPendingMessages(String connectedEndpointId, String peerNodeId) async {
    final pending = await ChatDatabaseHelper.instance.getPendingFor(peerNodeId);
    if (pending.isEmpty) return;

    debugPrint('[PendingQ] 📤 Found ${pending.length} pending message(s) for $peerNodeId. Delivering now...');

    int deliveredCount = 0;
    for (final row in pending) {
      final String msgId = row['id'] as String;
      final String payload = row['payload'] as String;
      try {
        final bytes = utf8.encode(payload);
        await Nearby().sendBytesPayload(connectedEndpointId, bytes);

        // ลบออกจากคิวหลังส่งสำเร็จ
        await ChatDatabaseHelper.instance.deletePendingMessage(msgId);
        deliveredCount++;

        // อัปเดตสถานะใน UI จาก PENDING → SENDING (ACK จะเปลี่ยนเป็น DELIVERED ภายหลัง)
        final idx = messages.indexWhere((m) => m.id == msgId);
        if (idx != -1) {
          messages[idx] = messages[idx].copyWith(status: 'SENDING');
          ChatDatabaseHelper.instance.updateMessageStatus(msgId, 'SENDING');
        }
        debugPrint('[PendingQ] ✅ Delivered pending msg $msgId to $peerNodeId');
      } catch (e) {
        debugPrint('[PendingQ] ❌ Failed to deliver pending msg $msgId: $e');
      }
    }

    if (deliveredCount > 0) {
      final peerName = discoveredMeshPeers[peerNodeId]?.peerName ?? peerNodeId;
      _showMuleAlert(
        '📬 ส่งมอบข้อความที่ฝากไว้สำเร็จ',
        'ระบบได้ส่งมอบข้อความที่คุณเคยฝากไว้ให้ @$peerName เรียบร้อยแล้ว',
      );
      NotificationService.instance.addNotification(
        AppNotification(
          id: 'pending_del_${DateTime.now().millisecondsSinceEpoch}',
          title: '📬 ส่งมอบข้อความที่ฝากไว้สำเร็จ',
          body: 'ข้อความที่คุณฝากไว้ในคิวออฟไลน์ถูกส่งมอบให้ @$peerName เรียบร้อยแล้วเมื่อเข้าใกล้กัน',
          category: NotificationCategory.mule,
          timestamp: DateTime.now(),
        ),
      );
    }

    notifyListeners();
  }

  // ==========================================================================
  // 🎒 Section: Data Mule Courier Engine (ระบบส่งสารแบบ Store-Carry-and-Forward)
  // ==========================================================================

  /// 🎒 ส่งข้อความผ่านคนส่งสาร (Data Mule Courier Dispatch) - แบบระบุคนเดียว
  Future<String?> dispatchMuleEnvelope({
    required String recipientId,
    required String recipientName,
    required String content,
    required String carrierEndpointId,
    bool isUrgent = false,
  }) {
    return dispatchMultiCarrierEnvelopes(
      recipientId: recipientId,
      recipientName: recipientName,
      content: content,
      carrierEndpointIds: [carrierEndpointId],
      isUrgent: isUrgent,
    );
  }

  /// 🎒🎒🎒 ส่งข้อความผ่านคนส่งสารหลายคนพร้อมกัน (Multi-Carrier Controlled K-Replication)
  /// 
  /// ใช้ในกรณีที่ผู้รับเป้าหมาย [recipientId] อยู่นอกระยะการเชื่อมต่อ
  /// ระบบจะคัดลอกซองจดหมาย [MuleEnvelope] เดียวกัน (Same ID) ให้คนเดินสารทุกคนใน [carrierEndpointIds] (สูงสุด 3 คน)
  /// เพื่อกระจายความเสี่ยง (Opportunistic Diversity) และเพิ่มโอกาสส่งถึงมือผู้รับสูงสุด
  Future<String?> dispatchMultiCarrierEnvelopes({
    required String recipientId,
    required String recipientName,
    required String content,
    required List<String> carrierEndpointIds,
    bool isUrgent = false,
  }) async {
    if (carrierEndpointIds.isEmpty) {
      return 'กรุณาเลือกคนส่งสารอย่างน้อย 1 คน';
    }

    final rateLimitError = checkRateLimit(type: 'TEXT', content: content);
    if (rateLimitError != null) {
      debugPrint('[RateLimit] ⚠️ $rateLimitError');
      return rateLimitError;
    }
    _recordSendTimestamp(type: 'TEXT');

    MuleEnvelope? envelope;
    try {
      final targetNodeId = _resolveTargetNodeId(
        recipientId: recipientId,
        recipientName: recipientName,
      );

      final innerPayload = jsonEncode({
        "content": content,
        "senderName": deviceName,
        "senderId": nodeId,
        "timestamp": DateTime.now().toIso8601String(),
      });

      final encryptedContent = CryptoMeshService.encryptPayload(
        plainText: innerPayload,
        recipientId: targetNodeId,
        senderId: nodeId,
      );

      final signature = CryptoMeshService.signData(encryptedContent);

      envelope = MuleEnvelope(
        senderNodeId: nodeId,
        senderCallsign: deviceName,
        recipientNodeId: targetNodeId,
        recipientCallsign: recipientName,
        encryptedPayload: encryptedContent,
        payloadIv: '',
        payloadAuthTag: '',
        senderSignature: signature,
        isUrgentSOS: isUrgent,
        maxHops: 5,
        expiresAt: DateTime.now().add(const Duration(hours: 48)),
      );

      // บันทึกข้อความลงในแชทตนเองเป็นสถานะ MULE_CARRIED
      final localDisplayMsg = NearbyMessage(
        id: envelope.envelopeId,
        senderId: nodeId,
        senderName: deviceName,
        recipientId: targetNodeId,
        recipientName: recipientName,
        content: content,
        timestamp: DateTime.now(),
        status: 'MULE_CARRIED',
        isEncrypted: true,
      );

      messages.insert(0, localDisplayMsg);
      await ChatDatabaseHelper.instance.insertMessage(
        localDisplayMsg,
        myNodeId: nodeId,
        myDeviceName: deviceName,
      );
      notifyListeners();

      final packet = {
        'isMuleEnvelope': true,
        'muleAction': 'DISPATCH',
        'envelope': envelope.toJson(),
      };

      final bytes = utf8.encode(jsonEncode(packet));
      int successCount = 0;

      for (final ep in carrierEndpointIds) {
        try {
          await Nearby().sendBytesPayload(ep, bytes);
          successCount++;
          final carrierName = connectedDevices[ep] ?? 'คนส่งสาร';
          debugPrint('[Data Mule] 🎒 Dispatched envelope ${envelope.envelopeId} to carrier $carrierName ($ep)');
        } catch (e) {
          debugPrint('[Data Mule Error] Failed to dispatch envelope to $ep: $e');
        }
      }

      if (successCount == 0) {
        final envId = envelope.envelopeId;
        final idx = messages.indexWhere((m) => m.id == envId);
        if (idx != -1) {
          messages[idx] = messages[idx].copyWith(status: 'FAILED');
          ChatDatabaseHelper.instance.updateMessageStatus(envId, 'FAILED');
          notifyListeners();
        }
        return 'ไม่สามารถส่งมอบซองจดหมายให้คนส่งสารได้ กรุณาลองใหม่อีกครั้ง';
      }

      return null;
    } catch (e) {
      debugPrint('[Data Mule Error] Failed in dispatchMultiCarrierEnvelopes: $e');
      final env = envelope;
      if (env != null) {
        final idx = messages.indexWhere((m) => m.id == env.envelopeId);
        if (idx != -1) {
          messages[idx] = messages[idx].copyWith(status: 'FAILED');
          ChatDatabaseHelper.instance.updateMessageStatus(env.envelopeId, 'FAILED');
          notifyListeners();
        }
      }
      return 'เกิดข้อผิดพลาดในการฝากข้อความกับคนส่งสาร: $e';
    }
  }

  /// 🎒 ตรวจสอบและส่งมอบซองจดหมายคนเดินสาร (Data Mule Auto-Handover & Opportunistic Relay)
  /// 
  /// 1. ส่งใบเสร็จ Delivery Receipts ให้โหนดที่เชื่อมต่อตรง (แจ้งผู้ส่งต้นทางและฉีดวัคซีนโหนดเพื่อนบ้าน)
  /// 2. ส่งมอบซองจดหมายที่จ่าหน้าถึงผู้รับนี้ (รองรับทั้ง Direct Handover และ Multi-Hop Delivery 1–5 ทอด)
  /// 3. ส่งต่อซองจดหมายให้คนเดินสารที่เชื่อมต่อตรงช่วยแบกต่อ (Courier-to-Courier Opportunistic Relay)
  Future<void> _deliverMuleEnvelopes(String connectedEndpointId, String peerNodeId) async {
    final bool isDirectPeer =
        discoveredMeshPeers[peerNodeId]?.directEndpoint == connectedEndpointId;

    // 1. ส่งมอบใบเสร็จ Delivery Receipts ที่ค้างอยู่ในเครื่องให้โหนดที่เชื่อมต่อตรง (เฉพาะรายการที่ยังไม่เคยส่งให้โหนดนี้)
    if (isDirectPeer) {
      for (final envId in _deliveredMuleReceipts.toList()) {
        if (!shouldSendMuleReceiptToPeer(peerNodeId, envId)) continue;
        final receiptPacket = {
          'isMuleEnvelope': true,
          'muleAction': 'DELIVERY_RECEIPT',
          'envelopeId': envId,
        };
        try {
          await Nearby().sendBytesPayload(connectedEndpointId, utf8.encode(jsonEncode(receiptPacket)));
          recordMuleReceiptSentToPeer(peerNodeId, envId);
        } catch (_) {}
      }
    }

    // 2. ส่งมอบซองจดหมายที่จ่าหน้าถึงผู้รับนี้ (มี Retry Cooldown 15s ป้องกันยิงถี่ทุก 6 วิระหว่างรอ DELIVER_ACK)
    final envelopes = await ChatDatabaseHelper.instance.getEnvelopesForRecipient(peerNodeId);
    if (envelopes.isNotEmpty) {
      final now = DateTime.now();
      for (final env in envelopes) {
        final attemptKey = '$peerNodeId::${env.envelopeId}';
        final lastAttempt = _lastMuleDeliverAttempt[attemptKey];
        if (lastAttempt != null && now.difference(lastAttempt) < _muleDeliverRetryCooldown) {
          continue;
        }
        final packet = {
          'isMuleEnvelope': true,
          'muleAction': 'DELIVER',
          'deliverTtl': 5,
          'envelope': env.toJson(),
        };
        try {
          final bytes = utf8.encode(jsonEncode(packet));
          await Nearby().sendBytesPayload(connectedEndpointId, bytes);
          _lastMuleDeliverAttempt[attemptKey] = now;
          debugPrint('[Data Mule] 📬 Handed over envelope ${env.envelopeId} to $peerNodeId via $connectedEndpointId');
        } catch (e) {
          debugPrint('[Data Mule] ❌ Failed to deliver envelope ${env.envelopeId}: $e');
        }
      }
    }

    // 3. 🔄 ส่งต่อซองจดหมายให้คนเดินสารที่เชื่อมต่อตรงช่วยแบกต่อ (ส่งซองละ 1 ครั้งต่อโหนดในเซสชัน เพื่อป้องกัน Bandwidth Storm)
    if (isDirectPeer && isDataMuleEnabled) {
      final relayEnvelopes = await ChatDatabaseHelper.instance.getEnvelopesForRelay(
        peerNodeId: peerNodeId,
        maxHops: 5, // จำกัดไม่เกิน 5 ทอดในการ relay ข้ามคนเดินสาร
      );
      for (final env in relayEnvelopes) {
        if (!shouldRelayMuleToPeer(peerNodeId, env.envelopeId)) continue;
        final relayedEnv = env.incrementHop();
        final relayPacket = {
          'isMuleEnvelope': true,
          'muleAction': 'MULE_RELAY',
          'envelope': relayedEnv.toJson(),
        };
        try {
          final bytes = utf8.encode(jsonEncode(relayPacket));
          await Nearby().sendBytesPayload(connectedEndpointId, bytes);
          recordMuleRelayedToPeer(peerNodeId, env.envelopeId);
          debugPrint('[Data Mule] 🔄 Relayed envelope ${env.envelopeId} (hop: ${relayedEnv.hopCarryCount}/${relayedEnv.maxHops}) to peer $peerNodeId');
        } catch (e) {
          debugPrint('[Data Mule Relay Error] Failed to relay envelope ${env.envelopeId}: $e');
        }
      }
    }
  }

  /// 📬 ประมวลผลและถอดรหัสซองจดหมายที่ส่งถึงมือผู้รับปลายทาง
  Future<void> _processDeliveredEnvelope(MuleEnvelope envelope, String fromEndpointId) async {
    // ตรวจสอบว่าเคยรับซองนี้ไปแล้วหรือไม่
    if (await ChatDatabaseHelper.instance.isPacketProcessed(envelope.envelopeId)) {
      debugPrint('[Data Mule] ℹ️ Envelope ${envelope.envelopeId} already processed. Resending DELIVER_ACK.');
      final ackPacket = {
        'isMuleEnvelope': true,
        'muleAction': 'DELIVER_ACK',
        'envelopeId': envelope.envelopeId,
      };
      try {
        await Nearby().sendBytesPayload(fromEndpointId, utf8.encode(jsonEncode(ackPacket)));
      } catch (_) {}
      return;
    }
    try {
      // 🔏 ตรวจสอบลายเซ็น XEdDSA หากเครื่องผู้รับมี Public Key ของผู้ส่งเก็บไว้ในระบบ
      final knownSenderPubKey =
          discoveredMeshPeers[envelope.senderNodeId]?.publicKeyHex ??
          IdentityService.instance.getStoredTrust(envelope.senderNodeId)?.publicKeyHex;
      if (knownSenderPubKey != null &&
          knownSenderPubKey.isNotEmpty &&
          envelope.senderSignature.startsWith('DATA_SIG_V3::')) {
        final sigValid = CryptoMeshService.verifyDataSignature(
          data: envelope.encryptedPayload,
          signature: envelope.senderSignature,
          publicKeyHex: knownSenderPubKey,
          senderId: envelope.senderNodeId,
        );
        if (!sigValid) {
          debugPrint('[Data Mule Guard] 🚨 Invalid XEdDSA signature on envelope ${envelope.envelopeId}. Rejected.');
          return;
        }
      }

      final decryptedJsonStr = CryptoMeshService.decryptPayload(
        cipherText: envelope.encryptedPayload,
        senderId: envelope.senderNodeId,
        recipientId: nodeId,
      );
      final inner = jsonDecode(decryptedJsonStr) as Map<String, dynamic>;
      final content = inner['content'] as String? ?? '';
      final senderName = inner['senderName'] as String? ?? envelope.senderCallsign;

      // บันทึก Processed หลังยืนยันลายเซ็นและถอดรหัสสำเร็จแล้วเท่านั้น (ป้องกันซองเสียหายมาบล็อกซองจริงจากคนเดินสารอีกคน)
      await ChatDatabaseHelper.instance.markPacketProcessed(envelope.envelopeId);

      final incomingMsg = NearbyMessage(
        id: envelope.envelopeId,
        senderId: envelope.senderNodeId,
        senderName: senderName,
        recipientId: nodeId,
        recipientName: deviceName,
        content: content,
        timestamp: envelope.createdAt,
        isEncrypted: true,
        status: 'DELIVERED',
      );

      messages.insert(0, incomingMsg);
      await ChatDatabaseHelper.instance.insertMessage(
        incomingMsg,
        myNodeId: nodeId,
        myDeviceName: deviceName,
      );
      notifyListeners();

      _showMuleAlert(
        '🎒 ได้รับข้อความผ่านคนส่งสาร',
        '$senderName: $content',
      );

      final ackPacket = {
        'isMuleEnvelope': true,
        'muleAction': 'DELIVER_ACK',
        'envelopeId': envelope.envelopeId,
      };
      await Nearby().sendBytesPayload(fromEndpointId, utf8.encode(jsonEncode(ackPacket)));
      debugPrint('[Data Mule] ✅ Processed and decrypted delivered envelope ${envelope.envelopeId}');
    } catch (e) {
      debugPrint('[Data Mule Error] Failed to decrypt delivered envelope: $e');
    }
  }

  /// 🎒 จัดการแพ็กเก็ตโปรโตคอล Data Mule (DISPATCH / DISPATCH_ACK / DELIVER / DELIVER_ACK / DELIVERY_RECEIPT / MULE_RELAY)
  Future<void> _handleIncomingMulePayload(Map<String, dynamic> json, String fromEndpointId) async {
    final action = json['muleAction'] as String?;
    if (action == null) return;

    if (action == 'DISPATCH') {
      if (!isDataMuleEnabled) {
        debugPrint('[Data Mule] ⚠️ Data Mule is disabled on this device. Rejected dispatch.');
        return;
      }
      final envMap = json['envelope'] as Map<String, dynamic>?;
      if (envMap == null) return;
      final envelope = MuleEnvelope.fromJson(envMap);
      if (envelope.isExpired) {
        debugPrint('[Data Mule] ⏱️ Dropped expired DISPATCH envelope ${envelope.envelopeId}');
        return;
      }
      // 💉 หากโหนดนี้มีใบเสร็จยืนยันแล้วว่าซองถูกส่งถึงมือผู้รับ ให้ส่ง DELIVERY_RECEIPT ตอบกลับทันที
      if (_deliveredMuleReceipts.contains(envelope.envelopeId)) {
        final receiptPacket = {
          'isMuleEnvelope': true,
          'muleAction': 'DELIVERY_RECEIPT',
          'envelopeId': envelope.envelopeId,
        };
        try {
          await Nearby().sendBytesPayload(fromEndpointId, utf8.encode(jsonEncode(receiptPacket)));
        } catch (_) {}
        return;
      }
      final inserted = await ChatDatabaseHelper.instance.insertMuleEnvelope(envelope);
      if (inserted) {
        await loadCarriedEnvelopes();
        _showMuleAlert(
          '🎒 ได้รับฝากข้อความคนเดินสาร',
          'ได้รับฝากซองจดหมายจาก ${envelope.senderCallsign} เพื่อนำไปส่งให้เพื่อน',
        );
        final ackPacket = {
          'isMuleEnvelope': true,
          'muleAction': 'DISPATCH_ACK',
          'envelopeId': envelope.envelopeId,
        };
        try {
          await Nearby().sendBytesPayload(fromEndpointId, utf8.encode(jsonEncode(ackPacket)));
        } catch (_) {}
      }
    } else if (action == 'DISPATCH_ACK') {
      final envId = json['envelopeId'] as String?;
      if (envId != null) {
        debugPrint('[Data Mule] ✅ Carrier acknowledged envelope $envId');
        final idx = messages.indexWhere((m) => m.id == envId);
        if (idx != -1 &&
            messages[idx].status != 'DELIVERED' &&
            messages[idx].status != 'READ') {
          messages[idx] = messages[idx].copyWith(status: 'MULE_CARRIED');
          ChatDatabaseHelper.instance.updateMessageStatus(envId, 'MULE_CARRIED');
          notifyListeners();
          _showMuleAlert(
            '🎒 คนเดินสารรับฝากสำเร็จ',
            'โหนดเพื่อนบ้านได้รับซองจดหมายเข้ารหัสของคุณแล้ว กำลังนำส่งให้ปลายทาง',
          );
          NotificationService.instance.addNotification(
            AppNotification(
              id: 'mule_ack_${DateTime.now().millisecondsSinceEpoch}',
              title: '🎒 คนเดินสารรับฝากข้อความสำเร็จ',
              body: 'โหนดเพื่อนบ้านยืนยันรับซองจดหมายเข้ารหัสของคุณแล้ว กำลังนำส่งให้ปลายทาง',
              category: NotificationCategory.mule,
              timestamp: DateTime.now(),
            ),
          );
        }
      }
    } else if (action == 'MULE_RELAY') {
      if (!isDataMuleEnabled) {
        debugPrint('[Data Mule] ⚠️ Data Mule is disabled on this device. Rejected relay.');
        return;
      }
      final envMap = json['envelope'] as Map<String, dynamic>?;
      if (envMap == null) return;
      final envelope = MuleEnvelope.fromJson(envMap);

      if (envelope.isExpired) {
        debugPrint('[Data Mule] ⏱️ Dropped expired MULE_RELAY envelope ${envelope.envelopeId}');
        return;
      }

      // 💉 หากรู้แล้วว่าซองนี้ส่งถึงปลายทางแล้ว ให้ฉีดวัคซีน DELIVERY_RECEIPT กลับไปยังคนส่งสารทันที
      if (_deliveredMuleReceipts.contains(envelope.envelopeId)) {
        final receiptPacket = {
          'isMuleEnvelope': true,
          'muleAction': 'DELIVERY_RECEIPT',
          'envelopeId': envelope.envelopeId,
        };
        try {
          await Nearby().sendBytesPayload(fromEndpointId, utf8.encode(jsonEncode(receiptPacket)));
        } catch (_) {}
        return;
      }

      // ถ้าตัวเราคือผู้รับเป้าหมาย ให้ส่งมอบข้อความเข้าแชทโดยตรงทันที
      if (envelope.recipientNodeId == nodeId) {
        debugPrint('[Data Mule] 🎯 Relayed envelope addressed to ME! Processing as delivered.');
        await _processDeliveredEnvelope(envelope, fromEndpointId);
        return;
      }

      // ถ้าตัวเราคือผู้ส่งเดิม หรือจำนวนทอดเกินขีดจำกัด ไม่ต้องรับต่อ
      if (envelope.senderNodeId == nodeId || envelope.hopCarryCount > envelope.maxHops) return;

      // ช่วยรับฝากซองเพื่อแบกต่อ
      final inserted = await ChatDatabaseHelper.instance.insertMuleEnvelope(envelope);
      if (inserted) {
        await loadCarriedEnvelopes();
        debugPrint('[Data Mule] 🎒 Accepted relayed envelope ${envelope.envelopeId} (hop: ${envelope.hopCarryCount}/${envelope.maxHops})');
      }
      // ส่ง RELAY_ACK กลับทั้งกรณีรับฝากใหม่หรือมีอยู่แล้ว เพื่อให้โหนดต้นทางรับทราบและหยุดส่งซ้ำ
      final ackPacket = {
        'isMuleEnvelope': true,
        'muleAction': 'RELAY_ACK',
        'envelopeId': envelope.envelopeId,
      };
      try {
        await Nearby().sendBytesPayload(fromEndpointId, utf8.encode(jsonEncode(ackPacket)));
      } catch (_) {}
    } else if (action == 'RELAY_ACK') {
      final envId = json['envelopeId'] as String?;
      if (envId != null) {
        final peerEntry = discoveredMeshPeers.entries
            .where((e) => e.value.directEndpoint == fromEndpointId)
            .firstOrNull;
        if (peerEntry != null) {
          recordMuleRelayedToPeer(peerEntry.key, envId);
        }
        debugPrint('[Data Mule] ✅ Received RELAY_ACK for envelope $envId from $fromEndpointId');
      }
    } else if (action == 'DELIVER') {
      final envMap = json['envelope'] as Map<String, dynamic>?;
      if (envMap == null) return;
      final envelope = MuleEnvelope.fromJson(envMap);

      if (envelope.isExpired) {
        debugPrint('[Data Mule] ⏱️ Dropped expired DELIVER envelope ${envelope.envelopeId}');
        return;
      }

      if (envelope.recipientNodeId != nodeId) {
        // 🌉 Multi-Hop Data Mule Delivery: หากปลายทางเชื่อมอยู่ผ่านโหนดเรา (1–5 ทอด) ให้ส่งต่อ DELIVER ไปยัง nextHop
        final deliverTtl = min((json['deliverTtl'] as int?) ?? 5, 5);
        if (deliverTtl > 1) {
          final targetPeer = discoveredMeshPeers[envelope.recipientNodeId];
          final directEp = targetPeer?.directEndpoint;
          final nextHop = (directEp != null &&
                  connectedDevices.containsKey(directEp) &&
                  directEp != fromEndpointId)
              ? directEp
              : _reversePathTable[envelope.recipientNodeId];

          if (nextHop != null &&
              nextHop != fromEndpointId &&
              connectedDevices.containsKey(nextHop)) {
            final forwardedPacket = {
              'isMuleEnvelope': true,
              'muleAction': 'DELIVER',
              'deliverTtl': deliverTtl - 1,
              'envelope': envMap,
            };
            try {
              await Nearby().sendBytesPayload(
                nextHop,
                utf8.encode(jsonEncode(forwardedPacket)),
              );
              debugPrint(
                '[Data Mule Bridge] 🌉 Forwarded DELIVER ${envelope.envelopeId} -> ${envelope.recipientNodeId} via $nextHop (ttl: ${deliverTtl - 1})',
              );
            } catch (e) {
              debugPrint('[Data Mule Bridge] ⚠️ Failed forwarding DELIVER to $nextHop: $e');
            }
            return;
          }
        }
        debugPrint('[Data Mule] ⚠️ Delivered envelope not intended for this node (${envelope.recipientNodeId} != $nodeId)');
        return;
      }

      await _processDeliveredEnvelope(envelope, fromEndpointId);
    } else if (action == 'DELIVER_ACK') {
      final envId = json['envelopeId'] as String?;
      if (envId != null) {
        debugPrint('[Data Mule] ✅ Received DELIVER_ACK for envelope $envId. Marking as DELIVERED in bag.');
        await ChatDatabaseHelper.instance.markMuleEnvelopeDelivered(envId);
        await ChatDatabaseHelper.instance.markPacketProcessed(envId);
        await ChatDatabaseHelper.instance.insertMuleReceipt(envId);
        await loadCarriedEnvelopes();
        _deliveredMuleReceipts.add(envId);
        _lastMuleDeliverAttempt.removeWhere((k, _) => k.endsWith('::$envId'));
        _showMuleAlert(
          '✅ ส่งมอบซองจดหมายสำเร็จ',
          'ซองจดหมายถูกส่งถึงมือผู้รับปลายทางเรียบร้อยแล้ว',
        );

        // 📢 ส่งต่อใบเสร็จแจ้งยืนยันส่งถึงมือ (DELIVERY_RECEIPT) ให้โหนดข้างเคียงทันที
        final receiptPacket = {
          'isMuleEnvelope': true,
          'muleAction': 'DELIVERY_RECEIPT',
          'envelopeId': envId,
        };
        final receiptBytes = utf8.encode(jsonEncode(receiptPacket));
        for (final ep in connectedDevices.keys.toList()) {
          try {
            await Nearby().sendBytesPayload(ep, receiptBytes);
          } catch (_) {}
        }
      }
    } else if (action == 'DELIVERY_RECEIPT') {
      final envId = json['envelopeId'] as String?;
      if (envId != null) {
        debugPrint('[Data Mule] 📜 Received DELIVERY_RECEIPT for envelope $envId');

        // 💉 Anti-Packet Vaccine: มาร์กสถานะเป็น DELIVERED + บันทึก Processed & Receipt ถาวรลง SQLite
        // เพื่อป้องกันไม่ให้รับซองที่ส่งถึงแล้วกลับมาอีกแม้ปิด-เปิดแอปใหม่
        await ChatDatabaseHelper.instance.markMuleEnvelopeDelivered(envId);
        await ChatDatabaseHelper.instance.markPacketProcessed(envId);
        await ChatDatabaseHelper.instance.insertMuleReceipt(envId);
        await loadCarriedEnvelopes();
        debugPrint('[Data Mule Vaccine] 💉 Marked delivered envelope $envId in my bag.');

        // อัปเดตสถานะแชทของผู้ส่งต้นทาง (ทั้งใน RAM และ SQLite)
        final idx = messages.indexWhere((m) => m.id == envId);
        if (idx != -1) {
          if (messages[idx].status != 'DELIVERED' && messages[idx].status != 'READ') {
            messages[idx] = messages[idx].copyWith(status: 'DELIVERED');
            await ChatDatabaseHelper.instance.updateMessageStatus(envId, 'DELIVERED');
            notifyListeners();
            _showMuleAlert(
              '✅ ข้อความส่งถึงมือแล้ว',
              'ข้อความที่คุณฝากคนส่งสารถูกนำส่งถึงผู้รับเรียบร้อยแล้ว',
            );
            NotificationService.instance.addNotification(
              AppNotification(
                id: 'mule_deliv_${DateTime.now().millisecondsSinceEpoch}',
                title: '✅ ข้อความคนเดินสารถึงมือแล้ว',
                body: 'ข้อความที่คุณฝากคนส่งสารถูกนำส่งถึงผู้รับเรียบร้อยแล้ว',
                category: NotificationCategory.mule,
                timestamp: DateTime.now(),
              ),
            );
          }
        } else {
          // อัปเดตลง SQLite เผื่อข้อความต้นทางอยู่นอกหน้าต่าง RAM
          await ChatDatabaseHelper.instance.updateMessageStatus(envId, 'DELIVERED');
        }

        // กระจายใบเสร็จต่อให้โหนดข้างเคียงที่ยังไม่เคยได้รับ (Gossip Vaccine Propagation)
        if (!_deliveredMuleReceipts.contains(envId)) {
          _deliveredMuleReceipts.add(envId);
          final receiptPacket = {
            'isMuleEnvelope': true,
            'muleAction': 'DELIVERY_RECEIPT',
            'envelopeId': envId,
          };
          final receiptBytes = utf8.encode(jsonEncode(receiptPacket));
          for (final ep in connectedDevices.keys.toList()) {
            if (ep != fromEndpointId) {
              try {
                await Nearby().sendBytesPayload(ep, receiptBytes);
              } catch (_) {}
            }
          }
        }
      }
    }
  }

  /// 📍 แชร์พิกัดละติจูด/ลองจิจูด ปัจจุบันเข้าสู่ห้องแชทสาธารณะ
  Future<void> sendLocation(double lat, double lng) async {
    final msg = NearbyMessage(
      senderId: nodeId,
      senderName: deviceName,
      content: "แชร์ตำแหน่งที่ตั้ง",
      timestamp: DateTime.now(),
      latitude: lat,
      longitude: lng,
      isLocation: true,
      ttl: 3,
    );

    _processedMessageIds.add(msg.id);
    messages.insert(0, msg);
    ChatDatabaseHelper.instance.insertMessage(
      msg,
      myNodeId: nodeId,
      myDeviceName: deviceName,
    );
    notifyListeners();

    final json = jsonEncode(msg.toJson());
    final bytes = utf8.encode(json);

    for (var endpointId in connectedDevices.keys.toList()) {
      try {
        await Nearby().sendBytesPayload(endpointId, bytes);
      } catch (e) {
        debugPrint('[Location] ⚠️ Error sending location to $endpointId: $e');
      }
    }
  }

  /// 📡 ตัวช่วยส่งแพ็กเก็ตแชทส่วนตัวเข้ารหัส (Private Location / Image / Voice)
  /// รองรับ Smart Unicast -> Per-Endpoint Flood Fallback และ Store-and-Forward เมื่อปลายทางออฟไลน์
  Future<void> _transmitPrivatePayload({
    required String targetNodeId,
    required NearbyMessage networkMsg,
    required NearbyMessage localDisplayMsg,
    required String logTag,
  }) async {
    final jsonStr = jsonEncode(networkMsg.toJson());
    final bytes = utf8.encode(jsonStr);

    if (shouldQueuePrivateMessageOffline(targetNodeId)) {
      debugPrint('[$logTag] 📤 Target $targetNodeId is offline — queuing ${networkMsg.id} in pending_messages.');
      await ChatDatabaseHelper.instance.insertPendingMessage(
        id: networkMsg.id,
        recipientNodeId: targetNodeId,
        payload: jsonStr,
      );
      final pendingMsg = localDisplayMsg.copyWith(status: 'PENDING');
      messages.insert(0, pendingMsg);
      await ChatDatabaseHelper.instance.insertMessage(
        pendingMsg,
        myNodeId: nodeId,
        myDeviceName: deviceName,
      );
      notifyListeners();
      return;
    }

    final sendingMsg = localDisplayMsg.copyWith(status: 'SENDING');
    messages.insert(0, sendingMsg);
    await ChatDatabaseHelper.instance.insertMessage(
      sendingMsg,
      myNodeId: nodeId,
      myDeviceName: deviceName,
    );
    notifyListeners();

    bool sent = false;
    final targetPeer = discoveredMeshPeers[targetNodeId];
    final directEp = (targetPeer != null && targetPeer.hopCount == 1)
        ? targetPeer.directEndpoint
        : null;
    final validDirect =
        (directEp != null && connectedDevices.containsKey(directEp)) ? directEp : null;
    final nextHop = validDirect ?? _reversePathTable[targetNodeId];

    if (nextHop != null && connectedDevices.containsKey(nextHop)) {
      try {
        await Nearby().sendBytesPayload(nextHop, bytes);
        sent = true;
      } catch (e) {
        debugPrint('[$logTag] ⚠️ Failed unicast to $nextHop: $e');
      }
    }

    if (!sent) {
      for (var endpointId in connectedDevices.keys.toList()) {
        try {
          await Nearby().sendBytesPayload(endpointId, bytes);
          sent = true;
        } catch (e) {
          debugPrint('[$logTag] ⚠️ Failed flood to $endpointId: $e');
        }
      }
    }

    if (!sent) {
      debugPrint('[$logTag] 📤 All transmission attempts failed — fallback queuing ${networkMsg.id}.');
      await ChatDatabaseHelper.instance.insertPendingMessage(
        id: networkMsg.id,
        recipientNodeId: targetNodeId,
        payload: jsonStr,
      );
      final idx = messages.indexWhere((m) => m.id == sendingMsg.id);
      if (idx != -1) {
        messages[idx] = messages[idx].copyWith(status: 'PENDING');
        ChatDatabaseHelper.instance.updateMessageStatus(networkMsg.id, 'PENDING');
        notifyListeners();
      }
    }
  }

  /// 🔒📍 แชร์พิกัดส่วนตัวหาปลายทางเฉพาะเจาะจง (Private Encrypted Location Sharing)
  Future<void> sendPrivateLocation({
    required String recipientId,
    required String recipientName,
    required double lat,
    required double lng,
  }) async {
    try {
      final targetNodeId = _resolveTargetNodeId(
        recipientId: recipientId,
        recipientName: recipientName,
      );

      // 1. แพ็กรวมพิกัดลับและข้อมูลผู้ส่งลง Inner Private Payload
      final innerPayload = jsonEncode({
        "content": "แชร์ตำแหน่งที่ตั้งส่วนตัว",
        "senderName": deviceName,
        "senderId": nodeId,
        "latitude": lat,
        "longitude": lng,
      });

      // 2. เข้ารหัสเนื้อหาทั้งหมดด้วย AES-256-CTR (+ HMAC-SHA256 Encrypt-then-MAC) + Ephemeral-Static ECDH ก่อนส่งลงคลื่นวิทยุ
      final encryptedContent = CryptoMeshService.encryptPayload(
        plainText: innerPayload,
        recipientId: targetNodeId,
        senderId: nodeId,
      );

      // 3. กำหนดพิกัดบน Header แพ็กเก็ตที่จะส่งผ่าน Relay เป็น null (Zero-Knowledge Routing Header)
      final msg = NearbyMessage(
        senderId: nodeId,
        senderName: deviceName,
        recipientId: targetNodeId,
        recipientName: recipientName,
        content: encryptedContent,
        timestamp: DateTime.now(),
        latitude: null,  // 🔒 โหนดรีเลย์ตรงกลางจะเห็นพิกัดเป็น null 100%
        longitude: null, // 🔒 โหนดรีเลย์ตรงกลางจะเห็นพิกัดเป็น null 100%
        isLocation: true,
        isEncrypted: true,
        ttl: 5,
      );

      _processedMessageIds.add(msg.id);

      // บนเครื่องผู้ส่ง บันทึกแสดงผลพิกัดจริงเพื่อปักหมุดบน UI ตนเอง
      final localDisplayMsg = msg.copyWith(
        content: "แชร์ตำแหน่งที่ตั้งส่วนตัว",
        latitude: lat,
        longitude: lng,
      );
      await _transmitPrivatePayload(
        targetNodeId: targetNodeId,
        networkMsg: msg,
        localDisplayMsg: localDisplayMsg,
        logTag: 'PrivateLocation',
      );
    } catch (e) {
      // 🛑 Fail Closed Pattern: หยุดการส่งทันที + แจ้ง Error แสดงผลบน UI
      debugPrint('[E2EE Fail-Closed Guard] Encryption failed, aborting private location transmission: $e');
      final errorMsg = NearbyMessage(
        senderId: 'SYSTEM',
        senderName: 'ระบบความปลอดภัย (E2EE Guard)',
        recipientId: nodeId,
        recipientName: deviceName,
        content: '🚨 [Fail Closed] การเข้ารหัสพิกัดขัดข้อง ระบบได้ยกเลิกการแชร์พิกัดส่วนตัวแล้ว ($e)',
        timestamp: DateTime.now(),
        status: 'FAILED',
      );
      messages.insert(0, errorMsg);
      notifyListeners();
    }
  }

  /// 🚨 ส่งสัญญาณขอความช่วยเหลือฉุกเฉินระดับสูงสุด (High Priority Local SOS Alert)
  /// มี Cooldown 3 วินาทีเพื่อป้องกันการส่งข้อความซ้ำโดยไม่ได้ตั้งใจ
  Future<String?> sendLocalSOS(String content) async {
    final rateLimitError = checkRateLimit(type: 'SOS');
    if (rateLimitError != null) {
      debugPrint('[RateLimit] ⚠️ $rateLimitError');
      return rateLimitError;
    }
    _recordSendTimestamp(type: 'SOS');

    final msg = NearbyMessage(
      senderId: nodeId,
      senderName: deviceName,
      content: content,
      timestamp: DateTime.now(),
      isSOS: true,
      ttl: 5, // SOS ได้รับสิทธิ์ในการรีเลย์ได้ไกลที่สุด (5 hops)
    );

    _processedMessageIds.add(msg.id);
    messages.insert(0, msg);
    ChatDatabaseHelper.instance.insertMessage(
      msg,
      myNodeId: nodeId,
      myDeviceName: deviceName,
    );
    notifyListeners();

    final json = jsonEncode(msg.toJson());
    final bytes = utf8.encode(json);

    for (var endpointId in connectedDevices.keys.toList()) {
      try {
        await Nearby().sendBytesPayload(endpointId, bytes);
      } catch (e) {
        debugPrint('[SOS] ⚠️ Error sending SOS to $endpointId: $e');
      }
    }
    return null;
  }

  /// 📷 ส่งรูปภาพถ่าย/จากคลังเข้าสู่ห้องแชท (รองรับทั้งแชทสาธารณะ และ E2EE ส่วนตัว)
  Future<String?> sendImageMessage({
    required String imagePath,
    String? recipientId,
    String? recipientName,
  }) async {
    final rateLimitError = checkRateLimit(type: 'MEDIA');
    if (rateLimitError != null) {
      debugPrint('[RateLimit] ⚠️ $rateLimitError');
      return rateLimitError;
    }

    try {
      final file = File(imagePath);
      if (!await file.exists()) return 'ไม่พบไฟล์รูปภาพ';
      final bytes = await file.readAsBytes();
      // 🛡️ ป้องกัน Payload Overrun บนคลื่น BLE (Nearby Connections BYTES payload จำกัดที่ 32KB)
      if (bytes.lengthInBytes > 22000) {
        return 'รูปภาพมีขนาดใหญ่เกินกว่าที่คลื่น BLE Mesh รองรับได้ (จำกัดไม่เกิน 22 KB)';
      }
      _recordSendTimestamp(type: 'MEDIA');
      final base64Str = base64Encode(bytes);

      if (recipientId != null && recipientId.isNotEmpty) {
        // แชทส่วนตัวเข้ารหัส E2EE Private
        final targetNodeId = _resolveTargetNodeId(
          recipientId: recipientId,
          recipientName: recipientName ?? recipientId,
        );

        final innerPayload = jsonEncode({
          "content": "[รูปภาพ]",
          "senderName": deviceName,
          "senderId": nodeId,
          "mediaType": "IMAGE",
          "base64Data": base64Str,
        });

        final encryptedContent = CryptoMeshService.encryptPayload(
          plainText: innerPayload,
          recipientId: targetNodeId,
          senderId: nodeId,
        );

        final msg = NearbyMessage(
          senderId: nodeId,
          senderName: deviceName,
          recipientId: targetNodeId,
          recipientName: recipientName,
          content: encryptedContent,
          timestamp: DateTime.now(),
          mediaType: "IMAGE",
          isEncrypted: true,
          ttl: 5,
        );

        // 🛡️ ตรวจสอบขนาดแพ็กเก็ตหลังเข้ารหัส E2EE + Base64 ไม่ให้เกินเพดาน 32KB ของ Nearby BYTES
        if (utf8.encode(jsonEncode(msg.toJson())).length > 32768) {
          return 'รูปภาพหลังเข้ารหัส E2EE มีขนาดเกิน 32 KB ที่คลื่น BLE Mesh รองรับได้ กรุณาลดขนาดภาพ';
        }

        _processedMessageIds.add(msg.id);

        final localDisplayMsg = msg.copyWith(
          content: "[รูปภาพ]",
          mediaPath: imagePath,
        );
        await _transmitPrivatePayload(
          targetNodeId: targetNodeId,
          networkMsg: msg,
          localDisplayMsg: localDisplayMsg,
          logTag: 'PrivateImage',
        );
      } else {
        // แชทสาธารณะ Public Mesh
        final msg = NearbyMessage(
          senderId: nodeId,
          senderName: deviceName,
          content: "[รูปภาพ]",
          timestamp: DateTime.now(),
          mediaType: "IMAGE",
          base64Data: base64Str,
          ttl: 3,
        );

        final payloadBytes = utf8.encode(jsonEncode(msg.toJson()));
        if (payloadBytes.length > 32768) {
          return 'รูปภาพมีขนาดเกิน 32 KB ที่คลื่น BLE Mesh รองรับได้ กรุณาลดขนาดภาพ';
        }

        _processedMessageIds.add(msg.id);

        final localDisplayMsg = msg.copyWith(mediaPath: imagePath, base64Data: null);
        messages.insert(0, localDisplayMsg);
        ChatDatabaseHelper.instance.insertMessage(
          localDisplayMsg,
          myNodeId: nodeId,
          myDeviceName: deviceName,
        );
        notifyListeners();

        for (var endpointId in connectedDevices.keys.toList()) {
          try {
            await Nearby().sendBytesPayload(endpointId, payloadBytes);
          } catch (e) {
            debugPrint('[PublicImage] ⚠️ Error sending image to $endpointId: $e');
          }
        }
      }
      return null;
    } catch (e) {
      debugPrint('[Send Image Error]: $e');
      return 'เกิดข้อผิดพลาดในการส่งรูปภาพ: $e';
    }
  }

  /// 🎙️ ส่งข้อความเสียง (Voice Message) เข้าสู่ห้องแชท (รองรับทั้งแชทสาธารณะ และ E2EE ส่วนตัว)
  Future<String?> sendVoiceMessage({
    required String audioPath,
    required int durationSeconds,
    String? recipientId,
    String? recipientName,
  }) async {
    final rateLimitError = checkRateLimit(type: 'MEDIA');
    if (rateLimitError != null) {
      debugPrint('[RateLimit] ⚠️ $rateLimitError');
      return rateLimitError;
    }

    try {
      final file = File(audioPath);
      if (!await file.exists()) return 'ไม่พบไฟล์ข้อความเสียง';
      final bytes = await file.readAsBytes();
      // 🛡️ ป้องกัน Payload Overrun บนคลื่น BLE (Nearby Connections BYTES payload จำกัดที่ 32KB)
      if (bytes.lengthInBytes > 22000) {
        return 'ข้อความเสียงมีขนาดยาวเกินกว่าที่คลื่น BLE Mesh รองรับได้ (จำกัดไม่เกิน 6 วินาที)';
      }
      _recordSendTimestamp(type: 'MEDIA');
      final base64Str = base64Encode(bytes);

      if (recipientId != null && recipientId.isNotEmpty) {
        // แชทส่วนตัวเข้ารหัส E2EE Private
        final targetNodeId = _resolveTargetNodeId(
          recipientId: recipientId,
          recipientName: recipientName ?? recipientId,
        );

        final innerPayload = jsonEncode({
          "content": "[ข้อความเสียง]",
          "senderName": deviceName,
          "senderId": nodeId,
          "mediaType": "AUDIO",
          "durationSeconds": durationSeconds,
          "base64Data": base64Str,
        });

        final encryptedContent = CryptoMeshService.encryptPayload(
          plainText: innerPayload,
          recipientId: targetNodeId,
          senderId: nodeId,
        );

        final msg = NearbyMessage(
          senderId: nodeId,
          senderName: deviceName,
          recipientId: targetNodeId,
          recipientName: recipientName,
          content: encryptedContent,
          timestamp: DateTime.now(),
          mediaType: "AUDIO",
          durationSeconds: durationSeconds,
          isEncrypted: true,
          ttl: 5,
        );

        // 🛡️ ตรวจสอบขนาดแพ็กเก็ตหลังเข้ารหัส E2EE + Base64 ไม่ให้เกินเพดาน 32KB ของ Nearby BYTES
        if (utf8.encode(jsonEncode(msg.toJson())).length > 32768) {
          return 'ข้อความเสียงหลังเข้ารหัส E2EE มีขนาดเกิน 32 KB ที่คลื่น BLE Mesh รองรับได้ กรุณาอัดให้สั้นลง';
        }

        _processedMessageIds.add(msg.id);

        final localDisplayMsg = msg.copyWith(
          content: "[ข้อความเสียง]",
          mediaPath: audioPath,
        );
        await _transmitPrivatePayload(
          targetNodeId: targetNodeId,
          networkMsg: msg,
          localDisplayMsg: localDisplayMsg,
          logTag: 'PrivateVoice',
        );
      } else {
        // แชทสาธารณะ Public Mesh
        final msg = NearbyMessage(
          senderId: nodeId,
          senderName: deviceName,
          content: "[ข้อความเสียง]",
          timestamp: DateTime.now(),
          mediaType: "AUDIO",
          durationSeconds: durationSeconds,
          base64Data: base64Str,
          ttl: 3,
        );

        final payloadBytes = utf8.encode(jsonEncode(msg.toJson()));
        if (payloadBytes.length > 32768) {
          return 'ข้อความเสียงมีขนาดเกิน 32 KB ที่คลื่น BLE Mesh รองรับได้ กรุณาอัดให้สั้นลง';
        }

        _processedMessageIds.add(msg.id);

        final localDisplayMsg = msg.copyWith(mediaPath: audioPath, base64Data: null);
        messages.insert(0, localDisplayMsg);
        ChatDatabaseHelper.instance.insertMessage(
          localDisplayMsg,
          myNodeId: nodeId,
          myDeviceName: deviceName,
        );
        notifyListeners();

        for (var endpointId in connectedDevices.keys.toList()) {
          try {
            await Nearby().sendBytesPayload(endpointId, payloadBytes);
          } catch (e) {
            debugPrint('[PublicVoice] ⚠️ Error sending voice to $endpointId: $e');
          }
        }
      }
      return null;
    } catch (e) {
      debugPrint('[Send Voice Error]: $e');
      return 'เกิดข้อผิดพลาดในการส่งข้อความเสียง: $e';
    }
  }


  // --------------------------------------------------------------------------
  // 🔔 Local System Notifications (ระบบส่งการแจ้งเตือนเตือนภัยบนแถบสถานะ Android/iOS)
  // --------------------------------------------------------------------------

  /// บันทึกเวลาที่แจ้งเตือนผู้ใช้งานใกล้เคียงล่าสุด ป้องกันแจ้งเตือนซ้ำถี่เกินไป (peerId -> DateTime)
  final Map<String, DateTime> _lastProximityAlertTimes = {};

  Future<void> _notifyProximity(String peerId, String displayName) async {
    final now = DateTime.now();
    final lastTime = _lastProximityAlertTimes[peerId];
    if (lastTime != null && now.difference(lastTime).inSeconds < 60) {
      return; // ไม่เตือนซ้ำหากเพิ่งเตือนไปใน 60 วินาที
    }
    _lastProximityAlertTimes[peerId] = now;
    final resolved = resolvePeerDisplayName(peerId, fallbackName: displayName);
    await _showProximityAlert(resolved);
  }

  /// 🏷️ แปลงรหัส Peer ID เป็นชื่อที่แท้จริงของผู้ใช้ โดยตรวจสอบจาก Trust Store และ Discovered Peers
  String resolvePeerDisplayName(String peerId, {String? fallbackName}) {
    bool isCustomRealName(String? name) {
      if (name == null || name.trim().isEmpty) return false;
      final trimmed = name.trim();
      final lower = trimmed.toLowerCase();
      if (lower.startsWith('node_') ||
          lower == 'survivor' ||
          lower == 'unknown' ||
          lower.startsWith('survivor ') ||
          lower.startsWith('survivor_') ||
          lower.startsWith('survivor #') ||
          trimmed.startsWith('Survivor_') ||
          trimmed.startsWith('Survivor #') ||
          RegExp(r'^[0-9a-fA-F]{6,}$').hasMatch(trimmed.replaceAll(' ', ''))) {
        return false;
      }
      return true;
    }

    // 1. ตรวจสอบชื่อจริงจาก Identity Trust Store ก่อน
    final storedTrust = IdentityService.instance.getStoredTrust(peerId);
    if (storedTrust != null && isCustomRealName(storedTrust.displayName)) {
      return storedTrust.displayName.trim();
    }

    // 2. ตรวจสอบชื่อจาก Mesh Peer ที่ค้นพบ
    final meshPeer = discoveredMeshPeers[peerId];
    if (meshPeer != null && isCustomRealName(meshPeer.peerName)) {
      return meshPeer.peerName.trim();
    }

    // 3. ตรวจสอบจาก fallbackName
    if (isCustomRealName(fallbackName)) {
      return fallbackName!.trim();
    }

    // 4. กรณีมี Callsign อยู่แล้ว
    if (meshPeer != null &&
        meshPeer.peerName.isNotEmpty &&
        !meshPeer.peerName.startsWith('node_') &&
        meshPeer.peerName.toLowerCase() != 'survivor') {
      return meshPeer.peerName.trim();
    }

    if (fallbackName != null &&
        fallbackName.trim().isNotEmpty &&
        !fallbackName.startsWith('node_') &&
        fallbackName.toLowerCase() != 'survivor') {
      return fallbackName.trim();
    }

    return generateTacticalCallsign(peerId);
  }

  Future<void> _showProximityAlert(String peerName) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'proximity_channel',
          'Nearby Alerts',
          channelDescription:
              'Notifications when other emergency users are nearby',
          importance: Importance.high,
          priority: Priority.high,
        );
    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );
    await _notifications.show(
      201,
      '🤝 พบผู้ใช้งานใกล้เคียง',
      'ตรวจพบ $peerName อยู่ในระยะบลูทูธ สามารถส่งข้อความขอความช่วยเหลือได้แม้ไม่มีเน็ต',
      details,
    );
  }

  Future<void> _showSOSAlert(String peerName, String content) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'sos_channel',
          'Immediate SOS Alerts',
          channelDescription: 'High priority SOS alerts from nearby users',
          importance: Importance.max,
          priority: Priority.high,
          color: Color(0xFFE53935),
          enableLights: true,
          enableVibration: true,
        );
    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );
    await _notifications.show(
      202,
      '🚨 SOS: $peerName ต้องการความช่วยเหลือ!',
      content,
      details,
    );
  }

  Future<void> _showPrivateMessageAlert(String peerName, String content) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'private_msg_channel',
          'Private Direct Messages',
          channelDescription: 'Encrypted private messages from peers',
          importance: Importance.high,
          priority: Priority.high,
          color: Color(0xFF1E88E5),
          enableLights: true,
          enableVibration: true,
        );
    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );
    await _notifications.show(
      203,
      '🔒 ข้อความส่วนตัวจาก $peerName',
      content,
      details,
    );
  }

  Future<void> _showPublicMessageAlert(String peerName, String content) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'public_msg_channel',
          'Public Mesh Messages',
          channelDescription: 'Broadcast messages from nearby mesh peers',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          color: Color(0xFF00E676),
          enableLights: true,
          enableVibration: true,
        );
    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );
    await _notifications.show(
      204,
      '💬 แชทออฟไลน์: $peerName',
      content,
      details,
    );
  }

  Future<void> _showMuleAlert(String title, String content) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'mule_msg_channel',
          'Data Mule Messages',
          channelDescription: 'Courier and store-and-carry offline messages',
          importance: Importance.high,
          priority: Priority.high,
          color: Color(0xFFFF9800),
          enableLights: true,
          enableVibration: true,
        );
    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );
    final notifId = (DateTime.now().millisecondsSinceEpoch % 100000) + 200;
    await _notifications.show(
      notifId,
      title,
      content,
      details,
    );
  }

  // --------------------------------------------------------------------------
  // 🗑️ Chat Clearing Operations (ระบบล้างประวัติแชททั้งใน RAM และ SQLite)
  // --------------------------------------------------------------------------

  /// 🗑️ ล้างประวัติข้อความแชทสาธารณะ
  Future<void> clearPublicChat() async {
    await ChatDatabaseHelper.instance.clearConversation('PUBLIC');
    messages.removeWhere(
      (m) =>
          m.recipientId == null ||
          m.recipientId == 'ALL' ||
          m.recipientId!.isEmpty,
    );
    notifyListeners();
  }

  /// 🗑️ ล้างประวัติข้อความแชทส่วนตัวกับคู่สนทนาที่ระบุ (รองรับทั้ง peerId และ peerName)
  Future<void> clearPrivateChat(String peerIdOrName) async {
    final convId = 'PEER_$peerIdOrName';
    await ChatDatabaseHelper.instance.clearConversation(convId);
    final peer = discoveredMeshPeers[peerIdOrName];
    if (peer != null) {
      if (peer.peerId != peerIdOrName) {
        await ChatDatabaseHelper.instance.clearConversation('PEER_${peer.peerId}');
      }
      if (peer.peerName != peerIdOrName) {
        await ChatDatabaseHelper.instance.clearConversation('PEER_${peer.peerName}');
      }
    }
    messages.removeWhere((m) {
      final isRecipientPeer =
          m.recipientId == peerIdOrName ||
          m.recipientName == peerIdOrName ||
          (peer != null && (m.recipientId == peer.peerId || m.recipientName == peer.peerName));
      final isSenderPeer =
          m.senderId == peerIdOrName ||
          m.senderName == peerIdOrName ||
          (peer != null && (m.senderId == peer.peerId || m.senderName == peer.peerName));
      return isRecipientPeer || isSenderPeer;
    });
    notifyListeners();
  }

  /// 🗑️ ลบโหนดเพื่อน (Peer) ออกจากระบบ พร้อมลบประวัติการสนทนาและกุญแจทั้งหมด
  Future<void> deletePeer(String peerId) async {
    // 1. ลบจากหน่วยความจำ RAM
    discoveredMeshPeers.remove(peerId);
    _reversePathTable.remove(peerId);
    messages.removeWhere((m) {
      final isRecipientPeer = m.recipientId == peerId;
      final isSenderPeer = m.senderId == peerId;
      return isRecipientPeer || isSenderPeer;
    });

    // 2. ลบออกจาก SQLite Database (ทั้ง messages และ pending queue)
    final convId = 'PEER_$peerId';
    await ChatDatabaseHelper.instance.clearConversation(convId);
    await ChatDatabaseHelper.instance.deletePendingMessagesFor(peerId);

    // 3. ลบออกจาก IdentityService Trust Store
    await IdentityService.instance.removeTrust(peerId);

    // 4. ลบ Public Key ออกจาก CryptoMeshService
    CryptoMeshService.removePeerPublicKey(peerId);

    debugPrint('[NearbyService] 🗑️ Peer $peerId completely deleted.');
    notifyListeners();
  }

  /// 🗑️ ล้างประวัติข้อความทั้งหมดในแอป
  Future<void> clearAllChatHistory() async {
    await ChatDatabaseHelper.instance.clearAllMessages();
    messages.clear();
    notifyListeners();
  }

  // ===========================================================================
  // 📌 Section: Offline Notice Board System (Epidemic Bulletin Board @ #mesh)
  // ===========================================================================

  /// 📖 โหลดประกาศที่ยังไม่หมดอายุจากฐานข้อมูล SQLite ขึ้น RAM
  Future<void> loadNotices() async {
    final active = await ChatDatabaseHelper.instance.getActiveNotices();
    notices = active;
    notifyListeners();
  }

  /// 📌 โพสต์ประกาศฉุกเฉินสาธารณะใหม่ขึ้นกระดานออฟไลน์
  Future<void> postNotice({
    required String content,
    required Duration expiresIn,
    bool isUrgent = false,
    double? latitude,
    double? longitude,
  }) async {
    final notice = MeshNotice(
      authorId: nodeId,
      authorName: deviceName,
      content: content,
      createdAt: DateTime.now(),
      expiresAt: DateTime.now().add(expiresIn),
      isUrgent: isUrgent,
      latitude: latitude,
      longitude: longitude,
      hopCount: 1,
    );

    // 1. บันทึกลง SQLite Database และอัปเดต RAM
    _processedMessageIds.add(notice.id);
    await ChatDatabaseHelper.instance.markPacketProcessed(notice.id);
    await ChatDatabaseHelper.instance.insertNotice(notice);

    notices.insert(0, notice);
    notices.sort((a, b) {
      if (a.isUrgent && !b.isUrgent) return -1;
      if (!a.isUrgent && b.isUrgent) return 1;
      return b.createdAt.compareTo(a.createdAt);
    });
    notifyListeners();

    // 2. กระจายสัญญาณประกาศไปยังทุกโหนดที่เชื่อมต่ออยู่ (Epidemic Broadcast)
    final bytes = utf8.encode(jsonEncode(notice.toJson()));
    for (var endpointId in connectedDevices.keys.toList()) {
      try {
        await Nearby().sendBytesPayload(endpointId, bytes);
      } catch (_) {}
    }
    debugPrint('[Notice Mesh] 📌 Posted and broadcast notice: ${notice.id}');
  }

  /// 📌 จัดการแพ็กเก็ตกระดานประกาศฉุกเฉินออฟไลน์ (Epidemic Notice Propagation)
  Future<void> _handleIncomingNotice(Map<String, dynamic> json, String fromEndpointId) async {
    try {
      final notice = MeshNotice.fromJson(json);

      // 1. ตรวจสอบว่าประกาศหมดอายุหรือยัง
      if (notice.isExpired) {
        debugPrint('[Notice Mesh] ⏱️ Dropped expired notice: ${notice.id}');
        return;
      }

      // 2. ป้องกันประมวลผลซ้ำ (Deduplication Check)
      if (_processedMessageIds.contains(notice.id) ||
          await ChatDatabaseHelper.instance.isPacketProcessed(notice.id)) {
        return;
      }
      _processedMessageIds.add(notice.id);
      await ChatDatabaseHelper.instance.markPacketProcessed(notice.id);

      // 3. บันทึกลง SQLite Database และอัปเดต RAM List
      await ChatDatabaseHelper.instance.insertNotice(notice);
      final existingIdx = notices.indexWhere((n) => n.id == notice.id);
      if (existingIdx != -1) {
        notices[existingIdx] = notice;
      } else {
        notices.insert(0, notice);
        notices.sort((a, b) {
          if (a.isUrgent && !b.isUrgent) return -1;
          if (!a.isUrgent && b.isUrgent) return 1;
          return b.createdAt.compareTo(a.createdAt);
        });
      }
      notifyListeners();

      // 4. แสดงการแจ้งเตือน หากเป็นประกาศด่วน (Urgent Notice Alert)
      if (notice.isUrgent) {
        _showNoticeAlert(notice.authorName, notice.content);
      }

      // 5. ส่งต่อแบบ Epidemic Gossip Relay ข้ามโหนดไปรอบตัว (จำกัดไม่เกิน 5 ทอดตามนโยบาย Mesh)
      if (notice.hopCount < 5) {
        final relayedNotice = notice.copyWith(hopCount: notice.hopCount + 1);
        final relayBytes = utf8.encode(jsonEncode(relayedNotice.toJson()));

        for (var otherEndpointId in connectedDevices.keys.toList()) {
          if (otherEndpointId != fromEndpointId) {
            try {
              await Nearby().sendBytesPayload(otherEndpointId, relayBytes);
            } catch (_) {}
          }
        }
      }
      debugPrint('[Notice Mesh] 📢 Received and gossiped notice from ${notice.authorName}: ${notice.content}');
    } catch (e) {
      debugPrint('[Notice Mesh Error] Failed to handle incoming notice: $e');
    }
  }

  /// 🚨 แจ้งเตือนเมื่อมีประกาศด่วนฉุกเฉินเข้ามาใหม่
  Future<void> _showNoticeAlert(String author, String content) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'urgent_notice_channel',
      'Urgent Mesh Notices',
      channelDescription: 'Emergency notices broadcast across the mesh',
      importance: Importance.high,
      priority: Priority.high,
      color: Color(0xFFFF5252),
      enableLights: true,
      enableVibration: true,
    );
    const NotificationDetails details = NotificationDetails(android: androidDetails);
    await _notifications.show(
      Random().nextInt(100000),
      '🚨 [ประกาศด่วน] $author',
      content,
      details,
    );
  }
  Future<void> deleteNotice(String noticeId) async {
    notices.removeWhere((n) => n.id == noticeId);
    await ChatDatabaseHelper.instance.deleteNotice(noticeId);
    notifyListeners();
  }
}
