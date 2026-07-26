import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:meshtalk/features/channels/providers/channel_provider.dart';
import 'package:meshtalk/features/identity/providers/identity_provider.dart';
import 'sync_service.dart';

part 'sync_provider.g.dart';

@riverpod
SyncService syncService(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  return SyncService(db);
}

@riverpod
class AutoSyncNotifier extends _$AutoSyncNotifier {
  @override
  Future<void> build() async {
    Connectivity().onConnectivityChanged.listen((results) async {
      final isOnline = results.any((r) => r != ConnectivityResult.none);
      if (isOnline) {
        await triggerSync();
      }
    });

    final initialStatus = await Connectivity().checkConnectivity();
    if (initialStatus.any((r) => r != ConnectivityResult.none)) {
      await triggerSync();
    }
  }

  Future<bool> triggerSync() async {
    final identity = await ref.read(identityNotifierProvider.future);
    if (identity == null) return false;

    final service = ref.read(syncServiceProvider);
    return service.syncAll(identity);
  }
}
