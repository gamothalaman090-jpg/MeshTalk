import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../design/theme.dart';
import '../channel_provider.dart';

class CreateChannelScreen extends ConsumerStatefulWidget {
  const CreateChannelScreen({super.key});

  @override
  ConsumerState<CreateChannelScreen> createState() => _CreateChannelScreenState();
}

class _CreateChannelScreenState extends ConsumerState<CreateChannelScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _passphraseController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _passphraseController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final repo = ref.read(channelRepositoryProvider);
      final channel = await repo.createChannel(
        name: _nameController.text,
        passphrase: _passphraseController.text,
      );
      if (mounted) {
        context.pop();
        context.push('/chat/${channel.id}');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'JOIN / CREATE ROOM',
          style: TextStyle(
            fontFamily: 'Space Grotesk',
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(MeshTokens.sp6),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CHANNEL NAME',
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                    color: MeshTokens.ink3,
                  ),
                ),
                const SizedBox(height: MeshTokens.sp2),
                TextFormField(
                  controller: _nameController,
                  autofocus: true,
                  style: const TextStyle(color: MeshTokens.ink),
                  decoration: const InputDecoration(
                    hintText: 'e.g. Squad-Alpha',
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Name is required';
                    return null;
                  },
                ),
                const SizedBox(height: MeshTokens.sp6),
                const Text(
                  'SHARED PASSPHRASE (AES-256 KEY)',
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                    color: MeshTokens.ink3,
                  ),
                ),
                const SizedBox(height: MeshTokens.sp2),
                TextFormField(
                  controller: _passphraseController,
                  obscureText: true,
                  style: const TextStyle(color: MeshTokens.ink),
                  decoration: const InputDecoration(
                    hintText: 'Secret passphrase shared with your squad',
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Passphrase is required';
                    if (val.trim().length < 4) return 'At least 4 characters';
                    return null;
                  },
                ),
                const SizedBox(height: MeshTokens.sp4),
                const Text(
                  'Peers with the same channel name and passphrase will be able to decrypt and participate in this room.',
                  style: TextStyle(fontSize: 12, color: MeshTokens.ink3, height: 1.4),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submit,
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: MeshTokens.paper),
                          )
                        : const Text('JOIN / CREATE'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
