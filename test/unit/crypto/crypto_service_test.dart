import 'package:flutter_test/flutter_test.dart';
import 'package:meshtalk/core/errors/failures.dart';
import 'package:meshtalk/features/crypto/crypto_service.dart';
import 'package:meshtalk/features/crypto/key_derivation.dart';

void main() {
  group('CryptoService Tests', () {
    late CryptoService cryptoService;

    setUp(() {
      cryptoService = CryptoService();
    });

    test('Derived key is deterministic for same channel and passphrase', () {
      final key1 = KeyDerivation.deriveChannelKey('general', 'secret123');
      final key2 = KeyDerivation.deriveChannelKey('general', 'secret123');

      expect(key1, equals(key2));
      expect(key1.length, equals(32)); // 256 bits
    });

    test('Different passphrases produce different keys', () {
      final key1 = KeyDerivation.deriveChannelKey('general', 'secret123');
      final key2 = KeyDerivation.deriveChannelKey('general', 'wrongpass');

      expect(key1, isNot(equals(key2)));
    });

    test('Encrypt and decrypt roundtrip restores original plaintext', () {
      final key = KeyDerivation.deriveChannelKey('rescue', 'storm2024');
      const originalMessage = 'Need assistance at sector 7!';

      final encrypted = cryptoService.encrypt(originalMessage, key);
      expect(encrypted, isNotEmpty);
      expect(encrypted, isNot(equals(originalMessage)));

      final decrypted = cryptoService.decrypt(encrypted, key);
      expect(decrypted, equals(originalMessage));
    });

    test('Decryption with wrong key throws DecryptionFailure', () {
      final correctKey = KeyDerivation.deriveChannelKey('rescue', 'correct_pass');
      final wrongKey = KeyDerivation.deriveChannelKey('rescue', 'wrong_pass');

      final encrypted = cryptoService.encrypt('Secret payload', correctKey);

      expect(
        () => cryptoService.decrypt(encrypted, wrongKey),
        throwsA(isA<DecryptionFailure>()),
      );
    });

    test('Decryption of tampered ciphertext fails', () {
      final key = KeyDerivation.deriveChannelKey('test', 'pass');
      final encrypted = cryptoService.encrypt('Integrity test', key);

      // Corrupt last character
      final corrupted = '${encrypted.substring(0, encrypted.length - 2)}AA';

      expect(
        () => cryptoService.decrypt(corrupted, key),
        throwsA(isA<DecryptionFailure>()),
      );
    });
  });
}
