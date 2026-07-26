import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_constants.dart';
import '../domain/user_identity.dart';

class IdentityRepository {
  final SharedPreferences _prefs;
  static const String _key = 'user_identity_v1';

  IdentityRepository(this._prefs);

  Future<UserIdentity?> getIdentity() async {
    final raw = _prefs.getString(_key);
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return UserIdentity.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Future<UserIdentity> createIdentity(String displayName) async {
    final identity = UserIdentity(
      deviceId: const Uuid().v4(),
      displayName: displayName.trim(),
      createdAt: DateTime.now(),
    );
    await _save(identity);
    return identity;
  }

  Future<UserIdentity> updateDisplayName(String newName) async {
    final current = await getIdentity();
    if (current == null) {
      return createIdentity(newName);
    }
    final updated = current.copyWith(displayName: newName.trim());
    await _save(updated);
    return updated;
  }

  Future<void> _save(UserIdentity identity) async {
    await _prefs.setString(_key, jsonEncode(identity.toJson()));
  }
}
