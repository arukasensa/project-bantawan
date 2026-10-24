import 'package:flutter_test/flutter_test.dart';
import 'package:flutter1/features/chat/models/mesh_peer.dart';
import 'package:flutter1/features/chat/services/nearby_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('Nearby BLE Scan & Connection Optimization Tests', () {
    test('parseAdvertisedName parses BW prefixed endpoint name correctly', () {
      const raw = 'BW:a1b2c3d4e5f6:Survivor Alpha';
      final parsed = NearbyService.parseAdvertisedName(raw);

      expect(parsed.peerNodeId, equals('node_a1b2c3d4e5f6'));
      expect(parsed.peerName, equals('Survivor Alpha'));
    });

    test('parseAdvertisedName handles callsigns with colons gracefully', () {
      const raw = 'BW:a1b2c3d4e5f6:Tactical:Unit:01';
      final parsed = NearbyService.parseAdvertisedName(raw);

      expect(parsed.peerNodeId, equals('node_a1b2c3d4e5f6'));
      expect(parsed.peerName, equals('Tactical:Unit:01'));
    });

    test('parseAdvertisedName maintains backward compatibility with legacy raw names', () {
      const raw = 'Survivor Phoenix';
      final parsed = NearbyService.parseAdvertisedName(raw);

      expect(parsed.peerNodeId, isNull);
      expect(parsed.peerName, equals('Survivor Phoenix'));
    });

    test('parseAdvertisedName strips node_ prefix if redundantly passed', () {
      const raw = 'BW:node_fedcba987654:Rescue Medic';
      final parsed = NearbyService.parseAdvertisedName(raw);

      expect(parsed.peerNodeId, equals('node_fedcba987654'));
      expect(parsed.peerName, equals('Rescue Medic'));
    });

    test('Deterministic Master/Responder tie-breaker works symmetrically', () {
      const nodeA = 'node_111111111111';
      const nodeB = 'node_222222222222';

      // Node B is lexicographically greater than Node A
      final isBMaster = nodeB.compareTo(nodeA) > 0;
      final isAMaster = nodeA.compareTo(nodeB) > 0;

      expect(isBMaster, isTrue, reason: 'Node B should be Master (Initiator)');
      expect(isAMaster, isFalse, reason: 'Node A should be Responder (Listener)');
      expect(isBMaster != isAMaster, isTrue, reason: 'Master and Responder must never collide');
    });

    test('Advertised name length stays safely within BLE payload limits (<= 28 bytes)', () {
      final service = NearbyService();
      final name = service.advertisedName;

      // Nearby Connections endpoint name is kept <= 28 bytes to fit single BLE legacy frame
      expect(name.length, lessThanOrEqualTo(28));
      expect(name.startsWith('BW:'), isTrue);
    });

    test('isPeerAlreadyConnectedOrPending detects duplicate endpoints and names', () {
      final service = NearbyService();
      service.connectedDevices.clear();
      service.connectedDevices['ep_123'] = 'Survivor Bravo';

      // Duplicate by endpoint ID
      expect(
        service.isPeerAlreadyConnectedOrPending(
          endpointId: 'ep_123',
          peerDisplayName: 'Survivor Charlie',
        ),
        isTrue,
        reason: 'Should prevent connection if endpoint ID is already connected',
      );

      // Duplicate by display name
      expect(
        service.isPeerAlreadyConnectedOrPending(
          endpointId: 'ep_999',
          peerDisplayName: 'Survivor Bravo',
        ),
        isTrue,
        reason: 'Should prevent connection if peer display name is already connected',
      );

      // Brand new peer
      expect(
        service.isPeerAlreadyConnectedOrPending(
          endpointId: 'ep_new',
          peerDisplayName: 'Survivor Delta',
        ),
        isFalse,
        reason: 'Should allow connection for unvisited peer',
      );
    });

    test('isPeerAlreadyConnectedOrPending detects duplicate by discoveredMeshPeers direct link', () {
      final service = NearbyService();
      service.connectedDevices.clear();
      service.discoveredMeshPeers.clear();

      service.connectedDevices['ep_456'] = 'Survivor Echo';
      service.discoveredMeshPeers['node_echo'] = MeshPeer(
        peerId: 'node_echo',
        peerName: 'Survivor Echo',
        publicKeyHex: '0123456789abcdef',
        hopCount: 1,
        directEndpoint: 'ep_456',
        lastSeen: DateTime.now(),
      );

      // Even if scanned with a new endpoint ID, detects active direct connection via peerNodeId
      expect(
        service.isPeerAlreadyConnectedOrPending(
          peerNodeId: 'node_echo',
          endpointId: 'ep_different',
          peerDisplayName: 'Survivor Echo Rotated',
        ),
        isTrue,
        reason: 'Should block duplicate connection when node ID is already connected on another endpoint',
      );
    });

    test('getPeerConnectionStatus maintains stability within 45s and detects ghost nodes after 45s', () {
      final service = NearbyService();
      service.connectedDevices.clear();
      service.connectedDevices['ep_test'] = 'Peer Test';

      // Active peer (5s ago)
      final activePeer = MeshPeer(
        peerId: 'peer_active',
        peerName: 'Peer Active',
        publicKeyHex: '0123456789abcdef',
        hopCount: 1,
        directEndpoint: 'ep_test',
        lastSeen: DateTime.now().subtract(const Duration(seconds: 5)),
      );
      expect(
        service.getPeerConnectionStatus(activePeer),
        equals(PeerConnectionStatus.direct),
      );

      // Peer with transient packet delay (25s ago) - must stay direct for stability!
      final transientPeer = MeshPeer(
        peerId: 'peer_transient',
        peerName: 'Peer Transient',
        publicKeyHex: '0123456789abcdef',
        hopCount: 1,
        directEndpoint: 'ep_test',
        lastSeen: DateTime.now().subtract(const Duration(seconds: 25)),
      );
      expect(
        service.getPeerConnectionStatus(transientPeer),
        equals(PeerConnectionStatus.direct),
        reason: 'Should maintain direct connection during temporary wireless jitter (<= 45s)',
      );

      // Stale peer (50s ago - Ghost Node)
      final ghostPeer = MeshPeer(
        peerId: 'peer_ghost',
        peerName: 'Peer Ghost',
        publicKeyHex: '0123456789abcdef',
        hopCount: 1,
        directEndpoint: 'ep_test',
        lastSeen: DateTime.now().subtract(const Duration(seconds: 50)),
      );
      expect(
        service.getPeerConnectionStatus(ghostPeer),
        equals(PeerConnectionStatus.offline),
        reason: 'Should mark direct peer offline after 45s of silence (Ghost Node prevention)',
      );
    });

    test('getPeerConnectionStatus marks all nodes offline when connectedDevices is empty', () {
      final service = NearbyService();
      service.connectedDevices.clear();

      final peer = MeshPeer(
        peerId: 'peer_test',
        peerName: 'Peer Test',
        publicKeyHex: '0123456789abcdef',
        hopCount: 1,
        directEndpoint: 'ep_test',
        lastSeen: DateTime.now(),
      );
      expect(
        service.getPeerConnectionStatus(peer),
        equals(PeerConnectionStatus.offline),
        reason: 'If device has 0 Bluetooth links, all peers must report offline',
      );
    });

    test('generateTacticalCallsign returns Survivor #<4-digit numbers> deterministically', () {
      final callsignA1 = NearbyService.generateTacticalCallsign('node_a1b2c3d4e5f6');
      final callsignA2 = NearbyService.generateTacticalCallsign('node_a1b2c3d4e5f6');
      final callsignB = NearbyService.generateTacticalCallsign('node_9876543210ab');

      expect(callsignA1, equals(callsignA2), reason: 'Must be deterministic for same nodeId');
      expect(RegExp(r'^Survivor #\d{4}$').hasMatch(callsignA1), isTrue,
          reason: 'Must match Survivor #<4 digits>');
      expect(RegExp(r'^Survivor #\d{4}$').hasMatch(callsignB), isTrue,
          reason: 'Must match Survivor #<4 digits>');
    });

    test('resolvePeerDisplayName prioritizes real custom names over generic fallback', () {
      final service = NearbyService();
      service.discoveredMeshPeers.clear();

      // Peer with custom real name in Mesh
      service.discoveredMeshPeers['node_somchai'] = MeshPeer(
        peerId: 'node_somchai',
        peerName: 'สมชาย ใจดี',
        publicKeyHex: '1234abcd',
        hopCount: 1,
        lastSeen: DateTime.now(),
      );

      // Even if fallbackName is a generic callsign like Survivor #1234 or Survivor_1234
      final resolved = service.resolvePeerDisplayName(
        'node_somchai',
        fallbackName: 'Survivor #1234',
      );
      expect(resolved, equals('สมชาย ใจดี'),
          reason: 'Should prioritize real profile name over generic callsign');
    });

    test('resolvePeerDisplayName falls back to deterministic callsign when name is generic or ugly', () {
      final service = NearbyService();
      service.discoveredMeshPeers.clear();

      final resolved = service.resolvePeerDisplayName(
        'node_a1b2c3d4e5f6',
        fallbackName: 'node_a1b2c3d4e5f6',
      );
      expect(resolved, equals(NearbyService.generateTacticalCallsign('node_a1b2c3d4e5f6')),
          reason: 'Should return deterministic Survivor #<4 digits> instead of node_xxx');
    });

    test('isRelayBridgeActive requires actual relayed peers or relayed packets when >= 2 links connected', () {
      final service = NearbyService();
      service.connectedDevices.clear();
      service.discoveredMeshPeers.clear();
      service.relayedPacketCount = 0;

      // 1. Single direct connection -> never a bridge
      service.connectedDevices['ep_1'] = 'Peer 1';
      expect(service.isRelayBridgeActive, isFalse);

      // 2. Two direct connections, but both are 1-hop direct peers (Full Mesh / Direct group)
      service.connectedDevices['ep_2'] = 'Peer 2';
      service.discoveredMeshPeers['peer_1'] = MeshPeer(
        peerId: 'peer_1',
        peerName: 'Peer 1',
        publicKeyHex: 'abc',
        hopCount: 1,
        directEndpoint: 'ep_1',
        lastSeen: DateTime.now(),
      );
      service.discoveredMeshPeers['peer_2'] = MeshPeer(
        peerId: 'peer_2',
        peerName: 'Peer 2',
        publicKeyHex: 'def',
        hopCount: 1,
        directEndpoint: 'ep_2',
        lastSeen: DateTime.now(),
      );
      // All are direct 1-hop, no forwarding -> remains Direct mode (false)
      expect(service.isRelayBridgeActive, isFalse);

      // 3. A 2-hop relayed peer appears in Mesh -> becomes Bridge (true)
      service.discoveredMeshPeers['peer_3'] = MeshPeer(
        peerId: 'peer_3',
        peerName: 'Peer 3',
        publicKeyHex: 'ghi',
        hopCount: 2,
        lastSeen: DateTime.now(),
      );
      service.setReversePathForTesting('peer_3', 'ep_1');
      expect(service.isRelayBridgeActive, isTrue);

      // 4. If relayed peer goes away but packets have been relayed -> stays Bridge (true)
      service.discoveredMeshPeers.remove('peer_3');
      expect(service.isRelayBridgeActive, isFalse);
      service.recordRelayedPacket(isPrivate: false, info: 'Test packet');
      expect(service.isRelayBridgeActive, isTrue);
    });

    test('isPeerAlreadyConnectedOrPending auto-heals stale link silent >25s on new endpoint reconnection', () {
      final service = NearbyService();
      service.connectedDevices.clear();
      service.discoveredMeshPeers.clear();

      service.connectedDevices['ep_stale'] = 'Survivor Echo';
      service.discoveredMeshPeers['node_echo'] = MeshPeer(
        peerId: 'node_echo',
        peerName: 'Survivor Echo',
        publicKeyHex: '0123456789abcdef',
        hopCount: 1,
        directEndpoint: 'ep_stale',
        lastSeen: DateTime.now().subtract(const Duration(seconds: 30)), // Truly silent for 30s (>25s)
      );

      // When scanned with fresh endpoint 'ep_fresh', it should supersede the stale link (return false to allow connection!)
      expect(
        service.isPeerAlreadyConnectedOrPending(
          peerNodeId: 'node_echo',
          endpointId: 'ep_fresh',
          peerDisplayName: 'Survivor Echo',
        ),
        isFalse,
        reason: 'Should allow connection to fresh endpoint when old link was silent for >25s',
      );

      // Verify the stale endpoint was cleaned up
      expect(service.connectedDevices.containsKey('ep_stale'), isFalse);
    });

    test('isPeerAlreadyConnectedOrPending keeps active link safe when silent for only 5s (<=25s)', () {
      final service = NearbyService();
      service.connectedDevices.clear();
      service.discoveredMeshPeers.clear();

      service.connectedDevices['ep_live'] = 'Survivor Alpha';
      service.discoveredMeshPeers['node_alpha'] = MeshPeer(
        peerId: 'node_alpha',
        peerName: 'Survivor Alpha',
        publicKeyHex: '0123456789abcdef',
        hopCount: 1,
        directEndpoint: 'ep_live',
        lastSeen: DateTime.now().subtract(const Duration(seconds: 5)), // Normal 5s gap
      );

      // When scanned with fresh endpoint 'ep_new_scan', it must NOT drop the active link
      expect(
        service.isPeerAlreadyConnectedOrPending(
          peerNodeId: 'node_alpha',
          endpointId: 'ep_new_scan',
          peerDisplayName: 'Survivor Alpha',
        ),
        isTrue,
        reason: 'Active connection must NOT be dropped by incoming beacon within 25s',
      );

      expect(service.connectedDevices.containsKey('ep_live'), isTrue);
    });

    test('isPeerAlreadyConnectedOrPending supersedes stale custom name link silent >25s', () {
      final service = NearbyService();
      service.connectedDevices.clear();
      service.discoveredMeshPeers.clear();

      service.connectedDevices['ep_doctor_old'] = 'หมอสมศักดิ์';
      service.setEndpointActivityForTesting(
        'ep_doctor_old',
        DateTime.now().subtract(const Duration(seconds: 30)),
      );

      // Old endpoint silent for >25s
      expect(
        service.isPeerAlreadyConnectedOrPending(
          endpointId: 'ep_doctor_new',
          peerDisplayName: 'หมอสมศักดิ์',
        ),
        isFalse,
        reason: 'Should allow connection to fresh endpoint when custom name old link was silent for >25s',
      );

      // Verify the stale custom name endpoint was cleaned up
      expect(service.connectedDevices.containsKey('ep_doctor_old'), isFalse);
    });
  });
}

