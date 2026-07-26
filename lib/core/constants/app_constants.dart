/// Global app constants — single source of truth.
/// Never read process.env directly; always use this class.
class AppConstants {
  AppConstants._();

  // ── App Identity ─────────────────────────────────────────────────────────
  static const String appName = 'MeshTalk';
  static const String appVersion = '1.0.0';

  // ── Sentry ───────────────────────────────────────────────────────────────
  /// Replace with your Sentry DSN before release.
  static const String sentryDsn = '';
  static const String environment = 'development';

  // ── Mesh Networking ───────────────────────────────────────────────────────
  /// Nearby Connections service ID — must be unique per app.
  static const String nearbyServiceId = 'com.meshtalk.mesh';

  /// Max hop count before message is dropped.
  static const int meshTtl = 7;

  /// Max message payload size in bytes (keep small for BLE).
  static const int maxPayloadBytes = 1024;

  /// Peer discovery timeout in seconds.
  static const int discoveryTimeoutSeconds = 30;

  // ── Crypto ────────────────────────────────────────────────────────────────
  /// PBKDF2 iteration count for channel key derivation.
  static const int pbkdf2Iterations = 100000;

  /// AES-GCM key length in bytes (256-bit).
  static const int aesKeyBytes = 32;

  /// AES-GCM IV length in bytes.
  static const int aesIvBytes = 12;

  /// AES-GCM auth tag length in bytes.
  static const int aesTagBytes = 16;

  // ── Storage ───────────────────────────────────────────────────────────────
  static const String prefsKeyDeviceId = 'meshtalk_device_id';
  static const String prefsKeyDisplayName = 'meshtalk_display_name';
  static const String prefsKeyOnboardingDone = 'meshtalk_onboarding_done';

  // ── Database ──────────────────────────────────────────────────────────────
  static const String dbName = 'meshtalk.db';
  static const int dbVersion = 1;

  // ── UI ────────────────────────────────────────────────────────────────────
  static const Duration animFast = Duration(milliseconds: 150);
  static const Duration animMed = Duration(milliseconds: 300);
  static const Duration animSlow = Duration(milliseconds: 500);
}
