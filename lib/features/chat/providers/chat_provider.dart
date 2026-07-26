import 'dart:typed_data';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import '../../channels/providers/channel_provider.dart';
import '../../crypto/crypto_service.dart';
import '../../crypto/key_derivation.dart';
import '../../identity/providers/identity_provider.dart';
import '../../mesh/domain/mesh_message.dart';
import '../../mesh/providers/mesh_provider.dart';
import '../data/message_repository.dart';
import '../domain/message.dart';

part 'chat_provider.g.dart';

@riverpod
MessageRepository messageRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  return MessageRepository(db);
}

@riverpod
CryptoService cryptoService(Ref ref) {
  return CryptoService();
}

@riverpod
Stream<List<Message>> channelMessages(Ref ref, String channelId) {
  final repo = ref.watch(messageRepositoryProvider);
  return repo.watchMessagesForChannel(channelId);
}

@riverpod
class ChatController extends _$ChatController {
  @override
  void build() {
    // Listen for incoming mesh messages
    ref.listen<AsyncValue<MeshMessage>>(
      incomingMeshMessagesProvider,
      (previous, next) {
        final meshMsg = next.valueOrNull;
        if (meshMsg != null) {
          _handleIncomingMeshMessage(meshMsg);
        }
      },
    );
  }

  Future<void> _handleIncomingMeshMessage(MeshMessage meshMsg) async {
    final channelRepo = ref.read(channelRepositoryProvider);
    final messageRepo = ref.read(messageRepositoryProvider);
    final crypto = ref.read(cryptoServiceProvider);

    final channel = await channelRepo.getChannelById(meshMsg.channelId);
    if (channel == null) return; // Channel not joined / doesn't exist

    try {
      final key = KeyDerivation.deriveChannelKey(channel.name, channel.passphrase);
      final decryptedText = crypto.decrypt(meshMsg.encryptedPayload, key);

      final identity = await ref.read(identityNotifierProvider.future);
      final isMine = identity?.deviceId == meshMsg.senderId;

      final message = Message(
        id: meshMsg.id,
        channelId: meshMsg.channelId,
        senderId: meshMsg.senderId,
        senderName: meshMsg.senderName,
        content: decryptedText,
        timestamp: meshMsg.timestamp,
        hopCount: meshMsg.hopCount,
        isRelayed: meshMsg.hopCount > 0,
        isOutgoing: isMine,
      );

      await messageRepo.saveMessage(message);
    } catch (_) {
      // Failed to decrypt — likely wrong channel key or corrupted message
    }
  }

  Future<void> sendMessage({
    required String channelId,
    required String content,
  }) async {
    if (content.trim().isEmpty) return;

    final identity = await ref.read(identityNotifierProvider.future);
    if (identity == null) return;

    final channelRepo = ref.read(channelRepositoryProvider);
    final messageRepo = ref.read(messageRepositoryProvider);
    final meshRepo = ref.read(meshRepositoryProvider);
    final crypto = ref.read(cryptoServiceProvider);

    final channel = await channelRepo.getChannelById(channelId);
    if (channel == null) return;

    final key = KeyDerivation.deriveChannelKey(channel.name, channel.passphrase);
    final encryptedPayload = crypto.encrypt(content.trim(), key);

    final msgId = const Uuid().v4();
    final now = DateTime.now();

    final meshMsg = MeshMessage(
      id: msgId,
      channelId: channelId,
      senderId: identity.deviceId,
      senderName: identity.displayName,
      encryptedPayload: encryptedPayload,
      timestamp: now,
      hopCount: 0,
      originDeviceId: identity.deviceId,
    );

    // Save local copy
    final localMsg = Message(
      id: msgId,
      channelId: channelId,
      senderId: identity.deviceId,
      senderName: identity.displayName,
      content: content.trim(),
      timestamp: now,
      hopCount: 0,
      isRelayed: false,
      isOutgoing: true,
    );
    await messageRepo.saveMessage(localMsg);

    // Broadcast to mesh
    await meshRepo.broadcastMessage(meshMsg);
  }
}
