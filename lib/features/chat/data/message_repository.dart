import 'package:drift/drift.dart';
import '../../../database/app_database.dart';
import '../domain/message.dart';

class MessageRepository {
  final AppDatabase _db;

  MessageRepository(this._db);

  Stream<List<Message>> watchMessagesForChannel(String channelId) {
    return (_db.select(_db.messagesTable)
          ..where((t) => t.channelId.equals(channelId))
          ..orderBy([(t) => OrderingTerm(expression: t.timestamp, mode: OrderingMode.asc)]))
        .watch()
        .map((rows) => rows.map(_toDomain).toList());
  }

  Future<void> saveMessage(Message msg) async {
    await _db.into(_db.messagesTable).insertOnConflictUpdate(
          MessagesTableCompanion.insert(
            id: msg.id,
            channelId: msg.channelId,
            senderId: msg.senderId,
            senderName: msg.senderName,
            payload: msg.content,
            timestamp: msg.timestamp,
            hopCount: Value(msg.hopCount),
            isRelayed: Value(msg.isRelayed),
            isOutgoing: Value(msg.isOutgoing),
          ),
        );
  }

  Message _toDomain(MessagesTableData data) => Message(
        id: data.id,
        channelId: data.channelId,
        senderId: data.senderId,
        senderName: data.senderName,
        content: data.payload,
        timestamp: data.timestamp,
        hopCount: data.hopCount,
        isRelayed: data.isRelayed,
        isOutgoing: data.isOutgoing,
      );
}
