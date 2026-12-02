import 'package:desafio/core/formatters/brl_currency.dart';
import 'package:flutter_test/flutter_test.dart';

// Substitui o teste do contador gerado pelo `flutter create`.
// Os testes da aplicação estão em test/core e test/features.
void main() {
  test('smoke: formatação em Real', () {
    expect(BrlCurrency.format(100), r'R$ 1,00');
  });
}
