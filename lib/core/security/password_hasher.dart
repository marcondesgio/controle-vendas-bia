import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Estratégia de hash de senha (Strategy). A implementação pode ser trocada
/// (ex.: bcrypt/argon2 em um back-end) sem alterar o repositório.
abstract interface class PasswordHasher {
  String generateSalt();
  String hash(String password, String salt);
  bool verify({
    required String password,
    required String salt,
    required String expectedHash,
  });
}

/// SHA-256 com salt aleatório e múltiplas iterações (key stretching).
class Sha256PasswordHasher implements PasswordHasher {
  Sha256PasswordHasher({Random? random, this.iterations = 10000})
      : _random = random ?? Random.secure();

  final Random _random;
  final int iterations;

  @override
  String generateSalt() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  @override
  String hash(String password, String salt) {
    var digest = sha256.convert(utf8.encode('$salt:$password'));
    for (var i = 0; i < iterations; i++) {
      digest = sha256.convert(digest.bytes);
    }
    return digest.toString();
  }

  @override
  bool verify({
    required String password,
    required String salt,
    required String expectedHash,
  }) {
    final actual = hash(password, salt);
    return _constantTimeEquals(actual, expectedHash);
  }

  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
