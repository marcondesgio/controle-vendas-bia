import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Formatação de valores em Real (R$ 1.234,56).
///
/// Os valores trafegam em centavos (int) para evitar erros de arredondamento
/// de ponto flutuante em somas financeiras.
abstract final class BrlCurrency {
  static final NumberFormat _format = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: r'R$',
    decimalDigits: 2,
  );

  /// Máximo aceito no campo: R$ 999.999.999,99
  static const int maxDigits = 11;

  static String format(int cents) =>
      // O intl usa espaço não separável depois do símbolo; trocamos por um
      // espaço comum para facilitar cópia, testes e leitura.
      _format.format(cents / 100).replaceAll(' ', ' ');

  /// Converte qualquer texto ("R$ 1.234,56", "1234,56") em centavos,
  /// considerando apenas os dígitos.
  static int parseToCents(String text) {
    final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return 0;
    final limited =
        digits.length > maxDigits ? digits.substring(digits.length - maxDigits) : digits;
    return int.parse(limited);
  }
}

/// Máscara de moeda para TextField: cada dígito digitado entra pela direita,
/// como numa maquininha (1 → R$ 0,01 → R$ 0,12 → R$ 1,23).
class CurrencyInputFormatter extends TextInputFormatter {
  const CurrencyInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return TextEditingValue.empty;
    if (digits.length > BrlCurrency.maxDigits) {
      digits = digits.substring(0, BrlCurrency.maxDigits);
    }
    final text = BrlCurrency.format(int.parse(digits));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
