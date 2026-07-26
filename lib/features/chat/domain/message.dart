import 'package:equatable/equatable.dart';

class Message extends Equatable {
  const Message({
    required this.id,
    required this.channelId,
    required this.senderId,
    required this.senderName,
    required this.content,
    required this.timestamp,
    this.hopCount = 0,
    this.isRelayed = false,
    this.isOutgoing = false,
  });

  final String id;
  final String channelId;
  final String senderId;
  final String senderName;
  final String content;
  final DateTime timestamp;
  final int hopCount;
  final bool isRelayed;
  final bool isOutgoing;

  @override
  List<Object?> get props => [
        id,
        channelId,
        senderId,
        senderName,
        content,
        timestamp,
        hopCount,
        isRelayed,
        isOutgoing
      ];
}
