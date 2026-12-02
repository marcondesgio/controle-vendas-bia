import '../entities/payment_method.dart';
import '../entities/sale.dart';
import 'sales_summary.dart';

/// Filtro de período do dashboard.
enum RevenueGranularity {
  daily('Diário'),
  weekly('Semanal'),
  monthly('Mensal'),
  custom('Personalizado');

  const RevenueGranularity(this.label);

  final String label;
}

/// Tamanho de cada barra do gráfico.
enum BucketSize { day, week, month }

/// Intervalo de datas fechado (início e fim inclusos).
class DateRange {
  DateRange(DateTime start, DateTime end)
      : start = DateTime(start.year, start.month, start.day),
        end = DateTime(end.year, end.month, end.day);

  final DateTime start;
  final DateTime end;

  bool contains(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    return !d.isBefore(start) && !d.isAfter(end);
  }

  int get days => end.difference(start).inDays + 1;
}

/// Uma barra do gráfico: totais de um dia, semana ou mês.
class RevenueBucket {
  RevenueBucket({required this.start, required this.end});

  final DateTime start;
  final DateTime end;
  int receivedCents = 0;
  int awaitingCents = 0;
  int lostCents = 0;
  int orders = 0;
}

/// Relatório de faturamento do dashboard, calculado só a partir das vendas
/// (regra de negócio pura, sem Flutter).
class RevenueReport {
  const RevenueReport({
    required this.range,
    required this.bucketSize,
    required this.buckets,
    required this.summary,
    required this.receivedByPayment,
  });

  /// Monta o relatório.
  ///
  /// - Diário / Semanal / Mensal: todo o período com vendas, agrupado por
  ///   dia, semana (segunda a domingo) ou mês.
  /// - Personalizado: o intervalo escolhido; o agrupamento se ajusta ao
  ///   tamanho (até 62 dias por dia, até 1 ano por semana, acima disso por mês).
  factory RevenueReport.build(
    List<Sale> sales, {
    required RevenueGranularity granularity,
    DateRange? customRange,
  }) {
    final range = granularity == RevenueGranularity.custom && customRange != null
        ? customRange
        : _fullRange(sales);
    if (range == null) return RevenueReport.empty;

    final size = switch (granularity) {
      RevenueGranularity.daily => BucketSize.day,
      RevenueGranularity.weekly => BucketSize.week,
      RevenueGranularity.monthly => BucketSize.month,
      RevenueGranularity.custom => range.days <= 62
          ? BucketSize.day
          : (range.days <= 366 ? BucketSize.week : BucketSize.month),
    };

    // Barras contínuas (inclusive períodos sem venda), do início ao fim.
    final buckets = <RevenueBucket>[];
    var cursor = _bucketStart(range.start, size);
    while (!cursor.isAfter(range.end)) {
      final next = _nextBucket(cursor, size);
      buckets.add(RevenueBucket(start: cursor, end: next.subtract(const Duration(days: 1))));
      cursor = next;
    }

    final inRange = sales.where((s) => range.contains(s.date)).toList();
    final byPayment = <PaymentMethod?, int>{};
    for (final sale in inRange) {
      final bucket = buckets.lastWhere((b) => !sale.date.isBefore(b.start));
      bucket.orders++;
      if (sale.status.isReceived) {
        bucket.receivedCents += sale.amountInCents;
        byPayment[sale.paymentMethod] = (byPayment[sale.paymentMethod] ?? 0) + sale.amountInCents;
      }
      if (sale.status.isAwaitingPayment) bucket.awaitingCents += sale.amountInCents;
      if (sale.status.isLost) bucket.lostCents += sale.amountInCents;
    }

    return RevenueReport(
      range: range,
      bucketSize: size,
      buckets: buckets,
      summary: SalesSummary.fromSales(inRange),
      receivedByPayment: byPayment,
    );
  }

  static final RevenueReport empty = RevenueReport(
    range: null,
    bucketSize: BucketSize.day,
    buckets: const [],
    summary: SalesSummary.empty,
    receivedByPayment: const {},
  );

  final DateRange? range;
  final BucketSize bucketSize;
  final List<RevenueBucket> buckets;
  final SalesSummary summary;

  /// Faturamento recebido (Pago + Enviado) por forma de pagamento;
  /// a chave `null` representa "Não informado".
  final Map<PaymentMethod?, int> receivedByPayment;

  bool get hasRevenue => buckets.any((b) => b.receivedCents > 0);

  static DateRange? _fullRange(List<Sale> sales) {
    if (sales.isEmpty) return null;
    var min = sales.first.date;
    var max = sales.first.date;
    for (final s in sales) {
      if (s.date.isBefore(min)) min = s.date;
      if (s.date.isAfter(max)) max = s.date;
    }
    return DateRange(min, max);
  }

  static DateTime _bucketStart(DateTime d, BucketSize size) => switch (size) {
        BucketSize.day => DateTime(d.year, d.month, d.day),
        BucketSize.week => DateTime(d.year, d.month, d.day - (d.weekday - DateTime.monday)),
        BucketSize.month => DateTime(d.year, d.month),
      };

  static DateTime _nextBucket(DateTime start, BucketSize size) => switch (size) {
        BucketSize.day => DateTime(start.year, start.month, start.day + 1),
        BucketSize.week => DateTime(start.year, start.month, start.day + 7),
        BucketSize.month => DateTime(start.year, start.month + 1),
      };
}
