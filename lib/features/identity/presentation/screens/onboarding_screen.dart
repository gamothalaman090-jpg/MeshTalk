import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../design/theme.dart';
import '../../../../shared/router/app_router.dart';
import '../../providers/identity_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await ref
          .read(identityNotifierProvider.notifier)
          .registerUser(_nameController.text);
      if (mounted) {
        context.go(AppRoutes.permissions);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(MeshTokens.sp6),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(MeshTokens.sp3),
                  decoration: BoxDecoration(
                    color: MeshTokens.paper2,
                    borderRadius: BorderRadius.circular(MeshTokens.radiusMd),
                    border: Border.all(color: MeshTokens.border),
                  ),
                  child: const Icon(
                    Icons.bluetooth_audio,
                    color: MeshTokens.accent,
                    size: 40,
                  ),
                ),
                const SizedBox(height: MeshTokens.sp6),
                const Text(
                  'WELCOME TO MESHTALK',
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: MeshTokens.ink,
                  ),
                ),
                const SizedBox(height: MeshTokens.sp2),
                const Text(
                  'Offline-first peer-to-peer mesh messaging. Communicate via Bluetooth & Wi-Fi Direct without cellular or internet connectivity.',
                  style: TextStyle(
                    fontSize: 14,
                    color: MeshTokens.ink2,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: MeshTokens.sp8),
                const Text(
                  'CHOOSE CALLSIGN',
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
                  maxLength: 24,
                  style: const TextStyle(color: MeshTokens.ink),
                  decoration: const InputDecoration(
                    hintText: 'e.g. Operator Alpha',
                    counterText: '',
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Callsign is required';
                    }
                    if (val.trim().length < 2) {
                      return 'At least 2 characters';
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) => _submit(),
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
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: MeshTokens.paper,
                            ),
                          )
                        : const Text('ENTER THE MESH'),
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
