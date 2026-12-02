/// Normaliza texto para busca: minúsculas e sem acentos
/// ("Letícia" encontra "leticia").
abstract final class TextNormalizer {
  static const String _from = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
  static const String _to = 'aaaaaeeeeiiiiooooouuuucn';

  static String normalize(String input) {
    final lower = input.toLowerCase();
    final buffer = StringBuffer();
    for (final char in lower.split('')) {
      final index = _from.indexOf(char);
      buffer.write(index >= 0 ? _to[index] : char);
    }
    return buffer.toString();
  }
}
