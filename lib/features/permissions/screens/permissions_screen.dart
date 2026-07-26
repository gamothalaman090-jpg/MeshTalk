import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:meshtalk/design/theme.dart';
import 'package:meshtalk/shared/router/app_router.dart';
import 'package:meshtalk/features/permissions/permissions_notifier.dart';

class PermissionsScreen extends ConsumerWidget {
  const PermissionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permissionsAsync = ref.watch(permissionsNotifierProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(MeshTokens.sp6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              const Icon(
                Icons.security_outlined,
                size: 48,
                color: MeshTokens.accent,
              ),
              const SizedBox(height: MeshTokens.sp4),
              const Text(
                'PERMISSIONS REQUIRED',
                style: TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: MeshTokens.ink,
                ),
              ),
              const SizedBox(height: MeshTokens.sp2),
              const Text(
                'MeshTalk requires Bluetooth & Location access to discover nearby devices and form offline mesh networks.',
                style: TextStyle(fontSize: 14, color: MeshTokens.ink2, height: 1.5),
              ),
              const SizedBox(height: MeshTokens.sp6),
              permissionsAsync.when(
                data: (state) => Column(
                  children: [
                    _PermissionTile(
                      title: 'Bluetooth Scan & Connect',
                      subtitle: 'Discover and connect to nearby peers',
                      isGranted: state.bluetoothGranted,
                    ),
                    const SizedBox(height: MeshTokens.sp3),
                    _PermissionTile(
                      title: 'Location (Fine)',
                      subtitle: 'Required by Android for BLE scanning',
                      isGranted: state.locationGranted,
                    ),
                    const SizedBox(height: MeshTokens.sp3),
                    _PermissionTile(
                      title: 'Nearby Devices (Wi-Fi)',
                      subtitle: 'Wi-Fi Direct peer connections',
                      isGranted: state.nearbyGranted,
                    ),
                  ],
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Text('Error: $err', style: const TextStyle(color: MeshTokens.error)),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () async {
                    await ref.read(permissionsNotifierProvider.notifier).requestAll();
                    final updated = ref.read(permissionsNotifierProvider).valueOrNull;
                    if (updated?.allGranted == true && context.mounted) {
                      context.go(AppRoutes.peers);
                    }
                  },
                  child: const Text('GRANT PERMISSIONS'),
                ),
              ),
              const SizedBox(height: MeshTokens.sp3),
              Center(
                child: TextButton(
                  onPressed: () => context.go(AppRoutes.peers),
                  child: const Text(
                    'SKIP FOR NOW',
                    style: TextStyle(color: MeshTokens.ink3, fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    required this.title,
    required this.subtitle,
    required this.isGranted,
  });

  final String title;
  final String subtitle;
  final bool isGranted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(MeshTokens.sp4),
      decoration: BoxDecoration(
        color: MeshTokens.paper1,
        borderRadius: BorderRadius.circular(MeshTokens.radiusMd),
        border: Border.all(
          color: isGranted ? MeshTokens.success.withValues(alpha: 0.3) : MeshTokens.border,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isGranted ? Icons.check_circle : Icons.circle_outlined,
            color: isGranted ? MeshTokens.success : MeshTokens.ink3,
          ),
          const SizedBox(width: MeshTokens.sp3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: MeshTokens.ink,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12, color: MeshTokens.ink3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
