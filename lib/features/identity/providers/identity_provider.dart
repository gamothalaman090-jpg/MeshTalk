import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/identity_repository.dart';
import '../domain/user_identity.dart';

part 'identity_provider.g.dart';

@riverpod
Future<SharedPreferences> sharedPreferences(Ref ref) async {
  return SharedPreferences.getInstance();
}

@riverpod
Future<IdentityRepository> identityRepository(Ref ref) async {
  final prefs = await ref.watch(sharedPreferencesProvider.future);
  return IdentityRepository(prefs);
}

@riverpod
class IdentityNotifier extends _$IdentityNotifier {
  @override
  Future<UserIdentity?> build() async {
    final repo = await ref.watch(identityRepositoryProvider.future);
    return repo.getIdentity();
  }

  Future<void> registerUser(String displayName) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = await ref.read(identityRepositoryProvider.future);
      return repo.createIdentity(displayName);
    });
  }

  Future<void> updateName(String newName) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = await ref.read(identityRepositoryProvider.future);
      return repo.updateDisplayName(newName);
    });
  }
}
