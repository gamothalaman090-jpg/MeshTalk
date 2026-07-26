import 'dart:convert';
import 'package:equatable/equatable.dart';

class MeshMessage extends Equatable {
  const MeshMessage({
    required this.id,
    required this.channelId,
    required this.senderId,
    required this.senderName,
    required this.encryptedPayload,
    required this.timestamp,
    required this.hopCount,
    required this.originDeviceId,
  });

  final String id;
  final String channelId;
  final String senderId;
  final String senderName;
  final String encryptedPayload;
  final DateTime timestamp;
  final int hopCount;
  final String originDeviceId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'channelId': channelId,
        'senderId': senderId,
        'senderName': senderName,
        'encryptedPayload': encryptedPayload,
        'timestamp': timestamp.toIso8601String(),
        'hopCount': hopCount,
        'originDeviceId': originDeviceId,
      };

  factory MeshMessage.fromJson(Map<String, dynamic> json) => MeshMessage(
        id: json['id'] as String,
        channelId: json['channelId'] as String,
        senderId: json['senderId'] as String,
        senderName: json['senderName'] as String,
        encryptedPayload: json['encryptedPayload'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        hopCount: json['hopCount'] as int,
        originDeviceId: json['originDeviceId'] as String,
      );

  String toRawString() => jsonEncode(toJson());

  factory MeshMessage.fromRawString(String raw) =>
      MeshMessage.fromJson(jsonDecode(raw) as Map<String, dynamic>);

  MeshMessage incrementHop() => MeshMessage(
        id: id,
        channelId: channelId,
        senderId: senderId,
        senderName: senderName,
        encryptedPayload: encryptedPayload,
        timestamp: timestamp,
        hopCount: hopCount + 1,
        originDeviceId: originDeviceId,
      );

  @override
  List<Object?> get props => [
        id,
        channelId,
        senderId,
        senderName,
        encryptedPayload,
        timestamp,
        hopCount,
        originDeviceId
      ];
}
