import 'dart:convert';
import 'dart:typed_data';
import 'package:pointycastle/export.dart';
import '../../core/constants/app_constants.dart';

class KeyDerivation {
  KeyDerivation._();

  /// Derives 256-bit AES key from channel name and passphrase using PBKDF2-HMAC-SHA256.
  static Uint8List deriveChannelKey(String channelName, String passphrase) {
    final salt = utf8.encode(channelName.trim().toLowerCase());
    final passphraseBytes = utf8.encode(passphrase);

    final derivator = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64))
      ..init(Pbkdf2Parameters(
        Uint8List.fromList(salt),
        AppConstants.pbkdf2Iterations,
        AppConstants.aesKeyBytes,
      ));

    return derivator.process(Uint8List.fromList(passphraseBytes));
  }
}
