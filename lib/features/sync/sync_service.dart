import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;
import 'package:meshtalk/core/utils/logger.dart';
import 'package:meshtalk/database/app_database.dart';
import 'package:meshtalk/features/identity/domain/user_identity.dart';

class SyncService {
  final AppDatabase _db;
  final String _baseUrl;

  SyncService(this._db, {String? baseUrl})
      : _baseUrl = baseUrl ?? 'http://10.0.2.2:4000/api';

  Future<bool> syncAll(UserIdentity identity) async {
    log.i('Starting background sync with server: $_baseUrl', tag: 'SYNC');
    bool success = true;

    try {
      // 1. Sync Channels
      final channels = await _db.select(_db.channelsTable).get();
      if (channels.isNotEmpty) {
        final channelPayload = channels
            .map((c) => {
                  'id': c.id,
                  'name': c.name,
                  'colorValue': c.colorValue,
                })
            .toList();

        final res = await http.post(
          Uri.parse('$_baseUrl/sync/channels'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'deviceId': identity.deviceId,
            'channels': channelPayload,
          }),
        );
        log.i('Channel sync response: ${res.statusCode}', tag: 'SYNC');
      }

      // 2. Sync Messages (Decrypted Audit Log)
      final messages = await _db.select(_db.messagesTable).get();
      if (messages.isNotEmpty) {
        final messagePayload = messages
            .map((m) => {
                  'id': m.id,
                  'channelId': m.channelId,
                  'senderId': m.senderId,
                  'senderName': m.senderName,
                  'content': m.payload,
                  'timestamp': m.timestamp.toIso8601String(),
                  'hopCount': m.hopCount,
                  'isRelayed': m.isRelayed,
                })
            .toList();

        final res = await http.post(
          Uri.parse('$_baseUrl/sync/messages'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'deviceId': identity.deviceId,
            'displayName': identity.displayName,
            'messages': messagePayload,
          }),
        );
        log.i('Message sync response: ${res.statusCode}', tag: 'SYNC');
      }

      // 3. Sync Peer Logs
      final peers = await _db.select(_db.peersTable).get();
      if (peers.isNotEmpty) {
        final peerPayload = peers
            .map((p) => {
                  'deviceId': p.deviceId,
                  'displayName': p.displayName,
                  'lastSeen': p.lastSeen.toIso8601String(),
                  'rssi': p.rssi,
                  'isConnected': p.isConnected,
                })
            .toList();

        final res = await http.post(
          Uri.parse('$_baseUrl/sync/peers'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'reporterId': identity.deviceId,
            'peers': peerPayload,
          }),
        );
        log.i('Peer sync response: ${res.statusCode}', tag: 'SYNC');
      }

      return success;
    } catch (e) {
      log.e('Sync failed (offline or server unreachable): $e', tag: 'SYNC');
      return false;
    }
  }
}
