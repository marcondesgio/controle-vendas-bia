import 'package:desafio/core/formatters/br_date.dart';
import 'package:desafio/core/formatters/brl_currency.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

TextEditingValue _type(TextInputFormatter formatter, String text) =>
    formatter.formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: text));

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  group('BrlCurrency', () {
    test('formata centavos no padrão Real', () {
      expect(BrlCurrency.format(0), r'R$ 0,00');
      expect(BrlCurrency.format(4500), r'R$ 45,00');
      expect(BrlCurrency.format(123456), r'R$ 1.234,56');
    });

    test('converte texto formatado em centavos', () {
      expect(BrlCurrency.parseToCents(r'R$ 1.234,56'), 123456);
      expect(BrlCurrency.parseToCents(''), 0);
    });

    test('máscara preenche da direita para a esquerda', () {
      const formatter = CurrencyInputFormatter();
      expect(_type(formatter, '1').text, r'R$ 0,01');
      expect(_type(formatter, '123').text, r'R$ 1,23');
      expect(_type(formatter, '15000').text, r'R$ 150,00');
    });
  });

  group('BrDate', () {
    test('formata em dd/MM/yyyy', () {
      expect(BrDate.format(DateTime(2025, 2, 9)), '09/02/2025');
    });

    test('aceita apenas datas válidas no padrão', () {
      expect(BrDate.tryParse('09/02/2025'), DateTime(2025, 2, 9));
      expect(BrDate.tryParse('31/02/2025'), isNull);
      expect(BrDate.tryParse('2025-02-09'), isNull);
      expect(BrDate.tryParse('9/2/2025'), isNull);
    });

    test('converte de/para ISO usado na persistência', () {
      final date = DateTime(2025, 3, 5);
      expect(BrDate.toIso(date), '2025-03-05');
      expect(BrDate.fromIso('2025-03-05'), date);
    });

    test('máscara insere as barras', () {
      const formatter = DateInputFormatter();
      expect(_type(formatter, '0902').text, '09/02');
      expect(_type(formatter, '09022025').text, '09/02/2025');
      expect(_type(formatter, '0902202599').text, '09/02/2025');
    });
  });
}
