import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../identity/providers/identity_provider.dart';
import '../data/mesh_repository.dart';
import '../domain/mesh_message.dart';
import '../domain/peer.dart';

part 'mesh_provider.g.dart';

@riverpod
MeshRepository meshRepository(Ref ref) {
  final repo = NearbyMeshRepository();
  ref.onDispose(() {
    repo.stopMesh();
  });
  return repo;
}

@riverpod
Stream<List<Peer>> discoveredPeers(Ref ref) {
  final repo = ref.watch(meshRepositoryProvider);
  return repo.discoveredPeers;
}

@riverpod
Stream<MeshMessage> incomingMeshMessages(Ref ref) {
  final repo = ref.watch(meshRepositoryProvider);
  return repo.incomingMessages;
}

@riverpod
class MeshInitializer extends _$MeshInitializer {
  @override
  Future<bool> build() async {
    final identity = await ref.watch(identityNotifierProvider.future);
    if (identity != null) {
      final repo = ref.read(meshRepositoryProvider);
      await repo.startMesh(identity.deviceId, identity.displayName);
      return true;
    }
    return false;
  }
}
