import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:nearby_connections/nearby_connections.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/logger.dart';
import '../domain/mesh_message.dart';
import '../domain/peer.dart';

abstract class MeshRepository {
  Stream<List<Peer>> get discoveredPeers;
  Stream<MeshMessage> get incomingMessages;

  Future<void> startMesh(String deviceId, String displayName);
  Future<void> stopMesh();
  Future<void> broadcastMessage(MeshMessage message);
}

class NearbyMeshRepository implements MeshRepository {
  final Nearby _nearby = Nearby();

  final _peersController = StreamController<List<Peer>>.broadcast();
  final _messagesController = StreamController<MeshMessage>.broadcast();

  final Map<String, Peer> _peersMap = {};
  final Set<String> _connectedEndpoints = {};
  final Set<String> _seenMessageIds = {};

  String? _myDeviceId;
  String? _myDisplayName;

  @override
  Stream<List<Peer>> get discoveredPeers => _peersController.stream;

  @override
  Stream<MeshMessage> get incomingMessages => _messagesController.stream;

  @override
  Future<void> startMesh(String deviceId, String displayName) async {
    _myDeviceId = deviceId;
    _myDisplayName = displayName;

    log.i('Starting Mesh Networking as $displayName ($deviceId)', tag: 'MESH');

    try {
      // Start Advertising
      await _nearby.startAdvertising(
        '$displayName|$deviceId',
        Strategy.P2P_CLUSTER,
        onConnectionInitiated: _onConnectionInitiated,
        onConnectionResult: _onConnectionResult,
        onDisconnected: _onDisconnected,
        serviceId: AppConstants.nearbyServiceId,
      );
    } catch (e) {
      log.w('Start Advertising notice: $e', tag: 'MESH');
    }

    try {
      // Start Discovery
      await _nearby.startDiscovery(
        '$displayName|$deviceId',
        Strategy.P2P_CLUSTER,
        onEndpointFound: (endpointId, name, serviceId) {
          log.i('Peer found: $name ($endpointId)', tag: 'MESH');
          final parts = name.split('|');
          final peerName = parts[0];
          final peerId = parts.length > 1 ? parts[1] : endpointId;

          _peersMap[endpointId] = Peer(
            deviceId: peerId,
            displayName: peerName,
            lastSeen: DateTime.now(),
            isConnected: false,
          );
          _peersController.add(_peersMap.values.toList());

          // Automatically connect to build cluster mesh
          _requestConnection(endpointId, '$displayName|$deviceId');
        },
        onEndpointLost: (endpointId) {
          log.i('Peer lost: $endpointId', tag: 'MESH');
          _peersMap.remove(endpointId);
          _peersController.add(_peersMap.values.toList());
        },
        serviceId: AppConstants.nearbyServiceId,
      );
    } catch (e) {
      log.w('Start Discovery notice: $e', tag: 'MESH');
    }
  }

  void _requestConnection(String endpointId, String myName) async {
    try {
      await _nearby.requestConnection(
        myName,
        endpointId,
        onConnectionInitiated: _onConnectionInitiated,
        onConnectionResult: _onConnectionResult,
        onDisconnected: _onDisconnected,
      );
    } catch (e) {
      log.w('Request connection failed for $endpointId: $e', tag: 'MESH');
    }
  }

  void _onConnectionInitiated(String endpointId, ConnectionInfo info) async {
    log.i('Connection initiated with ${info.endpointName}', tag: 'MESH');
    // Auto-accept P2P connection in cluster mode
    await _nearby.acceptConnection(
      endpointId,
      onPayloadReceived: (endId, payload) => _onPayloadReceived(endId, payload),
    );
  }

  void _onConnectionResult(String endpointId, Status status) {
    log.i('Connection result for $endpointId: ${status.name}', tag: 'MESH');
    if (status == Status.CONNECTED) {
      _connectedEndpoints.add(endpointId);
      if (_peersMap.containsKey(endpointId)) {
        _peersMap[endpointId] = _peersMap[endpointId]!.copyWith(isConnected: true);
        _peersController.add(_peersMap.values.toList());
      }
    }
  }

  void _onDisconnected(String endpointId) {
    log.i('Peer disconnected: $endpointId', tag: 'MESH');
    _connectedEndpoints.remove(endpointId);
    if (_peersMap.containsKey(endpointId)) {
      _peersMap[endpointId] = _peersMap[endpointId]!.copyWith(isConnected: false);
      _peersController.add(_peersMap.values.toList());
    }
  }

  void _onPayloadReceived(String endpointId, Payload payload) {
    if (payload.type == PayloadType.BYTES && payload.bytes != null) {
      final str = utf8.decode(payload.bytes!);
      try {
        final message = MeshMessage.fromRawString(str);

        // Deduplication check
        if (_seenMessageIds.contains(message.id)) {
          return;
        }
        _seenMessageIds.add(message.id);

        log.i('Received MeshMessage ${message.id} (hop: ${message.hopCount})', tag: 'MESH');

        // Deliver to UI
        _messagesController.add(message);

        // Multi-hop relay: if hopCount < TTL, increment hop and re-broadcast to other connected nodes
        if (message.hopCount < AppConstants.meshTtl) {
          final relayedMsg = message.incrementHop();
          _relayMessage(relayedMsg, excludeEndpoint: endpointId);
        }
      } catch (e) {
        log.e('Failed to parse incoming payload: $e', tag: 'MESH');
      }
    }
  }

  @override
  Future<void> broadcastMessage(MeshMessage message) async {
    _seenMessageIds.add(message.id);
    final rawBytes = Uint8List.fromList(utf8.encode(message.toRawString()));

    for (final endpointId in _connectedEndpoints) {
      try {
        await _nearby.sendBytesPayload(endpointId, rawBytes);
      } catch (e) {
        log.e('Failed to send payload to $endpointId: $e', tag: 'MESH');
      }
    }
  }

  void _relayMessage(MeshMessage message, {required String excludeEndpoint}) async {
    final rawBytes = Uint8List.fromList(utf8.encode(message.toRawString()));

    for (final endpointId in _connectedEndpoints) {
      if (endpointId == excludeEndpoint) continue;
      try {
        await _nearby.sendBytesPayload(endpointId, rawBytes);
        log.i('Relayed message ${message.id} to $endpointId', tag: 'MESH');
      } catch (e) {
        log.e('Failed to relay to $endpointId: $e', tag: 'MESH');
      }
    }
  }

  @override
  Future<void> stopMesh() async {
    try {
      await _nearby.stopAdvertising();
      await _nearby.stopDiscovery();
      await _nearby.stopAllEndpoints();
      _connectedEndpoints.clear();
      _peersMap.clear();
      log.i('Mesh networking stopped.', tag: 'MESH');
    } catch (e) {
      log.e('Error stopping mesh: $e', tag: 'MESH');
    }
  }
}
