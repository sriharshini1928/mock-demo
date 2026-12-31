import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Salted SHA-256 password hasher for offline local accounts.
///
/// Stored format: `sha256$<saltBase64>$<digestHex>`.
abstract final class PasswordHasher {
  static const String _scheme = 'sha256';
  static const int _saltBytes = 16;

  /// Generates a cryptographically secure salt and returns a salted SHA-256 hash.
  static String hash(String password, {String? salt}) {
    final effectiveSalt = salt ?? _generateSalt();
    final digest = _computeDigest(password, effectiveSalt);
    return '$_scheme\$$effectiveSalt\$$digest';
  }

  /// Verifies [password] against [storedHash] using constant-time comparison.
  static bool verify(String password, String storedHash) {
    final parts = storedHash.split(r'$');
    if (parts.length != 3 || parts[0] != _scheme) {
      return false;
    }
    final salt = parts[1];
    final expectedDigest = parts[2];
    if (salt.isEmpty || expectedDigest.isEmpty) {
      return false;
    }
    final candidateDigest = _computeDigest(password, salt);
    return _constantTimeEquals(candidateDigest, expectedDigest);
  }

  static String _generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(_saltBytes, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String _computeDigest(String password, String salt) {
    final payload = utf8.encode('$salt:$password');
    return sha256.convert(payload).toString();
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
