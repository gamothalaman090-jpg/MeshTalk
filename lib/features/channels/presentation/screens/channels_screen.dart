import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../design/theme.dart';
import '../../../shared/router/app_router.dart';
import '../../domain/channel.dart';
import '../channel_provider.dart';

class ChannelsScreen extends ConsumerWidget {
  const ChannelsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final channelsAsync = ref.watch(channelsStreamProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(MeshTokens.sp4),
              child: Row(
                children: [
                  const Text(
                    'ENCRYPTED CHANNELS',
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: MeshTokens.ink3,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.add, color: MeshTokens.accent),
                    onPressed: () => context.push(AppRoutes.createChannel),
                    tooltip: 'Join or Create Channel',
                  ),
                ],
              ),
            ),
            const Divider(color: MeshTokens.border),
            Expanded(
              child: channelsAsync.when(
                data: (channels) {
                  if (channels.isEmpty) {
                    return const Center(
                      child: Text('No active channels', style: TextStyle(color: MeshTokens.ink3)),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(MeshTokens.sp4),
                    itemCount: channels.length,
                    separatorBuilder: (_, __) => const SizedBox(height: MeshTokens.sp3),
                    itemBuilder: (context, index) {
                      final ch = channels[index];
                      return _ChannelCard(channel: ch);
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Center(
                  child: Text('Error loading channels: $err', style: const TextStyle(color: MeshTokens.error)),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: MeshTokens.accent,
        foregroundColor: MeshTokens.paper,
        icon: const Icon(Icons.add_comment_outlined),
        label: const Text(
          'NEW ROOM',
          style: TextStyle(fontFamily: 'Space Grotesk', fontWeight: FontWeight.w700),
        ),
        onPressed: () => context.push(AppRoutes.createChannel),
      ),
    );
  }
}

class _ChannelCard extends StatelessWidget {
  const _ChannelCard({required this.channel});

  final Channel channel;

  @override
  Widget build(BuildContext context) {
    final accentColor = Color(channel.colorValue);

    return InkWell(
      onTap: () => context.push('/chat/${channel.id}'),
      borderRadius: BorderRadius.circular(MeshTokens.radiusLg),
      child: Container(
        padding: const EdgeInsets.all(MeshTokens.sp4),
        decoration: BoxDecoration(
          color: MeshTokens.paper1,
          borderRadius: BorderRadius.circular(MeshTokens.radiusLg),
          border: Border.all(color: MeshTokens.border),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(color: accentColor, width: 1.5),
              ),
              child: Center(
                child: Icon(Icons.lock_outline, color: accentColor, size: 20),
              ),
            ),
            const SizedBox(width: MeshTokens.sp4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '# ${channel.name}',
                        style: const TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: MeshTokens.ink,
                        ),
                      ),
                      if (channel.isDefault) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: MeshTokens.paper2,
                            borderRadius: BorderRadius.circular(MeshTokens.radiusSm),
                          ),
                          child: const Text(
                            'PUBLIC',
                            style: TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: MeshTokens.ink3,
                            ),
                          ),
                        ),
                      ]
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'AES-256 Encrypted Channel',
                    style: TextStyle(fontSize: 12, color: MeshTokens.ink3),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: MeshTokens.ink3),
          ],
        ),
      ),
    );
  }
}
