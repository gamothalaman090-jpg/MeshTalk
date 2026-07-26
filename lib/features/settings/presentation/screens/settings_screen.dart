import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meshtalk/core/constants/app_constants.dart';
import 'package:meshtalk/design/theme.dart';
import 'package:meshtalk/features/identity/providers/identity_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _nameController = TextEditingController();
  bool _isEditing = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final identityAsync = ref.watch(identityNotifierProvider);

    return Scaffold(
      body: SafeArea(
        child: identityAsync.when(
          data: (identity) {
            if (identity == null) {
              return const Center(child: Text('Identity not initialized'));
            }

            if (!_isEditing && _nameController.text != identity.displayName) {
              _nameController.text = identity.displayName;
            }

            return ListView(
              padding: const EdgeInsets.all(MeshTokens.sp4),
              children: [
                const Text(
                  'NODE CONFIGURATION',
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: MeshTokens.ink3,
                  ),
                ),
                const SizedBox(height: MeshTokens.sp3),

                // Callsign Card
                Container(
                  padding: const EdgeInsets.all(MeshTokens.sp4),
                  decoration: BoxDecoration(
                    color: MeshTokens.paper1,
                    borderRadius: BorderRadius.circular(MeshTokens.radiusLg),
                    border: Border.all(color: MeshTokens.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CALLSIGN (DISPLAY NAME)',
                        style: TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: MeshTokens.ink3,
                        ),
                      ),
                      const SizedBox(height: MeshTokens.sp2),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _nameController,
                              enabled: _isEditing,
                              style: const TextStyle(
                                fontFamily: 'Space Grotesk',
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: MeshTokens.ink,
                              ),
                              decoration: const InputDecoration(
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              ),
                            ),
                          ),
                          const SizedBox(width: MeshTokens.sp2),
                          IconButton(
                            icon: Icon(_isEditing ? Icons.check : Icons.edit, color: MeshTokens.accent),
                            onPressed: () async {
                              if (_isEditing) {
                                await ref
                                    .read(identityNotifierProvider.notifier)
                                    .updateName(_nameController.text);
                              }
                              setState(() => _isEditing = !_isEditing);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: MeshTokens.sp4),

                // Device ID Card
                Container(
                  padding: const EdgeInsets.all(MeshTokens.sp4),
                  decoration: BoxDecoration(
                    color: MeshTokens.paper1,
                    borderRadius: BorderRadius.circular(MeshTokens.radiusLg),
                    border: Border.all(color: MeshTokens.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PERMANENT NODE UUID',
                        style: TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: MeshTokens.ink3,
                        ),
                      ),
                      const SizedBox(height: MeshTokens.sp2),
                      SelectableText(
                        identity.deviceId,
                        style: const TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 13,
                          color: MeshTokens.accent,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: MeshTokens.sp6),

                const Text(
                  'PROTOCOL PARAMETERS',
                  style: TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: MeshTokens.ink3,
                  ),
                ),
                const SizedBox(height: MeshTokens.sp3),

                _SettingRow(
                  label: 'Mesh Hop Limit (TTL)',
                  value: '${AppConstants.meshTtl} Hops',
                ),
                const SizedBox(height: MeshTokens.sp2),
                const _SettingRow(
                  label: 'Encryption Standard',
                  value: 'AES-256-GCM',
                ),
                const SizedBox(height: MeshTokens.sp2),
                const _SettingRow(
                  label: 'Key Derivation',
                  value: 'PBKDF2-SHA256 (100k iter)',
                ),
                const SizedBox(height: MeshTokens.sp2),
                const _SettingRow(
                  label: 'Transport Layers',
                  value: 'BLE + Wi-Fi Direct',
                ),
                const SizedBox(height: MeshTokens.sp2),
                const _SettingRow(
                  label: 'App Version',
                  value: AppConstants.appVersion,
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text('Error: $err')),
        ),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: MeshTokens.sp4, vertical: MeshTokens.sp3),
      decoration: BoxDecoration(
        color: MeshTokens.paper1,
        borderRadius: BorderRadius.circular(MeshTokens.radiusMd),
        border: Border.all(color: MeshTokens.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: MeshTokens.ink2),
          ),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: MeshTokens.ink,
            ),
          ),
        ],
      ),
    );
  }
}
