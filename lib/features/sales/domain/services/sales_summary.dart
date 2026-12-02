import '../entities/sale.dart';

/// Indicadores financeiros calculados a partir de uma lista de vendas.
class SalesSummary {
  const SalesSummary({
    required this.orderCount,
    required this.receivedCents,
    required this.awaitingCents,
    required this.lostCents,
  });

  factory SalesSummary.fromSales(Iterable<Sale> sales) {
    var count = 0;
    var received = 0;
    var awaiting = 0;
    var lost = 0;
    for (final sale in sales) {
      count++;
      if (sale.status.isReceived) received += sale.amountInCents;
      if (sale.status.isAwaitingPayment) awaiting += sale.amountInCents;
      if (sale.status.isLost) lost += sale.amountInCents;
    }
    return SalesSummary(
      orderCount: count,
      receivedCents: received,
      awaitingCents: awaiting,
      lostCents: lost,
    );
  }

  static const SalesSummary empty = SalesSummary(
    orderCount: 0,
    receivedCents: 0,
    awaitingCents: 0,
    lostCents: 0,
  );

  final int orderCount;

  /// Pago + Enviado.
  final int receivedCents;

  /// Pendente.
  final int awaitingCents;

  /// Cancelado + Devolvido.
  final int lostCents;
}
