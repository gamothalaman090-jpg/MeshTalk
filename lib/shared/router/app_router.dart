import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:meshtalk/features/identity/presentation/screens/onboarding_screen.dart';
import 'package:meshtalk/features/identity/providers/identity_provider.dart';
import 'package:meshtalk/features/permissions/screens/permissions_screen.dart';
import 'package:meshtalk/features/peers/presentation/screens/peers_screen.dart';
import 'package:meshtalk/features/channels/presentation/screens/channels_screen.dart';
import 'package:meshtalk/features/channels/presentation/screens/create_channel_screen.dart';
import 'package:meshtalk/features/chat/presentation/screens/chat_screen.dart';
import 'package:meshtalk/features/settings/presentation/screens/settings_screen.dart';
import 'package:meshtalk/shared/widgets/shell_scaffold.dart';

part 'app_router.g.dart';

abstract final class AppRoutes {
  static const String onboarding    = '/onboarding';
  static const String permissions   = '/permissions';
  static const String peers         = '/peers';
  static const String channels      = '/channels';
  static const String createChannel = '/channels/create';
  static const String chat          = '/chat/:channelId';
  static const String settings      = '/settings';
}

@riverpod
GoRouter appRouter(Ref ref) {
  final identityAsync = ref.watch(identityNotifierProvider);

  return GoRouter(
    initialLocation: AppRoutes.peers,
    redirect: (context, state) {
      final identity = identityAsync.valueOrNull;
      final onboardingDone = identity != null;

      if (!onboardingDone && state.matchedLocation != AppRoutes.onboarding) {
        return AppRoutes.onboarding;
      }
      if (onboardingDone && state.matchedLocation == AppRoutes.onboarding) {
        return AppRoutes.peers;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.permissions,
        builder: (context, state) => const PermissionsScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => ShellScaffold(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.peers,
            pageBuilder: (context, state) => _noAnim(state, const PeersScreen()),
          ),
          GoRoute(
            path: AppRoutes.channels,
            pageBuilder: (context, state) => _noAnim(state, const ChannelsScreen()),
          ),
          GoRoute(
            path: AppRoutes.settings,
            pageBuilder: (context, state) => _noAnim(state, const SettingsScreen()),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.createChannel,
        builder: (context, state) => const CreateChannelScreen(),
      ),
      GoRoute(
        path: AppRoutes.chat,
        builder: (context, state) => ChatScreen(channelId: state.pathParameters['channelId']!),
      ),
    ],
  );
}

CustomTransitionPage<void> _noAnim(GoRouterState state, Widget child) =>
    CustomTransitionPage(
      key: state.pageKey,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) => child,
    );
