import 'package:flutter/material.dart';
import '../../../design/theme.dart';
import '../domain/message.dart';

class ChatBubble extends StatelessWidget {
  const ChatBubble({required this.message, super.key});

  final Message message;

  @override
  Widget build(BuildContext context) {
    final isMine = message.isOutgoing;
    final timeStr =
        '${message.timestamp.hour.toString().padLeft(2, '0')}:${message.timestamp.minute.toString().padLeft(2, '0')}';

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: MeshTokens.sp4,
          vertical: MeshTokens.sp3,
        ),
        decoration: BoxDecoration(
          color: isMine ? MeshTokens.accent : MeshTokens.paper2,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(MeshTokens.radiusMd),
            topRight: const Radius.circular(MeshTokens.radiusMd),
            bottomLeft: Radius.circular(isMine ? MeshTokens.radiusMd : 2),
            bottomRight: Radius.circular(isMine ? 2 : MeshTokens.radiusMd),
          ),
          border: Border.all(
            color: isMine ? MeshTokens.accent : MeshTokens.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isMine) ...[
              Text(
                message.senderName,
                style: const TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: MeshTokens.accentDim,
                ),
              ),
              const SizedBox(height: 2),
            ],
            Text(
              message.content,
              style: TextStyle(
                fontSize: 14,
                color: isMine ? MeshTokens.paper : MeshTokens.ink,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (message.isRelayed) ...[
                  Icon(
                    Icons.alt_route_outlined,
                    size: 11,
                    color: isMine ? MeshTokens.paper.withValues(alpha: 0.7) : MeshTokens.warning,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '${message.hopCount} HOPS',
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: isMine ? MeshTokens.paper.withValues(alpha: 0.7) : MeshTokens.warning,
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  timeStr,
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 10,
                    color: isMine ? MeshTokens.paper.withValues(alpha: 0.7) : MeshTokens.ink3,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
