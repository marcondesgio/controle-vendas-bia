import 'package:desafio/features/sales/domain/entities/order_status.dart';
import 'package:desafio/features/sales/domain/entities/payment_method.dart';
import 'package:desafio/features/sales/domain/entities/sale.dart';
import 'package:desafio/features/sales/domain/services/revenue_report.dart';
import 'package:flutter_test/flutter_test.dart';

Sale _sale(DateTime date, int cents, OrderStatus status) => Sale(
      id: '$date$cents',
      clientName: 'Cliente',
      product: 'Produto',
      quantity: 1,
      amountInCents: cents,
      status: status,
      date: date,
      paymentMethod: PaymentMethod.pix,
    );

void main() {
  final sales = [
    _sale(DateTime(2025, 1, 6), 1000, OrderStatus.pago), // segunda
    _sale(DateTime(2025, 1, 8), 500, OrderStatus.enviado),
    _sale(DateTime(2025, 1, 20), 300, OrderStatus.pendente),
    _sale(DateTime(2025, 2, 3), 700, OrderStatus.pago),
    _sale(DateTime(2025, 2, 4), 200, OrderStatus.cancelado),
  ];

  test('mensal agrupa por mês e soma só Pago + Enviado como faturamento', () {
    final report = RevenueReport.build(sales, granularity: RevenueGranularity.monthly);
    expect(report.buckets.length, 2);
    expect(report.buckets[0].receivedCents, 1500);
    expect(report.buckets[0].awaitingCents, 300);
    expect(report.buckets[1].receivedCents, 700);
    expect(report.summary.receivedCents, 2200);
  });

  test('semanal começa na segunda-feira e inclui semanas sem venda', () {
    final report = RevenueReport.build(sales, granularity: RevenueGranularity.weekly);
    expect(report.buckets.first.start, DateTime(2025, 1, 6));
    expect(report.buckets.first.receivedCents, 1500);
    expect(report.buckets.length, 5); // 06/01, 13/01, 20/01, 27/01, 03/02
  });

  test('diário tem uma barra por dia do período', () {
    final report = RevenueReport.build(sales, granularity: RevenueGranularity.daily);
    expect(report.buckets.length, 30); // 06/01 a 04/02
  });

  test('personalizado filtra o intervalo escolhido', () {
    final report = RevenueReport.build(
      sales,
      granularity: RevenueGranularity.custom,
      customRange: DateRange(DateTime(2025, 2, 1), DateTime(2025, 2, 28)),
    );
    expect(report.bucketSize, BucketSize.day);
    expect(report.summary.orderCount, 2);
    expect(report.summary.receivedCents, 700);
    expect(report.receivedByPayment[PaymentMethod.pix], 700);
  });
}
