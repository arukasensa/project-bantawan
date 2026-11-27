import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter1/features/chat/models/mesh_peer.dart';
import 'package:flutter1/features/chat/services/chat_database_helper.dart';
import 'package:flutter1/features/chat/services/crypto_mesh_service.dart';
import 'package:flutter1/features/chat/services/nearby_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('Persistent Node ID & Identity Tests', () {
    test('nodeId stays consistent and is generated properly', () async {
      await CryptoMeshService.initKeys();
      final nodeId1 = CryptoMeshService.nodeId;
      expect(nodeId1, isNotEmpty);
      expect(nodeId1.startsWith('node_'), isTrue);

      // Re-running initKeys should maintain identical nodeId
      await CryptoMeshService.initKeys();
      final nodeId2 = CryptoMeshService.nodeId;
      expect(nodeId2, equals(nodeId1));
    });

    test('MeshPeer updates display name without creating duplicate peer', () {
      final peersMap = <String, MeshPeer>{};
      const peerNodeId = 'node_target_9999';

      // First announcement: "Survivor_1234"
      final firstPeer = MeshPeer(
        peerId: peerNodeId,
        peerName: 'Survivor_1234',
        publicKeyHex: 'aabbccdd',
        hopCount: 1,
      );
      peersMap[firstPeer.peerId] = firstPeer;

      expect(peersMap.length, equals(1));
      expect(peersMap[peerNodeId]?.peerName, equals('Survivor_1234'));

      // Second announcement: User changes name to "Rescue_Leader"
      final updatedPeer = MeshPeer(
        peerId: peerNodeId,
        peerName: 'Rescue_Leader',
        publicKeyHex: 'aabbccdd',
        hopCount: 1,
      );
      peersMap[updatedPeer.peerId] = updatedPeer;

      // Must remain exactly 1 entry with updated name
      expect(peersMap.length, equals(1));
      expect(peersMap[peerNodeId]?.peerName, equals('Rescue_Leader'));
    });

    test('ChatDatabaseHelper.getConversationId maintains room despite name changes', () {
      const myNodeId = 'node_my_device_1111';
      const peerNodeId = 'node_peer_device_2222';

      final msg1 = NearbyMessage(
        id: 'msg_001',
        senderId: myNodeId,
        senderName: 'Survivor_Old',
        recipientId: peerNodeId,
        recipientName: 'Friend_Old',
        content: 'Hello friend!',
        timestamp: DateTime.now(),
      );

      final convId1 = ChatDatabaseHelper.getConversationId(
        msg1,
        myNodeId: myNodeId,
      );
      expect(convId1, equals('PEER_$peerNodeId'));

      // Friend changes name to "Friend_NewName"
      final msg2 = NearbyMessage(
        id: 'msg_002',
        senderId: peerNodeId,
        senderName: 'Friend_NewName',
        recipientId: myNodeId,
        recipientName: 'Survivor_Old',
        content: 'Hi! I changed my callsign.',
        timestamp: DateTime.now(),
      );

      final convId2 = ChatDatabaseHelper.getConversationId(
        msg2,
        myNodeId: myNodeId,
      );

      // Both messages must route to the identical conversation room!
      expect(convId2, equals(convId1));
      expect(convId2, equals('PEER_$peerNodeId'));
    });

    test('Fail-closed security: encrypt throws without registered public key (no fallback guessing)', () async {
      await CryptoMeshService.initKeys();
      // Trying to encrypt for an unregistered peer must throw fail-closed exception
      expect(
        () => CryptoMeshService.encryptPayload(
          plainText: 'Secret Message',
          recipientId: 'node_unregistered_peer',
          senderId: CryptoMeshService.nodeId,
        ),
        throwsA(isA<Exception>()),
      );
    });

    test('Fail-closed security: rejects legacy insecure ENC packets', () {
      final legacyResult = CryptoMeshService.decryptPayload(
        cipherText: 'ENC_V2::insecure_xor_data',
        recipientId: 'node_test',
        senderId: 'node_peer',
      );
      expect(legacyResult.contains('รูปแบบการเข้ารหัสรุ่นเก่าที่ไม่ปลอดภัย'), isTrue);
    });

    test('RFC 7748 X25519 scalar multiplication matches official test vector', () {
      const alicePrivHex =
          '77076d0a7318a57d3c16c17251b26645df4c2f87ebc0992ab177fba51db92c2a';
      const alicePubExpected =
          '8520f0098930a754748b7ddcb43ef75a0dbf3a0d26381af4eba4a98eaa9b4e6a';
      final privBytes = <int>[];
      for (int i = 0; i < alicePrivHex.length; i += 2) {
        privBytes.add(int.parse(alicePrivHex.substring(i, i + 2), radix: 16));
      }
      final basePoint = [9, ...List<int>.filled(31, 0)];
      final pubBytes = CryptoMeshService.x25519(privBytes, basePoint);
      final pubHex =
          pubBytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
      expect(pubHex, equals(alicePubExpected));
    });

    test('XEdDSA signData and verifyDataSignature succeed for valid payload and reject tampered data', () async {
      await CryptoMeshService.initKeys();
      final senderId = CryptoMeshService.nodeId;
      final pubKey = CryptoMeshService.myPublicKeyHex;
      final payload = CryptoMeshService.computePeerAnnounceSignatureData(
        senderId,
        'Doctor_Alpha',
        pubKey,
        {'bloodType': 'O+', 'allergies': 'Penicillin'},
      );

      final sig = CryptoMeshService.signData(payload);
      expect(sig.startsWith('DATA_SIG_V3::'), isTrue);

      // Valid signature verifies with public key alone
      expect(
        CryptoMeshService.verifyDataSignature(
          data: payload,
          signature: sig,
          publicKeyHex: pubKey,
          senderId: senderId,
        ),
        isTrue,
      );

      // Tampered medical profile must fail verification
      final tamperedPayload = CryptoMeshService.computePeerAnnounceSignatureData(
        senderId,
        'Doctor_Alpha',
        pubKey,
        {'bloodType': 'AB-', 'allergies': 'None'},
      );
      expect(
        CryptoMeshService.verifyDataSignature(
          data: tamperedPayload,
          signature: sig,
          publicKeyHex: pubKey,
          senderId: senderId,
        ),
        isFalse,
      );
    });

    test('E2EE V5 prevents pre-auth nonce poisoning from tampered MAC packets', () async {
      await CryptoMeshService.initKeys();
      final myId = CryptoMeshService.nodeId;
      CryptoMeshService.registerPeerPublicKey(myId, CryptoMeshService.myPublicKeyHex);

      final validCipher = CryptoMeshService.encryptPayload(
        plainText: 'Genuine SOS message',
        recipientId: myId,
        senderId: myId,
      );

      // Corrupt only the MAC part while keeping the exact same ephemeralPub/iv/msgId
      final parts = validCipher.split('::');
      parts[6] = 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=';
      final forgedCipher = parts.join('::');

      final forgedResult = CryptoMeshService.decryptPayload(
        cipherText: forgedCipher,
        recipientId: myId,
        senderId: myId,
      );
      expect(forgedResult.contains('ถูกดัดแปลง'), isTrue);

      // Legitimate packet arriving afterwards must STILL decrypt cleanly (not poisoned!)
      final validResult = CryptoMeshService.decryptPayload(
        cipherText: validCipher,
        recipientId: myId,
        senderId: myId,
      );
      expect(validResult, equals('Genuine SOS message'));

      // Replaying the legitimate packet a second time must now be rejected
      final replayResult = CryptoMeshService.decryptPayload(
        cipherText: validCipher,
        recipientId: myId,
        senderId: myId,
      );
      expect(replayResult.contains('Replay Attack'), isTrue);
    });

    test('NearbyService.mergeLoadedMessages merges private and public history without duplicates in descending time order', () {
      final service = NearbyService();
      service.messages.clear();

      final t1 = DateTime(2026, 10, 1, 10, 0, 0);
      final t2 = DateTime(2026, 10, 1, 10, 5, 0);
      final t3 = DateTime(2026, 10, 1, 10, 10, 0);

      final existingPublic = NearbyMessage(
        id: 'pub_1',
        senderId: 'node_a',
        senderName: 'Alpha',
        content: 'Public message',
        timestamp: t2,
      );
      service.messages.add(existingPublic);

      final loadedFromDb = [
        NearbyMessage(
          id: 'priv_old',
          senderId: 'node_me',
          senderName: 'Me',
          recipientId: 'node_b',
          recipientName: 'Bravo',
          content: 'Older private chat',
          timestamp: t1,
          isEncrypted: true,
        ),
        existingPublic, // duplicate should be skipped
        NearbyMessage(
          id: 'priv_new',
          senderId: 'node_b',
          senderName: 'Bravo',
          recipientId: 'node_me',
          recipientName: 'Me',
          content: 'Newest private chat',
          timestamp: t3,
          isEncrypted: true,
        ),
      ];

      final changed = service.mergeLoadedMessages(loadedFromDb);
      expect(changed, isTrue);
      expect(service.messages.length, equals(3));
      expect(service.messages[0].id, equals('priv_new'));
      expect(service.messages[1].id, equals('pub_1'));
      expect(service.messages[2].id, equals('priv_old'));

      // Re-merging identical messages must return false and not duplicate
      expect(service.mergeLoadedMessages(loadedFromDb), isFalse);
      expect(service.messages.length, equals(3));
    });
  });
}
