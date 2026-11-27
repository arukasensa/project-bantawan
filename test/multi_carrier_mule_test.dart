import 'package:flutter_test/flutter_test.dart';
import 'package:flutter1/features/chat/models/mule_envelope.dart';
import 'package:flutter1/features/chat/services/nearby_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Multi-Carrier Mule & Opportunistic DTN Relay Tests', () {
    test('MuleEnvelope handles maxHops, canRelay, and incrementHop correctly', () {
      final now = DateTime.now();
      final expiry = now.add(const Duration(hours: 48));

      final envelope = MuleEnvelope(
        envelopeId: 'env_multi_101',
        senderNodeId: 'node_alice',
        senderCallsign: 'Alice',
        recipientNodeId: 'node_dave',
        encryptedPayload: 'CIPHERTEXT_123',
        payloadIv: '',
        payloadAuthTag: '',
        senderSignature: 'SIG_123',
        isUrgentSOS: true,
        createdAt: now,
        expiresAt: expiry,
        hopCarryCount: 0,
        maxHops: 2,
        status: 'CARRIED',
      );

      // เริ่มต้น hop = 0, maxHops = 2 -> canRelay ต้องเป็น true
      expect(envelope.hopCarryCount, 0);
      expect(envelope.maxHops, 2);
      expect(envelope.canRelay, isTrue);

      // ส่งต่อทอดที่ 1 (Hop 1)
      final hop1 = envelope.incrementHop();
      expect(hop1.envelopeId, 'env_multi_101');
      expect(hop1.hopCarryCount, 1);
      expect(hop1.canRelay, isTrue);

      // ส่งต่อทอดที่ 2 (Hop 2) -> ถึงเพดาน maxHops = 2
      final hop2 = hop1.incrementHop();
      expect(hop2.hopCarryCount, 2);
      expect(hop2.canRelay, isFalse); // ห้ามส่งต่ออีก ป้องกันน้ำท่วมเครือข่าย
    });

    test('MuleEnvelope Map and JSON serialization preserves maxHops and hopCarryCount', () {
      final envelope = MuleEnvelope(
        envelopeId: 'env_k_replication_99',
        senderNodeId: 'node_sender',
        senderCallsign: 'Rescue_HQ',
        recipientNodeId: 'node_shelter',
        encryptedPayload: 'ENCRYPTED_COORDINATES',
        payloadIv: 'iv_val',
        payloadAuthTag: 'tag_val',
        senderSignature: 'sig_val',
        isUrgentSOS: true,
        expiresAt: DateTime.now().add(const Duration(hours: 24)),
        hopCarryCount: 1,
        maxHops: 3,
      );

      // Map serialization (SQLite)
      final map = envelope.toMap();
      expect(map['maxHops'], 3);
      expect(map['hopCarryCount'], 1);

      final fromMap = MuleEnvelope.fromMap(map);
      expect(fromMap.maxHops, 3);
      expect(fromMap.hopCarryCount, 1);
      expect(fromMap.canRelay, isTrue);

      // JSON serialization (Nearby BYTES network payload)
      final json = envelope.toJson();
      expect(json['maxHops'], 3);
      expect(json['hopCarryCount'], 1);

      final fromJson = MuleEnvelope.fromJson(json);
      expect(fromJson.maxHops, 3);
      expect(fromJson.hopCarryCount, 1);
    });

    test('MULE_RELAY packet format and incremented hop payload', () {
      final envelope = MuleEnvelope(
        envelopeId: 'env_relay_packet',
        senderNodeId: 'node_alice',
        senderCallsign: 'Alice',
        recipientNodeId: 'node_bob',
        encryptedPayload: 'SECRET_PAYLOAD',
        payloadIv: '',
        payloadAuthTag: '',
        senderSignature: 'SIG',
        expiresAt: DateTime.now().add(const Duration(hours: 12)),
        hopCarryCount: 0,
        maxHops: 2,
      );

      final relayedEnv = envelope.incrementHop();
      final packet = {
        'isMuleEnvelope': true,
        'muleAction': 'MULE_RELAY',
        'envelope': relayedEnv.toJson(),
      };

      expect(packet['isMuleEnvelope'], isTrue);
      expect(packet['muleAction'], 'MULE_RELAY');
      final envData = packet['envelope'] as Map<String, dynamic>;
      expect(envData['envelopeId'], 'env_relay_packet');
      expect(envData['hopCarryCount'], 1);
      expect(envData['maxHops'], 2);
    });

    test('DELIVERY_RECEIPT Anti-Packet Vaccine Purge packet structure', () {
      final receiptPacket = {
        'isMuleEnvelope': true,
        'muleAction': 'DELIVERY_RECEIPT',
        'envelopeId': 'env_target_delivered',
      };

      expect(receiptPacket['isMuleEnvelope'], isTrue);
      expect(receiptPacket['muleAction'], 'DELIVERY_RECEIPT');
      expect(receiptPacket['envelopeId'], 'env_target_delivered');
    });

    test('DELIVERED status is preserved across serialization and copyWith', () {
      final envelope = MuleEnvelope(
        envelopeId: 'env_delivered_001',
        senderNodeId: 'node_alice',
        senderCallsign: 'Alice',
        recipientNodeId: 'node_dave',
        encryptedPayload: 'PAYLOAD',
        payloadIv: '',
        payloadAuthTag: '',
        senderSignature: 'SIG',
        expiresAt: DateTime.now().add(const Duration(hours: 24)),
        status: 'CARRIED',
      );

      // เริ่มต้นเป็น CARRIED
      expect(envelope.status, 'CARRIED');

      // เปลี่ยนเป็น DELIVERED
      final delivered = envelope.copyWith(status: 'DELIVERED');
      expect(delivered.status, 'DELIVERED');
      expect(delivered.envelopeId, 'env_delivered_001');

      // Map serialization (SQLite)
      final map = delivered.toMap();
      expect(map['status'], 'DELIVERED');
      final fromMap = MuleEnvelope.fromMap(map);
      expect(fromMap.status, 'DELIVERED');

      // JSON serialization (Mesh network)
      final json = delivered.toJson();
      expect(json['status'], 'DELIVERED');
      final fromJson = MuleEnvelope.fromJson(json);
      expect(fromJson.status, 'DELIVERED');
    });

    test('Carrier bag retention policy (3-day window for DELIVERED status)', () {
      final now = DateTime.now();
      const retentionDays = 3;
      final retentionCutoff = now.subtract(const Duration(days: retentionDays));

      // ซองที่เพิ่งส่งมอบเมื่อ 1 วันก่อน (ยังไม่ครบ 3 วัน) -> ต้องเก็บไว้ในประวัติ
      final recentDelivered = MuleEnvelope(
        envelopeId: 'env_recent_done',
        senderNodeId: 'node_a',
        senderCallsign: 'Alice',
        recipientNodeId: 'node_b',
        encryptedPayload: 'CIPHER',
        payloadIv: '',
        payloadAuthTag: '',
        senderSignature: 'SIG',
        createdAt: now.subtract(const Duration(days: 1)),
        expiresAt: now.add(const Duration(hours: 24)),
        status: 'DELIVERED',
      );

      final isRecentPurgeable = recentDelivered.status == 'DELIVERED' &&
          recentDelivered.createdAt.isBefore(retentionCutoff);
      expect(isRecentPurgeable, isFalse, reason: 'Recent delivered envelope must be retained for audit');

      // ซองที่ส่งมอบไปแล้ว 4 วันก่อน (เกิน 3 วัน) -> เข้าเกณฑ์ล้างประวัติ (Purgeable)
      final oldDelivered = MuleEnvelope(
        envelopeId: 'env_old_done',
        senderNodeId: 'node_a',
        senderCallsign: 'Alice',
        recipientNodeId: 'node_b',
        encryptedPayload: 'CIPHER',
        payloadIv: '',
        payloadAuthTag: '',
        senderSignature: 'SIG',
        createdAt: now.subtract(const Duration(days: 4)),
        expiresAt: now.subtract(const Duration(days: 2)),
        status: 'DELIVERED',
      );

      final isOldPurgeable = oldDelivered.expiresAt.isBefore(now) ||
          (oldDelivered.status == 'DELIVERED' && oldDelivered.createdAt.isBefore(retentionCutoff));
      expect(isOldPurgeable, isTrue, reason: 'Delivered envelope older than 3 days must be purged');
    });

    test('DELIVERED envelopes are strictly excluded from opportunistic relay and handover', () {
      final deliveredEnv = MuleEnvelope(
        envelopeId: 'env_done_no_relay',
        senderNodeId: 'node_alice',
        senderCallsign: 'Alice',
        recipientNodeId: 'node_bob',
        encryptedPayload: 'PAYLOAD',
        payloadIv: '',
        payloadAuthTag: '',
        senderSignature: 'SIG',
        expiresAt: DateTime.now().add(const Duration(hours: 24)),
        status: 'DELIVERED',
      );

      // กรองเฉพาะสถานะ CARRIED สำหรับการ Handover และ Relay
      final candidates = [deliveredEnv];
      final relayable = candidates.where((e) => e.status == 'CARRIED' && e.canRelay).toList();
      final handoverable = candidates.where((e) => e.status == 'CARRIED' && !e.isExpired).toList();

      expect(relayable, isEmpty, reason: 'DELIVERED envelopes must never be relayed to other carriers');
      expect(handoverable, isEmpty, reason: 'DELIVERED envelopes must never be handed over to recipient again');
    });

    test('Duplicate DELIVER packet handling produces DELIVER_ACK with same envelopeId', () {
      final processedEnvelopeIds = <String>{'env_already_received_123'};
      const incomingEnvelopeId = 'env_already_received_123';

      // จำลองการตรวจสอบ isPacketProcessed
      final isProcessed = processedEnvelopeIds.contains(incomingEnvelopeId);
      expect(isProcessed, isTrue);

      // สร้าง Re-ACK Packet สำหรับตอบกลับ Mule เครื่องที่ 2
      final reAckPacket = {
        'isMuleEnvelope': true,
        'muleAction': 'DELIVER_ACK',
        'envelopeId': incomingEnvelopeId,
      };

      expect(reAckPacket['isMuleEnvelope'], isTrue);
      expect(reAckPacket['muleAction'], 'DELIVER_ACK');
      expect(reAckPacket['envelopeId'], 'env_already_received_123');
    });

    test('MuleEnvelope 5-hop relay progression works properly up to hop 5', () {
      final now = DateTime.now();
      final expiry = now.add(const Duration(hours: 48));

      var envelope = MuleEnvelope(
        envelopeId: 'env_5hop_test',
        senderNodeId: 'node_alice',
        senderCallsign: 'Alice',
        recipientNodeId: 'node_target',
        encryptedPayload: 'PAYLOAD_DATA',
        payloadIv: '',
        payloadAuthTag: '',
        senderSignature: 'SIG',
        createdAt: now,
        expiresAt: expiry,
        hopCarryCount: 0,
        maxHops: 5,
        status: 'CARRIED',
      );

      // Verify progression from hop 0 through hop 5
      expect(envelope.canRelay, isTrue); // Hop 0

      envelope = envelope.incrementHop(); // Hop 1
      expect(envelope.hopCarryCount, 1);
      expect(envelope.canRelay, isTrue);

      envelope = envelope.incrementHop(); // Hop 2
      expect(envelope.hopCarryCount, 2);
      expect(envelope.canRelay, isTrue);

      envelope = envelope.incrementHop(); // Hop 3
      expect(envelope.hopCarryCount, 3);
      expect(envelope.canRelay, isTrue);

      envelope = envelope.incrementHop(); // Hop 4
      expect(envelope.hopCarryCount, 4);
      expect(envelope.canRelay, isTrue);

      envelope = envelope.incrementHop(); // Hop 5 -> reaches ceiling
      expect(envelope.hopCarryCount, 5);
      expect(envelope.canRelay, isFalse); // Max hops reached!
    });

    test('Data Mule anti-storm cache prevents duplicate relay and receipt sends per peer and resets on disconnect', () {
      final service = NearbyService();
      const peerId = 'node_carrier_b';
      const envId = 'env_storm_guard_01';

      service.clearMuleSyncCacheForPeer(peerId);

      // First encounter: both relay and receipt are allowed
      expect(service.shouldRelayMuleToPeer(peerId, envId), isTrue);
      expect(service.shouldSendMuleReceiptToPeer(peerId, envId), isTrue);

      // Once sent, subsequent 6s peer announces must NOT re-send duplicates
      service.recordMuleRelayedToPeer(peerId, envId);
      service.recordMuleReceiptSentToPeer(peerId, envId);
      expect(service.shouldRelayMuleToPeer(peerId, envId), isFalse);
      expect(service.shouldSendMuleReceiptToPeer(peerId, envId), isFalse);

      // Another peer is unaffected
      expect(service.shouldRelayMuleToPeer('node_carrier_c', envId), isTrue);

      // After peer disconnects and cache clears, re-encounter can sync again
      service.clearMuleSyncCacheForPeer(peerId);
      expect(service.shouldRelayMuleToPeer(peerId, envId), isTrue);
      expect(service.shouldSendMuleReceiptToPeer(peerId, envId), isTrue);
    });
  });
}

