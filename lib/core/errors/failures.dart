/// Typed failure hierarchy — maps to repository/service error boundaries.
/// Pattern: throw AppFailure subclass, catch in Notifier, expose as AsyncError.
sealed class AppFailure implements Exception {
  const AppFailure(this.message, {this.cause});
  final String message;
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message${cause != null ? ' | cause: $cause' : ''}';
}

// ── Mesh failures ─────────────────────────────────────────────────────────
final class MeshNotStartedFailure extends AppFailure {
  const MeshNotStartedFailure() : super('Mesh network not started.');
}

final class MeshSendFailure extends AppFailure {
  const MeshSendFailure(super.message, {super.cause});
}

final class PeerDiscoveryFailure extends AppFailure {
  const PeerDiscoveryFailure(super.message, {super.cause});
}

// ── Crypto failures ───────────────────────────────────────────────────────
final class EncryptionFailure extends AppFailure {
  const EncryptionFailure(super.message, {super.cause});
}

final class DecryptionFailure extends AppFailure {
  const DecryptionFailure(super.message, {super.cause});
}

final class KeyDerivationFailure extends AppFailure {
  const KeyDerivationFailure(super.message, {super.cause});
}

// ── Database failures ─────────────────────────────────────────────────────
final class DatabaseReadFailure extends AppFailure {
  const DatabaseReadFailure(super.message, {super.cause});
}

final class DatabaseWriteFailure extends AppFailure {
  const DatabaseWriteFailure(super.message, {super.cause});
}

// ── Identity failures ─────────────────────────────────────────────────────
final class IdentityNotFoundFailure extends AppFailure {
  const IdentityNotFoundFailure() : super('Device identity not initialised.');
}

// ── Permission failures ───────────────────────────────────────────────────
final class PermissionDeniedFailure extends AppFailure {
  const PermissionDeniedFailure(super.message);
}

final class PermissionPermanentlyDeniedFailure extends AppFailure {
  const PermissionPermanentlyDeniedFailure(super.message);
}
