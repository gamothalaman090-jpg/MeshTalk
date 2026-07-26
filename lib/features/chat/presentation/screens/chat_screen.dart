import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../design/theme.dart';
import '../../channels/providers/channel_provider.dart';
import '../providers/chat_provider.dart';
import 'chat_bubble.dart';
import 'message_input.dart';

class ChatScreen extends ConsumerWidget {
  const ChatScreen({required this.channelId, super.key});

  final String channelId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Ensure chat controller is listening for mesh messages
    ref.watch(chatControllerProvider);

    final messagesAsync = ref.watch(channelMessagesProvider(channelId));
    final channelAsync = ref.watch(channelsStreamProvider);

    final channel = channelAsync.asData?.value.firstWhere(
      (c) => c.id == channelId,
      orElse: () => throw Exception('Channel not found'),
    );

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '# ${channel?.name ?? "Room"}',
              style: const TextStyle(
                fontFamily: 'Space Grotesk',
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Row(
              children: [
                Icon(Icons.lock_outline, size: 10, color: MeshTokens.success),
                SizedBox(width: 4),
                Text(
                  'AES-256 ENCRYPTED',
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: MeshTokens.success,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              data: (messages) {
                if (messages.isEmpty) {
                  return const Center(
                    child: Text(
                      'No messages in this channel yet.\nStart transmitting to nearby mesh peers!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: MeshTokens.ink3, fontSize: 13, height: 1.5),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(MeshTokens.sp4),
                  reverse: false,
                  itemCount: messages.length,
                  separatorBuilder: (_, __) => const SizedBox(height: MeshTokens.sp3),
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    return ChatBubble(message: msg);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Text('Error: $err', style: const TextStyle(color: MeshTokens.error)),
              ),
            ),
          ),
          MessageInput(
            onSend: (text) {
              ref.read(chatControllerProvider.notifier).sendMessage(
                    channelId: channelId,
                    content: text,
                  );
            },
          ),
        ],
      ),
    );
  }
}
