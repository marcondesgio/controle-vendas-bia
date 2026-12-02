import 'order_status.dart';
import 'payment_method.dart';

/// Venda (uma linha da aba "Pedidos" da planilha).
class Sale {
  const Sale({
    required this.id,
    required this.clientName,
    required this.product,
    required this.quantity,
    required this.amountInCents,
    required this.status,
    required this.date,
    this.paymentMethod,
    this.notes = '',
  });

  final String id;
  final String clientName;
  final String product;
  final int quantity;

  /// Valor total do pedido, em centavos.
  final int amountInCents;
  final OrderStatus status;
  final DateTime date;

  /// Pode ser nulo em pedidos antigos da planilha sem forma de pagamento.
  final PaymentMethod? paymentMethod;
  final String notes;

  Sale copyWith({
    String? id,
    String? clientName,
    String? product,
    int? quantity,
    int? amountInCents,
    OrderStatus? status,
    DateTime? date,
    PaymentMethod? paymentMethod,
    String? notes,
  }) {
    return Sale(
      id: id ?? this.id,
      clientName: clientName ?? this.clientName,
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      amountInCents: amountInCents ?? this.amountInCents,
      status: status ?? this.status,
      date: date ?? this.date,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      notes: notes ?? this.notes,
    );
  }
}
