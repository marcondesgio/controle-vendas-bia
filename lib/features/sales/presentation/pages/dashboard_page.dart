import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/formatters/br_date.dart';
import '../../../../core/formatters/brl_currency.dart';
import '../../../../core/router/app_routes.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/services/revenue_report.dart';
import '../controllers/dashboard_controller.dart';
import '../styles/tag_styles.dart';
import '../widgets/revenue_bar_chart.dart';
import '../widgets/summary_cards.dart';

/// Versão 2.0: dashboard de controle financeiro.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  Future<void> _pickRange(BuildContext context) async {
    final controller = context.read<DashboardController>();
    final current = controller.customRange ?? controller.report.range;
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100, 12, 31),
      initialDateRange: current == null
          ? null
          : DateTimeRange(start: current.start, end: current.end),
      locale: const Locale('pt', 'BR'),
      helpText: 'Selecione o período',
      saveText: 'Aplicar',
      cancelText: 'Cancelar',
      fieldStartLabelText: 'Início',
      fieldEndLabelText: 'Fim',
      fieldStartHintText: BrDate.hint,
      fieldEndHintText: BrDate.hint,
    );
    if (picked != null) controller.setCustomRange(DateRange(picked.start, picked.end));
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<DashboardController>();
    final report = controller.report;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Voltar para as vendas',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.sales),
        ),
        title: const Text('Dashboard financeiro 2.0'),
      ),
      body: controller.isLoading
          ? const Center(child: CircularProgressIndicator())
          : controller.error != null
              ? Center(child: Text(controller.error!))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 48),
                  children: [
                    Text('Período de rendimento', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        for (final g in RevenueGranularity.values)
                          ChoiceChip(
                            label: Text(g.label),
                            avatar: Icon(_iconFor(g), size: 18),
                            selected: controller.granularity == g,
                            onSelected: (_) => g == RevenueGranularity.custom
                                ? _pickRange(context)
                                : controller.setGranularity(g),
                          ),
                        if (controller.granularity == RevenueGranularity.custom)
                          TextButton.icon(
                            onPressed: () => _pickRange(context),
                            icon: const Icon(Icons.edit_calendar_outlined),
                            label: const Text('Alterar datas'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (report.range != null)
                      Text(
                        '${BrDate.format(report.range!.start)} a '
                        '${BrDate.format(report.range!.end)} • '
                        'agrupado por ${_bucketLabel(report.bucketSize)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    const SizedBox(height: 20),
                    SummaryCards(summary: report.summary),
                    const SizedBox(height: 20),
                    _Section(
                      title: 'Faturamento (Pago + Enviado)',
                      child: RevenueBarChart(
                        buckets: report.buckets,
                        bucketSize: report.bucketSize,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _Section(
                      title: 'Recebido por forma de pagamento',
                      child: _PaymentBreakdown(values: report.receivedByPayment),
                    ),
                  ],
                ),
    );
  }

  static IconData _iconFor(RevenueGranularity g) => switch (g) {
        RevenueGranularity.daily => Icons.today,
        RevenueGranularity.weekly => Icons.view_week_outlined,
        RevenueGranularity.monthly => Icons.calendar_month,
        RevenueGranularity.custom => Icons.date_range,
      };

  static String _bucketLabel(BucketSize size) => switch (size) {
        BucketSize.day => 'dia',
        BucketSize.week => 'semana',
        BucketSize.month => 'mês',
      };
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

/// Barras horizontais com o recebido por forma de pagamento.
class _PaymentBreakdown extends StatelessWidget {
  const _PaymentBreakdown({required this.values});

  final Map<PaymentMethod?, int> values;

  @override
  Widget build(BuildContext context) {
    final total = values.values.fold<int>(0, (a, b) => a + b);
    if (total == 0) return const Text('Sem faturamento no período selecionado.');

    final entries = values.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final theme = Theme.of(context);
    return Column(
      children: [
        for (final e in entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 150,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: e.key?.toChip() ?? missingPaymentChip,
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: e.value / total,
                      minHeight: 12,
                      color: e.key?.color ?? theme.colorScheme.outline,
                      backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 170,
                  child: Text(
                    '${BrlCurrency.format(e.value)} (${(e.value / total * 100).toStringAsFixed(0)}%)',
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
