import 'package:flutter/material.dart';
import '../../../design/theme.dart';

class MessageInput extends StatefulWidget {
  const MessageInput({required this.onSend, super.key});

  final ValueChanged<String> onSend;

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  final _controller = TextEditingController();

  void _handleSend() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      widget.onSend(text);
      _controller.clear();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(MeshTokens.sp3),
      decoration: const BoxDecoration(
        color: MeshTokens.paper1,
        border: Border(top: BorderSide(color: MeshTokens.border)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _handleSend(),
                style: const TextStyle(color: MeshTokens.ink, fontSize: 14),
                decoration: const InputDecoration(
                  hintText: 'Transmit encrypted message...',
                  contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
              ),
            ),
            const SizedBox(width: MeshTokens.sp2),
            IconButton(
              onPressed: _handleSend,
              icon: const Icon(Icons.send_rounded),
              color: MeshTokens.accent,
            ),
          ],
        ),
      ),
    );
  }
}
