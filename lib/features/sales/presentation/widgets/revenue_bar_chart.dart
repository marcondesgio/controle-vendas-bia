import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/formatters/br_date.dart';
import '../../../../core/formatters/brl_currency.dart';
import '../../domain/services/revenue_report.dart';

/// Gráfico de barras do faturamento (Pago + Enviado) por período.
/// Feito só com widgets do Flutter: sem dependência de pacote de gráficos.
class RevenueBarChart extends StatelessWidget {
  const RevenueBarChart({
    super.key,
    required this.buckets,
    required this.bucketSize,
    this.height = 240,
  });

  final List<RevenueBucket> buckets;
  final BucketSize bucketSize;
  final double height;

  static final DateFormat _dayMonth = DateFormat('dd/MM', 'pt_BR');
  static const List<String> _months = [
    'jan', 'fev', 'mar', 'abr', 'mai', 'jun', 'jul', 'ago', 'set', 'out', 'nov', 'dez',
  ];
  static const List<String> _monthNames = [
    'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
    'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro',
  ];

  String _label(RevenueBucket b) => switch (bucketSize) {
        BucketSize.day || BucketSize.week => _dayMonth.format(b.start),
        BucketSize.month =>
          '${_months[b.start.month - 1]}/${(b.start.year % 100).toString().padLeft(2, '0')}',
      };

  String _period(RevenueBucket b) => switch (bucketSize) {
        BucketSize.day => BrDate.format(b.start),
        BucketSize.week => '${BrDate.format(b.start)} a ${BrDate.format(b.end)}',
        BucketSize.month => '${_monthNames[b.start.month - 1]}/${b.start.year}',
      };

  /// Valor curto para o topo da barra: R$ 1,2 mil.
  static String _compact(int cents) {
    final reais = cents / 100;
    if (reais >= 1000) {
      return 'R\$ ${NumberFormat('#,##0.0', 'pt_BR').format(reais / 1000)} mil';
    }
    return 'R\$ ${NumberFormat('#,##0', 'pt_BR').format(reais)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (buckets.every((b) => b.receivedCents == 0)) {
      return SizedBox(
        height: height,
        child: const Center(child: Text('Sem faturamento no período selecionado.')),
      );
    }

    final maxCents = buckets.map((b) => b.receivedCents).reduce((a, b) => a > b ? a : b);
    final slotWidth = bucketSize == BucketSize.month ? 72.0 : 52.0;
    final showValues = buckets.length <= 16;
    const labelArea = 40.0;
    const valueArea = 20.0;
    final barArea = height - labelArea - valueArea;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Maior período: ${BrlCurrency.format(maxCents)}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: height,
          child: Scrollbar(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final b in buckets)
                    SizedBox(
                      width: slotWidth,
                      child: Tooltip(
                        message: '${_period(b)}\n'
                            'Recebido: ${BrlCurrency.format(b.receivedCents)}\n'
                            'A receber: ${BrlCurrency.format(b.awaitingCents)}\n'
                            'Pedidos: ${b.orders}',
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            SizedBox(
                              height: valueArea,
                              child: showValues && b.receivedCents > 0
                                  ? FittedBox(
                                      child: Text(
                                        _compact(b.receivedCents),
                                        style: theme.textTheme.labelSmall,
                                      ),
                                    )
                                  : null,
                            ),
                            SizedBox(
                              height: barArea,
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 350),
                                  curve: Curves.easeOut,
                                  width: slotWidth * 0.6,
                                  height: b.receivedCents == 0
                                      ? 2
                                      : (b.receivedCents / maxCents * barArea).clamp(4.0, barArea),
                                  decoration: BoxDecoration(
                                    color: b.receivedCents == 0
                                        ? theme.colorScheme.outlineVariant
                                        : theme.colorScheme.primary,
                                    borderRadius:
                                        const BorderRadius.vertical(top: Radius.circular(6)),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              height: labelArea,
                              child: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  _label(b),
                                  style: theme.textTheme.labelSmall,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
