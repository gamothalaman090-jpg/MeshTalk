import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../design/theme.dart';
import '../../mesh/domain/peer.dart';
import '../../mesh/providers/mesh_provider.dart';

class PeersScreen extends ConsumerWidget {
  const PeersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Ensure mesh is initialized
    ref.watch(meshInitializerProvider);
    final peersAsync = ref.watch(discoveredPeersProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Radar visualizer header
            const _RadarVisualizer(),
            const Divider(color: MeshTokens.border),

            // Peer list header
            Padding(
              padding: const EdgeInsets.all(MeshTokens.sp4),
              child: Row(
                children: [
                  const Text(
                    'DISCOVERED PEERS',
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: MeshTokens.ink3,
                    ),
                  ),
                  const Spacer(),
                  peersAsync.when(
                    data: (peers) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: MeshTokens.paper2,
                        borderRadius: BorderRadius.circular(MeshTokens.radiusFull),
                        border: Border.all(color: MeshTokens.border),
                      ),
                      child: Text(
                        '${peers.length} ACTIVE',
                        style: const TextStyle(
                          fontFamily: 'Space Grotesk',
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: MeshTokens.accent,
                        ),
                      ),
                    ),
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),

            // Peer list body
            Expanded(
              child: peersAsync.when(
                data: (peers) {
                  if (peers.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(MeshTokens.sp6),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.wifi_tethering_off, size: 40, color: MeshTokens.ink3),
                            SizedBox(height: MeshTokens.sp3),
                            Text(
                              'Scanning for nearby mesh nodes...',
                              style: TextStyle(color: MeshTokens.ink2, fontSize: 14),
                            ),
                            SizedBox(height: MeshTokens.sp1),
                            Text(
                              'Keep Bluetooth & Wi-Fi enabled on nearby devices running MeshTalk.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: MeshTokens.ink3, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: MeshTokens.sp4),
                    itemCount: peers.length,
                    separatorBuilder: (_, __) => const SizedBox(height: MeshTokens.sp2),
                    itemBuilder: (context, index) {
                      final peer = peers[index];
                      return _PeerCard(peer: peer);
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Center(
                  child: Text('Failed to load peers: $err', style: const TextStyle(color: MeshTokens.error)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RadarVisualizer extends StatefulWidget {
  const _RadarVisualizer();

  @override
  State<_RadarVisualizer> createState() => _RadarVisualizerState();
}

class _RadarVisualizerState extends State<_RadarVisualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      width: double.infinity,
      color: MeshTokens.paper,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _RadarPainter(progress: _controller.value),
          );
        },
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  final double progress;

  _RadarPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.height * 0.42;

    final gridPaint = Paint()
      ..color = MeshTokens.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Draw concentric circles
    for (int i = 1; i <= 3; i++) {
      canvas.drawCircle(center, maxRadius * (i / 3), gridPaint);
    }

    // Draw crosshair
    canvas.drawLine(Offset(center.dx - maxRadius, center.dy), Offset(center.dx + maxRadius, center.dy), gridPaint);
    canvas.drawLine(Offset(center.dx, center.dy - maxRadius), Offset(center.dx, center.dy + maxRadius), gridPaint);

    // Draw expanding radar wave
    final waveRadius = maxRadius * progress;
    final waveOpacity = (1.0 - progress).clamp(0.0, 1.0);

    final wavePaint = Paint()
      ..color = MeshTokens.accent.withValues(alpha: waveOpacity * 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawCircle(center, waveRadius, wavePaint);

    // Draw center beacon node
    final centerPaint = Paint()
      ..color = MeshTokens.accent
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 5, centerPaint);
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) => oldDelegate.progress != progress;
}

class _PeerCard extends StatelessWidget {
  const _PeerCard({required this.peer});

  final Peer peer;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(MeshTokens.sp3),
      decoration: BoxDecoration(
        color: MeshTokens.paper1,
        borderRadius: BorderRadius.circular(MeshTokens.radiusMd),
        border: Border.all(
          color: peer.isConnected ? MeshTokens.accent.withValues(alpha: 0.3) : MeshTokens.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: MeshTokens.paper2,
              shape: BoxShape.circle,
              border: Border.all(
                color: peer.isConnected ? MeshTokens.accent : MeshTokens.border,
              ),
            ),
            child: Center(
              child: Text(
                peer.displayName.isNotEmpty ? peer.displayName[0].toUpperCase() : '?',
                style: const TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontWeight: FontWeight.w700,
                  color: MeshTokens.accent,
                ),
              ),
            ),
          ),
          const SizedBox(width: MeshTokens.sp3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  peer.displayName,
                  style: const TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: MeshTokens.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'ID: ${peer.deviceId.substring(0, 8)}...',
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 11,
                    color: MeshTokens.ink3,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: peer.isConnected ? MeshTokens.success.withValues(alpha: 0.15) : MeshTokens.paper2,
              borderRadius: BorderRadius.circular(MeshTokens.radiusSm),
            ),
            child: Text(
              peer.isConnected ? 'CONNECTED' : 'IN MESH RANGE',
              style: TextStyle(
                fontFamily: 'Space Grotesk',
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: peer.isConnected ? MeshTokens.success : MeshTokens.ink3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
