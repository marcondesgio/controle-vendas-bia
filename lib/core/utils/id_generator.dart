import 'dart:math';

/// Abstração para geração de identificadores (DIP): permite trocar por UUID
/// ou pelo id vindo de um back-end sem tocar nos repositórios.
abstract interface class IdGenerator {
  String next();
}

class TimestampIdGenerator implements IdGenerator {
  TimestampIdGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  @override
  String next() {
    final timestamp = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final suffix = _random.nextInt(0x3FFFFFFF).toRadixString(36).padLeft(7, '0');
    return '$timestamp-$suffix';
  }
}
