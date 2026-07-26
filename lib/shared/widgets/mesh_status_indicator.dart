import 'package:flutter/material.dart';
import 'package:meshtalk/design/theme.dart';

class MeshStatusIndicator extends StatefulWidget {
  const MeshStatusIndicator({super.key});

  @override
  State<MeshStatusIndicator> createState() => _MeshStatusIndicatorState();
}

class _MeshStatusIndicatorState extends State<MeshStatusIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _opacity = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: MeshTokens.paper2,
        borderRadius: BorderRadius.circular(MeshTokens.radiusFull),
        border: Border.all(color: MeshTokens.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: _opacity,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: MeshTokens.accent,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: MeshTokens.accentGlow,
                    blurRadius: 6,
                    spreadRadius: 2,
                  )
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          const Text(
            'MESH ACTIVE',
            style: TextStyle(
              fontFamily: 'Space Grotesk',
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
              color: MeshTokens.accent,
            ),
          ),
        ],
      ),
    );
  }
}
