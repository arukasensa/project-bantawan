import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter1/features/chat/models/mesh_peer.dart';
import 'package:flutter1/features/chat/services/nearby_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Tactical Mesh Relay Engine Tests', () {
    test('isRelayBridgeActive returns true when node has 2 or more direct connections and relayed activity', () {
      final service = NearbyService();
      service.connectedDevices.clear();

      expect(service.isRelayBridgeActive, isFalse);

      service.connectedDevices['ep_a'] = 'Node A';
      expect(service.isRelayBridgeActive, isFalse);

      service.connectedDevices['ep_c'] = 'Node C';
      // Without relayed peers or packets relayed, remains false (Full Mesh / direct group)
      expect(service.isRelayBridgeActive, isFalse);

      // Once a packet is relayed or a 2-hop peer is present, becomes true
      service.recordRelayedPacket(isPrivate: false, info: 'Relayed bridge test');
      expect(service.isRelayBridgeActive, isTrue);
    });

    test('recordRelayedPacket updates counters and last relayed information', () {
      final service = NearbyService();
      final initialTotal = service.relayedPacketCount;
      final initialPub = service.relayedPublicCount;
      final initialPriv = service.relayedPrivateCount;

      service.recordRelayedPacket(
        isPrivate: false,
        info: 'Public broadcast relay test',
      );

      expect(service.relayedPacketCount, equals(initialTotal + 1));
      expect(service.relayedPublicCount, equals(initialPub + 1));
      expect(service.relayedPrivateCount, equals(initialPriv));
      expect(service.lastRelayedPacketInfo, equals('Public broadcast relay test'));
      expect(service.lastRelayedPacketTime, isNotNull);

      service.recordRelayedPacket(
        isPrivate: true,
        info: 'Private E2EE packet relay test',
      );

      expect(service.relayedPacketCount, equals(initialTotal + 2));
      expect(service.relayedPrivateCount, equals(initialPriv + 1));
      expect(service.lastRelayedPacketInfo, equals('Private E2EE packet relay test'));
    });

    test('MeshPeer 2-hop status resolution with direct bridge presence', () {
      final service = NearbyService();
      service.connectedDevices.clear();
      service.discoveredMeshPeers.clear();

      // Node B is directly connected to this node
      service.connectedDevices['ep_b'] = 'Node B';
      service.discoveredMeshPeers['node_b'] = MeshPeer(
        peerId: 'node_b',
        peerName: 'Node B',
        publicKeyHex: 'key_b',
        hopCount: 1,
        directEndpoint: 'ep_b',
      );

      // Node C is 2 hops away, reached through Node B
      final peerC = MeshPeer(
        peerId: 'node_c',
        peerName: 'Node C',
        publicKeyHex: 'key_c',
        hopCount: 2,
        directEndpoint: null,
      );
      service.discoveredMeshPeers['node_c'] = peerC;

      // When reverse path to C points to ep_b which is connected:
      service.setReversePathForTesting('node_c', 'ep_b');

      final statusC = service.getPeerConnectionStatus(peerC);
      expect(statusC, equals(PeerConnectionStatus.relayed));

      // If ep_b disconnects, peer C must become offline
      service.connectedDevices.remove('ep_b');
      final statusCOffline = service.getPeerConnectionStatus(peerC);
      expect(statusCOffline, equals(PeerConnectionStatus.offline));
    });

    test('Direct link takes strict priority over relayed path in getPeerConnectionStatus', () {
      final service = NearbyService();
      service.connectedDevices.clear();
      service.discoveredMeshPeers.clear();

      // Node B is bridge
      service.connectedDevices['ep_b'] = 'Node B';
      // Node C is also directly connected to A
      service.connectedDevices['ep_c'] = 'Node C';

      final peerC = MeshPeer(
        peerId: 'node_c',
        peerName: 'Node C',
        publicKeyHex: 'key_c',
        hopCount: 1,
        directEndpoint: 'ep_c',
      );
      service.discoveredMeshPeers['node_c'] = peerC;

      // Even if reversePathTable erroneously had ep_b recorded
      service.setReversePathForTesting('node_c', 'ep_b');

      // Direct link must win!
      final status = service.getPeerConnectionStatus(peerC);
      expect(status, equals(PeerConnectionStatus.direct));
    });

    test('Seamless dynamic failover: direct link disconnection falls back to 2-hop bridge relay', () {
      final service = NearbyService();
      service.connectedDevices.clear();
      service.discoveredMeshPeers.clear();

      // Bridge Node B is connected
      service.connectedDevices['ep_b'] = 'Node B';
      // Node C starts directly connected
      service.connectedDevices['ep_c'] = 'Node C';

      final peerC = MeshPeer(
        peerId: 'node_c',
        peerName: 'Node C',
        publicKeyHex: 'key_c',
        hopCount: 1,
        directEndpoint: 'ep_c',
      );
      service.discoveredMeshPeers['node_c'] = peerC;

      expect(service.getPeerConnectionStatus(peerC), equals(PeerConnectionStatus.direct));

      // User C walks away -> Direct link ep_c disconnects
      service.connectedDevices.remove('ep_c');

      // Peer C is updated through bridge Node B (2-hop reverse path via ep_b)
      final relayedPeerC = peerC.copyWith(
        hopCount: 2,
        directEndpoint: null,
      );
      service.discoveredMeshPeers['node_c'] = relayedPeerC;
      service.setReversePathForTesting('node_c', 'ep_b');

      // Now C is reachable via 2-hop relay through B
      expect(service.getPeerConnectionStatus(relayedPeerC), equals(PeerConnectionStatus.relayed));
    });

    test('Disconnected node C does not falsely report online when only node B is connected', () {
      final service = NearbyService();
      service.connectedDevices.clear();
      service.discoveredMeshPeers.clear();
      service.clearReversePathsForTesting();

      // Only Node B is connected
      service.connectedDevices['ep_b'] = 'Node B';
      service.discoveredMeshPeers['node_b'] = MeshPeer(
        peerId: 'node_b',
        peerName: 'Node B',
        publicKeyHex: 'key_b',
        hopCount: 1,
        directEndpoint: 'ep_b',
      );

      // Node C was turned off / disconnected (hopCount = 99 and directEndpoint null)
      final peerC = MeshPeer(
        peerId: 'node_c',
        peerName: 'Node C',
        publicKeyHex: 'key_c',
        hopCount: 99,
        directEndpoint: null,
        lastSeen: DateTime.now().subtract(const Duration(seconds: 10)),
      );
      service.discoveredMeshPeers['node_c'] = peerC;

      // Node C MUST report offline!
      expect(service.getPeerConnectionStatus(peerC), equals(PeerConnectionStatus.offline));

      // Even if peerC had hopCount = 1 but endpoint ep_c_dead is not in connectedDevices, it must report offline!
      final stale1HopPeerC = peerC.copyWith(hopCount: 1, directEndpoint: 'ep_c_dead');
      expect(service.getPeerConnectionStatus(stale1HopPeerC), equals(PeerConnectionStatus.offline));
    });

    test('MeshPeer 5-hop status resolution across multi-hop relay chain (A -> B -> C -> D -> E -> F)', () {
      final service = NearbyService();
      service.connectedDevices.clear();
      service.discoveredMeshPeers.clear();
      service.clearReversePathsForTesting();

      // Node B is directly connected as the 1st bridge
      service.connectedDevices['ep_b'] = 'Node B';
      service.discoveredMeshPeers['node_b'] = MeshPeer(
        peerId: 'node_b',
        peerName: 'Node B',
        publicKeyHex: 'key_b',
        hopCount: 1,
        directEndpoint: 'ep_b',
      );

      // Node F is 5 hops away (relayed via bridge B)
      final peerF = MeshPeer(
        peerId: 'node_f',
        peerName: 'Survivor F',
        publicKeyHex: 'key_f',
        hopCount: 5,
        directEndpoint: null,
      );
      service.discoveredMeshPeers['node_f'] = peerF;
      service.setReversePathForTesting('node_f', 'ep_b');

      // Peer F must be recognized as Relayed (online)
      expect(peerF.isReachable, isTrue);
      expect(service.getPeerConnectionStatus(peerF), equals(PeerConnectionStatus.relayed));

      // If bridge ep_b disconnects, 5-hop peer F becomes offline
      service.connectedDevices.remove('ep_b');
      expect(service.getPeerConnectionStatus(peerF), equals(PeerConnectionStatus.offline));
    });

    test('advertisedName bounds total length to <= 24 bytes and safeName <= 8 bytes even with Thai UTF-8 text', () {
      final service = NearbyService();

      // Thai name: "ผู้รอดชีวิต" (11 characters, 33 UTF-8 bytes)
      service.deviceName = "ผู้รอดชีวิต";
      final advThai = service.advertisedName;
      final thaiBytes = utf8.encode(advThai);
      expect(thaiBytes.length, lessThanOrEqualTo(24));
      expect(advThai.startsWith('BW:'), isTrue);

      final parsedThai = NearbyService.parseAdvertisedName(advThai);
      expect(parsedThai.peerNodeId, isNotNull);
      expect(parsedThai.peerName.isNotEmpty, isTrue);

      // Long English name: "Survivor_Alpha_Echo_1234"
      service.deviceName = "Survivor_Alpha_Echo_1234";
      final advEng = service.advertisedName;
      final engBytes = utf8.encode(advEng);
      expect(engBytes.length, lessThanOrEqualTo(24));

      // Short name
      service.deviceName = "Bob";
      final advShort = service.advertisedName;
      final shortBytes = utf8.encode(advShort);
      expect(shortBytes.length, lessThanOrEqualTo(24));
      expect(advShort.endsWith(':Bob'), isTrue);
    });

    test('parseAdvertisedName supports both BW: format and legacy raw names', () {
      final modern = NearbyService.parseAdvertisedName('BW:a1b2c3d4e5f6:Alice');
      expect(modern.peerNodeId, equals('node_a1b2c3d4e5f6'));
      expect(modern.peerName, equals('Alice'));

      final legacy = NearbyService.parseAdvertisedName('LegacyDevice');
      expect(legacy.peerNodeId, isNull);
      expect(legacy.peerName, equals('LegacyDevice'));
    });

    test('Route poisoning with hopCount 99 immediately marks peer offline', () {
      final service = NearbyService();
      service.discoveredMeshPeers.clear();

      final peer = MeshPeer(
        peerId: 'node_target',
        peerName: 'Victim',
        publicKeyHex: 'key_victim',
        hopCount: 99, // Poisoned tombstone
        directEndpoint: null,
      );
      service.discoveredMeshPeers['node_target'] = peer;

      expect(peer.isReachable, isFalse);
      expect(service.getPeerConnectionStatus(peer), equals(PeerConnectionStatus.offline));
    });

    test('MeshPeer hopCount 99 is marked unreachable to prevent phantom count-to-infinity resurrection', () {
      final peer = MeshPeer(
        peerId: 'node_ghost',
        peerName: 'Ghost',
        publicKeyHex: 'key_ghost',
        hopCount: 99,
      );
      expect(peer.isReachable, isFalse);
      expect(peer.isDirect, isFalse);
    });

    test('shouldQueuePrivateMessageOffline queues offline/timed-out peers even when other neighbors are connected', () {
      final service = NearbyService();
      service.connectedDevices.clear();
      service.discoveredMeshPeers.clear();
      service.clearReversePathsForTesting();

      // Another neighbor (Node B) is connected, so connectedDevices is NOT empty
      service.connectedDevices['ep_b'] = 'Node B';

      // Case 1: Target peer timed out (hopCount still 1, but lastSeen 90s ago -> offline)
      service.discoveredMeshPeers['node_c'] = MeshPeer(
        peerId: 'node_c',
        peerName: 'Node C',
        publicKeyHex: 'key_c',
        hopCount: 1,
        directEndpoint: 'ep_c_old',
        lastSeen: DateTime.now().subtract(const Duration(seconds: 90)),
      );
      expect(service.shouldQueuePrivateMessageOffline('node_c'), isTrue);

      // Case 2: Target peer has hopCount 99 tombstone
      service.discoveredMeshPeers['node_d'] = MeshPeer(
        peerId: 'node_d',
        peerName: 'Node D',
        publicKeyHex: 'key_d',
        hopCount: 99,
      );
      expect(service.shouldQueuePrivateMessageOffline('node_d'), isTrue);

      // Case 3: Target peer is genuinely online (direct)
      service.discoveredMeshPeers['node_b'] = MeshPeer(
        peerId: 'node_b',
        peerName: 'Node B',
        publicKeyHex: 'key_b',
        hopCount: 1,
        directEndpoint: 'ep_b',
        lastSeen: DateTime.now(),
      );
      expect(service.shouldQueuePrivateMessageOffline('node_b'), isFalse);

      // Case 4: User explicitly chose Hold Locally (forceQueueOffline: true)
      expect(
        service.shouldQueuePrivateMessageOffline('node_b', forceQueueOffline: true),
        isTrue,
      );
    });

    test('MeshPeer.copyWith(clearDirectEndpoint: true) properly clears stale directEndpoint to null', () {
      final peer = MeshPeer(
        peerId: 'node_x',
        peerName: 'Alpha',
        publicKeyHex: 'key_x',
        hopCount: 1,
        directEndpoint: 'ep_old_123',
      );

      // Without flag, omitting directEndpoint preserves existing value
      final renamed = peer.copyWith(peerName: 'Alpha_Updated');
      expect(renamed.directEndpoint, equals('ep_old_123'));

      // With clearDirectEndpoint: true, directEndpoint is explicitly cleared to null
      final poisoned = peer.copyWith(
        hopCount: 99,
        clearDirectEndpoint: true,
        lastSeen: DateTime.fromMillisecondsSinceEpoch(0),
      );
      expect(poisoned.directEndpoint, isNull);
      expect(poisoned.hopCount, equals(99));
      expect(poisoned.isReachable, isFalse);
    });
  });
}


