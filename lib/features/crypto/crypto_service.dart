import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:pointycastle/export.dart';
import '../../core/constants/app_constants.dart';
import '../../core/errors/failures.dart';

class CryptoService {
  final SecureRandom _random = _initRandom();

  static SecureRandom _initRandom() {
    final secureRandom = SecureRandom('Fortuna');
    final seed = Uint8List(32);
    final random = Random.secure();
    for (var i = 0; i < 32; i++) {
      seed[i] = random.nextInt(256);
    }
    secureRandom.seed(KeyParameter(seed));
    return secureRandom;
  }

  /// Encrypts plaintext string with AES-256-GCM using derived channel key.
  /// Output format: base64(IV[12] + Ciphertext + Tag[16])
  String encrypt(String plaintext, Uint8List key) {
    try {
      final iv = _random.nextBytes(AppConstants.aesIvBytes);
      final cipher = GCMBlockCipher(AESEngine())
        ..init(
          true,
          AEADParameters(
            KeyParameter(key),
            AppConstants.aesTagBytes * 8,
            iv,
            Uint8List(0),
          ),
        );

      final plaintextBytes = utf8.encode(plaintext);
      final cipherText = cipher.process(Uint8List.fromList(plaintextBytes));

      final combined = Uint8List(iv.length + cipherText.length);
      combined.setRange(0, iv.length, iv);
      combined.setRange(iv.length, combined.length, cipherText);

      return base64Encode(combined);
    } catch (e, stack) {
      throw EncryptionFailure('Failed to encrypt message', cause: e);
    }
  }

  /// Decrypts base64 payload back to plaintext string using channel key.
  String decrypt(String base64Payload, Uint8List key) {
    try {
      final combined = base64Decode(base64Payload);
      if (combined.length < AppConstants.aesIvBytes + AppConstants.aesTagBytes) {
        throw const DecryptionFailure('Payload too short');
      }

      final iv = combined.sublist(0, AppConstants.aesIvBytes);
      final cipherText = combined.sublist(AppConstants.aesIvBytes);

      final cipher = GCMBlockCipher(AESEngine())
        ..init(
          false,
          AEADParameters(
            KeyParameter(key),
            AppConstants.aesTagBytes * 8,
            iv,
            Uint8List(0),
          ),
        );

      final decryptedBytes = cipher.process(cipherText);
      return utf8.decode(decryptedBytes);
    } catch (e) {
      if (e is AppFailure) rethrow;
      throw DecryptionFailure('Failed to decrypt payload', cause: e);
    }
  }
}
