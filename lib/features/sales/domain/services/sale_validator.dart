import '../../../../core/validators/validators.dart';
import '../entities/sale.dart';

/// Regras de negócio de uma venda, independentes da UI.
class SaleValidator {
  const SaleValidator();

  /// Retorna a primeira mensagem de erro encontrada, ou `null` se válida.
  String? validate(Sale sale, {bool requirePayment = true}) {
    return Validators.required(sale.clientName, field: 'Nome do cliente') ??
        Validators.required(sale.product, field: 'Produto') ??
        (sale.quantity < 1 ? 'A quantidade deve ser maior que zero' : null) ??
        (sale.amountInCents < 0 ? 'O valor não pode ser negativo' : null) ??
        (requirePayment && sale.paymentMethod == null
            ? 'Selecione a forma de pagamento'
            : null);
  }
}
