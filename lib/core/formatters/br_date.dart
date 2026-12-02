import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Datas no padrão brasileiro dd/MM/yyyy.
abstract final class BrDate {
  static const String pattern = 'dd/MM/yyyy';
  static const String hint = 'dd/mm/aaaa';

  static final DateFormat _display = DateFormat(pattern, 'pt_BR');
  static final RegExp _regex = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$');

  static String format(DateTime date) => _display.format(date);

  /// Converte "dd/MM/yyyy" em DateTime. Retorna `null` para textos fora do
  /// padrão ou datas inexistentes (ex.: 31/02/2025).
  static DateTime? tryParse(String text) {
    final match = _regex.firstMatch(text.trim());
    if (match == null) return null;
    final day = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final year = int.parse(match.group(3)!);
    final date = DateTime(year, month, day);
    final isSameDate =
        date.year == year && date.month == month && date.day == day;
    return isSameDate ? date : null;
  }

  /// Formato usado na persistência (yyyy-MM-dd), independente de locale.
  static String toIso(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static DateTime fromIso(String iso) {
    final parts = iso.split('-').map(int.parse).toList();
    return DateTime(parts[0], parts[1], parts[2]);
  }
}

/// Máscara dd/mm/aaaa: insere as barras automaticamente enquanto digita.
class DateInputFormatter extends TextInputFormatter {
  const DateInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > 8) digits = digits.substring(0, 8);

    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 2 || i == 4) buffer.write('/');
      buffer.write(digits[i]);
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
